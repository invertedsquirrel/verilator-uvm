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

test.compile(verilator_flags2=['--stats', '-fno-inline-funcs-eager'])

test.execute(expect_filename=test.golden_filename)

if test.vlt_all:
    # The four calls with table entries are evaluated at compile time; the one that reaches
    # the default $display is not
    test.file_grep_not(test.obj_dir + "/" + test.vm_prefix + "___024root__0.cpp",
                       r'lut_TOP\(vlSymsp, [0-3]U, [4-7]U,')

    test.file_grep(test.stats, r'Optimizations, Const function calls evaluated\s+(\d+)', 8)

test.passes()
