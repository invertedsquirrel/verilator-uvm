// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0x exp=%0x (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

// IEEE 1800-2023 6.22.2: integral types are equivalent, so may connect to a ref, if they
// have the same width, signing, and number of states

// verilator lint_off ASCRANGE

module t;
  typedef struct packed {
    bit [15:0] hi;
    bit [15:0] lo;
  } pair_t;

  function automatic void set_int(ref int unsigned r, input int unsigned v);
    r = v;
  endfunction
  function automatic void set_byte(ref byte r, input byte v);
    r = v;
  endfunction
  function automatic void set_wide(ref bit [1:0][47:0] r, input bit [95:0] v);
    r = v;
  endfunction
  function automatic int unsigned get_int(const ref int unsigned r);
    return r;
  endfunction

  initial begin
    automatic bit [0:31] asc;
    automatic bit [3:0][7:0] pack;
    automatic pair_t pair;
    automatic bit signed [7:0] sbyte;
    automatic bit [95:0] wide;
    set_int(asc, 32'h12345678);
    `checkh(asc, 32'h12345678);
    `checkh(asc[0:3], 4'h1);
    `checkh(get_int(asc), 32'h12345678);
    set_int(pack, 32'h12345678);
    `checkh(pack[3], 8'h12);
    set_int(pair, 32'h12345678);
    `checkh(pair.lo, 16'h5678);
    set_byte(sbyte, -8'sd5);
    `checkh(sbyte, -8'sd5);
    set_wide(wide, 96'h123456789abcdef013579bdf);
    `checkh(wide, 96'h123456789abcdef013579bdf);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
