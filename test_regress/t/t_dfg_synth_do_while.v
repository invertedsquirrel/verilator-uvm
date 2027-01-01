// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

module t;
  logic clk = 0;
  int cyc = 0;
  logic en = 0;
  int id = 0;
  int id_next;
  int cnt;

  always #5 clk = !clk;

  // The loop body is a single basic block, that branches back to itself
  function automatic int non_repeating(int prev);
    int r = 0;
    do r = $urandom_range(0, 3); while (r == prev);
    return r;
  endfunction

  function automatic int next_odd(int prev);
    int r = prev;
    do r = r + 1; while (!r[0]);
    return r;
  endfunction

  assign id_next = en ? non_repeating(id) : id;
  assign cnt = next_odd(cyc);

  always @(posedge clk) begin
    cyc <= cyc + 1;
    en <= cyc[0];
    id <= id_next;
    if (en && id_next == id) $stop;
    if (!en && id_next != id) $stop;
    if (cnt != (cyc[0] ? cyc + 2 : cyc + 1)) $stop;
    if (cyc == 50) begin
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end
endmodule
