// -*- mode: C++; c-file-style: "cc-mode" -*-
//*************************************************************************
// DESCRIPTION: Verilator: Assertion expansion
//
// Code available from: https://verilator.org
//
//*************************************************************************
//
// This program is free software; you can redistribute it and/or modify it
// under the terms of either the GNU Lesser General Public License Version 3
// or the Perl Artistic License Version 2.0.
// SPDX-FileCopyrightText: 2005-2027 Wilson Snyder
// SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0
//
//*************************************************************************

#ifndef VERILATOR_V3ASSERT_H_
#define VERILATOR_V3ASSERT_H_

#include "config_build.h"
#include "verilatedos.h"

#include "V3Ast.h"

//============================================================================

class V3AssertCommon final {
public:
    // Check a sampled value function can sample a value of this type, else report it on nodep
    static void checkSampledDType(AstNode* nodep, const AstNodeDType* dtypep,
                                  bool allowUnpacked = false) VL_MT_DISABLED;
    // Element data type of an unpacked array, else the data type itself
    static const AstNodeDType* sampledElementDTypep(const AstNodeDType* dtypep) VL_MT_DISABLED;
    static void collectDefaultDisable(AstNetlist* nodep) VL_MT_DISABLED;
    // Return an expression reading the assertion control state. With sitep, from newAssertSite(),
    // this is the state of one assertion. Prefix and suffix are added to the C++ expression.
    static AstCExpr* newAssertCtlGet(FileLine* flp, const char* query, VAssertType type,
                                     VAssertDirectiveType directiveType, AstVar* sitep,
                                     int width = 1, const string& prefix = "",
                                     const string& suffix = "") VL_MT_DISABLED;
    // True if the design has assertion controls that select scopes or assertions
    static bool hasScopedAssertCtl(AstNetlist* nodep) VL_MT_DISABLED;
    // Create a variable in modp with the handle of the control state of the assertion nodep
    static AstVar* newAssertSite(const AstNode* nodep, AstNodeModule* modp,
                                 const string& name) VL_MT_DISABLED;
    // Check an SVA value is within the implementation limit, else report it on nodep
    static bool checkSvaValueLimit(AstNode* nodep, const AstConst* constp,
                                   const char* what) VL_MT_DISABLED;
    // Fold the bounds of a cycle delay in a sequence, and check they are non-negative
    // elaboration-time constants (IEEE 1800-2023 16.7). If not, report it on errp, and replace
    // them with constants, so later steps do not fail after the error.
    static void checkSvaCycleDelay(AstDelay* nodep, AstNode* errp) VL_MT_DISABLED;
    // True if the expression references a formal argument of a sequence or property
    static bool refsSvaFormal(const AstNode* nodep) VL_MT_DISABLED;
};

class V3Assert final {
public:
    static void assertAll(AstNetlist* nodep) VL_MT_DISABLED;
};

#endif  // Guard
