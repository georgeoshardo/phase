# PHASE Performance Results

Small correctness fixture: `test_inputs/seqphase_testing.inp`
Representative performance fixture: `/home/georgeos/GitHub/phase/src/phase.2.1.1.source/all_73_individuals_for_PHASE.inp`
SeqPHASE smoke commands: `-d1 -MS`, `-d1 -MR0`, `-d1 -MQ`
Main performance command shape: `-S123 -d1 -MR0 <large-input> phase.out <Niter> <Nthin> <Nburn>`

The representative fixture is an untracked local 73-individual, 81-locus mixed `M/S` PHASE input with IDs. It was not committed because its sensitivity/commit suitability is unknown.

| Change | Path | Baseline median real | New median real | Output comparison |
| --- | --- | ---: | ---: | --- |
| Per-update haplotype probability cache | `-d1 -MR0`, `20 1 20` | 32.78 | 32.82 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| FDLS workspace reuse | `-d1 -MR0`, `20 1 20` | 32.17 | 30.18 | Passed `-MR0`, `-MQ` fixed-seed checks |
| Opt-in `make fast` target | `-d1 -MR0`, `20 1 20` | 30.21 | 28.00 | Passed default-vs-fast `-MS`, `-MR0` fixed-seed checks |
| Final default source changes | `-d1 -MR0`, `20 1 20` | 32.47 | 29.52 | Passed final `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| Final default source changes | `-d1 -MR0`, `100 1 100` | 96.04 | 86.95 | Passed final `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 2 ArrayQ setup reuse | `-d1 -MR0`, `20 1 20` | 29.73 | 13.56 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 2 FDLS transition inputs | `-d1 -MR0`, `100 1 100` | 70.38 | 68.30 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 2 positive hap allele cache | `-d1 -MR0`, `100 1 100` | 67.98 | 69.22 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 2 vector probability cache | `-d1 -MR0`, `100 1 100` | 69.37 | 69.28 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 2 final source changes | `-d1 -MR0`, `20 1 20` | 30.20 | 13.20 | Passed final fixed-seed checks |
| PLAN 2 final source changes | `-d1 -MR0`, `100 1 100` | 86.34 | 69.01 | Passed final fixed-seed checks |
| PLAN 3 compact positive view | `-d1 -MR0`, `100 1 100` | 69.53 | 68.36 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 3 common FDLS kernel | `-d1 -MR0`, `100 1 100` | 68.61 | 45.67 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 3 common workspace reuse | `-d1 -MR0`, `100 1 100` | 45.41 | 45.35 | Passed `-MS`, `-MR0`, `-MQ` fixed-seed checks |
| PLAN 3 opt-in OpenMP candidate probabilities | `-d1 -MR0`, `100 1 100`, 4-thread smoke | 45.32 | 73.72 | Rejected: passed fixed-seed checks but failed performance gate |
| PLAN 3 final default source changes | `-d1 -MR0`, `20 1 20` | 13.35 | 10.28 | Passed final fixed-seed checks |
| PLAN 3 final default source changes | `-d1 -MR0`, `100 1 100` | 69.76 | 45.47 | Passed final fixed-seed checks |
