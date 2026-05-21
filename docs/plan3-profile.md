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
