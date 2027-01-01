// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0x exp=%0x (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

class Regs;
  rand int other;
  rand bit [31:0] free[4];  // Not constrained
  rand bit [31:0] con[4];  // Constrained
  rand bit [15:0] md[2:1][0:2];  // Multidimensional, constrained
  rand bit [31:0] mdfree[2:1][0:2];
  rand bit [31:0] last;
  static rand bit [31:0] stat[3];
  constraint c_con {
    foreach (con[i]) con[i] inside {[1 : 1000], 5000};
    con[0] != con[1];
  }
  constraint c_md {foreach (md[i, j]) md[i][j] < 100 || md[i][j] == 200;}
  // Frozen elements also apply where they are not directly selected by a constant
  rand bit [1:0] sel;
  constraint c_sel {con[sel] == 5000;}

  function void only_port(int port);
    for (int x = 0; x < 4; x++) begin
      if (x != port) begin
        free[x].rand_mode(0);
        con[x].rand_mode(0);
      end
    end
  endfunction
endclass

module t;
  initial begin
    automatic Regs r = new;
    automatic bit [31:0] prev;
    automatic int changes_free = 0;
    automatic int changes_con = 0;
    automatic int changes_md = 0;
    automatic int changes_other = 0;

    for (int x = 0; x < 4; x++) `checkh(r.con[x].rand_mode(), 1);
    r.only_port(2);
    for (int x = 0; x < 4; x++) begin
      `checkh(r.free[x].rand_mode(), int'(x == 2));
      `checkh(r.con[x].rand_mode(), int'(x == 2));
      r.free[x] = x + 10;
      r.con[x] = x + 20;
    end
    foreach (r.md[i, j]) r.md[i][j] = 200;
    foreach (r.mdfree[i, j]) r.mdfree[i][j] = 300;
    r.md[2][1].rand_mode(0);
    r.mdfree[1][2].rand_mode(0);
    r.stat[1].rand_mode(0);
    r.stat[1] = 77;
    `checkh(r.md[2][0].rand_mode(), 1);
    `checkh(r.md[2][1].rand_mode(), 0);
    `checkh(r.md[1][1].rand_mode(), 1);

    repeat (20) begin
      prev = r.last;
      `checkh(r.randomize(), 1);
      if (r.last != prev) changes_other++;
      // Frozen
      `checkh(r.free[0], 10);
      `checkh(r.free[1], 11);
      `checkh(r.free[3], 13);
      `checkh(r.con[0], 20);
      `checkh(r.con[1], 21);
      `checkh(r.con[3], 23);
      `checkh(r.md[2][1], 200);
      `checkh(r.mdfree[1][2], 300);
      `checkh(r.stat[1], 77);
      // Random; only enabled element can meet c_sel
      `checkh(r.sel, 2);
      `checkh(r.con[2], 5000);
      if (r.free[2] != 12) changes_free++;
      foreach (r.md[i, j]) if (!(i == 2 && j == 1) && r.md[i][j] != 200) changes_md++;
      if (r.mdfree[2][1] != 300 && r.mdfree[1][1] != 300) changes_free++;
    end
    if (changes_free < 30) $stop;
    if (changes_md < 20) $stop;
    if (changes_other < 15) $stop;

    // Inline constraints
    r.c_sel.constraint_mode(0);
    `checkh(r.randomize() with { con[2] == 33; }, 1);
    `checkh(r.con[2], 33);
    `checkh(r.con[1], 21);
    `checkh(r.randomize() with { con[1] == 33; }, 0);  // Frozen at another value
    `checkh(r.con[1], 21);
    `checkh(r.randomize() with { con[1] == 21; }, 1);

    // Out of range must not affect other variables
    for (int x = 4; x < 40; x++) r.free[x].rand_mode(0);
    `checkh(r.last.rand_mode(), 1);
    `checkh(r.con[2].rand_mode(), 1);

    // Whole array
    r.con.rand_mode(1);
    for (int x = 0; x < 4; x++) `checkh(r.con[x].rand_mode(), 1);
    repeat (20) begin
      `checkh(r.randomize(), 1);
      if (r.con[0] != 20 && r.con[1] != 21) changes_con++;
    end
    if (changes_con < 10) $stop;
    r.rand_mode(0);
    prev = r.free[2];
    `checkh(r.free[2].rand_mode(), 0);
    `checkh(r.randomize(), 1);
    `checkh(r.free[2], prev);

    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
