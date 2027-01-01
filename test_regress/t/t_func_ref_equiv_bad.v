// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

module t;
  typedef enum int unsigned {A, B} en_t;

  function automatic void set(ref int unsigned r);
    r = 1;
  endfunction

  initial begin
    automatic int sign;
    automatic logic [31:0] fourstate;
    automatic bit [30:0] narrow;
    automatic en_t en;
    set(sign);  // Bad: signing
    set(fourstate);  // Bad: four-state
    set(narrow);  // Bad: width
    set(en);  // Bad: enum only equivalent to itself
  end
endmodule
