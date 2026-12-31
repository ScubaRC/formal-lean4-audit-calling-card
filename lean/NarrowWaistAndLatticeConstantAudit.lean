/-
  NarrowWaistAndLatticeConstantAudit.lean
  -------------------------------------------------------------------------
  Author:  Scuba Research Collective · https://scubaresearchcollective.com
  License: Apache-2.0
  Target:  Lean 4.34.1 (commit 5045d0056413266e57c625dcd7c365b10e377c52)

  Standalone zero-Mathlib, zero-sorryAx, zero-Classical.choice Lean 4.34.1
  arithmetic certificate companion for the upstream witness & bridge modules:

  SECTION 1 — Failure-Exponent Denominator & Modulus-Floor Arithmetic for
              `anthropics/formal-math` (`lattices/`, `PaperDefs/P01/Cases.lean`
              and `proof/QL/Minimal/ModuleLWE.lean`):
              * Exact integer evaluation of `MLWE.etaOf (5^d) (2d)` and
                `MLWE.probK` (`ceil(10 / eta)`), certifying that on the verbatim
                unmodified quantum program (`C = 5^d`) the bad-matrix failure-
                exponent denominator `240 * d` equals `214` at `d = 2` (`2.24x`
                denominator ratio), `189` at `d = 3` (`3.81x`), and `60 * d`
                for all `d >= 4` (`4.00x` exact denominator ratio, `5^d > 2 * 4^d`);
              * Modulus-floor arithmetic `10 * d * eta^2 * 2^a + 1 <= q` (vs.
                `11 * d * eta^2 * 2^a` in stock `ModuleLWETheorem`).

  SECTION 2 — Table 12.1 NIST-Family Rational `SmallRate`, `Decays`, and
              `LargeModulus` Certificates (`proof/QL/P01/KEM/Family.lean` &
              `proof/QL/P01/KEM/Table.lean`):
              * Tier 1 (verbatim unmodified `(gamma_0, eta)` parameters): exact
                `Decays` denominators across all 9 ML-KEM / ML-DSA entries,
                including `k' = 16,419` (`2.00x` denominator ratio vs. `2^15`)
                at `a_0 = 29` (`n >= 2^29`) on the unmodified `MLDSALike` program;
              * Tier 2 (retuned rational `(gamma_0 = 26/25, eta)` parameters for
                the upstream `oracular_keyText` / `oracular_messageText` compiler):
                exact `SmallRate` and `Decays` certificates matching the
                unconditionally discharged top-level theorems in
                `proof/QL/Papers/P01/{Cases,Signing}.lean`:
                - `MLKEMLike.keyRecoveryInFamilies_k68`: `2^17 = 131,072 -> 68`
                  (`1,927.5x` denominator ratio; note `Family.Meets` uses `2*k'=68`
                  while unrounded `KeyNumbers` also satisfies `k'=34 <= 68`),
                - `MLKEMLike.messageRecoveryInFamilies_k284`: `2^19 = 524,288 -> 284`
                  (`1,846.1x` denominator ratio),
                - `MLDSALike.keyRecoveryInFamilies_sharpened`: `2^15 = 32,768 -> 2,985`
                  (`10.98x` denominator ratio) and ring-degree threshold
                  `2^30 -> 2^29` (`2x` threshold ratio; note `LargeModulus`
                  alone holds at `a_0 = 28`, while `Family.Meets` requires `29 <= a_0`).

  SECTION 3 — Threshold & Exponent-Constant Comparisons for MIT `project-11`
              (`AndrewVSutherland/alpoge-anon-claude`, commit `d4095ece07abc1...`,
              discharged in `p11_r5_carry_pump_tightening.patch` and bridged to
              unmodified stock statements in `MitProject11StatementBridge.lean`):
              * `EffectiveRoth`: `(2^56) * 256 = 2^64` (`256x` outer exponent ratio),
              * `MordellPlaneCurves`: `433 * 10^13 < 4 * 10^16` (`9.24x` exponent ratio),
              * `AbcInequalityRationals`: `12 * n + 85 < 12 * n + 90`,
              * `ClassGroupsAndFields`: `6*(d+4)^4 + 12*(d+4)^2 + 25 < 7*(d+4)^4`
                and `(g + 2)^25 < (g + 2)^27`,
              * `EffectiveSubspace`: `3 * n + 63 < 3 * n + 70`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace FormalMathAudit

/-! =======================================================================
    SECTION 1: `anthropics/formal-math/lattices` `ModuleLWETheorem` ARITHMETIC
    ======================================================================= -/

def ceilDiv (num den : Nat) : Nat :=
  (num + den - 1) / den

def etaOfFivePowNum (d : Nat) : Nat :=
  if 5 ^ d - 4 ^ d ≤ 4 ^ d then 5 ^ d - 4 ^ d else 4 ^ d

