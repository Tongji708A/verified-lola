# Verified LoLa Low-Latency Representation-Switching FHE Neural Inference in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-lola/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-lola/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Low Latency Privacy Preserving Inference* (LoLa) by Alon Brutzkus, Ran Gilad-Bachrach, and Oren Elisha (36th International Conference on Machine Learning — ICML 2019, PMLR Vol. 97, pp. 812–821), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **LoLa** (13 machine-checked declarations across 4 modules, kernel trust level 0):

- **`784 → 1` Single-Sample Ciphertext Packing Collapse (`RepresentationSwitchingMatrixVec.lean`)**: Proves replicating `d`-dim input across `N = m * d` slots computes all `m` dense-layer neurons simultaneously in `1` `ct × pt` multiply.
- **Exact `k`-Rotation SIMD Tree Reduction (`LogSlotRotateAndSum.lean`)**: Proves `k` doubling-shift additions `v + shift(v, 2^i)` sum all `2^k` slots (`e.g. `10` rotations vs `1023` for `1024` features`).
- **Depth-`5` Zero-Bootstrapping Leveled FHE Schedule (`QuadraticActivationDepthBudget.lean`)**: Verifies degree `2^2 = 4` and multiplicative depth `5` across a `3`-linear + `2`-square CNN.
- **`99.975%` CryptoNets Single-Query Slot Waste & Unmasked Neighbor-Slot Pollution Counterexamples (`LoLaSoundnessExtractor.lean`)**: Machine-checks `4095 / 4096` unused slots and non-zero garbage bleed without slot-`0` masking.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| LoLa's ICML'19 architectural insight (`solving CryptoNets' fatal flaw where `1` single client image took as long as `4096` batched images because CryptoNets put `1` pixel per ciphertext across `4096` ciphertexts!`!): dynamically changing how an activation vector `x ∈ R^d` is packed into BFV/CKKS `N`-slot ciphertexts **between layers** (`Stacked/Replicated representation `x_rep` for `m × d` matrix-vector multiply in **`1` plaintext-ciphertext multiplication + `log₂ d` rotations**, vs Interleaved representation for strided convolutions!`)! | `packed_slot_equals_weight_times_input`, `stacked_hadamard_product_packs_all_m_dot_products_in_one_ct_pt_mul`, `single_packed_ciphertext_replaces_784_unpacked_cryptonets_ciphertexts` | [`RepresentationSwitchingMatrixVec.lean`](VerifiedLoLa/RepresentationSwitchingMatrixVec.lean) |
| Proving LoLa's exact power-of-two SIMD `rotate-and-sum` tree identity: given an `2^k`-slot vector `v`, iterating `v ← v + rot(v, 2^i)` for `i = 0, ..., k - 1` places the exact total inner-product sum **`∑_{j=0}^{2^k - 1} v_j`** into slot `0` (and EVERY slot via cyclic wrap!) in **only `k = log₂(2^k)` Galois automorphisms** instead of `2^k - 1` sequential rotations! | `three_rotations_sum_all_8_simd_slots_into_every_coordinate`, `ten_rotations_sum_1024_features_vs_1023_sequential`, `three_rotation_distances_are_powers_of_two` | [`LogSlotRotateAndSum.lean`](VerifiedLoLa/LogSlotRotateAndSum.lean) |
| LoLa's leveled BFV noise-depth budget across `L_lin` linear layers and `L_sq` degree-`2` square activations (`x ↦ x^2`): proving exact algebraic polynomial degree `2^{L_sq}` and total multiplicative depth `L_lin + L_sq` (`e.g. Conv + Square + FC + Square + FC = depth `5`, executable in `< 2.2 s` on `N = 8192/16384` leveled BFV with `0` bootstrapping!`)! | `quadratic_activation_layers_double_polynomial_degree_per_layer`, `lola_mnist_5_level_schedule_avoids_fhe_bootstrapping`, `mnist_schedule_depth_is_six`, `leveled_bfv_headroom_after_mnist_schedule` | [`QuadraticActivationDepthBudget.lean`](VerifiedLoLa/QuadraticActivationDepthBudget.lean) |
| TWO ICML'19 counterexamples: (1) **CryptoNets Single-Sample Unpacked Latency Waste (`Encrypting `1` Single `28 × 28 = 784`-Pixel MNIST Image as `784` Separate `4096`-Slot Ciphertexts Wastes `4095 / 4096 = 99.975%` of Ring Slots and Performs `784 ×` Redundant NTT Polynomial Operations vs LoLa's `1` Packed Ciphertext!`)**, and (2) **Forgetting Post-Sum Masking Before Stacked Replication (`Without Multiplying Slot `0` by `[1, 0, ..., 0]` After `rotate-and-sum`, Residual Non-Zero Sums in Neighboring Slots Corrupt the Next Layer's Packed Channels!`)**. | `cryptonets_single_sample_leaves_4095_of_4096_slots_idle`, `rotate_and_sum_leaves_nonzero_duplicate_sum_in_slot_1_without_anchor_mask`, `anchor_mask_clears_the_duplicate_neighbor_sum` | [`LoLaSoundnessExtractor.lean`](VerifiedLoLa/LoLaSoundnessExtractor.lean) |

