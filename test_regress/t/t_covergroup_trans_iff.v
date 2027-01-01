// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// Transition bins with an iff guard and with value ranges (IEEE 1800-2023 19.5, 19.5.2)

module t;
  localparam int TOP = 11;

  covergroup cg with function sample (bit [3:0] v, bit en);
    guarded: coverpoint v {
      bins on = (0 => 1) iff (en);
      bins off = (0 => 1) iff (!en);
      bins both = (0 => 1);
      bins several[] = (0 => 1), (1 => 2) iff (en);
      ignore_bins ignored = (1 => 2) iff (!en);
      illegal_bins bad = (1 => 2) iff (!en);  // A hit stops the test
    }
    ranged: coverpoint v {
      bins last = (15 => [0 : 3]);
      bins first = ([4 : 7] => 15);
      bins lists = (1, [4 : 5] => [8 : 9], TOP);
      bins steps = ([0 : 1] => [2 : 3] => [4 : $]);
      bins all = (15 => [0 : 1048755]);  // Limited to the type of v
      bins gated = ([0 : 7] => [8 : 15]) iff (en);
      bins none = (0 => [16 : 20]);  // No values of v, leaves the report
    }
  endgroup

  cg inst = new;

  initial begin
    // The guard matters at the sample completing a transition
    inst.sample(0, 0);
    inst.sample(1, 1);  // 0=>1 on, both, several
    inst.sample(2, 1);  // 1=>2 several
    inst.sample(0, 1);
    inst.sample(1, 0);  // 0=>1 off, both
    inst.sample(2, 1);  // 1=>2 several
    inst.sample(9, 1);  // 0:1 => 2:3 => 4:$ steps; gated

    inst.sample(15, 1);
    inst.sample(3, 1);  // last, all
    inst.sample(15, 0);  // Not first, nor gated
    inst.sample(4, 1);  // Not last; all
    inst.sample(8, 0);  // lists, not gated
    inst.sample(5, 1);
    inst.sample(11, 1);  // lists, gated
    inst.sample(5, 1);
    inst.sample(10, 1);  // Not lists; gated
    inst.sample(7, 1);
    inst.sample(15, 1);  // first, gated
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
