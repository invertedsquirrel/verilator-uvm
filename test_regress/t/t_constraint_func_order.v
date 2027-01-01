// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define check_rand(call) do if ((call) != 1) begin $write("%%Error: %s:%0d: randomize failed\n", `__FILE__,`__LINE__); `stop; end while(0);
// verilog_format: on

// Functions with branches, so evaluated at runtime with the solved arguments
// (IEEE 1800-2023 18.5.11)
function automatic bit [7:0] table_func(bit [7:0] idx);
  case (idx[1:0])
    2'd0: return 8'd11;
    2'd1: return 8'd22;
    2'd2: return 8'd33;
    default: return 8'd44;
  endcase
endfunction

class Config;
  bit [15:0] base = 100;
  function bit [15:0] lookup(int unsigned port);
    bit [15:0] value;
    value = base + 16'(port);
    return value;
  endfunction
endclass

class Packet;
  Config cfg = new;
  rand int unsigned port;
  rand bit [15:0] etype;
  rand bit [7:0] a;
  rand bit [7:0] b;
  rand bit [7:0] c;
  bit use_cfg = 1;
  function int count_ones(bit [7:0] w);
    for (count_ones = 0; w != 0; w = w >> 1) count_ones += int'(w & 1'b1);
  endfunction
  function bit [7:0] one_branch(bit [7:0] m);
    one_branch = 8'd3;
    if (m > 128) return 7;
  endfunction
  constraint c_port {port < 8;}
  rand bit [7:0] e;
  constraint c_branch {e == one_branch(a);}
  constraint c_etype {
    if (use_cfg) {
      etype == cfg.lookup(port);
    }
  }
  // Chain: a is solved, then b, then c
  constraint c_chain {
    c == table_func(b) + 8'd1;
    b == table_func(a);
  }
  constraint c_mixed {count_ones(a) inside {[2 : 5]};}
endclass

class Derived extends Packet;
  rand bit [7:0] d;
  randc bit [1:0] cyc;
  rand bit [7:0] arr[4];
  rand bit [7:0] res[4];
  constraint c_d {
    d == table_func(8'(port));
    soft port == 5;
  }
  constraint c_arr {foreach (arr[i]) res[i] == table_func(arr[i]);}
endclass

module t;
  function automatic void check_base(Packet p);
    `checkd(p.port < 8, 1);
    if (p.use_cfg) `checkd(p.etype, 16'(100 + p.port));
    `checkd(p.b, table_func(p.a));
    `checkd(p.c, table_func(p.b) + 8'd1);
    `checkd(p.e, p.a > 128 ? 8'd7 : 8'd3);
  endfunction

  initial begin
    automatic Packet p = new;
    automatic Derived d = new;
    automatic bit [7:0] ports_seen = 0;
    automatic bit [3:0] cyc_seen;
    automatic bit [7:0] x;
    automatic bit [7:0] y;

    for (int i = 0; i < 40; ++i) begin
      // 'a' isn't reconsidered when its value doesn't satisfy the function
      if (p.randomize() with {a inside {8'h0f, 8'h33, 8'h85};} != 1) `stop;
      check_base(p);
      ports_seen[p.port[2:0]] = 1;
    end
    if ($countones(ports_seen) < 4) `stop;

    for (int i = 0; i < 10; ++i) begin
      cyc_seen = 0;
      for (int j = 0; j < 4; ++j) begin
        `check_rand(d.randomize() with {a == 8'h0f;});
        check_base(d);
        `checkd(d.port, 5);
        `checkd(d.d, table_func(8'(d.port)));
        foreach (d.arr[k]) `checkd(d.res[k], table_func(d.arr[k]));
      end
    end

    // Inline constraint with a function of random members
    for (int i = 0; i < 10; ++i) begin
      `check_rand(d.randomize() with {a == 8'h33; port == 32'(table_func(8'(cyc)) - 8'd11) / 11;});
      check_base(d);
      `checkd(d.port, 32'(d.cyc));
    end

    // Disabled variable as an argument keeps its value
    p.port.rand_mode(0);
    p.port = 6;
    `check_rand(p.randomize() with {a == 8'h55;});
    `checkd(p.port, 6);
    `checkd(p.etype, 106);

    // Check only, functions use current values
    `checkd(p.randomize(null), 1);
    p.etype = 1;
    `checkd(p.randomize(null), 0);
    p.use_cfg = 0;
    `checkd(p.randomize(null), 1);

    for (int i = 0; i < 10; ++i) begin
      `check_rand(std::randomize(x, y) with {x < 100; y == table_func(x);});
      `checkd(x < 100, 1);
      `checkd(y, table_func(x));
    end

    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
