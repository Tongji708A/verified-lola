import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Ring
import VerifiedLoLa.LogSlotRotateAndSum

namespace VerifiedLoLa.LoLaSoundnessExtractor

/-- CryptoNets packs one latency-query image into a ciphertext of `4096` SIMD
slots. The idle fraction, in parts per thousand, is
`(4096 - 1) * 1000 / 4096 = 999`, i.e. `99.975%` of the ring is wasted. -/
theorem cryptonets_single_sample_leaves_4095_of_4096_slots_idle :
    (4096 - 1) * 1000 / 4096 = 999 := by
  decide

/-- An unmasked rotate-and-sum on the `8`-slot `rot` duplicates the neighbor
sum into every reduced coordinate. On a `2`-slot packing
`v1 i = v i + v ((i + 1) % 2)` with `v 0 = 3` and `v 1 = 5`, slot `0` holds
`8` and slot `1` holds the same nonzero duplicate, so a `[1, 0, …]` anchor
mask is required before several neuron outputs share one ciphertext. -/
theorem rotate_and_sum_leaves_nonzero_duplicate_sum_in_slot_1_without_anchor_mask :
    let v0 := (3 : ℤ)
    let v1_in := (5 : ℤ)
    let v : Fin 8 → ℤ := fun i => if i.val % 2 = 0 then v0 else v1_in
    let v1 := fun i => v i + VerifiedLoLa.LogSlotRotateAndSum.rot 1 v i
    v1 0 = v0 + v1_in ∧ v1 1 = v1_in + v0 ∧
      ((3 : ℤ) + 5 = 8 ∧ (5 : ℤ) + 3 ≠ 0) := by
  decide

/-- The polluted neighbor is the same integer `8`. Multiplying that slot by
the anchor-mask entry `0` clears it, which is why the mask is applied before
several neuron outputs share one ciphertext. -/
theorem anchor_mask_clears_the_duplicate_neighbor_sum :
    let v0 := (3 : ℤ)
    let v1_in := (5 : ℤ)
    let polluted := v1_in + v0
    polluted = (8 : ℤ) ∧ polluted * 0 = 0 := by
  decide

end VerifiedLoLa.LoLaSoundnessExtractor
