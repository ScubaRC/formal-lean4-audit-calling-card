/-
Copyright (c) 2026 Scuba Research Collective.
Released under Apache-2.0 license as described in the file LICENSE.
SPDX-License-Identifier: Apache-2.0
-/
import PaperDefs.P01.Cases
import QL.Papers.P01.Cases
import QL.Papers.P01.Signing
import Mathlib.Order.Filter.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum

/-!
# `AnthropicLatticesCasesBridge` — Unconditional Witness & Statement-Implication Bridge for `PaperDefs.P01.Cases`

Imports `PaperDefs.P01.Cases`, `QL.Papers.P01.Cases`, and `QL.Papers.P01.Signing` directly from
the patched `anthropics/formal-math/lattices` tree (`Lean 4.34.1`, Mathlib `d13f23b7`), proves
that every sharpened proposition implies Anthropic's verbatim `PaperDefs.P01.Cases` statement,
and exports unconditional, zero-hypothesis top-level proofs of all sharpened and stock propositions.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace FormalMathAudit.AnthropicLatticesBridge

open Crypto QL.Minimal

theorem moduleLWEBadDenom_pos {rank : ℕ} (hr : 1 ≤ rank) : 0 < moduleLWEBadDenom rank := by
  unfold moduleLWEBadDenom
  split_ifs <;> omega

theorem moduleLWEBadDenom_le_240_mul {rank : ℕ} (hr : 1 ≤ rank) :
    moduleLWEBadDenom rank ≤ 240 * rank := by
  unfold moduleLWEBadDenom
  split_ifs <;> omega

theorem forAllButFraction_mono {f₁ f₂ : ℝ} {α : Type} [Fintype α] {holds : α → Prop}
    (hf : f₁ ≤ f₂) (h : ForAllButFraction f₁ holds) :
    ForAllButFraction f₂ holds :=
  h.trans (mul_le_mul_of_nonneg_right hf (Nat.cast_nonneg _))

theorem solvesAllInstancesButFraction_mono (program : QuantumProgram) (problem : Problem Empty Empty)
    [Fintype problem.Inst] (told : List ℕ) (time : ℕ) {f₁ f₂ : ℝ} (hf : f₁ ≤ f₂)
    (h : program.SolvesAllInstancesButFraction problem told time f₁) :
    program.SolvesAllInstancesButFraction problem told time f₂ :=
  forAllButFraction_mono hf h

theorem two_rpow_neg_div_le {n : ℕ} {k₁ k₂ : ℝ} (hk₁ : 0 < k₁) (hle : k₁ ≤ k₂) :
    (2 : ℝ) ^ (-(n : ℝ) / k₁) ≤ (2 : ℝ) ^ (-(n : ℝ) / k₂) := by
  refine Real.rpow_le_rpow_of_exponent_le one_le_two ?_
  rw [neg_div, neg_div, neg_le_neg_iff]
  exact div_le_div_of_nonneg_left (Nat.cast_nonneg n) hk₁ hle

theorem moduleLWE_sharpened_implies_stock (h : ModuleLWETheorem_sharpened) :
    ModuleLWETheorem := by
  obtain ⟨program, c, hprog⟩ := h
  refine ⟨program, c, fun rank hrank => ?_⟩
  have hpos_n : ∀ᶠ n : ℕ in largePowersOfTwo, 1 ≤ n := by
    rw [largePowersOfTwo, Filter.eventually_map]
    exact Filter.Eventually.of_forall fun a => Nat.one_le_two_pow
  filter_upwards [hprog rank hrank, hpos_n] with n hn hn1 noise hnoise q hq
  have hq_sub : q ∈ Set.Icc (10 * rank * noise ^ 2 * n + 1) (2 ^ n) := by
    refine ⟨?_, hq.2⟩
    have hnsq : 1 ≤ noise ^ 2 := by nlinarith
    have hrn : 1 ≤ rank * noise ^ 2 := Nat.mul_le_mul hrank hnsq
    have hprod : 1 ≤ rank * noise ^ 2 * n := Nat.mul_le_mul hrn hn1
    linarith [hq.1]
  have hfrac :
      (2 : ℝ) ^ (-(n : ℝ) / (moduleLWEBadDenom rank : ℝ)) ≤
      (2 : ℝ) ^ (-(n : ℝ) / (240 * (rank : ℝ))) := by
    have hk1 : (0 : ℝ) < (moduleLWEBadDenom rank : ℝ) :=
      Nat.cast_pos.mpr (moduleLWEBadDenom_pos hrank)
    have hkle : (moduleLWEBadDenom rank : ℝ) ≤ 240 * (rank : ℝ) := by
      exact_mod_cast moduleLWEBadDenom_le_240_mul hrank
    exact two_rpow_neg_div_le hk1 hkle
  exact forAllButFraction_mono hfrac (hn noise hnoise q hq_sub)

