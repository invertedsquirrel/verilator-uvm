// DESCRIPTION: Verilator: Class cycle collector with UVM sequences
//
// A sequence keeps 'req' after finish_item, and UVM sets req's parent sequence back to the
// sequence, so every finished sequence is an unreachable cycle that only the class cycle
// collector frees.
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilator lint_off DECLFILENAME
package gc_stats_pkg;
  int unsigned live_max;
endpackage
// verilator lint_on DECLFILENAME

module t;
  import uvm_pkg::*;
  // verilator lint_off UNUSEDSIGNAL
  // verilator lint_off WIDTHTRUNC

  localparam int NSEQ = 400;
  localparam int NITEM = 10;

  class item extends uvm_sequence_item;
    rand int data;
    `uvm_object_utils(item)
    function new(string name = "item");
      super.new(name);
    endfunction
  endclass

  class seq extends uvm_sequence #(item);
    `uvm_object_utils(seq)
    function new(string name = "seq");
      super.new(name);
    endfunction
    virtual task body();
      for (int i = 0; i < NITEM; i++) begin
        req = item::type_id::create("req");
        start_item(req);
        if (!req.randomize()) `uvm_error("SEQ", "randomize failed")
        req.data = i;
        finish_item(req);
      end
    endtask
  endclass

  class drv extends uvm_driver #(item);
    `uvm_component_utils(drv)
    int count;
    int bad;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    virtual task run_phase(uvm_phase phase);
      forever begin
        seq_item_port.get_next_item(req);
        #1;
        if (req.data != count % NITEM || req.get_parent_sequence() == null) bad++;
        count++;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class test extends uvm_test;
    `uvm_component_utils(test)
    uvm_sequencer #(item) sqr;
    drv d;
    function new(string name, uvm_component parent = null);
      super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      sqr = uvm_sequencer#(item)::type_id::create("sqr", this);
      d = drv::type_id::create("d", this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
      d.seq_item_port.connect(sqr.seq_item_export);
    endfunction
    virtual task run_phase(uvm_phase phase);
      seq sq;
      phase.raise_objection(this);
      for (int s = 0; s < NSEQ; s++) begin
        sq = seq::type_id::create($sformatf("seq%0d", s));
        sq.start(sqr);
      end
      phase.drop_objection(this);
    endtask
    virtual function void report_phase(uvm_phase phase);
      bit gc_off = $test$plusargs("verilator+gc+off");
      super.report_phase(phase);
      $display("items %0d, bad %0d, max live class objects %0d", d.count, d.bad,
               gc_stats_pkg::live_max);
      if (d.count != NSEQ * NITEM || d.bad != 0) begin
        `uvm_error("TEST", "wrong item count or contents")
      end else if (!gc_off && gc_stats_pkg::live_max > 4000) begin
        `uvm_error("TEST", "class objects not freed")
      end else if (gc_off && gc_stats_pkg::live_max < 5000) begin
        `uvm_error("TEST", "expected growth without the cycle collector")
      end else begin
        $write("** UVM TEST PASSED **\n");
      end
    endfunction
  endclass

  always #20 begin
    int unsigned live;
    live = $c32("vlSymsp->__Vm_deleter.gcObjects()");
    if (live > gc_stats_pkg::live_max) gc_stats_pkg::live_max = live;
  end

  initial begin
    run_test("test");
  end
endmodule
