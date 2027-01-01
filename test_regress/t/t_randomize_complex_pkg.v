// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0x exp=%0x (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

package Pkg;
  class Tag;
    rand bit [7:0] x;
  endclass
  class Item;
    rand Tag tag = new;
    Tag tags[2];
    function new;
      foreach (tags[i]) tags[i] = new;
    endfunction
  endclass
endpackage

class Seq #(type REQ = int);
endclass

// Members have package-scoped class types, and the class has a parameterized base,
// so the type references are not linked until after the base is specialized
class MySeq extends Seq #(Pkg::Item);
  Pkg::Item item = new;
  Pkg::Item items[2];
  task run;
    int x;  // Hidden by Tag::x inside the constraints
    x = 99;
    foreach (items[i]) items[i] = new;
    if (item.tag.randomize() with { x == 8'h12; } == 0) $stop;
    `checkh(item.tag.x, 8'h12);
    if (item.tags[1].randomize() with { x == 8'h34; } == 0) $stop;
    `checkh(item.tags[1].x, 8'h34);
    if (items[1].tag.randomize() with { x == 8'h56; } == 0) $stop;
    `checkh(items[1].tag.x, 8'h56);
    `checkh(x, 99);
  endtask
endclass

module t;
  initial begin
    automatic MySeq s = new;
    s.run();
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
