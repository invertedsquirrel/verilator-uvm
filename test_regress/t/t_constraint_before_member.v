// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

class Inner;
  rand bit [7:0] slot;
endclass

class Item;
  rand bit [7:0] slot;
  rand Inner inner;
  function new();
    inner = new;
  endfunction
  constraint slot_c {
    slot inside {[0 : 3]};
    solve slot before inner.slot;
    inner.slot == slot;
  }
endclass

class Top;
  rand Item it;
  rand bit sel;
  function new();
    it = new;
  endfunction
  // Without the ordering, 'sel' would rarely be set
  constraint c {
    solve sel before it.inner.slot;
    solve sel before it.slot;
    sel -> it.inner.slot == 2;
    it.inner.slot != 1;
  }
endclass

module t;
  initial begin
    automatic Top top = new;
    automatic int sels = 0;
    repeat (100) begin
      if (top.randomize() != 1) $stop;
      if (top.it.inner.slot != top.it.slot) $stop;
      if (top.it.slot > 3 || top.it.slot == 1) $stop;
      if (top.sel && top.it.inner.slot != 2) $stop;
      sels += int'(top.sel);
    end
    if (sels < 30 || sels > 70) begin
      $write("%%Error: 'sel' was set %0d times of 100\n", sels);
      $stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
