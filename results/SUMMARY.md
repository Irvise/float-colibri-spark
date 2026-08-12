# Prover benchmark results

Project: `/home/fernando/Dirt/colibri2-test/bench/float_bench.gpr`  
Flags: `-U -j14 --level=4 --counterexamples=on --report=statistics --timeout=30`  
Per-VC proof timeout: 30 s.  Per-prover wall-clock budget: 7200 s.

| prover | checks proved | unproved | counterexamples | VC by prover | max steps | wall time |
|---|---|---|---|---|---|---|
| colibri | 188 | 44 | 10 | 271 | 4695 | 0:49.74 |
| colibri2 | 109 | 123 | 9 | 240 | 696348 | 5:37.00 |
| altergo | 183 | 49 | 9 | 259 | 288513 | 2:35.83 |
| z3 | 204 | 28 | 11 | 789 | 91210 | 1:22.49 |
| cvc5 | 218 | 14 | 11 | 1214 | 17485 | 0:45.14 |

## Unproved checks per prover

Each row is a check that at least one prover could not prove. `x` marks a prover that failed it.

| check | colibri | colibri2 | altergo | z3 | cvc5 |
|---|---|---|---|---|
| `float_algorithms.adb:10:17` | ✓ | x | ✓ | x | ✓ |
| `float_algorithms.adb:10:27` | x | x | x | ✓ | ✓ |
| `float_algorithms.adb:10:32` | ✓ | x | ✓ | x | ✓ |
| `float_algorithms.adb:19:33` | x | x | x | x | ✓ |
| `float_algorithms.adb:20:17` | ✓ | x | x | ✓ | ✓ |
| `float_algorithms.adb:20:25` | x | x | x | ✓ | ✓ |
| `float_algorithms.adb:29:33` | ✓ | x | x | x | ✓ |
| `float_algorithms.adb:30:18` | ✓ | x | ✓ | ✓ | ✓ |
| `float_algorithms.adb:30:22` | ✓ | x | ✓ | ✓ | ✓ |
| `float_algorithms.adb:9:33` | x | x | x | x | ✓ |
| `float_algorithms.ads:12:14` | x | x | x | x | ✓ |
| `float_algorithms.ads:20:14` | x | x | x | x | ✓ |
| `float_algorithms.ads:27:14` | ✓ | x | x | x | x |
| `float_bench.adb:11:22` | ✓ | x | x | ✓ | ✓ |
| `float_bench.adb:12:14` | ✓ | x | ✓ | ✓ | ✓ |
| `float_bench.adb:13:22` | ✓ | x | x | ✓ | ✓ |
| `float_bench.adb:21:22` | ✓ | x | x | ✓ | ✓ |
| `float_bench.adb:23:22` | ✓ | x | x | ✓ | ✓ |
| `float_bench.adb:32:33` | ✓ | x | x | ✓ | ✓ |
| `float_bench.adb:32:51` | ✓ | ✓ | ✓ | x | ✓ |
| `float_bench.adb:33:17` | ✓ | x | ✓ | ✓ | ✓ |
| `float_bench.adb:53:20` | ✓ | x | ✓ | ✓ | ✓ |
| `float_bench.ads:18:14` | ✓ | x | x | ✓ | ✓ |
| `float_bench.ads:25:14` | ✓ | x | x | ✓ | ✓ |
| `float_bench.ads:25:49` | ✓ | ✓ | ✓ | x | ✓ |
| `float_bench.ads:31:48` | ✓ | x | x | ✓ | ✓ |
| `float_bench.ads:38:14` | ✓ | ✓ | x | ✓ | ✓ |
| `float_bench.ads:38:45` | ✓ | x | ✓ | ✓ | ✓ |
| `float_bench.ads:44:14` | ✓ | x | x | ✓ | ✓ |
| `float_bugs.adb:17:22` | ✓ | x | ✓ | ✓ | ✓ |
| `float_bugs.adb:22:16` | x | x | x | x | x |
| `float_bugs.adb:27:16` | x | x | x | x | x |
| `float_bugs.ads:12:14` | x | x | x | x | x |
| `float_bugs.ads:17:14` | x | x | x | x | x |
| `float_bugs.ads:23:14` | ✓ | x | x | x | x |
| `float_curves.adb:13:16` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:13:20` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:13:24` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:14:14` | ✓ | x | x | x | ✓ |
| `float_curves.adb:14:24` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:14:28` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:14:32` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:15:14` | ✓ | x | x | x | ✓ |
| `float_curves.adb:15:20` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:15:24` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:15:28` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:15:32` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:16:14` | ✓ | x | x | x | ✓ |
| `float_curves.adb:16:26` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.adb:7:20` | ✓ | x | ✓ | ✓ | ✓ |
| `float_curves.ads:10:14` | ✓ | x | x | ✓ | ✓ |
| `float_curves.ads:22:14` | ✓ | x | x | ✓ | ✓ |
| `float_curves.ads:22:50` | x | ✓ | ✓ | x | x |
| `float_hard.adb:12:18` | ✓ | x | ✓ | ✓ | ✓ |
| `float_hard.adb:12:29` | ✓ | x | ✓ | ✓ | ✓ |
| `float_hard.adb:17:16` | ✓ | x | x | ✓ | ✓ |
| `float_hard.adb:27:20` | ✓ | x | ✓ | ✓ | ✓ |
| `float_hard.adb:27:24` | ✓ | x | ✓ | ✓ | ✓ |
| `float_hard.ads:10:14` | ✓ | x | x | ✓ | ✓ |
| `float_hard.ads:16:14` | ✓ | x | x | ✓ | ✓ |
| `float_hard.ads:23:14` | ✓ | ✓ | x | ✓ | ✓ |
| `float_hard.ads:23:46` | ✓ | x | ✓ | ✓ | ✓ |
| `float_hard.ads:31:14` | x | x | x | x | x |
| `float_hard.ads:31:38` | ✓ | x | ✓ | ✓ | ✓ |
| `float_hard.ads:39:14` | ✓ | x | x | ✓ | ✓ |
| `float_real_bugs.adb:14:14` | ✓ | x | ✓ | ✓ | ✓ |
| `float_real_bugs.adb:15:14` | ✓ | x | ✓ | ✓ | ✓ |
| `float_real_bugs.adb:26:29` | x | x | x | x | x |
| `float_real_bugs.adb:7:16` | x | x | x | x | x |
| `float_real_bugs.ads:10:14` | x | x | x | x | x |
| `float_real_bugs.ads:16:14` | x | x | x | x | x |
| `float_real_bugs.ads:23:14` | x | x | x | x | x |
| `float_real_bugs.ads:30:14` | ✓ | ✓ | x | ✓ | ✓ |
| `main.adb:11:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:12:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:13:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:13:56` | ✓ | ✓ | x | x | x |
| `main.adb:14:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:15:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:16:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:17:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:19:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:19:50` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:20:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:20:60` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:21:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:21:57` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:22:19` | x | x | x | ✓ | ✓ |
| `main.adb:22:24` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:22:52` | ✓ | x | x | ✓ | ✓ |
| `main.adb:23:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:23:24` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:25:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:25:53` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:26:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:27:28` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:29:19` | x | x | x | ✓ | ✓ |
| `main.adb:30:28` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:31:19` | x | x | x | ✓ | ✓ |
| `main.adb:32:28` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:33:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:33:53` | ✓ | x | ✓ | ✓ | ✓ |
| `main.adb:35:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:36:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:37:19` | x | x | x | ✓ | ✓ |
| `main.adb:38:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:40:19` | x | x | x | ✓ | ✓ |
| `main.adb:41:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:42:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:43:19` | x | x | ✓ | ✓ | ✓ |
| `main.adb:44:19` | x | x | ✓ | ✓ | ✓ |

---

Generated by `benchmark.sh` on 2026-08-12 20:07 UTC.
