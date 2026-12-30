// DESCRIPTION: Verilator: Constrained randomization of arrays with many elements
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

class Blocks;
  int length;
  rand bit [55:0] data[];
  rand bit [7:0] kind[];
  rand bit [1:0] header[];
  constraint size_c {
    data.size() == length;
    kind.size() == length;
    header.size() == length;
  }
  constraint value_c {
    foreach (data[i]) {
      if (i == 0) {
        header[i] == 2'b01;
        kind[i] == 8'h78;
      } else if (i == length - 1) {
        header[i] == 2'b01;
        kind[i] == 8'hff;
      } else {
        header[i] == 2'b10;
        data[i][7:0] > 8'h10;
      }
    }
  }
endclass

module t;
  Blocks b;
  bit [55:0] prev[];
  int diffs;

  initial begin
    b = new;
    b.length = 600;
    // The constraints stay the same, so this uses each of the ways to pick a solution
    repeat (4) begin
      `checkd(b.randomize(), 1);
      `checkd(b.data.size(), 600);
      foreach (b.data[i]) begin
        `checkd(b.header[i], ((i == 0 || i == 599) ? 2'b01 : 2'b10));
        if (i != 0 && i != 599) `checkd(b.data[i][7:0] > 8'h10, 1'b1);
      end
      `checkd(b.kind[0], 8'h78);
      `checkd(b.kind[599], 8'hff);
      if (prev.size() != 0 && prev != b.data) ++diffs;
      prev = b.data;
    end
    `checkd(diffs > 0, 1'b1);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
