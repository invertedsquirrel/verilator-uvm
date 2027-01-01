// DESCRIPTION: Verilator: Class cycle collector frees unreachable reference cycles
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

package gc_pkg;
  event go;
  int done = 0;
endpackage

class Node;
  int id;
  Node next;
  Node q[$];
  Node dyn[];
  Node aa[int];
  int ka[Node];
  Node arr[2];
  Node sa[string];
  function new(int i);
    id = i;
  endfunction
  // Suspends in a method of an object only reachable through a cycle
  task wait_self();
    #300;
    if (next != this) $stop;
  endtask
endclass

typedef struct {
  Node n;
  int x;
} hold_t;

class Holder;
  hold_t s;  // Handles in structs are not visited; they must count as external
endclass

class Keeper;
  static Node keep;
endclass

class Seq;
  Seq self;
  Node req;
  int id;
  function new(int i);
    id = i;
    self = this;
    req = new(i);
    req.next = req;
  endfunction
  function bit ok();
    return self == this && req != null && req.next == req && req.id == id;
  endfunction
  task body_delay();
    #300;
    if (!ok()) $stop;
    gc_pkg::done++;
  endtask
  task body_event();
    @gc_pkg::go;
    if (!ok()) $stop;
    gc_pkg::done++;
  endtask
  task body_nested();
    req.wait_self();
    if (!ok()) $stop;
    gc_pkg::done++;
  endtask
  // As a UVM sequence start(): fork the body, the caller then drops its handle
  task start(int kind);
    fork
      case (kind)
        0: body_delay();
        1: body_event();
        default: body_nested();
      endcase
    join_none
  endtask
endclass

module t;
  Node mod_keep;
  Node mod_q[$];
  Node mod_aa[string];
  Holder mod_holder;
  mailbox #(Node) mb = new;
  int unsigned live, maxlive, mb_live;
  bit gc_off;

  function automatic Node ring(int n, int base);
    Node h = new(base);
    Node p = h;
    for (int i = 1; i < n; i++) begin
      p.next = new(base + i);
      p = p.next;
    end
    p.next = h;
    return h;
  endfunction

  function automatic bit ring_ok(Node h, int n, int base);
    Node p = h;
    for (int i = 0; i < n; i++) begin
      if (p == null || p.id != base + i) return 0;
      p = p.next;
    end
    return p == h;
  endfunction

  // 20 objects, all in unreachable cycles once this returns
  function automatic void make_garbage(int base);
    Node a, b, c;
    a = new(base);
    b = new(base + 1);
    a.next = b;
    b.next = a;
    c = ring(5, base + 10);
    c = new(base + 20);
    c.next = c;
    a = new(base + 30);
    b = new(base + 31);
    a.q.push_back(b);
    b.q.push_back(a);
    a = new(base + 40);
    b = new(base + 41);
    a.aa[1] = b;
    b.aa[2] = a;
    a = new(base + 50);
    b = new(base + 51);
    a.ka[b] = 1;
    b.ka[a] = 2;
    a = new(base + 60);
    b = new(base + 61);
    a.arr[0] = b;
    b.arr[1] = a;
    a = new(base + 70);
    b = new(base + 71);
    a.dyn = new[1];
    a.dyn[0] = b;
    b.dyn = new[1];
    b.dyn[0] = a;
    a = new(base + 80);
    b = new(base + 81);
    a.sa["x"] = b;
    b.sa["y"] = a;
  endfunction

  task automatic suspended_local();
    Node h = ring(3, 5000);
    #400;
    if (!ring_ok(h, 3, 5000)) $stop;
    gc_pkg::done++;
  endtask

  task automatic spawn_forked_local();
    Node h = ring(4, 6000);
    fork
      begin
        #400;
        if (!ring_ok(h, 4, 6000)) $stop;
        gc_pkg::done++;
      end
    join_none
  endtask

  task automatic spawn_seq(int kind);
    Seq s = new(2000 + kind * 10);
    s.start(kind);
  endtask

  initial begin
    Node n;
    gc_off = $test$plusargs("verilator+gc+off");
    // Cycles still referenced from outside
    Keeper::keep = ring(3, 1000);
    mod_keep = ring(4, 1100);
    mod_q.push_back(ring(5, 1200));
    mod_aa["k"] = ring(6, 1300);
    mod_holder = new;
    mod_holder.s.n = ring(2, 1400);
    mb.put(ring(3, 1500));
    // Suspended processes holding objects only reachable through cycles
    fork
      suspended_local();
    join_none
    spawn_forked_local();
    for (int kind = 0; kind < 3; kind++) spawn_seq(kind);

    for (int iter = 0; iter < 300; iter++) begin
      make_garbage(10000 + iter * 100);
      #2;
      live = $c32("vlSymsp->__Vm_deleter.gcObjects()");
      if (live > maxlive) maxlive = live;
      if (iter == 150) ->gc_pkg::go;
    end

    `checkd(ring_ok(Keeper::keep, 3, 1000), 1);
    `checkd(ring_ok(mod_keep, 4, 1100), 1);
    `checkd(ring_ok(mod_q[0], 5, 1200), 1);
    `checkd(ring_ok(mod_aa["k"], 6, 1300), 1);
    `checkd(ring_ok(mod_holder.s.n, 2, 1400), 1);
    mb.get(n);
    `checkd(ring_ok(n, 3, 1500), 1);
    `checkd(gc_pkg::done, 5);
    $display("created %0d garbage objects, max live %0d", 300 * 20, maxlive);
    if (gc_off) begin
      if (maxlive < 300 * 20) $stop;
    end else begin
      if (maxlive > 2000) $stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