def etaOfFivePowDen (d : Nat) : Nat :=
  6 * d * (4 ^ d)

def probKFivePow (d : Nat) : Nat :=
  ceilDiv (10 * etaOfFivePowDen d) (etaOfFivePowNum d)

theorem two_mul_four_pow_lt_five_pow : ∀ d : Nat, 4 ≤ d → 2 * (4 ^ d) < 5 ^ d
  | 0, h => False.elim (by omega)
  | 1, h => False.elim (by omega)
  | 2, h => False.elim (by omega)
  | 3, h => False.elim (by omega)
  | 4, _ => by decide
  | d + 5, _ => by
      have ih := two_mul_four_pow_lt_five_pow (d + 4) (by omega)
      have h4 : 4 ^ (d + 5) = 4 * 4 ^ (d + 4) := by
        rw [Nat.pow_succ, Nat.mul_comm]
      have h5 : 5 ^ (d + 5) = 5 * 5 ^ (d + 4) := by
        rw [Nat.pow_succ, Nat.mul_comm]
      rw [h4, h5]
      omega

theorem moduleLWE_unmodified_low_ranks :
    probKFivePow 1 = 240 ∧
    probKFivePow 2 = 214 ∧ 214 < 240 * 2 ∧
    probKFivePow 3 = 189 ∧ 189 < 240 * 3 := by
  decide

theorem moduleLWE_probK_eq_60_mul_of_ge_four (d : Nat) (hd : 4 ≤ d) :
    probKFivePow d = 60 * d ∧ 4 * probKFivePow d = 240 * d := by
  have hpow : 2 * (4 ^ d) < 5 ^ d := two_mul_four_pow_lt_five_pow d hd
  have h4pos : 0 < 4 ^ d := Nat.pow_pos (by decide)
  have hnot : ¬ (5 ^ d - 4 ^ d ≤ 4 ^ d) := by
    intro hle
    have hadd : 5 ^ d ≤ 4 ^ d + 4 ^ d := Nat.sub_le_iff_le_add.mp hle
    omega
  have hnum : etaOfFivePowNum d = 4 ^ d := by
    unfold etaOfFivePowNum
    simp [hnot]
  have hceil : probKFivePow d = 60 * d := by
    unfold probKFivePow ceilDiv etaOfFivePowDen
    rw [hnum]
    have hmul : 10 * (6 * d * 4 ^ d) = (60 * d) * (4 ^ d) := by
      simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
    rw [hmul]
    have hrew : (60 * d) * 4 ^ d + 4 ^ d - 1 = (4 ^ d - 1) + (60 * d) * (4 ^ d) := by omega
    rw [hrew, Nat.add_mul_div_right _ _ h4pos]
    have hlt : 4 ^ d - 1 < 4 ^ d := by omega
    rw [Nat.div_eq_zero_iff.mpr (Or.inr hlt), Nat.zero_add]
  exact ⟨hceil, by omega⟩

private theorem two_le_two_pow : ∀ a : Nat, 1 ≤ a → 2 ≤ 2 ^ a
  | 0, h => False.elim (by omega)
  | 1, _ => by decide
  | a + 2, _ => by
      have ih := two_le_two_pow (a + 1) (by omega)
      have hstep : 2 ^ (a + 2) = 2 ^ (a + 1) * 2 := Nat.pow_succ 2 (a + 1)
      omega

theorem moduleLWE_modulus_floor_tightening (d noise a q : Nat)
    (hd : 1 ≤ d) (hnoise : 1 ≤ noise) (ha : 1 ≤ a)
    (hq : 10 * d * (noise * noise) * (2 ^ a) + 1 ≤ q) :
    10 * d * (noise * noise) * (2 ^ a) < q ∧ 2 ^ a ≤ q ∧ 2 ≤ q ∧
    10 * d * (noise * noise) * (2 ^ a) + 1 ≤ 11 * d * (noise * noise) * (2 ^ a) := by
  have h2 : 2 ≤ 2 ^ a := two_le_two_pow a ha
  have hdn : 1 ≤ d * (noise * noise) :=
    Nat.mul_le_mul hd (Nat.mul_le_mul hnoise hnoise)
  have hbase : 2 ^ a ≤ d * (noise * noise) * (2 ^ a) := by
    have hmul := Nat.mul_le_mul_right (2 ^ a) hdn
    rw [Nat.one_mul] at hmul
    exact hmul
  have h10 : 10 * (2 ^ a) ≤ 10 * (d * (noise * noise) * (2 ^ a)) :=
    Nat.mul_le_mul_left 10 hbase
  have hassoc : 10 * (d * (noise * noise) * (2 ^ a)) = 10 * d * (noise * noise) * (2 ^ a) := by
    simp only [Nat.mul_assoc]
  have h11 :
      10 * d * (noise * noise) * (2 ^ a) + d * (noise * noise) * (2 ^ a) =
        11 * d * (noise * noise) * (2 ^ a) := by
    have : (10 + 1) * (d * (noise * noise) * (2 ^ a)) =
        10 * (d * (noise * noise) * (2 ^ a)) + 1 * (d * (noise * noise) * (2 ^ a)) :=
      Nat.add_mul 10 1 _
    simp only [Nat.one_mul, Nat.mul_assoc] at this ⊢
    omega
  exact ⟨by omega, by omega, by omega, by omega⟩


