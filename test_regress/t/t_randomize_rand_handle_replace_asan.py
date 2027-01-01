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
test.top_filename = "t/t_randomize_rand_handle_replace.v"

if not test.have_solver:
    test.skip("No constraint solver installed")

# --runtime-debug builds with -fsanitize=address, to catch writes into freed objects
test.compile(verilator_flags2=["--binary", "--runtime-debug"])

test.execute()

test.passes()
