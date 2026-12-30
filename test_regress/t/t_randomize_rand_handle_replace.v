// DESCRIPTION: Verilator: Verilog Test module
//
// randomize() acts on the objects the rand class handles refer to at the time
// of the call, and skips null handles (IEEE 1800-2023 18.4)
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define checkr(gotv,lo,hi) do if ((gotv) < (lo) || (gotv) > (hi)) begin $write("%%Error: %s:%0d:  got=%0d exp=[%0d:%0d]\n", `__FILE__,`__LINE__, (gotv), (lo), (hi)); `stop; end while(0);
// verilog_format: on

class Sub;
  rand int x;
  constraint c_sub {x inside {[100 : 200]};}
endclass

// Constraint of the containing class through the handle
class Top;
  rand Sub sub;
  rand int y;
  constraint c_top {
    sub.x < 150;
    y inside {[1 : 9]};
  }
  function new;
    sub = new;
  endfunction
endclass

class TopD extends Top;
  rand int w;
  constraint c_d {w inside {[20 : 29]};}
endclass

// Two levels of rand handles
class Mid;
  rand Sub s;
  rand int z;
  constraint c_mid {z == s.x + 1;}
  function new;
    s = new;
  endfunction
endclass

class Top2;
  rand Mid m;
  constraint c_top2 {m.s.x > 180;}
  function new;
    m = new;
  endfunction
endclass

// Handle null at construction, only the sub-object's own constraints
class Top3;
  rand Sub sub;
  rand int y;
  constraint c_top3 {y inside {[1 : 9]};}
endclass

// Queue of rand handles
class Top4;
  rand Sub q[$];
  constraint c_top4 {foreach (q[i]) q[i].x < 120;}
endclass

module t;
  Top t1;
  TopD td;
  Top2 t2;
  Top3 t3;
  Top4 t4;
  Sub old;
  Sub s;
  Mid oldm;

  initial begin
    // Replace the handle, keeping the old object alive
    t1 = new;
    `checkd(t1.randomize(), 1);
    `checkr(t1.sub.x, 100, 149);
    old = t1.sub;
    t1.sub = new;
    t1.sub.x = 7;
    old.x = 5;
    `checkd(t1.randomize(), 1);
    `checkr(t1.sub.x, 100, 149);
    `checkd(old.x, 5);
    // Replace it, freeing the old object (deleted after the delay)
    for (int i = 0; i < 20; ++i) begin
      t1.sub = new;
      t1.sub.x = -1;
      #1;
      `checkd(t1.randomize(), 1);
      `checkr(t1.sub.x, 100, 149);
      `checkr(t1.y, 1, 9);
    end
    // Inline constraint through the handle
    t1.sub = new;
    `checkd(t1.randomize() with {sub.x == 123;}, 1);
    `checkd(t1.sub.x, 123);
    `checkd(old.x, 5);

    // Derived class, registrations of the base class
    td = new;
    `checkd(td.randomize(), 1);
    td.sub = new;
    td.sub.x = 0;
    `checkd(td.randomize(), 1);
    `checkr(td.sub.x, 100, 149);
    `checkr(td.w, 20, 29);

    // Two levels
    t2 = new;
    `checkd(t2.randomize(), 1);
    `checkr(t2.m.s.x, 181, 200);
    `checkd(t2.m.z, t2.m.s.x + 1);
    t2.m.s = new;
    #1;
    `checkd(t2.randomize(), 1);
    `checkr(t2.m.s.x, 181, 200);
    `checkd(t2.m.z, t2.m.s.x + 1);
    oldm = t2.m;
    oldm.z = 3;
    t2.m = new;
    `checkd(t2.randomize(), 1);
    `checkr(t2.m.s.x, 181, 200);
    `checkd(t2.m.z, t2.m.s.x + 1);
    `checkd(oldm.z, 3);

    // Null at construction, assigned later, set back to null
    t3 = new;
    `checkd(t3.randomize(), 1);
    `checkr(t3.y, 1, 9);
    t3.sub = new;
    `checkd(t3.randomize(), 1);
    `checkr(t3.sub.x, 100, 200);
    old = t3.sub;
    old.x = 5;
    t3.sub = null;
    `checkd(t3.randomize(), 1);
    `checkd(old.x, 5);
    old = null;
    #1;
    for (int i = 0; i < 5; ++i) begin
      t3.y = 0;
      `checkd(t3.randomize(), 1);
      `checkr(t3.y, 1, 9);
    end
    t3.sub = new;
    t3.sub.x = 0;
    `checkd(t3.randomize(), 1);
    `checkr(t3.sub.x, 100, 200);

    // Queue of rand handles, filled after construction
    t4 = new;
    `checkd(t4.randomize(), 1);
    s = new;
    t4.q.push_back(s);
    s = new;
    t4.q.push_back(s);
    for (int i = 0; i < 5; ++i) begin
      t4.q[0].x = 1000;
      t4.q[1].x = 1000;
      `checkd(t4.randomize(), 1);
      `checkr(t4.q[0].x, -2147483648, 119);
      `checkr(t4.q[1].x, -2147483648, 119);
      s = new;
      t4.q[0] = s;
      s = null;
      #1;
    end
    // Shrunk: the removed element is not randomized any more
    old = t4.q.pop_back();
    old.x = 1000;
    t4.q[0].x = 1000;
    `checkd(t4.randomize(), 1);
    `checkr(t4.q[0].x, -2147483648, 119);
    `checkd(old.x, 1000);

    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
