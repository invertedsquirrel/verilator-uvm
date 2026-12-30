// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkr(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got=%.17g exp=%.17g\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Time literals must have the value nearest to what is written, as any other real literal

module unit_ps;
  timeunit 1ps; timeprecision 1ps;
  initial begin
    `checkr(1ns, 1000.0);
    `checkr(2.1ns, 2100.0);
    `checkr(3ns, 3000.0);
    `checkr(1us, 1000000.0);
    `checkr(7ps, 7.0);
    `checkr(0.625ns / 1ns, 0.625);
    `checkr($floor((0.625ns / 1ns) * 16), 10.0);
  end
endmodule

module unit_ns;
  timeunit 1ns; timeprecision 1ps;
  initial begin
    `checkr(1ns, 1.0);
    `checkr(2.1ns, 2.1);
    `checkr(1us, 1000.0);
    `checkr(7ps, 0.007);
    `checkr(0.625ns, 0.625);
  end
endmodule

module unit_us;
  timeunit 1us; timeprecision 1ps;
  initial begin
    `checkr(1ns, 0.001);
    `checkr(0.625ns, 0.000625);
    `checkr(1ms, 1000.0);
  end
endmodule

module t;
  timeunit 1ns; timeprecision 1ps;
  unit_ps u_ps ();
  unit_ns u_ns ();
  unit_us u_us ();
  initial begin
    #1;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
