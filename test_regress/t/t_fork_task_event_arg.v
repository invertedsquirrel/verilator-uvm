// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

// Concurrent processes running the same task, each suspending on a value selected by the task's
// argument: each process must keep its own argument across the suspension.
module t;
  bit clk;
  always #5 clk = ~clk;

  // Event control on the argument
  event ev[4];
  int count[4];
  int wrong;

  task automatic trigger(int chan);
    forever begin
      @(posedge clk);
      ->ev[chan];
    end
  endtask

  task automatic wait_ev(int chan);
    int me = chan;
    forever begin
      @(ev[chan]);
      if (chan != me) wrong++;
      count[chan]++;
    end
  endtask

  initial begin
    for (int i = 0; i < 4; i++) begin
      automatic int j = i;
      fork
        trigger(j);
        wait_ev(j);
      join_none
    end
  end

  // Wait on the argument
  int sel;
  int wait_count[4];

  task automatic wait_sel(int c);
    wait (sel == c);
    wait_count[c]++;
  endtask

  initial begin
    for (int i = 1; i < 4; i++) begin
      automatic int j = i;
      fork
        wait_sel(j);
      join_none
    end
    for (int i = 1; i < 4; i++) #10 sel = i;
  end

  // Suspending only in a called task
  event nest_ev[4];
  int nest_count[4];

  task automatic nest_inner(int c);
    @(nest_ev[c]);
    nest_count[c]++;
  endtask

  task automatic nest_outer(int c);
    nest_inner(c);
  endtask

  initial begin
    for (int i = 1; i < 4; i++) begin
      automatic int j = i;
      fork
        nest_outer(j);
      join_none
    end
    #15;
    ->nest_ev[1];
    ->nest_ev[2];
    ->nest_ev[3];
  end

  // Suspending in a fork-join of the task
  event join_ev[4];
  int join_count[4];

  task automatic both(int c);
    fork
      begin @(join_ev[c]); join_count[c]++; end
      begin @(join_ev[c]); join_count[c]++; end
    join
  endtask

  initial begin
    for (int i = 1; i < 4; i++) begin
      automatic int j = i;
      fork
        both(j);
      join_none
    end
    #15;
    ->join_ev[1];
    ->join_ev[2];
    ->join_ev[3];
  end

  // A fork-join_none of the task, whose process captures the argument
  event spawn_ev;
  int spawn_sum;

  task automatic spawn(int c);
    fork
      begin @(spawn_ev); spawn_sum += c; end
    join_none
  endtask

  initial begin
    fork
      spawn(2);
    join
    #15 ->spawn_ev;
  end

  // Two calls of the same task in one fork, with an output argument
  int ret_count[2];

  task automatic wait_ret(int idx, output int n);
    repeat (3) @(ev[idx]);
    n = idx + 10;
  endtask

  initial begin
    fork
      wait_ret(1, ret_count[0]);
      wait_ret(2, ret_count[1]);
    join
    `checkd(ret_count[0], 11);
    `checkd(ret_count[1], 12);
  end

  initial begin
    #100;
    `checkd(wrong, 0);
    `checkd(count[0], count[3]);
    `checkd(count[1], count[3]);
    `checkd(count[2], count[3]);
    if (count[3] < 9) `stop;
    for (int i = 1; i < 4; i++) begin
      `checkd(wait_count[i], 1);
      `checkd(nest_count[i], 1);
      `checkd(join_count[i], 2);
    end
    `checkd(spawn_sum, 2);
    `checkd(ret_count[0], 11);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
