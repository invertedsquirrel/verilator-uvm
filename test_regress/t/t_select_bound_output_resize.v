// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// Bounds checked array element, as an output argument of different width, and calling a method of

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

class Cls;
  int calls;
  virtual task get(input int i, output bit [15:0] o);
    calls++;
    #1 o = 16'(i + 300);
  endtask
  virtual task add(input int i, inout bit [15:0] o);
    calls++;
    #1 o += 16'(i);
  endtask
  function int count();
    return ++calls;
  endfunction
  task run();
    int wide5[5];
    int wide4[4];
    bit [7:0] narrow5[5];
    int qs[4][$];
    for (int i = -1; i < 10; i++) begin
      get(i, wide5[i]);
      get(i, wide4[i]);
      get(i, narrow5[i]);
      add(i, wide5[i]);
      add(i, wide4[i]);
    end
    `checkd(calls, 55);
    // Methods
    calls = 0;
    for (int i = -1; i < 10; i++) begin
      qs[i].push_back(i);
      qs[i].push_back(count());
    end
    `checkd(calls, 11);
    foreach (qs[i]) begin
      `checkd(qs[i].size(), 2);
      `checkd(qs[i][0], i);
      `checkd(qs[i][1], i + 2);
    end
    foreach (wide5[i]) `checkd(wide5[i], 300 + 2 * i);
    foreach (wide4[i]) `checkd(wide4[i], 300 + 2 * i);
    foreach (narrow5[i]) `checkd(narrow5[i], 8'(300 + i));
  endtask
endclass

module t;
  Cls c;
  initial begin
    c = new;
    c.run();
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