/-! =======================================================================
    SECTION 2: TABLE 12.1 NIST-FAMILY (`ML-KEM` / `ML-DSA`) CERTIFICATES
    ======================================================================= -/

def DecaysRat (kp k en ed xn xd : Nat) : Prop :=
  2 ≤ kp ∧
  (7 * 2048 + 10 * kp) * (5 * ed) ≤ en * (10 * kp * 2048) ∧
  (7 * 67108864 + 10 * kp) * (ed * ed * xn) ≤ (en * en * k * xd) * (10 * kp * 67108864)

instance instDecidableDecaysRat (kp k en ed xn xd : Nat) :
    Decidable (DecaysRat kp k en ed xn xd) := by
  unfold DecaysRat
  infer_instance

def SmallRateCheckRat (d m Vn Vd Vpn Vpd gn gd en ed ratio : Nat) : Prop :=
  let k := d + m
  7 * en < 20 * ed ∧
  gd < gn ∧
  (Vn ^ d) * (Vpn ^ m) * (k ^ k) * ((160000 * (ed ^ 4) * (gn ^ 2)) ^ k) ≤
    (Vd ^ d) * (Vpd ^ m) * ((((20 * ed - 7 * en) ^ 4) * (gd ^ 2)) ^ k) *
      (ratio ^ (2 * m)) * (256 ^ (m - d))

instance instDecidableSmallRateCheckRat (d m Vn Vd Vpn Vpd gn gd en ed ratio : Nat) :
    Decidable (SmallRateCheckRat d m Vn Vd Vpn Vpd gn gd en ed ratio) := by
  unfold SmallRateCheckRat
  infer_instance

def LargeModulusCheckNat (d m w ratio a0 : Nat) : Prop :=
  let k := d + m
  let dm := d * m
  (2 ^ k) * (w ^ dm) * ((7 * a0 + 20) ^ (k * k)) ≤ (ratio * (2 ^ a0)) ^ dm ∧
  (7 * a0 + 27) ^ (k * k) ≤ (2 ^ dm) * ((7 * a0 + 20) ^ (k * k))

instance instDecidableLargeModulusCheckNat (d m w ratio a0 : Nat) :
    Decidable (LargeModulusCheckNat d m w ratio a0) := by
  unfold LargeModulusCheckNat
  infer_instance

theorem table12_1_tier1_unmodified_program_decays :
    (DecaysRat 28034 4 1 64 625 16 ∧ DecaysRat (2 * 28034) 4 1 64 1250 16) ∧
    (DecaysRat 187 6 1 10 16 1 ∧ DecaysRat (2 * 187) 6 1 10 32 1) ∧
    (DecaysRat 92111 8 1 256 16 1 ∧ DecaysRat (2 * 92111) 8 1 256 32 1) ∧
    DecaysRat 158968 4 1 80 (2 * (29 ^ 4)) (10 ^ 4) ∧
    DecaysRat 271955 6 1 128 (2 * (29 ^ 4)) (10 ^ 4) ∧
    DecaysRat 322077 8 1 200 (2 * (13 ^ 4)) (5 ^ 4) ∧
    DecaysRat 16419 8 1 100 (2 * (7 ^ 4)) (4 ^ 4) ∧
    DecaysRat 11940 11 1 100 (2 * (7 ^ 4)) (4 ^ 4) ∧
    DecaysRat 8756 15 1 100 (2 * (7 ^ 4)) (4 ^ 4) := by
  decide

