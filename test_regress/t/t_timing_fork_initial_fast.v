// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// The initial block itself doesn't suspend, but what it forks runs until $finish

module t;
  bit clk;
  int cyc;

  initial
    fork
      forever #1 clk = ~clk;
      forever begin
        @(posedge clk);
        ++cyc;
      end
    join_none

  initial begin
    #100;
    if (cyc != 50) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
