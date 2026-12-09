/**
 * @file VENT_Model.cpp
 * @brief VENT's structure model "vent"
 *
 * VENT registers one model with ERF's structure coupling
 * (Submodules/ERF/Source/MovingBodies/Coupling/ERF_StructureModel.H);
 * erf.structures.model = vent selects it. The model holds no cooler units, samples
 * nothing and adds no source, so a run with it gives the plotfiles of the same run
 * without it. It carries:
 *
 * - the registration and the calls ERF makes (initialize, advance, the momentum-source
 *   call, finalize), each visible as one line in the log;
 * - the model's own record in ERF's checkpoint, <checkpoint>/vent/Header, with a format
 *   version. A restart reads it on the I/O rank and stops when it is missing or has
 *   another version.
 *
 * The model reads no inputs.
 */
#include <ERF_StructureModelRegistry.H>

#include <AMReX.H>
#include <AMReX_ParallelDescriptor.H>
#include <AMReX_Print.H>
#include <AMReX_Utility.H>
#include <AMReX_Vector.H>

#include <fstream>
#include <iomanip>
#include <sstream>
#include <string>
#include <vector>

using namespace amrex;

namespace {

/// Format version of <checkpoint>/vent/Header; raised when the record changes.
constexpr int vent_checkpoint_version = 1;

/// First line of <checkpoint>/vent/Header.
const char* const vent_checkpoint_title = "VENT checkpoint";

class VentModel : public StructureModel
{
public:
    explicit VentModel (int max_level) { amrex::ignore_unused(max_level); }

    const char* name () const override { return "vent"; }

    /// Level 0. With no units the model has no support to place on a finer level, and on
    /// level 0 ERF has no coarser level to restrict a source onto or to checkpoint one for.
    int level (int finest_level) const override
    {
        amrex::ignore_unused(finest_level);
        return 0;
    }

    /// No units, so no box: ERF's check against finer levels has nothing to refuse.
    std::vector<RealBox> support () const override { return {}; }

    void initialize (const StructureInit& init) override
    {
        m_end_time = init.time;
        if (!init.restart_chkfile.empty()) {
            read_checkpoint(init.restart_chkfile);
        }
        Print() << "VENT: structure model vent on level " << init.lev << ", "
                << m_num_units << " cooler units"
                << (init.restart_chkfile.empty() ? "" : ", restarted from " + init.restart_chkfile) << "\n";
    }

    void advance (const StructureStep& step) override
    {
        ++m_steps;
        m_end_time = step.time + step.dt;
    }

    /// Adds nothing: the model has no force on the air.
    void add_momentum_sources (int lev, MultiFab& xmom_src, MultiFab& ymom_src, MultiFab& zmom_src) const override
    {
        amrex::ignore_unused(lev, xmom_src, ymom_src, zmom_src);
    }

    void write_checkpoint (const std::string& checkpointname) const override
    {
        const std::string dir = checkpointname + "/vent";
        if (ParallelDescriptor::IOProcessor()) {
            if (!UtilCreateDirectory(dir, 0755)) { CreateDirectoryFailed(dir); }
            std::ofstream os(dir + "/Header");
            os << vent_checkpoint_title << "\n"
               << "version " << vent_checkpoint_version << "\n"
               << "units " << m_num_units << "\n";
            os.close();   // flush before the test: a full disk shows at the write, not at a restart
            if (!os) { Abort("erf.structures.model = vent: cannot write " + dir + "/Header"); }
        }
        ParallelDescriptor::Barrier();
    }

    bool supports_restart () const override { return true; }

    void finalize () override
    {
        // six digits: the same text in single and double precision for round step sizes
        Print() << std::setprecision(6) << "VENT: finished at t = " << m_end_time << " after "
                << m_steps << " steps of this run\n";
    }

private:
    /// Read <chkfile>/vent/Header. The I/O rank decides whether the file exists, so every
    /// rank takes the same branch on a file system that not all ranks see alike.
    void read_checkpoint (const std::string& chkfile)
    {
        const std::string file = chkfile + "/vent/Header";
        int exists = 0;
        if (ParallelDescriptor::IOProcessor()) { exists = FileExists(file) ? 1 : 0; }
        ParallelDescriptor::Bcast(&exists, 1, ParallelDescriptor::IOProcessorNumber());
        if (exists == 0) {
            Abort("erf.structures.model = vent: the checkpoint " + chkfile
                  + " holds no state of this model (no " + file + "); it was written without it");
        }
        Vector<char> buffer;
        ParallelDescriptor::ReadAndBcastFile(file, buffer);
        if (buffer.empty()) {
            Abort("erf.structures.model = vent: cannot read " + file);
        }
        std::istringstream is(std::string(buffer.dataPtr()));
        std::string title;
        std::string key_version;
        std::string key_units;
        int version = -1;
        int units = -1;
        std::getline(is, title);
        is >> key_version >> version >> key_units >> units;
        if (!is || title != vent_checkpoint_title || key_version != "version" || key_units != "units") {
            Abort("erf.structures.model = vent: cannot read " + file);
        }
        if (version != vent_checkpoint_version) {
            Abort("erf.structures.model = vent: " + file + " has version " + std::to_string(version)
                  + "; this executable reads version " + std::to_string(vent_checkpoint_version));
        }
        if (units != m_num_units) {
            Abort("erf.structures.model = vent: " + file + " holds " + std::to_string(units)
                  + " cooler units; this run has " + std::to_string(m_num_units));
        }
    }

    int m_num_units = 0;        // cooler units
    int m_steps = 0;            // steps advanced in this run (not checkpointed)
    double m_end_time = 0.0;    // end of the last step advanced, or the start time [s]
};

} // namespace

ERF_REGISTER_STRUCTURE_MODEL(VentModel, "vent")
