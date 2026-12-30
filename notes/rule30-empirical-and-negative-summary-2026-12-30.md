# Rule 30: Empirical & Negative Findings Summary (30 December 2026)

> [!NOTE]
> **Scope & Verification:** All empirical checks below are finite C/Python computations on explicit prefixes and words; they are **not** Lean kernel-checked proofs, and they leave all three Rule 30 prize problems open. The kernel-checked Lean contributions from this session are in [PR #923](https://github.com/WolframInstitute/Rule30PrizeKit/pull/923) (`Rule30AutomaticBridge` and `Rule30CenterPrefixPass`).

---

## 1. 2-Kernel Subsequence Count (Center Column)
- **Setup:** Prefix length $N = 131{,}072$ ($2^{17}$), fixed subsequence hash length $M = 32$ bits, $0 \le k \le 12$, $0 \le r < 2^k$.
- **Result:** Every $(k, r)$ is distinct: `distinct_at_k = 2^k` at every level, `cumulative_0..12 = 8191` ($2^{13} - 1$, zero collisions).
- **Control (Thue-Morse):** Identical 32-bit hasher on Thue-Morse gives `distinct_at_k = 2` and `cumulative = 2` for all $k \in \{1, \dots, 12\}$.
- **Takeaway:** Consistent with non-automaticity of `center`, but no finite prefix can prove an infinite 2-kernel.

---

## 2. Linear Complexity over $\mathbb{F}_2$ (Berlekamp-Massey)
- **Setup:** Doubling prefixes $N = 64, 128, \dots, 65{,}536$ of Rule 30's center column.
- **Result:** $L(N) / N = 0.5000$ at every doubling ($L(65{,}536) = 32{,}771$, $L(1{,}024) = 513$—explaining `R30-20261125-742d30`'s `511` as a finite-prefix ceiling).
- **Control (Thue-Morse):** Identical Berlekamp-Massey probe on Thue-Morse also gives $L(N) = N/2$ ($0.5000$) at every doubling.
- **Takeaway:** Linear complexity over $\mathbb{F}_2$ cannot separate 2-automatic sequences from random sequences.

---

## 3. Nested Splicing Closure (`R30-20261218-b6659a`)
- **Setup:** Fixed-point computation of the largest splicing-closed subset of distinct padded rows `Y` in `SlotFamily` (`192` at $T=5$, `768` at $T=6$, `3,072` at $T=7$).
- **Result:** `|largest_closed_subset| = 0` at $T = 5, 6, 7$, both for all $a \ge 0$ and restricted to $a \ge 1$.
- **Failure modes:** `a = 0, c = false` forces gap $0$ ($D \ge 1$ violated); `flipHead` can flip `(Finv Y)_0` to `false` even when the trace is valid.
- **Takeaway:** The $2^{0.751T} \approx 1.68^T$ nested-splicing route is dead; $\kappa(T)$'s empirical $\sim 1.69^T$ growth needs another mechanism.

---

## 4. `c = 1` Leftward Forcing & `Rule30DrivenLeft`
- **Identity:** $\text{cell}(t, -1) = c(t+1) \oplus (c(t) \lor \text{cell}(t, 1))$ pins $\text{cell}(t, -1) = \neg c(t+1)$ when $c(t) = 1$, but leaves $c(t) = 0$ free.
- **Induction:** Pinning column $-k$ requires $k$ consecutive `1`s in `c`. If `c` is eventually periodic with bounded runs of `1`s (max $R$), forcing stalls at $-R$; if eventually all-`1`s, left columns alternate `0, 1, 0, 1, ...` and contradict `no_left_periodic`.
- **Kit check:** `Rule30DrivenLeft.no_periodic_column_of_bounded` already proves an eventually periodic `c` is consistent with every negative column being aperiodic.

---

## 5. Left-Half Depth-$D$ Spatial Slices (`L_spatial_slice_eq_iff_col_neg1_window_eq`)
- **Setup:** Distinct spatial slices `cell(t, -1 .. -D)` over $T = 8{,}192$ steps for $D = 13 \dots 22$.
- **Result:** Matches the random-occupancy expectation $2^D(1 - e^{-T / 2^D})$ at every depth:
  - $D = 13$: `5,226` observed vs. `5,178` expected
  - $D = 14$: `6,497` observed vs. `6,447` expected
  - $D = 16$: `7,674` observed vs. `7,701` expected
  - $D = 22$: `8,184` observed vs. `8,183.9` expected
- **Takeaway:** The left half at depth $D \le 22$ is statistically indistinguishable from random occupancy, so fixed-$D$ slice distinctness cannot prove aperiodicity of column `-1`.

---

## 6. `RealDensityRegion` Barrier & Periodic / Eventually-Periodic Right Halves
- **Kit barrier:** `RealDensityRegion.real_density_region` (`limits_from_any_right_half`) proves that for *any* right half `r`, any `(c, a)` in `InPentagon` is realizable—so the right half alone cannot constrain center-column density.
- **Periodic & eventually-periodic right halves (left half all-white, `c(0) = 1`):**
  - All 30 periodic right halves ($P = 1..4$) over $T = 4096$ sit in `[0.4902, 0.5149]` with random-walk discrepancy $D(16384) \in [48.0, 139.5]$.
  - Note: $P = 1$ all-`1`s collapses to the finite two-cell seed `...000 1 1 000...` at `t = 1`.
  - Alternating right half (`0, 1, 0, 1, ...`, genuinely infinite): `0.5017` at $N = 65{,}536$, `D(65536) = 209.5`.
  - Eventually periodic right half (`1, 1, 0, 1, 0, 1, ...`): `0.5010` at $N = 65{,}536$ (`D = 81.5`), `0.49993` at $N = 100{,}000$ (`D = 123.5` at `n = 87,497`), no period $\le 2000$.

---

## 7. 2-Adic T-Function (`Φ(x) = x ⊕ (2x ∨ 4x)`)
- **Odd coset:** `Φ` mod $2^k$ is a single cycle only at $k = 2$; from $k = 3$ it fragments (OEIS A094605).
- **Diagonal read:** `c(t)` is `bit t` of `Φ^t(1)` (a moving coordinate), so orbit-level equidistribution in $\mathbb{Z}_2$ (`Odometer.lean`) does not control `c(t)`.

---

## 8. Implication Lattice & `Q01` Finite Reduction
- **Anti-Toeplitz:** Proved for $P = 1$ only because one residue class is the whole sequence `c` (`center_not_eventually_period_one`); $P = 2$ is open and strictly stronger than period `2`.
- **`Q01` (`Rule30ZeroBoundaryWidth52.lean`):** The period-`2` finite reduction terminates in a finite chunk enumeration (`W ≤ 56` kernel-checked in `1,024` chunks / `~345 s`; `W ≤ 52` shipped in `256` chunks).

---

## 9. `Q01_iff_integer` Pair-Potential Check & Open PRs
- **`Q01_iff_integer` (`G = F ∘ F`):** Hitting times below `300,000` are geometric($1/2$) (max `19` at `Y = 272,125`), while bit-length grows at `1,999` of `2,000` steps. Across `25,000` odd `Y` with $\ge 3$ odd steps, no simple pair statistic is non-increasing (popcount `5%`, `11`-pairs `8%`, `1`-runs `16%`, bit length `0%`).
- **Cryptanalysis bridge:** `coef_center_singleton` in `AlgebraicDegree.lean` is the two-term Möbius sum `Φ_t(0) + Φ_t(e_0)` (evaluating `Φ_t` at the seed); a fast evaluation would refute Problem 3 rather than support it.
- **Open PRs:**
  - `WolframInstitute/Rule30PrizeKit`: `#923` (`Rule30AutomaticBridge` + `Rule30CenterPrefixPass`), `#925` (`Odometer.lean` note), `#926` (`coef_center_singleton` docstring).
  - `leanprover-community/mathlib4`: `#48028` (`Holor` mode-wise linear maps, `cprank_embedAt`, `cprank_swapFirstTwo`, `cprank_dropOne`).
  - `google-deepmind/formal-conjectures`: `#13189` (draft, 4 `TensorRank.lean` structural lemmas) and `#13191` (ready, `isGenericRank_matrix` ported from `raidwaleed/formal-conjectures-proofs`).
