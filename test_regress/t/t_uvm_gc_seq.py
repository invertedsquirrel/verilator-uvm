#!/usr/bin/env python3
# DESCRIPTION: Verilator: Verilog Test driver/expect definition
#
# This program is free software; you can redistribute it and/or modify it
# under the terms of either the GNU Lesser General Public License Version 3
# or the Perl Artistic License Version 2.0.
# SPDX-FileCopyrightText: 2026 Don Cober
# SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0

import vltest_bootstrap

test.priority(50)
test.scenarios("vlt")

if test.have_dev_gcov:
    test.skip("Test suite intended for full dev coverage without needing this test")

test.compile(v_flags2=[
    "--binary",
    test.build_jobs_groups,
    "--CFLAGS -O0",
    "-Wall",
    "+incdir+t/uvm",  #
    "t/uvm/uvm_pkg_all_v2020_3_1_nodpi.svh",
])

test.execute(all_run_flags=["+UVM_NO_RELNOTES", "+verilator+gc+min+500", "+verilator+gc+stats"])

test.file_grep(test.run_log_filename, r"UVM TEST PASSED")
test.file_grep(test.run_log_filename, r"Class cycle collector: scanned")

test.passes()
