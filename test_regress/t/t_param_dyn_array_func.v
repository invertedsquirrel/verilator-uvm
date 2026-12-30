// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
`define checks(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got='%s' exp='%s'\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module sub #(
    parameter string NAME = "none",
    parameter int N = 0
);
  string got_name = NAME;
  int got_n = N;
endmodule

module t;
  typedef string names_t[];
  typedef int ints_t[];

  function names_t get_names();
    string names[4];
    string digit;
    for (int i = 0; i < 2; ++i) begin
      digit = i == 0 ? "0" : "1";
      names[i] = {"tx_", digit};
      names[i+2] = {"rx_", digit};
    end
    return names;
  endfunction

  function ints_t get_ints();
    int ints[3:1];
    for (int i = 1; i <= 3; ++i) ints[i] = i * 10;
    return ints;
  endfunction

  localparam string NAMES[] = get_names();
  localparam int INTS[] = get_ints();
  localparam string LITERAL[] = '{"abc", "", "de"};

  sub #(.NAME(NAMES[0]), .N(INTS[0])) u0 ();
  sub #(.NAME(NAMES[3]), .N(INTS[2])) u1 ();
  for (genvar i = 0; i < 3; ++i) begin : gen_lit
    sub #(.NAME(LITERAL[i])) u ();
  end

  initial begin
    #1;
    `checkd(NAMES.size(), 4);
    `checks(NAMES[1], "tx_1");
    `checks(NAMES[2], "rx_0");
    `checks(u0.got_name, "tx_0");
    `checks(u1.got_name, "rx_1");
    // Leftmost element becomes the first (IEEE 1800-2023 7.6)
    `checkd(INTS.size(), 3);
    `checkd(u0.got_n, 30);
    `checkd(u1.got_n, 10);
    `checks(gen_lit[0].u.got_name, "abc");
    `checks(gen_lit[1].u.got_name, "");
    `checks(gen_lit[2].u.got_name, "de");
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
