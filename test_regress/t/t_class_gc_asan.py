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
test.top_filename = "t/t_class_gc.v"

# --runtime-debug builds with -fsanitize=address, to catch use after free
test.compile(verilator_flags2=["--binary", "--runtime-debug"])

test.execute(all_run_flags=["+verilator+gc+min+20", "+verilator+gc+stats"])

test.file_grep(test.run_log_filename, r'Class cycle collector: scanned')

test.passes()
