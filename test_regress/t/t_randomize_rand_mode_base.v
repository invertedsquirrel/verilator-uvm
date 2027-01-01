// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Many classes share the rand_mode state and the randomizer of their base class

class Base;
  rand bit [7:0] b;
endclass

class D1 extends Base;
  rand bit [7:0] d;
  constraint c { d inside {[1 : 9]}; }
endclass

class D2 extends Base;
  rand bit [7:0] d;
  constraint c { d inside {[11 : 19]}; b != d; }
endclass

class D3 extends D2;
  rand bit [7:0] e;
  constraint c3 { e == d + 1; }
endclass

module t;
  Base plain;
  D1 d1, d1b;
  D2 d2;
  D3 d3, d3b;

  initial begin
    plain = new;
    plain.b = 5;
    plain.b.rand_mode(0);
    `checkd(plain.randomize(), 1);
    `checkd(plain.b, 8'd5);
    d1 = new;
    d1b = new;
    d2 = new;
    d3 = new;
    for (int i = 0; i < 10; i++) begin
      `checkd(d1.randomize(), 1);
      `checkd(d1.d inside {[1 : 9]}, 1'b1);
      `checkd(d2.randomize() with { d > 15; }, 1);
      `checkd(d2.d inside {[16 : 19]}, 1'b1);
      `checkd(d3.randomize(), 1);
      `checkd(d3.e, d3.d + 8'd1);
      // Inline constraints must not stay
      if (i > 4) `checkd(d2.randomize() with { d < 13; }, 1);
    end
    // Modes set before the first randomize
    d1b.d = 200;
    d1b.d.rand_mode(0);
    `checkd(d1b.randomize(), 0);
    d1b.d = 3;
    `checkd(d1b.randomize(), 1);
    `checkd(d1b.d, 8'd3);
    d1b.d.rand_mode(1);
    // Modes of one object do not change another
    d3.d = 14;
    d3.d.rand_mode(0);
    d3b = new;
    for (int i = 0; i < 5; i++) begin
      `checkd(d3.randomize(), 1);
      `checkd(d3.d, 8'd14);
      `checkd(d3.e, 8'd15);
      `checkd(d3b.randomize() with { d == 18; }, 1);
      `checkd(d3b.e, 8'd19);
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
