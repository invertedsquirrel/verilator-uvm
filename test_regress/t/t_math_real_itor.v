// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkr(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got=%f exp=%f\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0)
// verilog_format: on

module t;
  real arr[2];
  real r;
  int i;
  initial begin
    arr[0] = 25.0;
    arr[1] = -2.6;
    i = -7;
    // Converted to integer, with rounding, then back
    r = 1000 / $itor(arr[0]);
    `checkr(r, 40.0);
    `checkr($itor(arr[1]), -3.0);
    `checkr($itor(2.5), 3.0);
    `checkr($itor(i), -7.0);
    `checkr($itor(32'hffffffff), 4294967295.0);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
