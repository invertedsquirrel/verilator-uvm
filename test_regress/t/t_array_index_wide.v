// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// Index with more bits than needed to address the array, see IEEE 1800-2023 7.4.5 and 11.5.1.
// An out-of-range write does nothing, and a read returns the default value.

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0h exp=%0h\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define checks(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got='%s' exp='%s'\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

interface Ifc;
  int m[4][8];
  int nb[4][8];
  bit [3:0][7:0] p;
endinterface

class Cls;
  int m[4][8];
endclass

module t;
  Ifc ifc ();
  virtual Ifc vif;
  Cls c;

  int a5[5];
  int a8[8];
  int neg[-2:1];
  int rev[7:4];
  bit [7:0] p8;
  bit [4:0] p5;
  bit [3:0][7:0] pp;
  logic [3:0] mem[2][4];
  string ss[4];
  real rr[4];

  longint li;
  bit [71:0] wide;
  bit [3:0] nib;
  byte sb;
  int n;

  function automatic int next();
    n++;
    return n;
  endfunction
  function automatic int val(int i, int j);
    return (i >= 0 && i < 4 && j >= 0 && j < 8) ? i * 8 + j + 1 : 0;
  endfunction

  // Also as constant functions
  function automatic int funcWrite(int n);
    int a[4];
    for (int i = 0; i < n; i++) a[i] = i + 1;
    return a[0];
  endfunction
  function automatic int funcRead(int n);
    int a[4];
    a[1] = 7;
    return a[n];
  endfunction
  function automatic bit [7:0] funcPackedWrite(int n);
    bit [7:0] p;
    p = 0;
    for (int i = 0; i < n; i++) p[i] = i >= 8 || i == 2;
    return p;
  endfunction
  function automatic bit funcPackedRead(int n);
    bit [7:0] p;
    p = 8'hff;
    return p[n];
  endfunction
  localparam int FUNC_WRITE = funcWrite(6);
  localparam int FUNC_READ = funcRead(5);
  localparam bit [7:0] FUNC_PWRITE = funcPackedWrite(12);
  localparam bit FUNC_PREAD = funcPackedRead(9);

  initial begin
    vif = ifc;
    c = new;

    // Writes
    for (int i = -20; i < 40; i++) begin
      a5[i] = 100 + i;
      a8[i] = 100 + i;
      neg[i] = 100 + i;
      rev[i] = 100 + i;
      p8[i] = i[0];
      p5[i] = i[0];
      pp[i] = 8'(100 + i);
      ss[i] = $sformatf("s%0d", i);
      rr[i] = 1.0 * i;
      for (int j = -5; j < 20; j++) mem[i][j] = 4'(i * 4 + j);
      for (int j = -5; j < 20; j++) c.m[i][j] = i * 8 + j + 1;
      for (int j = -5; j < 20; j++) vif.m[i][j] = i * 8 + j + 1;
      for (int j = -5; j < 20; j++) vif.nb[i][j] <= i * 8 + j + 1;
      vif.p[i] = 8'(100 + i);
    end
    #1;

    // Elements, with constant indices
    `checkh(a5[0], 100);
    `checkh(a5[4], 104);
    `checkh(a8[0], 100);
    `checkh(a8[7], 107);
    `checkh(p8, 8'haa);
    `checkh(p5, 5'b01010);
    `checkh(pp, 32'h67666564);
    `checkh(ifc.p, 32'h67666564);
    `checkh(ifc.m[0][0], 1);
    `checkh(ifc.m[3][7], 32);
    `checkh(ifc.nb[0][0], 1);
    `checkh(ifc.nb[3][7], 32);
    `checkh(c.m[0][0], 1);
    `checkh(c.m[3][7], 32);

    // Reads
    for (int i = -20; i < 40; i++) begin
      `checkh(a5[i], (i >= 0 && i < 5) ? 100 + i : 0);
      `checkh(a8[i], (i >= 0 && i < 8) ? 100 + i : 0);
      `checkh(neg[i], (i >= -2 && i < 2) ? 100 + i : 0);
      `checkh(rev[i], (i >= 4 && i < 8) ? 100 + i : 0);
      `checkh(p8[i], (i >= 0 && i < 8) ? i[0] : 1'b0);
      `checkh(pp[i], (i >= 0 && i < 4) ? 8'(100 + i) : 8'h0);
      `checks(ss[i], (i >= 0 && i < 4) ? $sformatf("s%0d", i) : "");
      if (rr[i] != ((i >= 0 && i < 4) ? 1.0 * i : 0.0)) `stop;
      for (int j = -5; j < 20; j++) begin
        `checkh(c.m[i][j], val(i, j));
        `checkh(vif.m[i][j], val(i, j));
        if (i >= 0 && i < 2 && j >= 0 && j < 4) `checkh(mem[i][j], 4'(i * 4 + j));
      end

      // Other index widths
      sb = byte'(i);
      `checkh(a8[sb], (i >= 0 && i < 8) ? 100 + i : 0);
      li = longint'(i) + (i[0] ? 64'h1_0000_0000 : 64'h0);
      `checkh(a8[li], (i >= 0 && i < 8 && !i[0]) ? 100 + i : 0);
      wide = '0;
      wide[2:0] = i[2:0];
      wide[70] = i[0];
      `checkh(a8[wide], !i[0] ? 100 + {29'd0, i[2:0]} : 0);
      nib = i[3:0];
      `checkh(a8[nib], nib < 8 ? 100 + {28'd0, nib} : 0);
    end

    // Index with side effects is evaluated once
    n = 3;
    a8[next()] = 7;
    `checkh(n, 4);
    `checkh(a8[4], 7);
    n = 23;
    a8[next()] = 9;
    `checkh(n, 24);
    `checkh(a8[0], 100);
    a8[next()]++;
    `checkh(n, 25);
    `checkh(a8[1], 101);
    `checkh(a8[next()], 0);
    `checkh(n, 26);

    // Functions, with constant and with variable arguments
    `checkh(FUNC_WRITE, 1);
    `checkh(FUNC_READ, 0);
    `checkh(FUNC_PWRITE, 8'h04);
    `checkh(FUNC_PREAD, 1'b0);
    n = 6;
    `checkh(funcWrite(n), 1);
    n = 5;
    `checkh(funcRead(n), 0);
    n = 12;
    `checkh(funcPackedWrite(n), 8'h04);
    n = 9;
    `checkh(funcPackedRead(n), 1'b0);

    // Partly out of range
    n = 8;
    p8[n+:4] = 4'hf;
    `checkh(p8, 8'haa);
    p8[n-2+:4] = 4'hf;
    `checkh(p8, 8'hea);

    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
