// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// Input skews with long and irregular times between clocking events, or without any event

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0)
// verilog_format: on

module t;
  timeunit 1ns; timeprecision 1ns;

  logic clk = 0;
  logic never = 0;
  int fast = 0;  // Changes every ns, so is the time
  int slow = 0;  // Changes every 100 ns

  clocking cb3 @(posedge clk);
    input #3 fast, slow;
  endclocking
  clocking cb20 @(posedge clk);
    input #20 fast, slow;
  endclocking
  clocking cbn @(posedge never);
    input #3 fast;
  endclocking

  always #1 begin
    fast = -1;  // Glitch, never visible
    fast = int'($time);
  end
  always #100 slow = int'($time);

  task tick(input int gap);
    int now;
    #(gap);
    now = int'($time);
    clk = 1;
    @(cb3);
    #0;
    `checkd(cb3.fast, now - 3);
    `checkd(cb20.fast, now - 20);
    `checkd(cb3.slow, (now - 3) / 100 * 100);
    `checkd(cb20.slow, (now - 20) / 100 * 100);
    #1 clk = 0;
  endtask

  initial begin
    tick(30);
    tick(1);
    tick(2);
    tick(64);  // Less than the skew after 'slow' changes
    tick(5);
    tick(5000);
    tick(1);
    for (int i = 1; i < 40; ++i) tick(i);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
