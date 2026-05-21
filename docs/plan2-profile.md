# PLAN 2 Current-Head Profile

Current ref: `2e1795f`
Fixture: `/home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp`
Commands:
- `-S123 -d1 -MR0 /home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp phase.out 20 1 20`
- `-S123 -d1 -MR0 /home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp phase.out 100 1 100`

## Benchmark Medians

| Command | Median real seconds |
| --- | ---: |
| `20 1 20` | `29.46` |
| `100 1 100` | `86.86` |

## Flat Profile

| Function | Self % | Calls | Note |
| --- | ---: | ---: | --- |
| `ArrayQ::CalcQ(double, double)` | `59.46` | `24` | setup path |
| `HapList::ForwardsAlgorithm(...)` | `31.63` | `2041201` | iterative FDLS path |
| `HapList::FDLSProb(...)` | `3.80` | `1241905` | probability wrapper |
| `CIndividual::get_haplotype(int) const` | `1.39` | `4540592` | repeated haplotype access |
| `ClassPop::HapListMCMCResolvePhaseRemove(...)` | `1.08` | `23` | MCMC update driver |
| `correction(int, int, double)` | `0.84` | `75184901` | transition setup |

## Decision

Run Task 2 first because `ArrayQ::CalcQ` is a large, isolated setup cost. Then run Tasks 3 and 4 because they target the repeated FDLS path that scales with iteration count.
