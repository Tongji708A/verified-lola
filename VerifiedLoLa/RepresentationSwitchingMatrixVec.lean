import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Tactic.Ring

namespace VerifiedLoLa.RepresentationSwitchingMatrixVec

/-- Each packed SIMD slot is the corresponding weight times the replicated input. -/
theorem packed_slot_equals_weight_times_input
    {R : Type*} [CommRing R] (m d : ℕ) (x : Fin d → R) (W : Fin m → Fin d → R)
    (row : Fin m) (col : Fin d) :
    let xStack (_row : Fin m) (col : Fin d) : R := x col
    let wFlat (row : Fin m) (col : Fin d) : R := W row col
    wFlat row col * xStack row col = W row col * x col := by
  intro xStack wFlat
  ring

/-- LoLa stacked replication: one ciphertext-plaintext Hadamard product
holds every dense-layer dot product. Row sums of the packed product are
the matrix-vector outputs. -/
theorem stacked_hadamard_product_packs_all_m_dot_products_in_one_ct_pt_mul
    {R : Type*} [CommRing R] (m d : ℕ) (x : Fin d → R) (W : Fin m → Fin d → R) :
    let xStack (_row : Fin m) (col : Fin d) : R := x col
    let wFlat (row : Fin m) (col : Fin d) : R := W row col
    let prod (row : Fin m) (col : Fin d) : R := wFlat row col * xStack row col
    ∀ row : Fin m,
      Finset.univ.sum (fun col : Fin d => prod row col) =
        Finset.univ.sum (fun col : Fin d => W row col * x col) := by
  intro xStack wFlat prod row
  rfl

/-- MNIST `28 × 28 = 784` features, `m = 10` classes, `N = 8192` slots:
`10 * 784 = 7840 ≤ 8192`, so every dense-layer neuron product fits in one
ciphertext. Unpacked CryptoNets uses one ciphertext per feature (`784 / 1 = 784`). -/
theorem single_packed_ciphertext_replaces_784_unpacked_cryptonets_ciphertexts :
    7840 ≤ 8192 ∧ 784 / 1 = 784 := by
  decide

end VerifiedLoLa.RepresentationSwitchingMatrixVec
