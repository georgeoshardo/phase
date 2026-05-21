# PHASE Baseline Profile

Fixture: `/home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp`
Profile command: `./PHASE -S123 -d1 -MR0 <large-input> phase.out 20 1 20`
Baseline source ref: `b134df38714596321ab1fe175d183120ecbd8ebe`

## Required observations

- `test_inputs/seqphase_testing.inp` is mixed `M/S`, so `ALLSNP` is false for the smoke fixture.
- The representative fixture used for profiling is an untracked local PHASE input with 73 individuals, 81 mixed `M/S` loci, and individual IDs. It was kept out of git because its sensitivity/commit suitability is unknown.
- Default `-O2` baseline timing for the representative `-MR0` command was `real 32.86`, `user 32.79`, `sys 0.07`.
- Linux `perf` sampling was not available under the current container permissions. A separate `-pg` instrumented binary built from the same source was used for `gprof` function attribution; the instrumented run was `real 34.00`, `user 33.92`, `sys 0.08`.
- `gprof` attributed the top CPU time to:
  - `ArrayQ::CalcQ(double, double)`: 60.38% self time across 24 calls.
  - `HapList::ForwardsAlgorithm(...)`: 29.39% self time across 2,060,162 calls.
  - `HapList::FDLSProb(...)`: 4.77% self time across 1,260,866 calls.
  - `ClassPop::HapListMCMCResolvePhaseRemove(...)`: 1.42% self time across 23 calls.
  - `std::__do_uninit_fill_n<vector<double>...>`: 0.26% self time, consistent with repeated FDLS matrix allocation/fill.
- The dominant baseline path for mixed `M/S` `-d1 -MR0` is recombination probability evaluation through `FDLSProb` and `ForwardsAlgorithm`, plus repeated `ArrayQ::CalcQ` recomputation. This supports the planned FDLS workspace reuse and local probability-cache tasks. `NDiff` and all-SNP distance work do not appear relevant to this mixed `M/S` profile.
