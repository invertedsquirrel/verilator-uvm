// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// Crosses of variables, which create implicit coverpoints (IEEE 1800-2023 19.6)

// verilog_format: off
`define stop $stop
`define checkp(gotv,expv) do if ($sformatf("%0.2f", gotv) != (expv)) begin $write("%%Error: %s:%0d:  got=%0.2f exp=%s\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t;
  typedef enum bit [1:0] {
    RED,
    GREEN,
    BLUE
  } color_t;
  typedef struct packed {
    logic en;
    logic [1:0] mode;
  } cfg_t;

  color_t color;
  bit b;
  cfg_t cfg;

  covergroup cg;
    both: cross color, b;  // Both implicit
    cp_b: coverpoint b;
    again: cross color, cp_b;  // Same implicit coverpoint of color
    // The coverpoint declared later is used
    late: cross cfg_mode, b{ignore_bins off = binsof (cfg_mode) intersect {0};}
    cfg_mode: coverpoint cfg.mode;
    // verilator lint_off NONSTD
    dotted: cross cfg.en, b;
    // verilator lint_on NONSTD
  endgroup

  class Cls;
    color_t prev, next;
    covergroup cg_trans;
      trans: cross prev, next {bins same = trans with (prev == next);}
    endgroup
    function new;
      cg_trans = new;
    endfunction
  endclass

  cg cov = new;
  Cls obj = new;

  initial begin
    color = RED;
    b = 0;
    cfg = '{en: 1, mode: 2};
    cov.sample();
    `checkp(cov.both.get_inst_coverage(), "16.67");  // 1 of 6
    color = BLUE;
    b = 1;
    cov.sample();
    cov.sample();
    `checkp(cov.both.get_inst_coverage(), "33.33");
    `checkp(cov.again.get_inst_coverage(), "33.33");
    `checkp(cov.late.get_inst_coverage(), "33.33");  // 2 of 6
    `checkp(cov.dotted.get_inst_coverage(), "50.00");  // 2 of 4

    obj.prev = RED;
    obj.next = GREEN;
    obj.cg_trans.sample();
    obj.prev = GREEN;
    obj.cg_trans.sample();
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
