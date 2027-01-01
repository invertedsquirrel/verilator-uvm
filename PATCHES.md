# Patches carried on `uvm-stable`

`uvm-stable` is upstream Verilator plus the fixes below, needed to run a large
UVM 1.1d testbench (SystemVerilog constraints, class-heavy sequences, clocking
blocks, assertions). It is **not** built on upstream's tip: it sits on the newest
upstream commit that passes all of these gates:

1. every patch below applies,
2. the patched build has no `test_regress` failures that unpatched upstream lacks,
3. our UVM testbench builds and its smoke test passes.

| | |
|---|---|
| Upstream base | `6ed47462c` (2027-01-01, "Fix size cast width and signing of packed arrays (#8949) (#9754)") |

The branch only moves forward (`git pull` is always a fast-forward). Dated tags
`uvm-YYYY-MM-DD` mark tested points. Each fix also has its own branch
`fix/<name>` with its regression test, for upstream pull requests; when a fix is
merged upstream it is dropped from this list at the next rebase.

`fix/*` branches are rebased (force-pushed) onto each new upstream base; build
from `uvm-stable` or a tag.

## Build

```
git clone https://github.com/invertedsquirrel/verilator-uvm.git && cd verilator-uvm
git checkout uvm-stable          # or a tag, e.g. uvm-2026-12-30
autoconf && ./configure --prefix=$HOME/verilator-uvm
make -j && make install
```

Constraint solving needs `z3` (or another SMT solver) on `PATH`, as upstream.

## Fixes

| Branch `fix/...` | Change | Tests | Upstream |
|---|---|---|---|
| `a-wide-local-clear` | Fix wide 2-state locals only partly cleared | `t_func_local_wide_init` | not yet submitted |
| `r-clocking-net-drivers` | Fix clocking output on a net with other drivers | `t_clocking_net_drivers` `t_clocking_inout_vif_net` | not yet submitted |
| `d-clocking-sample-memory` | Fix clocking input samples kept forever | `t_clocking_input_gap` | not yet submitted |
| `e-refdtype-package` | Fix REFDTYPE internal error on package type reference | `t_randomize_complex_pkg` | not yet submitted |
| `f-itor-real` | Fix $itor(real) not compiling | `t_math_real_itor` | not yet submitted |
| `g-do-while-cfg` | Fix internal error on do..while in V3Cfg | `t_dfg_synth_do_while` | not yet submitted |
| `h-ref-equivalent` | Support ref arguments of equivalent types | `t_func_ref_equiv` `t_func_ref_equiv_bad` | not yet submitted |
| `i-string-replicate` | Support run-time string replication count | `t_string_repl_func` | not yet submitted |
| `j-param-dynarray` | Fix constant function into a dynamic-array parameter | `t_param_dyn_array_func` | not yet submitted |
| `l-inline-large` | Fix memory blowup when inlining large functions | `t_func_inline_large` | not yet submitted |
| `q-fork-initial-fast` | Compile forked processes of initial blocks as slow code | `t_timing_fork_initial_fast` | not yet submitted |
| `b-index-bounds` | Fix out-of-range index wrapping | `t_array_index_wide` `t_force_select_range` `t_select_bound_output_resize` | issue #9038 (upstream says the wrap is intended for speed; needs benchmarks) |
| `p-covergroup` | Support covergroup crosses of variables, iff, and ranges in transition bins | `t_covergroup_cross_implicit` `t_covergroup_trans_iff` | issue #8702 |
| `o-assertctl-scope` | Support $assertoff/$asserton with a scope | `t_assert_ctl_scope` `t_assert_ctl_scope_noinl` `t_assert_ctl_scope_savable_bad` | not yet submitted |
| `n-randomize` | Fix constraint segfault, solve..before through members, function arguments solved first | `t_constraint_before_member` `t_constraint_func_order` `t_randomize_rand_mode_array` `t_randomize_rand_mode_array_unsup` | not yet submitted |
| `s-solver-xor-size` | Fix XOR conditions of thousands of bits stalling the solver | `t_randomize_large_array` | not yet submitted |
| `t-lazy-randomizer-after-n` | Hold the constraint randomizer and constraint text only while needed | `t_randomize_copy` `t_randomize_rand_mode_base` | not yet submitted |
| `u-time-literal-exact` | Fix time literals such as 1ns not being exact | `t_time_literal_exact` | not yet submitted |
| `v-array-diversity-after-s` | Improve randomness of constrained arrays | `t_randomize_array_diversity` | maybe issue #9701 |
| `w-const-call-fold` | Fold constant function calls, including local lookup tables | `t_func_const_call_fold` | not yet submitted |
| `x-randomizer-release-element-tables` | Release per-element randomizer tables after each randomize() | existing randomize/UVM tests| not yet submitted |
| `gc-collector` | Add a cycle collector for class objects | `t_class_gc` `t_class_gc_asan` `t_class_gc_off` `t_uvm_gc_seq` `t_uvm_gc_seq_asan` `t_uvm_gc_seq_off` | discussion #4651 |
| `rand-handle-fix` | Fix nested rand class handles registered only once | `t_randomize_rand_handle_replace` `t_randomize_rand_handle_replace_asan` | issue #9647 |
| `ft-fork-task-event-arg` | Fix event controls on arguments of a task called in a fork branch | `t_fork_task_event_arg` | not yet submitted |
| `y-fork-concat-swap-lifetime` | Fix internal error on a concatenation swap assignment in a fork | `t_fork_concat_swap` | not yet submitted |

Branches `fix/t-...` and `fix/v-...` are based on the branch they depend on
(`fix/n-randomize`, `fix/s-solver-xor-size`); `fix/b-...`, `fix/x-...` and
`fix/rand-handle-fix` need several earlier patches and point at their commit in
the stack.

## Runtime options added by these patches

- `+verilator+gc+off`, `+verilator+gc+stats`, `+verilator+gc+min+<n>`, or
  `VERILATOR_GC=off|on|stats`: the class cycle collector (`fix/gc-collector`).
