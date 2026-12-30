// DESCRIPTION: Verilator: size() constraint inherited from a base class
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

class Base;
  rand byte unsigned arr[];
  rand int arr_len;
  rand bit [7:0] q[$];
  rand int q_size;
  constraint arr_len_c { arr_len == arr.size(); }
  constraint q_size_c { q_size == q.size(); q.size() < 8; }
endclass

class Sub;
  rand bit [1:0] channel;
endclass

class Derived extends Base;
  rand Sub cfg;
  function new;
    cfg = new;
  endfunction
endclass

class Empty extends Base;
endclass

module t;
  initial begin
    automatic Derived d = new;
    automatic Empty e = new;
    repeat (10) begin
      if (d.randomize() with { arr_len inside {[64:100]}; q_size inside {[1:7]}; } == 0) $stop;
      if (d.arr.size() != d.arr_len || d.arr_len < 64 || d.arr_len > 100) $stop;
      if (d.q.size() != d.q_size || d.q_size < 1 || d.q_size > 7) $stop;
      if (e.randomize() with { arr_len inside {[3:5]}; } == 0) $stop;
      if (e.arr.size() != e.arr_len || e.arr_len < 3 || e.arr_len > 5) $stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
