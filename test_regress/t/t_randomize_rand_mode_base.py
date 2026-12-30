#!/usr/bin/env python3
# DESCRIPTION: Verilator: Verilog Test driver/expect definition
#
# This program is free software; you can redistribute it and/or modify it
# under the terms of either the GNU Lesser General Public License Version 3
# or the Perl Artistic License Version 2.0.
# SPDX-FileCopyrightText: 2026 Don Cober
# SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0

import vltest_bootstrap

test.scenarios('vlt')

if not test.have_solver:
    test.skip("No constraint solver installed")

test.compile(verilator_flags2=["--binary"])

# The constructor sets the rand_mode state of the base class once, not once for each class
text = "".join(test.file_contents(f) for f in test.glob_some(test.obj_dir + "/*.cpp"))
calls = text.count("constraint.set_randmode(")
if calls != 1:
    test.error("Expected one call of set_randmode, got " + str(calls))

test.execute()

test.passes()
