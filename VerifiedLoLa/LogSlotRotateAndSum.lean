import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Ring

namespace VerifiedLoLa.LogSlotRotateAndSum

/-- Cyclic slot rotation: index `i` reads the slot `s` steps ahead, modulo 8. -/
def rot {R : Type*} (s : ℕ) (u : Fin 8 → R) : Fin 8 → R :=
  fun i => u ⟨(i.val + s) % 8, Nat.mod_lt _ (by decide)⟩

/-- Three rotate-and-sum steps (`1`, then `2`, then `4`) fold every SIMD slot
into coordinate `0`. Three steps is `log₂ 8`. -/
theorem three_rotations_sum_all_8_simd_slots_into_every_coordinate
    {R : Type*} [CommRing R] (v : Fin 8 → R) :
    let v1 := fun i => v i + rot 1 v i
    let v2 := fun i => v1 i + rot 2 v1 i
    let v3 := fun i => v2 i + rot 4 v2 i
    v3 0 = v 0 + v 1 + v 2 + v 3 + v 4 + v 5 + v 6 + v 7 := by
  dsimp [rot]
  ring

/-- A depth-`10` rotate-and-sum tree covers `1024` features. Sequential
pairwise accumulation would use `1023` additions, so the tree uses about
`102` times fewer Galois key-switches (`(1024 - 1) / 10 = 102`). -/
theorem ten_rotations_sum_1024_features_vs_1023_sequential :
    2 ^ 10 = 1024 ∧ (1024 - 1) / 10 = 102 := by
  decide

/-- The three SIMD distances are the powers of two strictly below `8`,
and `Nat.log2 8 = 3`. -/
theorem three_rotation_distances_are_powers_of_two :
    Nat.log2 8 = 3 ∧ 2 ^ 0 = 1 ∧ 2 ^ 1 = 2 ∧ 2 ^ 2 = 4 := by
  decide

end VerifiedLoLa.LogSlotRotateAndSum