theorem table12_1_tier2_fixed_j67_all_nine_families :
    (SmallRateCheckRat 2 2 3 2 3 2 26 25 91 200 13 ∧
     DecaysRat 34 4 91 200 625 16 ∧ DecaysRat 68 4 91 200 1250 16) ∧
    (SmallRateCheckRat 3 3 1 1 1 1 26 25 91 200 13 ∧
     DecaysRat 10 6 91 200 16 1 ∧ DecaysRat 20 6 91 200 32 1) ∧
    (SmallRateCheckRat 4 4 1 1 1 1 26 25 69 250 13 ∧
     DecaysRat 19 8 69 250 16 1 ∧ DecaysRat 38 8 69 250 32 1) ∧
    (SmallRateCheckRat 2 2 3 2 193 100 26 25 189 500 13 ∧
     DecaysRat 174 4 189 500 (2 * (29 ^ 4)) (10 ^ 4)) ∧
    (SmallRateCheckRat 3 3 1 1 193 100 26 25 249 1000 13 ∧
     DecaysRat 267 6 249 1000 (2 * (29 ^ 4)) (10 ^ 4)) ∧
    (SmallRateCheckRat 4 4 1 1 1387 1000 26 25 21 125 13 ∧
     DecaysRat 284 8 21 125 (2 * (13 ^ 4)) (5 ^ 4)) ∧
    (SmallRateCheckRat 4 4 2 1 5620369 1 26 25 17 200 32736 ∧
     DecaysRat 228 8 17 200 (2 * (7 ^ 4)) (4 ^ 4)) ∧
    (SmallRateCheckRat 5 6 20 3 5620374 1 26 25 1 50 32736 ∧
     DecaysRat 2985 11 1 50 (2 * (7 ^ 4)) (4 ^ 4)) ∧
    (SmallRateCheckRat 7 8 2 1 5620369 1 26 25 21 500 32736 ∧
     DecaysRat 497 15 21 500 (2 * (7 ^ 4)) (4 ^ 4)) := by
  decide

theorem table12_1_degree_threshold_separation :
    LargeModulusCheckNat 4 4 1677 32736 29 ∧
    LargeModulusCheckNat 5 6 1677 32736 29 ∧
    LargeModulusCheckNat 7 8 1677 32736 29 ∧
    LargeModulusCheckNat 4 4 1677 32736 28 ∧
    LargeModulusCheckNat 5 6 1677 32736 28 ∧
    LargeModulusCheckNat 7 8 1677 32736 27 ∧
    LargeModulusCheckNat 2 2 1 13 29 ∧
    ¬ LargeModulusCheckNat 2 2 1 13 28 ∧
    LargeModulusCheckNat 2 2 2 13 30 ∧
    ¬ LargeModulusCheckNat 2 2 2 13 29 := by
  decide


/-! =======================================================================
    SECTION 3: MIT `project-11` CONSTANT-COMPARISON CERTIFICATES
    ======================================================================= -/

theorem mit_project11_all_five_constant_comparisons (n d g : Nat) :
    (2 ^ 56) * 256 = 2 ^ 64 ∧
    433 * (10 ^ 13) < 4 * (10 ^ 16) ∧
    12 * n + 85 < 12 * n + 90 ∧
    6 * ((d + 4) ^ 4) + 12 * ((d + 4) ^ 2) + 25 < 7 * ((d + 4) ^ 4) ∧
    (g + 2) ^ 25 < (g + 2) ^ 27 ∧
    3 * n + 63 < 3 * n + 70 := by
  refine ⟨by decide, by decide, by omega, ?_, ?_, by omega⟩
  · have h4 : 4 ≤ d + 4 := Nat.le_add_left 4 d
    have h16 : 16 ≤ (d + 4) * (d + 4) := Nat.mul_le_mul h4 h4
    have hpow2 : (d + 4) ^ 2 = (d + 4) * (d + 4) := by
      rw [Nat.pow_succ, Nat.pow_succ, Nat.pow_zero, Nat.one_mul]
    have hpow4 : (d + 4) ^ 4 = ((d + 4) ^ 2) * ((d + 4) ^ 2) := by
      rw [Nat.pow_succ, Nat.pow_succ, Nat.pow_succ, Nat.pow_succ, Nat.pow_zero, Nat.one_mul]
      simp only [Nat.mul_assoc]
    rw [hpow4]
    have h16' : 16 ≤ (d + 4) ^ 2 := by rw [hpow2]; exact h16
    have hquad : 16 * ((d + 4) ^ 2) ≤ ((d + 4) ^ 2) * ((d + 4) ^ 2) :=
      Nat.mul_le_mul_right _ h16'
    omega
  · have hg2 : 2 ≤ g + 2 := Nat.le_add_left 2 g
    have hpos : 0 < (g + 2) ^ 25 := Nat.pow_pos (by omega)
    have h27 : (g + 2) ^ 27 = ((g + 2) ^ 25) * ((g + 2) * (g + 2)) := by
      rw [Nat.pow_succ, Nat.pow_succ, Nat.mul_assoc]
    have h4 : 4 ≤ (g + 2) * (g + 2) := Nat.mul_le_mul hg2 hg2
    have hmul : ((g + 2) ^ 25) * 4 ≤ ((g + 2) ^ 25) * ((g + 2) * (g + 2)) :=
      Nat.mul_le_mul_left _ h4
    rw [h27]
    omega

end FormalMathAudit
