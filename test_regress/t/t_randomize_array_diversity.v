// DESCRIPTION: Verilator: Constrained array elements are as random as scalars
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Don Cober
// SPDX-License-Identifier: CC0-1.0

class Fixed;
  rand bit [7:0] x;
  rand bit [7:0] a[8];
  rand bit [7:0] q[$];
  constraint c_lim {
    x < 200;
    foreach (a[i]) a[i] < 200;
    q.size() == 8;
    foreach (q[i]) q[i] < 200;
  }
endclass

class Big;
  rand bit [7:0] a[64];
  constraint c_lim { foreach (a[i]) a[i] < 200; }
endclass

module t;
  initial begin
    Fixed f;
    Big b;
    bit hx[bit [7:0]];
    bit ha[bit [7:0]];
    bit hq[bit [7:0]];
    int same;
    int nbr;
    f = new;
    b = new;
    same = 0;
    nbr = 0;
    for (int k = 0; k < 400; k++) begin
      if (f.randomize() != 1) $stop;
      hx[f.x] = 1;
      ha[f.a[5]] = 1;
      hq[f.q[3]] = 1;
      if (f.a[0] == f.a[1]) same++;
    end
    for (int k = 0; k < 40; k++) begin
      if (b.randomize() != 1) $stop;
      foreach (b.a[i]) if (b.a[i] >= 200) $stop;
      for (int i = 1; i < 64; i++) if (b.a[i] == b.a[i-1]) nbr++;
    end
    // Uniform values give about 175 distinct of 200 in 400 draws, 2 equal pairs in 400,
    // and 13 equal neighbours in 40 x 63; the limits leave a wide margin
    $display("distinct x %0d a %0d q %0d, equal pairs %0d, equal neighbours %0d",
             hx.num(), ha.num(), hq.num(), same, nbr);
    if (hx.num() < 140 || ha.num() < 140 || hq.num() < 140) $stop;
    if (same > 12) $stop;
    if (nbr > 50) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
