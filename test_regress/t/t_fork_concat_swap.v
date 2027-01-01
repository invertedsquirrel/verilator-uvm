// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2027 Verilator Contributors
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// A concatenation assignment that reads a variable it writes, in a forked process.
// V3Const swaps it through temporaries, which need a lifetime for V3Fork.

class Cls;
  logic [3:0] a, b;
  task automatic swap();
    fork
      begin
        #1;
        {a, b} = {b, a};
      end
    join_none
  endtask
endclass

module t;
  logic clk = 0;
  always #5 clk = ~clk;

  logic [3:0] a, b, c, d;
  logic [7:0][2:0] sig;

  clocking cb @(posedge clk);
    output sig;
  endclocking

  task automatic swap_cd();
    fork
      begin
        #1;
        {c, d} = {d, c};
      end
    join_none
  endtask

  // Clocking drive to a part-select with a variable index that is also read on the RHS
  task automatic drive(int idx);
    logic [7:0][2:0] val;
    int off;
    val = 24'h123456;
    off = idx % 8;
    fork
      begin
        @(posedge clk);
        cb.sig[off] <= val[off];
      end
    join_none
  endtask

  initial begin
    automatic Cls obj = new;
    a = 4'h1;
    b = 4'h2;
    c = 4'h3;
    d = 4'h4;
    obj.a = 4'h5;
    obj.b = 4'h6;
    sig = '0;
    fork
      begin
        #1;
        {a, b} = {b, a};
      end
    join_none
    swap_cd();
    obj.swap();
    drive(2);
    #30;
    `checkh(a, 4'h2);
    `checkh(b, 4'h1);
    `checkh(c, 4'h4);
    `checkh(d, 4'h3);
    `checkh(obj.a, 4'h6);
    `checkh(obj.b, 4'h5);
    `checkh(sig, 24'h000040);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
