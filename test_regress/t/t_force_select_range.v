// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0x exp=%0x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0)
// verilog_format: on

module t;
  logic [2:0] bits = 0;
  logic [2:0][7:0] bytes = 0;

  // As in code shared by designs with a different number of instances
  function automatic void set(int i, bit on);
    case (i)
      2: if (on) force t.bits[2] = 1'b1;
         else release t.bits[2];
      3: if (on) force t.bits[3] = 1'b1;
         else release t.bits[3];
      4: if (on) force t.bytes[3][5:1] = 5'h1f;
         else release t.bytes[3][5:1];
      5: if (on) force t.bytes[1][5:1] = 5'h1f;
         else release t.bytes[1][5:1];
    endcase
  endfunction

  initial begin
    for (int i = 3; i < 5; ++i) begin
      set(i, 1);
      #1;
      `checkh(bits, 3'b000);
      `checkh(bytes, 24'h0);
    end
    set(2, 1);
    set(5, 1);
    #1;
    `checkh(bits, 3'b100);
    `checkh(bytes, 24'h003e00);
    for (int i = 3; i < 5; ++i) set(i, 0);
    #1;
    `checkh(bits, 3'b100);
    set(2, 0);
    set(5, 0);
    bits = 3'b001;
    bytes = 24'h010203;
    #1;
    `checkh(bits, 3'b001);
    `checkh(bytes, 24'h010203);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
