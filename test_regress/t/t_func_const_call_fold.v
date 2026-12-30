// DESCRIPTION: Verilator: Calls with constant arguments to functions too large to inline
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

`define stop $stop
`define checkh(gotv, expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__, `__LINE__, (gotv), (expv)); `stop; end while (0);

module t #(parameter N = 4) (
    input clk
);
  int cyc = 0;
  logic [9:0] base = 10'h155;
  logic [9:0] din = 10'h0;

  // Lookup table: large, so V3Task may not inline it into many callers. The default
  // case has a $display that must run at run time, not at compile time.
  function automatic [9:0] lut(input [31:0] e, input [7:0] d);
    case ({e[3:0], d})
      {4'd0, 8'd7}: lut = 10'd11;
      {4'd1, 8'd6}: lut = 10'd22;
      {4'd2, 8'd5}: lut = 10'd33;
      {4'd3, 8'd4}: lut = 10'd44;
      default: begin
        lut = 10'd0;
        $display("lut default e=%0d d=%0d", e, d);
      end
    endcase
  endfunction

  // Lookup table held in an automatic local variable, written before read: evaluated
  function automatic [3:0] lut_local(input [1:0] sel);
    reg [3:0][3:0] tbl;
    tbl = {4'd9, 4'd7, 4'd5, 4'd3};
    lut_local = tbl[sel];
  endfunction

  // Small function called with one constant and one variable argument: not evaluated
  function [3:0] gmul4(input [3:0] a, input [3:0] b);
    gmul4[0] = ^({a[0], a[3], a[2], a[1]} & {b[0], b[1], b[2], b[3]});
    gmul4[1] = ^({a[0], a[1], a[3], a[2], a[3]} & {b[1], b[0], b[1], b[2], b[3]});
    gmul4[2] = ^({a[0], a[1], a[2], a[3], a[3]} & {b[2], b[1], b[0], b[2], b[3]});
    gmul4[3] = ^({a[0], a[1], a[2], a[3]} & {b[3], b[2], b[1], b[0]});
  endfunction

  // Keep state from call to call: must not be evaluated at compile time
  function [9:0] count_init(input [9:0] a);
    static logic [9:0] cnt = 10'd0;
    cnt = cnt + a;
    count_init = cnt;
  endfunction
  function [9:0] count_noinit(input [9:0] a);
    logic [9:0] cnt;
    cnt = cnt + a;
    count_noinit = cnt;
  endfunction

  // Reads a module variable: must not be evaluated at compile time
  function automatic [9:0] plus_base(input [9:0] a);
    plus_base = a + base;
  endfunction

  logic [9:0] folded[N];
  logic [3:0] spec[16];
  logic [3:0] ref_a[16];
  logic [3:0] refv[16];
  initial for (int i = 0; i < 16; i++) ref_a[i] = 4'(i);
  logic [9:0] dflt;
  logic [9:0] withBase;
  logic [3:0] fromLocal[4];
  for (genvar i = 0; i < 4; i++) begin : gl
    assign fromLocal[i] = lut_local(2'(i)) ^ din[3:0];
  end
  for (genvar i = 0; i < N; i++) begin : g
    assign folded[i] = lut(.e(i), .d(N * 2 - 1 - i)) ^ din;
  end
  for (genvar i = 0; i < 16; i++) begin : gs
    assign spec[i] = gmul4(4'(i), din[3:0]);
    assign refv[i] = gmul4(ref_a[i], din[3:0]);  // Both arguments variable
  end
  assign dflt = lut(.e(9), .d(8'd9));
  assign withBase = plus_base(10'd1);
  logic [9:0] cnt1, cnt2;
  initial begin
    cnt1 = count_init(10'd3);
    cnt2 = count_init(10'd3);
    `checkh(cnt1, 10'd3);
    `checkh(cnt2, 10'd6);
    cnt1 = count_noinit(10'd0);
    cnt1 = count_noinit(10'd5);
    cnt2 = count_noinit(10'd5);
    `checkh(cnt2 - cnt1, 10'd5);
  end

  always @(posedge clk) begin
    cyc <= cyc + 1;
    din <= din + 10'h101;
    for (int i = 0; i < 16; i++) `checkh(spec[i], refv[i]);
    if (cyc == 1) begin
      `checkh(folded[0], 10'd11 ^ 10'h101);
      `checkh(folded[1], 10'd22 ^ 10'h101);
      `checkh(folded[2], 10'd33 ^ 10'h101);
      `checkh(folded[3], 10'd44 ^ 10'h101);
      `checkh(dflt, 10'd0);
      `checkh(fromLocal[0], 4'd3 ^ 4'h1);
      `checkh(fromLocal[1], 4'd5 ^ 4'h1);
      `checkh(fromLocal[2], 4'd7 ^ 4'h1);
      `checkh(fromLocal[3], 4'd9 ^ 4'h1);
      `checkh(withBase, 10'h156);
      base <= 10'h200;
    end
    if (cyc == 3) begin
      `checkh(withBase, 10'h201);
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end
endmodule
