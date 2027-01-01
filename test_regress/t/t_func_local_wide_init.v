// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// IEEE 1800-2023 6.21: a 2-state automatic variable starts as zero on each call,
// including when its width is not a multiple of the word size

class Cls;
  int m_ones = 0;

  // Leave ones on the stack where check()'s variables go
  virtual function void dirty();
    bit [1:0][1039:0] a;
    bit [1:0][519:0] b;
    bit [1:0][1055:0] c;
    bit [2080:0] d;
    for (int i = 0; i < 2080; ++i) a[i/1040][i%1040] = 1'b1;
    for (int i = 0; i < 1040; ++i) b[i/520][i%520] = 1'b1;
    for (int i = 0; i < 2112; ++i) c[i/1056][i%1056] = 1'b1;
    for (int i = 0; i < 2081; ++i) d[i] = 1'b1;
    m_ones += $countones(a) + $countones(b) + $countones(c) + $countones(d);
  endfunction

  virtual function void check(int n);
    bit [1:0][1039:0] a;
    bit [1:0][519:0] b;
    bit [1:0][1055:0] c;
    bit [2080:0] d;
    for (int i = 0; i < n; ++i) begin
      a[i%2][i] = 1'b1;
      b[i%2][i] = 1'b1;
      c[i%2][i] = 1'b1;
      d[i] = 1'b1;
    end
    `checkd($countones(a), n);
    `checkd($countones(b), n);
    `checkd($countones(c), n);
    `checkd($countones(d), n);
  endfunction
endclass

module t;
  Cls c;
  initial begin
    c = new;
    c.dirty();
    c.check(0);
    c.dirty();
    c.check(3);
    `checkd(c.m_ones, 2 * (2080 + 1040 + 2112 + 2081));
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
