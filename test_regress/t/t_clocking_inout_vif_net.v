// DESCRIPTION: Verilator: Inout clockvar of a net driven through a virtual interface
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2027 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0x exp=%0x (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

interface ifc (
    input logic clk
);
  wire logic ready;
  wire logic valid;
  clocking master_cb @(posedge clk);
    default input #1ps output #1ps;
    input valid;
    inout ready;
  endclocking
  clocking slave_cb @(posedge clk);
    default input #1ps output #1ps;
    output valid;
    input ready;
  endclocking
  clocking mon_cb @(posedge clk);
    default input #1ps output #1ps;
    input valid;
    input ready;
  endclocking
endinterface

module t;
  logic clk = 0;
  always #5 clk = ~clk;

  ifc intf (clk);
  virtual ifc vi;

  task automatic drive_ready();
    bit r;
    r = 1;
    forever begin
      @(vi.master_cb);
      vi.master_cb.ready <= r;
    end
  endtask

  initial begin
    vi = intf;
    fork
      drive_ready();
      forever begin
        @(vi.slave_cb);
        vi.slave_cb.valid <= 1'b1;
      end
    join_none
    repeat (5) @(posedge clk);
    #2;
    `checkh(intf.ready, 1'b1);
    `checkh(intf.valid, 1'b1);
    `checkh(vi.master_cb.valid, 1'b1);
    `checkh(vi.mon_cb.ready, 1'b1);
    `checkh(vi.master_cb.ready, 1'b1);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
