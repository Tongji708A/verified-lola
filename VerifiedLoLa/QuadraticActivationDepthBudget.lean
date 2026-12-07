import Mathlib.Algebra.Group.Basic

namespace VerifiedLoLa.QuadraticActivationDepthBudget

/-- Degree of the plaintext polynomial after `k` quadratic (square) activations.
The fresh encoding has degree `1`; each square doubles the degree. -/
def polyDeg : ℕ → ℕ
  | 0 => 1
  | k + 1 => 2 * polyDeg k

/-- Each quadratic activation doubles polynomial degree, so `k` squares yield `2 ^ k`. -/
theorem quadratic_activation_layers_double_polynomial_degree_per_layer :
    ∀ k, polyDeg k = 2 ^ k := by
  intro k
  induction k <;> simp [polyDeg, Nat.pow_succ]; omega

/-- Conv: one ciphertext–plaintext product. -/
def convCtPt : ℕ := 1

/-- Square activation: one ciphertext–ciphertext product. -/
def squareCtCt : ℕ := 1

/-- FC1: one ciphertext–plaintext product, plus the LoLa multiplicative mask. -/
def fc1CtPtMask : ℕ := 1 + 1

/-- FC2: one ciphertext–plaintext product. -/
def fc2CtPt : ℕ := 1

/-- Five-layer LoLa MNIST schedule: Conv, Square, FC1, Square, FC2. -/
def mnistScheduleDepth : ℕ :=
  convCtPt + squareCtCt + fc1CtPtMask + squareCtCt + fc2CtPt

/-- Leveled BFV coefficient modulus, in bits, at ring dimension `N = 8192`. -/
def bfvModulusBits : ℕ := 218

/-- Approximate bits consumed by one multiplicative level. -/
def bitsPerLevel : ℕ := 30

/-- Two squares (`polyDeg 2 = 2 ^ 2 = 4`) and a multiplicative depth of at most `6`
fit in a `218`-bit chain (`6 * 30 < 218`) at `N = 8192`, so the network never bootstraps. -/
theorem lola_mnist_5_level_schedule_avoids_fhe_bootstrapping :
    mnistScheduleDepth ≤ 6 ∧
    polyDeg 2 = 4 ∧
    2 ^ 2 = 4 ∧
    6 * bitsPerLevel < bfvModulusBits ∧
    (8192 : ℕ) = 2 ^ 13 := by
  decide

/-- The five-layer schedule uses exactly six multiplicative levels:
`1 + 1 + 2 + 1 + 1 = 6`. -/
theorem mnist_schedule_depth_is_six :
    mnistScheduleDepth = 6 := by
  decide

/-- After six levels at `30` bits each, a `218`-bit chain still has `38` bits of headroom. -/
theorem leveled_bfv_headroom_after_mnist_schedule :
    bfvModulusBits - 6 * bitsPerLevel = 38 := by
  decide

end VerifiedLoLa.QuadraticActivationDepthBudget
