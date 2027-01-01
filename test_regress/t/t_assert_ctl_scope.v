// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0)
// verilog_format: on

// Each assertion counts its failures
module leaf (
    input clk,
    input ok
);
  int imm = 0;
  int conc = 0;
  int seq = 0;
  int pass = 0;
  always @(posedge clk) a_imm : assert (ok) ++pass; else ++imm;
  a_conc : assert property (@(posedge clk) ok) else ++conc;
  a_seq : assert property (@(posedge clk) 1'b1 |-> ##1 ok) else ++seq;
  function automatic void clear();
    imm = 0;
    conc = 0;
    seq = 0;
    pass = 0;
  endfunction
endmodule

module mid (
    input clk,
    input ok
);
  for (genvar i = 0; i < 2; ++i) begin : g
    leaf l (.clk, .ok);
  end
  // Same prefix as 'g', must not be selected with it
  if (1) begin : g2
    leaf l (.clk, .ok);
  end
  task off_from_below();
    $assertoff(0, g[1].l);  // Found in this scope
  endtask
  task off_upwards();
    $assertoff(0, b.g2);  // Found in the scope above
  endtask
endmodule

module t;
  logic clk = 0;
  logic ok = 0;
  always #5 clk = ~clk;

  mid a (.clk, .ok);
  mid b (.clk, .ok);

  class Ctl;
    static task off();
      $assertoff(0, "t.b");
    endtask
    static task on();
      $asserton(0, "t.b");
    endtask
  endclass

  // Failures in each leaf, one digit for each, after some clocks
  task run(input int exp_imm, input int exp_conc, input int exp_seq, input int line);
    int got;
    repeat (3) @(negedge clk);  // Ends earlier attempts
    a.g[0].l.clear();
    a.g[1].l.clear();
    a.g2.l.clear();
    b.g[0].l.clear();
    b.g[1].l.clear();
    b.g2.l.clear();
    repeat (2) @(negedge clk);
`define DIGITS(v) (a.g[0].l.v * 100000 + a.g[1].l.v * 10000 + a.g2.l.v * 1000 \
       + b.g[0].l.v * 100 + b.g[1].l.v * 10 + b.g2.l.v)
    if (`DIGITS(imm) != exp_imm || `DIGITS(conc) != exp_conc || `DIGITS(seq) != exp_seq) begin
      $write("%%Error: line %0d: imm=%06d conc=%06d seq=%06d\n", line, `DIGITS(imm),
             `DIGITS(conc), `DIGITS(seq));
      `stop;
    end
  endtask

  initial begin
    run(222222, 222222, 222222, `__LINE__);
    // A whole instance, and everything below it
    $assertoff(0, t.a);
    run(000222, 000222, 000222, `__LINE__);
    $asserton(0, t.a);
    run(222222, 222222, 222222, `__LINE__);
    // Relative name, with a generate block index
    $assertoff(0, a.g[1]);
    run(202222, 202222, 202222, `__LINE__);
    // Only the instances of a list
    $assertoff(0, a.g2, b.g[0].l);
    run(200022, 200022, 200022, `__LINE__);
    // Without a scope, all
    $asserton;
    run(222222, 222222, 222222, `__LINE__);
    // Single assertions
    $assertoff(0, a.g[0].l.a_imm, b.g2.l.a_conc);
    $assertkill(0, a.g[1].l.a_seq);
    run(022222, 222220, 202222, `__LINE__);
    $assertoff;
    run(0, 0, 0, `__LINE__);
    $asserton(0, b.g2.l.a_seq);
    run(0, 0, 2, `__LINE__);
    $asserton;
    // Not a name in the design, so nothing happens
    $assertoff(0, "t.nonexistent");
    run(222222, 222222, 222222, `__LINE__);
    // From a class, with the name in a string
    Ctl::off();
    run(222000, 222000, 222000, `__LINE__);
    Ctl::on();
    run(222222, 222222, 222222, `__LINE__);
    // Name resolution from an instance
    a.off_from_below();
    run(202222, 202222, 202222, `__LINE__);
    a.off_upwards();
    run(202220, 202220, 202220, `__LINE__);
    // Lock keeps the state of one instance
    $asserton;
    $assertcontrol(1, 15, 7, 0, t.b);
    $assertoff;
    run(000222, 000222, 000222, `__LINE__);
    $assertcontrol(2, 15, 7, 0, t.b);
    $asserton;
    // Action control
    $assertfailoff(0, t.a);
    run(000222, 000222, 000222, `__LINE__);
    $assertfailon(0, t.a);
    ok = 1;
    $assertpassoff(0, t.b);
    run(0, 0, 0, `__LINE__);
    `checkd(`DIGITS(pass), 222000);
    $assertpasson(0, t.b);
    run(0, 0, 0, `__LINE__);
    `checkd(`DIGITS(pass), 222222);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
