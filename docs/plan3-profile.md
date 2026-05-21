# PLAN 3 Starting Profile

Starting ref: `990920f`
Fixture: `/home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp`
Commands:
- `-S123 -d1 -MR0 /home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp phase.out 20 1 20`
- `-S123 -d1 -MR0 /home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp phase.out 100 1 100`

## Benchmark Medians

| Command | Median real seconds |
| --- | ---: |
| `20 1 20` | `13.20` |
| `100 1 100` | `69.29` |

## Flat Profile

| Function | Self % | Calls | Note |
| --- | ---: | ---: | --- |
| `HapList::ForwardsAlgorithm(...)` | `65.32` | `2041201` | iterative FDLS path |
| `HapList::MakePositiveHaps()` | `9.74` | `876676` | positive hap view rebuild |
| `HapList::FDLSProb(...)` | `7.43` | `1241905` | probability wrapper |
| `ArrayQ::CalcQ(double, double)` | `4.87` | `24` | setup path after PLAN 2 hoisting |
| `ClassPop::HapListMCMCResolvePhaseRemove(...)` | `3.06` | `23` | MCMC update driver |
| `CIndividual::get_haplotype(int) const` | `2.89` | `4540592` | repeated haplotype access |
| `GetCompHap(...)` | `1.40` | `2641244` | companion hap lookup |
| `HapList::PrepareFDLSWorkspaces(...)` | `0.99` | `1237321` | FDLS input preparation |
| `correction(int, int, double)` | `0.83` | `35257121` | transition setup |

## Decision

PLAN 3 targets the repeated FDLS path. Whole-program language translation and GPU implementation are deferred because the profile points to data-layout and kernel-specialization work inside the existing C++ implementation.

## After Single-Thread FDLS Kernel Changes

Current ref: `4b29dc2`
Profile command: `-S123 -d1 -MR0 /home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp phase.out 20 1 20`

| Function | Self % | Calls | Note |
| --- | ---: | ---: | --- |
| `HapList::ForwardsAlgorithm(...)` | `34.86` | `1608720` | remaining generic FDLS path |
| `HapList::MakePositiveHaps()` | `12.85` | `876676` | positive hap view rebuild |
| `HapList::ForwardsAlgorithmCommonObservedUseQuad(...)` | `10.84` | `432481` | specialized observed quadrature FDLS path |
| `HapList::FDLSProb(...)` | `10.50` | `1241905` | probability wrapper |
| `HapList::PrepareFDLSCommonHitProbs(...)` | `7.49` | `432481` | common-path hit probability preparation |
| `ArrayQ::CalcQ(double, double)` | `6.70` | `24` | setup path after PLAN 2 hoisting |
| `ClassPop::HapListMCMCResolvePhaseRemove(...)` | `4.25` | `23` | MCMC update driver |
| `CIndividual::get_haplotype(int) const` | `3.46` | `4540592` | repeated haplotype access |
| `HapList::PreparePositiveViewForNchr(int)` | `1.01` | `2041201` | positive view scaling by `nchr` |
| `HapList::PrepareFDLSWorkspaces(...)` | `0.89` | `1237321` | FDLS input preparation |

## OpenMP Decision

The single-thread changes improved the representative `100 1 100` benchmark from the PLAN 3 starting median of `69.29` seconds to `45.35` seconds after Task 4. FDLS candidate-probability work remains the dominant cost, now split across generic forward evaluation, the common forward kernel, FDLS wrapper work, and common hit-prob preparation. The optional OpenMP candidate-probability experiment is therefore eligible to attempt, but it must remain opt-in and must be reverted if it fails byte comparisons or does not improve the `100 1 100` median by at least `10%` with multiple threads.

## OpenMP Experiment Result

The opt-in OpenMP candidate-probability path passed fixed-seed byte comparisons against the default binary for `OMP_NUM_THREADS=1`, `2`, and `4` across `-d1 -MS`, `-d1 -MR0`, and `-d1 -MQ`. It was reverted because it failed the performance gate. The implementation copied read-only haplist state into per-thread evaluators for each individual update; that copy overhead dominated the parallel probability work.

Measured `100 1 100` timings:

| Thread count | Default median or timing | OpenMP median or timing | Decision |
| --- | ---: | ---: | --- |
| `1` | `45.54` | `71.99` | Rejected |
| `2` | `45.13` | `68.07` | Rejected after first pair |
| `4` | `45.32` | `73.72` | Rejected after smoke pair |

## Final PLAN 3 Result

Final default benchmark:

| Command | PLAN 3 start | PLAN 3 final |
| --- | ---: | ---: |
| `20 1 20` | `13.35` | `10.28` |
| `100 1 100` | `69.76` | `45.47` |

Accepted source changes:
- `perf: add compact positive haplotype view`
- `perf: specialize common FDLS forward path`
- `perf: reuse common FDLS vector workspaces`

Rejected or deferred changes:
- Whole-language rewrite: deferred because the bottleneck is FDLS data layout and dynamic-programming work, not C++ as a language.
- GPU backend: deferred until the FDLS probability layer is isolated into dense batched kernels.
- OpenMP candidate path: reverted because per-thread haplist-copy overhead made `1`, `2`, and `4` thread timings slower than the default binary.
