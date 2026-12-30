# Rule 30 Problem 2: Zero-Run Structure Note (30 December 2026)

## 1. Empirical Baseline ($N = 131{,}072$)
- `ones = 65,467` (`0.4995`), `zeros = 65,605`
- `0-runs = 32,756`, `avg_0_run = 2.003`, `max_0_run = 19` (fair-coin statistics, $p = 1/2$)
- `0`-runs starting with `cell(t, 1) = 1`: `8,281` (`25.3%`)
- `0`-runs starting with `cell(t, 1) = 0`: `24,475` (`74.7%`)

## 2. The Case Split on Zero-Runs
During any `0`-run in `c(t)` (`c(a+i) = 0` for `0 ≤ i < L`):
1. **If `cell(a, 1) = 1`:** By `Rule30BlackRuns.black_stays`, `cell(a+i, 1) = 1` for the entire run, so `c(t+1) = ¬ cell(t, -1)` (complemented copy of column `-1`, delayed by 1 step).
2. **If `cell(a, 1) = 0`:** While `cell(t, 1) = 0`, `c(t+1) = cell(t, -1)` (straight copy of column `-1`, delayed by 1 step). If `cell(t, 1)` flips to `1` mid-run, `black_stays` locks it to `1` for the rest of the run, switching to the complemented copy.

## 3. The Two-Chain Decomposition & Light-Cone Test
When `c(t) = 0` and `cell(t, 1) = 0`, the site-`1` update simplifies to `cell(t+1, 1) = cell(t, 2)`: column `1` copies column `2` until a `1` in column `2` flips `cell(t, 1)` to `1` (locking it via `black_stays`). Thus any `0`-run of length $L$ splits into two opposite chains:
- **Value (leftward):** `c(t+1)` is `cell(t, -1)` (while `cell(t, 1) = 0`) and `¬ cell(t, -1)` (once `cell(t, 1) = 1`).
- **Duration (rightward):** sustaining `cell(t, 1) = 0` for $k$ steps forces `cell(t, 2) = 0` for $k$ steps, which in turn defers to columns `3, 4, ...`.

**Test result (closed):** Chasing the rightward chain for `k` steps forces a spatial `0`-triangle `cell(a, 1) = ... = cell(a, k) = 0` at time `a`; the column index advances at speed `1` and never returns to an earlier column. Run durations are cone quantities, so Problem 2 needs a row-level mechanism that does not route through run lengths at all.
