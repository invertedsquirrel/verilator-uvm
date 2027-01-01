// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// A copied object must be randomized independently of the original
class Base;
  int id;
endclass

class Item extends Base;
  rand bit [15:0] a;
  rand bit [7:0] arr[4];
  bit [15:0] lo;
  constraint c {
    a > lo;
    foreach (arr[i]) arr[i] < 100;
  }
endclass

module t;
  Base plain, plain2;
  Item x, y, early;
  bit [15:0] saved;
  bit [7:0] saved_arr[4];
  int changed;

  initial begin
    plain = new;
    plain.id = 5;
    plain2 = new plain;
    `checkd(plain2.id, 5);
    `checkd(plain2.randomize(), 1);

    x = new;
    early = new x;  // Copied before the first randomize
    `checkd(x.randomize(), 1);
    y = new x;
    `checkd(y.a, x.a);
    saved = x.a;
    saved_arr = x.arr;
    for (int i = 0; i < 10; i++) begin
      y.lo = 16'd60000;
      `checkd(y.randomize(), 1);
      `checkd(y.a > 16'd60000, 1'b1);
      foreach (y.arr[j]) `checkd(y.arr[j] < 100, 1'b1);
      `checkd(early.randomize(), 1);
      if (y.arr != saved_arr) changed++;
      // The original is unchanged
      `checkd(x.a, saved);
      foreach (x.arr[j]) `checkd(x.arr[j], saved_arr[j]);
    end
    `checkd(changed > 0, 1'b1);
    saved = y.a;
    `checkd(x.randomize(), 1);
    `checkd(y.a, saved);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
