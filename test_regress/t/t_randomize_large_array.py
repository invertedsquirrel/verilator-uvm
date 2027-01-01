#!/usr/bin/env python3
# DESCRIPTION: Verilator: Verilog Test driver/expect definition
#
# This program is free software; you can redistribute it and/or modify it
# under the terms of either the GNU Lesser General Public License Version 3
# or the Perl Artistic License Version 2.0.
# SPDX-FileCopyrightText: 2026 Don Cober
# SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0

import vltest_bootstrap

test.scenarios('simulator')

if not test.have_solver:
    test.skip("No constraint solver installed")

solver_log = test.obj_dir + "/solver.log"

test.compile(verilator_flags2=["--binary"])

test.execute(all_run_flags=["+verilator+solver+file+" + solver_log])

# An XOR of too many bits makes the solver very slow.  The log splits long commands over lines.
with open(solver_log, 'r', encoding="utf8") as fh:
    xors = fh.read().split("(bvxor")[1:]
if not xors:
    test.error("No XOR constraints in solver log")
longest = max(xor.split("(check-sat")[0].count("(_ extract") for xor in xors)
if longest > 2000:
    test.error("XOR constraint of " + str(longest) + " bits in solver log")

test.passes()
