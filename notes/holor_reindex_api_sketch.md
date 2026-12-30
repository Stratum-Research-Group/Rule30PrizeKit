# Mathlib `Holor` Reindex & Padding API Sketch

**Target file:** `Mathlib/Data/Holor.lean` (342 lines)

## 1. `HolorIndex` Equivalence & `Holor` Action
```lean
/-- Reindex `HolorIndex` along an equivalence `σ : Fin ds₁.length ≃ Fin ds₂.length`
that preserves mode dimensions (`∀ i, ds₁[i] = ds₂[σ i]`). -/
def HolorIndex.reindex {ds₁ ds₂ : List ℕ}
    (σ : Fin ds₁.length ≃ Fin ds₂.length) (hσ : ∀ i, ds₁[i] = ds₂[σ i]) :
    HolorIndex ds₁ ≃ HolorIndex ds₂

/-- Pullback of a `Holor` along a `HolorIndex` equivalence (continuous linear equiv
when `α` is a topological ring/module). -/
def Holor.reindex {α : Type u} {ds₁ ds₂ : List ℕ}
    (e : HolorIndex ds₁ ≃ HolorIndex ds₂) (x : Holor α ds₂) : Holor α ds₁ :=
  x ∘ e
```
Specializations (all one-liners from `HolorIndex.reindex`):
- `HolorIndex.swapFirstTwo (m₁ m₂ : ℕ) (ds : List ℕ) : HolorIndex (m₁ :: m₂ :: ds) ≃ HolorIndex (m₂ :: m₁ :: ds)`
- `HolorIndex.dropOne (ds : List ℕ) : HolorIndex (1 :: ds) ≃ HolorIndex ds`

## 2. Prerequisites & The Two `cprank` Facts That Actually Need Proof
0. **Prerequisite (`CPRankMax` bound monotonicity):**
   ```lean
   theorem CPRankMax.mono [Mul α] [AddMonoid α] {m n : ℕ} {ds : List ℕ} {x : Holor α ds}
       (h : m ≤ n) (hx : CPRankMax m x) : CPRankMax n x
   ```
   *(Needed for the `≥` direction of `cprank_padZero` when dropping terms that project to `0`.)*

1. **Reindex invariance:**
   ```lean
   theorem cprank_reindex [Ring α] {ds₁ ds₂ : List ℕ}
       (σ : Fin ds₁.length ≃ Fin ds₂.length) (hσ : ∀ i, ds₁[i] = ds₂[σ i])
       (x : Holor α ds₂) :
       (Holor.reindex (HolorIndex.reindex σ hσ) x).cprank = x.cprank
   ```
   *(Plus `cprank_dropOne` as a convenience special case of `cprank_reindex`.)*
   - **Shared proof engine:** State once that `CPRankMax1` (and hence `CPRankMax n`) is preserved under applying a linear map in each mode. Both `cprank_reindex` (coordinate permutations) and `cprank_padZero` (coordinate projections, including zero-term annihilation when a projection kills one factor) then follow from a single `CPRankMax1.cons` induction.

2. **Zero-padding + projection invariance:**
   ```lean
   /-- Embed `Holor α ds₁` into `Holor α ds₂` (for `Forall₂ (· ≤ ·) ds₁ ds₂`) by padding with `0`. -/
   def Holor.padZero [Zero α] {ds₁ ds₂ : List ℕ} (h : List.Forall₂ (· ≤ ·) ds₁ ds₂)
       (x : Holor α ds₁) : Holor α ds₂

   theorem cprank_padZero [Ring α] {ds₁ ds₂ : List ℕ} (h : List.Forall₂ (· ≤ ·) ds₁ ds₂)
       (x : Holor α ds₁) :
       (Holor.padZero h x).cprank = x.cprank
   ```
   - `≤` direction: a rank-1 decomposition of `x` pads term-by-term to a decomposition of `padZero h x`.
   - `≥` direction: restricting a decomposition of `padZero h x` to `HolorIndex ds₁` recovers `x` with at most the same number of rank-1 terms (using `CPRankMax.mono`).

## 3. Downstream Consequences in `TensorRank.lean`
- `IsMaxRank` is defined as `IsGreatest (Set.range fun T : Holor ℂ ds => T.cprank) r` (`TensorRank.lean:121-122`), which builds attainment in (`∃ T, T.cprank = r`), so `IsMaxRank.mono` follows directly from `cprank_padZero` without a separate argument.
- Once `cprank_reindex` and `cprank_padZero` land in Mathlib, `isGenericRank_one`, `IsGenericRank.perm_first_two`, `IsMaxRank.perm_first_two`, and `IsMaxRank.mono` in `TensorRank.lean` all become 1–3 line corollaries.
