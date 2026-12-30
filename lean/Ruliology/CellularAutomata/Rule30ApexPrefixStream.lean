import Ruliology.CellularAutomata.Rule30ApexModels

/-!
# Single-Pass Prefix-Stream Transducers for Rule 30 Light-Cone Apexes

This module introduces a new streaming model family on top of `Rule30ApexModels`:
a deterministic single-pass left-to-right transducer `PrefixStreamTransducer S`
that reads a row `w` of width `2 * T + 1` once from left to right and emits
the center-column prefix `c(0..T)` (one bit after reading each `2 * t + 1` prefix).

We prove that any such transducer correct up to horizon `T` requires at least
`(T + 1) / 2` states, and that no fixed-state `PrefixStreamTransducer` can be
correct for all horizons `T`.
-/

namespace Ruliology.CellularAutomata.Rule30ApexPrefixStream

open Ruliology.CellularAutomata.Rule30ApexModels

/-- A deterministic single-pass left-to-right transducer with `S` states. -/
structure PrefixStreamTransducer (S : Nat) where
  start : Fin S
  step : Fin S → Bool → Fin S
  emit : Fin S → Bool

/-- Run `M` on a list of Booleans, returning the final state. -/
def PrefixStreamTransducer.run {S : Nat} (M : PrefixStreamTransducer S) (w : List Bool) : Fin S :=
  w.foldl M.step M.start

/-- Convert a `PrefixStreamTransducer S` into a `DFA S` by using `emit` as the output map. -/
def PrefixStreamTransducer.toDFA {S : Nat} (M : PrefixStreamTransducer S) : DFA S where
  start := M.start
  step := M.step
  accept := M.emit

/-- Emit the stream of bits `[c(0), ..., c(T)]` in a single left-to-right pass over `w`
by sampling `M.emit` after every `2 * t + 1` prefix (`t = 0, ..., w.length / 2`). -/
def PrefixStreamTransducer.emitStream {S : Nat} (M : PrefixStreamTransducer S) (w : List Bool) : List Bool :=
  (List.range ((w.length + 1) / 2)).map (fun t => M.emit (M.run (w.take (2 * t + 1))))

/-- A `PrefixStreamTransducer S` is `StreamCorrect T` if, in a single left-to-right pass over
any row `w` of width `2 * T + 1`, its emitted stream equals `[apex (w.take 1), ..., apex (w.take (2 * T + 1))]`. -/
def PrefixStreamTransducer.StreamCorrect {S : Nat} (M : PrefixStreamTransducer S) (T : Nat) : Prop :=
  ∀ w : List Bool, w.length = 2 * T + 1 →
    M.emitStream w = (List.range (T + 1)).map (fun t => apex (w.take (2 * t + 1)))

/-- A `PrefixStreamTransducer S` is `CorrectUpTo T` if, for every row `w` of length `2 * t + 1`
with `t ≤ T`, the emitted bit after reading `w` equals `apex w`. -/
def PrefixStreamTransducer.CorrectUpTo {S : Nat} (M : PrefixStreamTransducer S) (T : Nat) : Prop :=
  ∀ t, t ≤ T → ∀ w : List Bool, w.length = 2 * t + 1 → M.emit (M.run w) = apex w

theorem PrefixStreamTransducer.correctUpTo_of_streamCorrect {S : Nat} (M : PrefixStreamTransducer S) {T : Nat}
    (hM : M.StreamCorrect T) : M.CorrectUpTo T := by
  intro t ht w hw
  let pad : List Bool := w ++ List.replicate (2 * (T - t)) false
  have hpad_len : pad.length = 2 * T + 1 := by simp [pad, hw]; omega
  have htake : pad.take (2 * t + 1) = w := by
    simp [pad, hw]
  have hstream := congrArg (fun l => l[t]?) (hM pad hpad_len)
  simp only [PrefixStreamTransducer.emitStream, hpad_len, List.getElem?_map,
    List.getElem?_range (by omega : t < T + 1), show (2 * T + 1 + 1) / 2 = T + 1 by omega] at hstream
  simpa [htake] using hstream

private theorem foldl_eq_dfa_run {S : Nat} (M : PrefixStreamTransducer S) (s : Fin S) (w : List Bool) :
    w.foldl M.step s = M.toDFA.run s w := by
  induction w generalizing s with
  | nil => rfl
  | cons b bs ih => exact ih (M.step s b)

theorem PrefixStreamTransducer.toDFA_correctUpTo {S : Nat} (M : PrefixStreamTransducer S) {T : Nat}
    (hM : M.CorrectUpTo T) : M.toDFA.CorrectUpTo T := by
  intro w hodd hlen
  have h := hM (w.length / 2) (by omega) w (by omega)
  rwa [PrefixStreamTransducer.run, foldl_eq_dfa_run] at h

/-- Any single-pass `PrefixStreamTransducer S` emitting `c(0..T)` over width `2 * T + 1`
requires at least `(T + 1) / 2` states. -/
theorem prefix_stream_transducer_states_ge {S T : Nat} (M : PrefixStreamTransducer S)
    (hM : M.StreamCorrect T) : (T + 1) / 2 ≤ S :=
  (apex_machine_bounds_all_N).1 T S M.toDFA (M.toDFA_correctUpTo (M.correctUpTo_of_streamCorrect hM))

/-- No fixed-state `PrefixStreamTransducer` can emit `c(0..T)` for all horizons `T`. -/
theorem no_fixed_state_prefix_stream_transducer :
    ¬ ∃ (S : Nat) (M : PrefixStreamTransducer S), ∀ T, M.StreamCorrect T := by
  rintro ⟨S, M, hM⟩
  have h := prefix_stream_transducer_states_ge M (hM (2 * S + 1))
  omega

end Ruliology.CellularAutomata.Rule30ApexPrefixStream
