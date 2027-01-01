// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

class Inner;
  rand bit [7:0] arr[4];
  function void freeze(int i);
    arr[i].rand_mode(0);
  endfunction
endclass

class Outer;
  rand Inner in = new;
  constraint c {in.arr[1] == 8'd5;}
endclass

module t;
  initial begin
    automatic Outer o = new;
    o.in.freeze(1);
    void'(o.randomize());
  end
endmodule
