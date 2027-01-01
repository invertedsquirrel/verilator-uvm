// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checks(gotv,expv) do if ((gotv) != (expv)) begin $write("%%Error: %s:%0d:  got='%s' exp='%s'\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

class Table;
  int m_q[$];
  int m_n = 3;
  function int n();
    return m_n;
  endfunction
  function int qsize();
    return m_q.size();
  endfunction
  function string line();
    return {"|", {this.n() {"+--"}}, "|"};
  endfunction
  function string qline();
    string s;
    s = {qsize() {"ab"}};
    return s;
  endfunction
  function string vline(string s);
    return {m_q.size() {s}};
  endfunction
endclass

module t;
  function automatic int twice(int i);
    return i * 2;
  endfunction
  localparam string PSTR = {twice(2) {"x"}};

  initial begin
    automatic Table tbl = new;
    `checks(tbl.line(), "|+--+--+--|");
    `checks(tbl.qline(), "");
    tbl.m_n = 0;
    `checks(tbl.line(), "||");
    tbl.m_q.push_back(1);
    tbl.m_q.push_back(2);
    `checks(tbl.qline(), "abab");
    `checks(tbl.vline("xyz"), "xyzxyz");
    `checks(PSTR, "xxxx");
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
