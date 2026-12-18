---
name: benchmark
description: Vets a measured number before anyone reports or acts on it - speedups and regressions, latency, throughput, memory, model evaluation scores - by finding the bottleneck and checking setup, plausibility, failures, variance, user impact, and that the measured work really happened. Use when running a benchmark, comparing options, or about to claim that something got faster, slower, better or worse.
argument-hint: "[claim or benchmark]"
---

# Benchmark

Before running anything, write the sentence you expect to report ("p95 latency drops 30% at 50 concurrent sessions") and read the measurement script: what it times, counts and ignores. Check machine load with `uptime`; if you cannot quiet the machine, interleave the runs.

Settle each point with data from an actual run; reading the code is not evidence:

1. **What limits it?** Profile in a separate run you do not report (`node --cpu-prof`, `py-spy`, `top`, I/O wait) and name the bottleneck. Make sure the load generator is not the bottleneck.
2. **Was each side tuned?** Release builds, production flags, pools, caches and data as production has them. One side on defaults compares configurations, not code.
3. **Is it physically possible?** Check against bandwidth, core count and the share of time the changed part took; removing a step that takes 10% of the run saves about 10% at most. A result past the limit measured something else.
4. **Did it error?** Count failures and check the outputs are correct. Fast rejections and slow timeouts both distort numbers.
5. **Does it repeat?** At least five runs per side, alternating, reporting the median and range. A gap inside the run-to-run spread is no difference.
6. **Does it matter?** Measure the end-to-end path users wait on, with realistic sizes and concurrency, and state the micro result as a share of it.
7. **Did the work happen?** Confirm requests arrived, rows were written, promises were awaited and results were used.

For model evaluations, also check that every sample ran, the gap holds across seeds and data splits, no test data leaked into training, and the metric reflects what users experience.

Report the verdict first (faster, slower, no measurable difference, inconclusive), then the number with its unit, run count, range and limiter. Call it inconclusive if you cannot name the limiter, a side ran untuned, or questions 4 and 7 are unanswered.
