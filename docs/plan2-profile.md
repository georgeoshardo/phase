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

## After Tasks 2-5 Flat Profile

Current ref: `5be8351`
Profile command: `-S123 -d1 -MR0 /home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp phase.out 20 1 20`

| Function | Self % | Calls | Note |
| --- | ---: | ---: | --- |
| `HapList::ForwardsAlgorithm(...)` | `64.30` | `2041201` | iterative FDLS path |
| `HapList::MakePositiveHaps()` | `9.07` | `876676` | positive hap cache rebuild |
| `HapList::FDLSProb(...)` | `8.74` | `1241905` | probability wrapper |
| `ArrayQ::CalcQ(double, double)` | `4.37` | `24` | setup path after hoisting |
| `ClassPop::HapListMCMCResolvePhaseRemove(...)` | `3.46` | `23` | MCMC update driver |
| `CIndividual::get_haplotype(int) const` | `2.64` | `4540592` | repeated haplotype access |
| `GetCompHap(...)` | `1.73` | `2641244` | companion hap lookup |
| `correction(int, int, double)` | `0.82` | `35257121` | transition setup |
| `derivcorrection(int, int, double)` | `0.74` | `19561950` | derivative setup |
| `std::vector<int>::_M_default_append(...)` | `0.58` | `22225315` | vector growth/fill |
| `HapList::Add(Haplotype const&, double)` | `0.58` | `819218` | haplist update |
| `TNT::matmult<double>(...)` | `0.58` | `1176` | remaining matrix multiply |
| `HapList::PrepareFDLSWorkspaces(...)` | `0.49` | `1237321` | FDLS input preparation |
| `HapList::ResizeDoubleMatrix(...)` | `0.33` | `2040241` | matrix workspace sizing |
| `std::vector<double>::_M_default_append(...)` | `0.16` | `16361648` | vector growth/fill |
| `std::map<std::string, std::string>::operator[](...)` | `0.16` | `4714622` | command map lookup |
| `rnorm(double, double)` | `0.16` | `46594` | random normal draw |
| `ClassPop::logFDLSProb(...)` | `0.16` | `5544` | rho probability evaluation |
| `HapList::MakePairsIndex(...)` | `0.16` | `23` | pair index setup |
| `Haplotype::Haplotype(std::string)` | `0.08` | `4546506` | haplotype construction |

Decision: `HapList::ForwardsAlgorithm(...)` remains above the 15% gate, so Task 6 attempts the flat Alpha layout for the non-derivative, non-fuzzy FDLS path.

Flat Alpha result: reverted. It passed fixed-seed byte comparisons, but local-fixture medians were `13.22 -> 13.13` for `20 1 20` and `69.31 -> 68.78` for `100 1 100`, which is below the required 2% gain on `100 1 100`.
