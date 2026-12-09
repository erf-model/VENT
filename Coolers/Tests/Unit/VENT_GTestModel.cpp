/**
 * @file VENT_GTestModel.cpp
 * @brief Unit tests of the skeleton of VENT's structure model "vent"
 *
 * Coolers/ERFStructureModel.cmake adds this file through erf_structure_model_add_unit_tests,
 * so it is compiled into ERF's erf_unit_tests with ERF's test main, and the model is in
 * that executable through erf_structure_model_add. The tests reach the model by its
 * registered name, as ERF does.
 */
#include <gtest/gtest.h>

#include <ERF_StructureModelRegistry.H>

#include <AMReX_BoxArray.H>
#include <AMReX_DistributionMapping.H>
#include <AMReX_MultiFab.H>

#include <algorithm>
#include <string>
#include <vector>

using namespace amrex;

TEST(VentModel, IsRegisteredAsVent)
{
    const std::vector<std::string> names = structure_model_names();
    EXPECT_NE(std::find(names.begin(), names.end(), std::string("vent")), names.end())
        << "erf.structures.model = vent would not be accepted by this executable";

    auto model = make_structure_model("vent", 2);
    ASSERT_NE(model, nullptr) << "the vent model is not compiled into this executable";
    EXPECT_STREQ(model->name(), "vent");
    // It writes <checkpoint>/vent/Header and reads it back, so ERF may restart with it
    EXPECT_TRUE(model->supports_restart());
    // No cooler units yet: the finest level, no support and no plotfile fields
    EXPECT_EQ(model->level(0), 0);
    EXPECT_EQ(model->level(2), 2);
    EXPECT_TRUE(model->support().empty());
    EXPECT_TRUE(model->plot_var_names().empty());
}

TEST(VentModel, AddsNothingToTheMomentumSources)
{
    auto model = make_structure_model("vent", 0);
    ASSERT_NE(model, nullptr);

    // Face-centered sources on two boxes, holding values ERF's own sources would have left
    BoxArray ba(Box(IntVect(0, 0, 0), IntVect(15, 7, 7)));
    ba.maxSize(8);
    const DistributionMapping dm(ba);
    MultiFab xsrc(amrex::convert(ba, IntVect(1, 0, 0)), dm, 1, 1);
    MultiFab ysrc(amrex::convert(ba, IntVect(0, 1, 0)), dm, 1, 1);
    MultiFab zsrc(amrex::convert(ba, IntVect(0, 0, 1)), dm, 1, 1);
    xsrc.setVal(Real(3.0));
    ysrc.setVal(Real(-5.0));
    zsrc.setVal(Real(7.0));

    model->add_momentum_sources(0, xsrc, ysrc, zsrc);

    // Exact in single and double precision: small integers, and nothing may be added
    EXPECT_EQ(xsrc.min(0, 1), Real(3.0));
    EXPECT_EQ(xsrc.max(0, 1), Real(3.0));
    EXPECT_EQ(ysrc.min(0, 1), Real(-5.0));
    EXPECT_EQ(ysrc.max(0, 1), Real(-5.0));
    EXPECT_EQ(zsrc.min(0, 1), Real(7.0));
    EXPECT_EQ(zsrc.max(0, 1), Real(7.0));
}