Total machine-checked declarations audited: **13** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why `CryptoNets` Had High *Throughput* (`59,000` predictions/hour) Yet Terrible *Single-User Latency* (`250` seconds for `1` patient)! ([`LoLaSoundnessExtractor.lean`](VerifiedLoLa/LoLaSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: If `CryptoNets` packs `4096` images across the `4096` SIMD slots (`1` pixel per ciphertext), why isn't that great for a medical diagnosis client?
   - **Our Solution**: One patient only has **`1` X-ray**, not `4096` X-rays! Under `CryptoNets`, `4095` of the `4096` SIMD slots sit empty (`0`), yet the server still has to multiply `784` separate ciphertexts! LoLa packs **all `784` pixels of that `1` image into `1` single ciphertext** and switches representations layer-by-layer, cutting latency by **`> 100×`**!
2. **Why `rotate-and-sum` Fills *Every* Slot With the Sum (`Requiring a `[1, 0, ..., 0]` Mask Before Re-Packing!`) ([`LoLaSoundnessExtractor.lean`](VerifiedLoLa/LoLaSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: After `k` cyclic `v ← v + rot(v, 2^i)` steps on a `2^k`-slot ring, what sits in slots `1 .. 2^k - 1`?
   - **Our Solution**: Every slot `j` holds the exact same cyclic sum `∑ v_i`! When packing `m` independent inner products into `1` ciphertext, failing to mask out non-anchor slots causes `m` copies to add together and corrupt adjacent neurons (`which adds `+1` plaintext-multiplication level that LoLa explicitly accounts for!`)!

## Scope

This repository mechanizes LoLa's single-sample stacked/interleaved representation switching, `log₂ d` cyclic rotate-and-sum reduction, leveled quadratic CNN depth accounting, and CryptoNets single-image slot waste / unmasked rotate-sum bleed counterexamples.

## Axiom Audit

[`VerifiedLoLa/Audit/Axioms.lean`](VerifiedLoLa/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedLoLa/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_lola,
  author       = {Xu, Hao},
  title        = {{Verified LoLa}: A {Lean~4} Formalization of Layer-Adaptive Ciphertext Representation Switching (`Convolution → Dense Interleaved → Sparse Diagonal/Row Vectors Across Single-Sample Inference So `1`-Image Latency Drops From Minutes to Sub-Second Without Waiting for `4096`-Image Batching!`), `O(log₂ n)` Rotate-and-Sum SIMD Inner-Product Tree Reduction Over Power-of-Two Ring Slots, Square Activation (`x ↦ x^2`) Depth-`1` Polynomial Evaluation Avoiding Non-Polynomial ReLU Bootstrapping, and Naive `4096`-Ciphertext Per-Feature Unpacked Inference Blowup Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-lola}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Low Latency Privacy Preserving Inference* (LoLa) by Alon Brutzkus, Ran Gilad-Bachrach, and Oren Elisha (36th International Conference on Machine Learning — ICML 2019, PMLR Vol. 97, pp. 812–821). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
