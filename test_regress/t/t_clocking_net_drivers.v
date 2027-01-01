// DESCRIPTION: Verilator: Clocking output on a net with other drivers
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0x exp=%0x (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

interface ifc (
    input clk
);
  wire logic one;
  wire logic [7:0] data;
  wire logic [39:0] wide;
  wire logic undriven;
  wire logic [7:0] zero_skew;
  wire logic [7:0] part;
  tri1 [3:0] pull;
  clocking cb @(posedge clk);
    default input #1 output #1;
    output one;
    output data;
    output wide;
    output undriven;
    output part;
    output pull;
    output #0 zero_skew;
  endclocking
endinterface

module t;
  bit clk;
  bit other_en;
  bit [39:0] other;

  always #5 clk = ~clk;
  // Changes while disabled, so the nets are resolved again after the clocking drives
  always #1 other = other + 40'h1_0000_0001;

  ifc i (.clk);
  assign i.one = other_en ? other[0] : 1'bz;
  assign i.data = other_en ? other[7:0] : 8'bz;
  assign i.wide = other_en ? other : 40'bz;
  assign i.undriven = other[0];
  assign i.part[7:4] = other[3:0];
  assign i.zero_skew = other_en ? other[7:0] : 8'bz;

  virtual ifc v;

  initial begin
    v = i;
    other_en = 1;
    #2;
    // Not driven by the clocking block yet
    `checkh(i.data, other[7:0]);
    `checkh(i.wide, other);
    `checkh(i.pull, 4'hf);
    other_en = $test$plusargs("NEVER") != 0;
    @(v.cb);
    v.cb.one <= 1'b1;
    for (int k = 0; k < 8; ++k) v.cb.data[k] <= k[0];
    v.cb.wide <= 40'ha5_1234_5678;
    v.cb.zero_skew <= 8'h3c;
    v.cb.part[3:0] <= 4'h5;
    v.cb.pull <= 4'h6;
    repeat (3) begin
      @(negedge clk);
      #2;
      `checkh(i.one, 1'b1);
      `checkh(i.data, 8'haa);
      `checkh(i.wide, 40'ha5_1234_5678);
      `checkh(i.undriven, other[0]);
      `checkh(i.zero_skew, 8'h3c);
      `checkh(i.part, {other[3:0], 4'h5});
      `checkh(i.pull, 4'h6);
    end
    @(v.cb);
    v.cb.one <= 1'b0;
    v.cb.data <= 8'h5b;
    @(negedge clk);
    #2;
    `checkh(i.one, 1'b0);
    `checkh(i.data, 8'h5b);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