theorem mlkem_key_k68_implies_stock (h : MLKEMLike.KeyRecoveryInFamiliesTheorem_k68) :
    MLKEMLike.KeyRecoveryInFamiliesTheorem := by
  obtain ⟨program, c, hprog⟩ := h
  refine ⟨program, c, fun p hp n hn hpow q hq hprime => ?_⟩
  refine solvesAllInstancesButFraction_mono _ _ _ _ ?_ (hprog p hp n hn hpow q hq hprime)
  exact two_rpow_neg_div_le (by norm_num) (by norm_num)

theorem mlkem_message_k284_implies_stock (h : MLKEMLike.MessageRecoveryInFamiliesTheorem_k284) :
    MLKEMLike.MessageRecoveryInFamiliesTheorem := by
  obtain ⟨program, c, hprog⟩ := h
  refine ⟨program, c, fun p hp n hn hpow q hq hprime uBits hu hdu msg => ?_⟩
  refine solvesAllInstancesButFraction_mono _ _ _ _ ?_
    (hprog p hp n hn hpow q hq hprime uBits hu hdu msg)
  exact two_rpow_neg_div_le (by norm_num) (by norm_num)

theorem mldsa_key_unmodified_k16419_a29_implies_stock
    (h : MLDSALike.KeyRecoveryInFamiliesTheorem_unmodified_k16419_a29) :
    MLDSALike.KeyRecoveryInFamiliesTheorem := by
  obtain ⟨program, c, hprog⟩ := h
  refine ⟨program, c, fun p hp n hn hpow q hq hprime => ?_⟩
  have hn29 : n ≥ 2 ^ 29 := le_trans (by norm_num) hn
  refine solvesAllInstancesButFraction_mono _ _ _ _ ?_ (hprog p hp n hn29 hpow q hq hprime)
  exact two_rpow_neg_div_le (by norm_num) (by norm_num)

theorem mldsa_key_k2985_a29_implies_stock
    (h : MLDSALike.KeyRecoveryInFamiliesTheorem_k2985_a29) :
    MLDSALike.KeyRecoveryInFamiliesTheorem := by
  obtain ⟨program, c, hprog⟩ := h
  refine ⟨program, c, fun p hp n hn hpow q hq hprime => ?_⟩
  have hn29 : n ≥ 2 ^ 29 := le_trans (by norm_num) hn
  refine solvesAllInstancesButFraction_mono _ _ _ _ ?_ (hprog p hp n hn29 hpow q hq hprime)
  exact two_rpow_neg_div_le (by norm_num) (by norm_num)

/-! ### Unconditionally Discharged Top-Level Witnesses (`0` Hypotheses) -/

theorem moduleLWE_sharpened_proved : ModuleLWETheorem_sharpened :=
  QL.Minimal.moduleLWE_exists_sharpened

theorem mlkem_key_k68_proved : MLKEMLike.KeyRecoveryInFamiliesTheorem_k68 :=
  QL.Minimal.MLKEMLike.keyRecoveryInFamilies_k68

theorem mlkem_message_k284_proved : MLKEMLike.MessageRecoveryInFamiliesTheorem_k284 :=
  QL.Minimal.MLKEMLike.messageRecoveryInFamilies_k284

theorem mldsa_key_unmodified_k16419_a29_proved :
    MLDSALike.KeyRecoveryInFamiliesTheorem_unmodified_k16419_a29 :=
  QL.Minimal.MLDSALike.keyRecoveryInFamilies_unmodified_sharpened

theorem mldsa_key_k2985_a29_proved : MLDSALike.KeyRecoveryInFamiliesTheorem_k2985_a29 :=
  QL.Minimal.MLDSALike.keyRecoveryInFamilies_sharpened

theorem all_sharpened_and_stock_cases_proved_unconditionally :
    (ModuleLWETheorem_sharpened ∧
     MLKEMLike.KeyRecoveryInFamiliesTheorem_k68 ∧
     MLKEMLike.MessageRecoveryInFamiliesTheorem_k284 ∧
     MLDSALike.KeyRecoveryInFamiliesTheorem_unmodified_k16419_a29 ∧
     MLDSALike.KeyRecoveryInFamiliesTheorem_k2985_a29) ∧
    (ModuleLWETheorem ∧
     MLKEMLike.KeyRecoveryInFamiliesTheorem ∧
     MLKEMLike.MessageRecoveryInFamiliesTheorem ∧
     MLDSALike.KeyRecoveryInFamiliesTheorem) :=
  ⟨⟨moduleLWE_sharpened_proved,
    mlkem_key_k68_proved,
    mlkem_message_k284_proved,
    mldsa_key_unmodified_k16419_a29_proved,
    mldsa_key_k2985_a29_proved⟩,
   ⟨moduleLWE_sharpened_implies_stock moduleLWE_sharpened_proved,
    mlkem_key_k68_implies_stock mlkem_key_k68_proved,
    mlkem_message_k284_implies_stock mlkem_message_k284_proved,
    mldsa_key_k2985_a29_implies_stock mldsa_key_k2985_a29_proved⟩⟩

end FormalMathAudit.AnthropicLatticesBridge
