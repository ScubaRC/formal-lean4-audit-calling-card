import Statements.AbcInequalityRationalsProved
import Statements.ClassGroupsAndFieldsProved
import Statements.MordellPlaneCurvesProved
import Statements.EffectiveRothProved
import Statements.EffectiveSubspaceProved

/-!
# `MitProject11StatementBridge` — Formal Proof That All 5 Tightened `project-11` `R5` Endpoints Imply the Verbatim Unmodified Stock MIT `Statements/*.lean` Theorems

In `p11_r5_carry_pump_tightening.patch`, the five top-level `Statements/*.lean` constants are tightened:
1. `AbcInequalityRationals`: `tower 3 (12 * n + 90)` → `tower 3 (12 * n + 85)`
2. `ClassGroupsAndFields`:
   - `fiveExponentialsConstant`: `tower 5 (2 ^ (7 * (d + 4)^4) * (g + 1)^6)` → `tower 5 (2 ^ (6 * (d + 4)^4 + 12 * (d + 4)^2 + 25) * (g + 1)^6)`
   - `towerConst`: `tower 6 ((g + 2)^27)` → `tower 6 ((g + 2)^25)`
3. `MordellPlaneCurves`: `(15 * δ * [K:ℚ]) ^ (4 * 10^16 * [K:ℚ])` → `(15 * δ * [K:ℚ]) ^ (433 * 10^13 * [K:ℚ])`
4. `EffectiveRoth`: threshold `2 ^ (2^64 * ...)` → `2 ^ (2^56 * ...)`
5. `EffectiveSubspace`: `singleBound` `(16 * (n + R + 1))^(3*n + 70)` → `(16 * (n + R + 1))^(3*n + 63)`

This bridge module states the **verbatim unmodified stock MIT `Statement : Prop`** for all five endpoints
and formally proves in `Lean 4.34.1` (`0` `sorryAx`, standard axioms only) that the patched
`Statements/*Proved` theorems imply every stock MIT theorem.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option maxSynthPendingDepth 3

namespace MitProject11StatementBridge

open NumberField Module
open scoped BigOperators

/-! ## 1. `AbcInequalityRationals`: `tower 3 (12 * n + 85) → tower 3 (12 * n + 90)` -/

def StockAbcStatement : Prop :=
  ∀ n : ℕ,
    AbcInequalityRationals.AbcStatement.NaturalInequalityAt
      (1 / (n + 1))
      (AbcInequalityRationals.AbcStatement.tower 3 (12 * n + 90) : ℕ)

private lemma abc_tower_mono (h : ℕ) {x y : ℕ} (hxy : x ≤ y) :
    AbcInequalityRationals.AbcStatement.tower h x ≤
      AbcInequalityRationals.AbcStatement.tower h y := by
  induction h with
  | zero => exact hxy
  | succ h ih => exact Nat.pow_le_pow_right (by norm_num) ih

theorem abc_patched_implies_stock (h : AbcInequalityRationals.Statement) :
    StockAbcStatement := by
  intro n a b c ha hb hcop habc
  have hpat := h n a b c ha hb hcop habc
  have hK :
      ((AbcInequalityRationals.AbcStatement.tower 3 (12 * n + 85) : ℕ) : ℝ) ≤
      ((AbcInequalityRationals.AbcStatement.tower 3 (12 * n + 90) : ℕ) : ℝ) := by
    exact_mod_cast abc_tower_mono 3 (by omega)
  have hrad_nn :
      (0 : ℝ) ≤
        (AbcInequalityRationals.AbcStatement.naturalRadical (a * b * c) : ℝ) ^
          (1 + (1 / ((n : ℝ) + 1))) :=
    Real.rpow_nonneg (Nat.cast_nonneg _) _
  exact hpat.trans (mul_le_mul_of_nonneg_right hK hrad_nn)

theorem stock_abc_proved : StockAbcStatement :=
  abc_patched_implies_stock w072955.w765667

/-! ## 2. `ClassGroupsAndFields`: `6(d+4)^4 + 12(d+4)^2 + 25 → 7(d+4)^4` and `(g+2)^25 → (g+2)^27` -/

def stockFiveExponentialsConstant (d g : ℕ) : ℕ :=
  ClassGroupsAndFields.AbcStatement.tower 5 (2 ^ (7 * (d + 4) ^ 4) * (g + 1) ^ 6)

def stockCountsFiveExponentials : Prop :=
  ClassGroupsAndFields.Arithmetic.Variants.ExplicitInequalities.Torsion.UnramifiedOutsideWith
      stockFiveExponentialsConstant ∧
    ClassGroupsAndFields.Arithmetic.Variants.ExplicitInequalities.Torsion.DiscriminantMultiplicityWith
      stockFiveExponentialsConstant ∧
    ClassGroupsAndFields.Arithmetic.Variants.ExplicitInequalities.Torsion.NearlyLinearWith
      stockFiveExponentialsConstant ∧
    ClassGroupsAndFields.Arithmetic.Variants.ExplicitInequalities.Torsion.MalleUpperWith
      stockFiveExponentialsConstant ∧
    ClassGroupsAndFields.Arithmetic.Variants.ExplicitInequalities.Torsion.ClassGroupTorsionWith
      (fun d l g => stockFiveExponentialsConstant ((d + 1) * l) g)

def stockTowerConst (g : ℕ) : ℕ :=
  ClassGroupsAndFields.AbcStatement.tower 6 ((g + 2) ^ 27)

def stockCountsSixExponentials : Prop :=
  ClassGroupsAndFields.ExplicitBounds.CountingFieldsBounds.AllCountsWith stockTowerConst

def StockClassGroupsStatement : Prop :=
  stockCountsFiveExponentials ∧ stockCountsSixExponentials

private lemma cg_tower_mono (h : ℕ) {x y : ℕ} (hxy : x ≤ y) :
    ClassGroupsAndFields.AbcStatement.tower h x ≤
      ClassGroupsAndFields.AbcStatement.tower h y := by
  induction h with
  | zero => exact hxy
  | succ h ih => exact Nat.pow_le_pow_right (by norm_num) ih

private lemma five_exp_const_le (d g : ℕ) :
    ClassGroupsAndFields.ExplicitBounds.CountingFieldsBounds.TowerConstants.fiveExponentialsConstant d g ≤
      stockFiveExponentialsConstant d g := by
  unfold ClassGroupsAndFields.ExplicitBounds.CountingFieldsBounds.TowerConstants.fiveExponentialsConstant
    stockFiveExponentialsConstant
  refine cg_tower_mono 5 (Nat.mul_le_mul_right ((g + 1) ^ 6) (Nat.pow_le_pow_right (by norm_num) ?_))
  have h4 : 4 ≤ d + 4 := Nat.le_add_left 4 d
  have h16 : 16 ≤ (d + 4) ^ 2 := by nlinarith
  have hsq : (d + 4) ^ 4 = (d + 4) ^ 2 * (d + 4) ^ 2 := by ring
  nlinarith

private lemma six_exp_const_le (g : ℕ) :
    ClassGroupsAndFields.ExplicitBounds.CountingFieldsBounds.TowerConstants.towerConst g ≤
      stockTowerConst g := by
  unfold ClassGroupsAndFields.ExplicitBounds.CountingFieldsBounds.TowerConstants.towerConst
    stockTowerConst
  exact cg_tower_mono 6 (Nat.pow_le_pow_right (by omega) (by norm_num))

private lemma atMost_mono {S : Set ClassGroupsAndFields.CountingFields.Subfields} {x y : ℝ}
    (hx : ClassGroupsAndFields.CountingFields.AtMost S x) (hxy : x ≤ y) :
    ClassGroupsAndFields.CountingFields.AtMost S y :=
  ⟨hx.1, hx.2.trans hxy⟩

theorem classGroups_patched_implies_stock (h : ClassGroupsAndFields.Statement) :
    StockClassGroupsStatement := by
  obtain ⟨⟨h5_1, h5_2, h5_3, h5_4, h5_5⟩, ⟨h6_1, h6_2, h6_3, h6_4, h6_5⟩⟩ := h
  refine ⟨⟨?_, ?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_, ?_⟩⟩
  · intro d g m hm
    refine atMost_mono (h5_1 d g m hm) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast five_exp_const_le d g)
      (Real.rpow_nonneg (Nat.cast_nonneg m) _)
  · intro d g D hD
    refine atMost_mono (h5_2 d g D hD) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast five_exp_const_le d g)
      (Real.rpow_nonneg (Nat.cast_nonneg D) _)
  · intro d g X hX
    refine atMost_mono (h5_3 d g X hX) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast five_exp_const_le d g)
      (Real.rpow_nonneg (by linarith) _)
  · intro d a g ha X hX
    refine atMost_mono (h5_4 d a g ha X hX) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast five_exp_const_le d g)
      (Real.rpow_nonneg (by linarith) _)
  · intro d l g hl K _ _ hfin
    refine (h5_5 d l g hl K hfin).trans ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast five_exp_const_le ((d + 1) * l) g)
      (Real.rpow_nonneg (abs_nonneg _) _)
  · intro g d hdg m hm
    refine atMost_mono (h6_1 g d hdg m hm) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast six_exp_const_le g)
      (Real.rpow_nonneg (Nat.cast_nonneg m) _)
  · intro g d hdg D hD
    refine atMost_mono (h6_2 g d hdg D hD) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast six_exp_const_le g)
      (Real.rpow_nonneg (Nat.cast_nonneg D) _)
  · intro g d hdg X hX
    refine atMost_mono (h6_3 g d hdg X hX) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast six_exp_const_le g)
      (Real.rpow_nonneg (by linarith) _)
  · intro g d a hdg ha X hX
    refine atMost_mono (h6_4 g d a hdg ha X hX) ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast six_exp_const_le g)
      (Real.rpow_nonneg (by linarith) _)
  · intro g l hl hlg K _ _ hfin
    refine (h6_5 g l hl hlg K hfin).trans ?_
    exact mul_le_mul_of_nonneg_right (by exact_mod_cast six_exp_const_le g)
      (Real.rpow_nonneg (abs_nonneg _) _)

theorem stock_classGroups_proved : StockClassGroupsStatement :=
  classGroups_patched_implies_stock w193900.w765667

/-! ## 3. `MordellPlaneCurves`: `433 * 10^13 * [K:ℚ] → 4 * 10^16 * [K:ℚ]` -/

def StockMordellStatement : Prop :=
  ∀ (δ : ℕ) (K : Type) [Field K] [NumberField K]
    (i : K →+* MordellPlaneCurves.Arithmetic.PlaneModel.AlgebraicNumbers)
    (G : MvPolynomial (Fin 2) K) (η : ℝ) (_hδ : G.totalDegree ≤ δ)
    (_hG : MordellPlaneCurves.Arithmetic.PlaneModel.HasLargeHeight (MvPolynomial.map i G))
    (_hη : ∀ m, MordellPlaneCurves.AbcStatement.absoluteLogHeight (G.coeff m) ≤ η)
    (x y : K) (_heval : MvPolynomial.eval ![x, y] G = 0),
    max (MordellPlaneCurves.AbcStatement.absoluteLogHeight x)
        (MordellPlaneCurves.AbcStatement.absoluteLogHeight y) ≤
      (15 * δ * finrank ℚ K : ℝ) ^ (2 * 10 ^ 9 * finrank ℚ K) *
        (1 + η + Real.log |(discr K : ℝ)|) +
      (15 * δ * finrank ℚ K : ℝ) ^ (4 * 10 ^ 16 * finrank ℚ K)

theorem mordell_patched_implies_stock (h : MordellPlaneCurves.Statement) :
    StockMordellStatement := by
  intro δ K _ _ i G η hδ hG hη x y heval
  have hpat := h δ K i G η hδ hG hη x y heval
  have hd_pos : 0 < finrank ℚ K := finrank_pos
  have hpow_le :
      (15 * δ * finrank ℚ K : ℝ) ^ (433 * 10 ^ 13 * finrank ℚ K) ≤
      (15 * δ * finrank ℚ K : ℝ) ^ (4 * 10 ^ 16 * finrank ℚ K) := by
    rcases Nat.eq_zero_or_pos δ with rfl | hδ_pos
    · have h0 : (15 * (0 : ℕ) * finrank ℚ K : ℝ) = 0 := by simp
      rw [h0, zero_pow (by positivity), zero_pow (by positivity)]
    · have hbase1 : (1 : ℝ) ≤ (15 * δ * finrank ℚ K : ℝ) := by
        have hnat : 1 ≤ 15 * δ * finrank ℚ K := by nlinarith
        exact_mod_cast hnat
      have hexp : 433 * 10 ^ 13 * finrank ℚ K ≤ 4 * 10 ^ 16 * finrank ℚ K :=
        Nat.mul_le_mul_right _ (by norm_num)
      exact pow_le_pow_right₀ hbase1 hexp
  linarith

theorem stock_mordell_proved : StockMordellStatement :=
  mordell_patched_implies_stock w363960.w765667

/-! ## 4. `EffectiveRoth`: `2^56 → 2^64` Threshold Relaxation -/

def stockRothExplicitThreshold (e n : ℕ) : ℕ :=
  2 ^ (2 ^ 64 * (n + 1) ^ 6 * (Nat.log 2 (e * (n + 1)) + 2) ^ 5)

def StockEffectiveRothStatement : Prop :=
  ∀ (n : ℕ) (f : Polynomial ℤ) (_hf : 2 ≤ f.natDegree)
    (_hirr : Irreducible (f.map (Int.castRingHom ℚ))) (α : ℝ) (_hα : Polynomial.aeval α f = 0)
    (x y : ℤ) (_hy : 0 < y)
    (_hC : stockRothExplicitThreshold f.natDegree n *
        (1 + Real.log (∑ i ∈ f.support, |(f.coeff i : ℝ)|)) ≤ Real.log y),
    (y : ℝ) ^ (-2 - 1 / ((n : ℝ) + 1)) < |α - x / y|

theorem effectiveRoth_patched_implies_stock (h : EffectiveRoth.Statement) :
    StockEffectiveRothStatement := by
  intro n f hf hirr α hα x y hy hC
  refine h n f hf hirr α hα x y hy (le_trans ?_ hC)
  have hthr :
      EffectiveRoth.ExplicitBounds.RothTheorem.rothExplicitThreshold f.natDegree n ≤
      stockRothExplicitThreshold f.natDegree n := by
    unfold EffectiveRoth.ExplicitBounds.RothTheorem.rothExplicitThreshold stockRothExplicitThreshold
    refine Nat.pow_le_pow_right (by norm_num) ?_
    exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (by norm_num))
  have hfac_nn : (0 : ℝ) ≤ 1 + Real.log (∑ i ∈ f.support, |(f.coeff i : ℝ)|) := by
    have hcast : (∑ i ∈ f.support, |(f.coeff i : ℝ)|) =
        ((∑ i ∈ f.support, |f.coeff i| : ℤ) : ℝ) := by
      push_cast; rfl
    rw [hcast]
    exact add_nonneg zero_le_one (Real.log_intCast_nonneg _)
  exact mul_le_mul_of_nonneg_right (by exact_mod_cast hthr) hfac_nn

theorem stock_effectiveRoth_proved : StockEffectiveRothStatement :=
  effectiveRoth_patched_implies_stock w310549.w765667

/-! ## 5. `EffectiveSubspace`: `3 * n + 63 → 3 * n + 70` SingleBound Relaxation -/

def stockSingleBound (n R d t : ℕ) : ℕ :=
  2 ^ ((16 * (n + R + 1)) ^ (3 * n + 70) *
    ((d + 1) ^ 7 * (t + 1) ^ 6 * (Nat.log 2 ((d + 1) * (t + 1)) + 1) ^ 7))

def StockEffectiveSubspaceStatement : Prop :=
  ∀ (r R n : ℕ) (K : Type) [Field K] [NumberField K]
    (L : Fin R → Fin r → K) (T : Finset (FinitePlace K))
    (fI : InfinitePlace K → Fin r → Fin R)
    (fF : FinitePlace K → Fin r → Fin R) (_hr : 2 ≤ r)
    (_hF : EffectiveSubspace.Arithmetic.Roth.Subspace.Frames L T fI fF)
    (x : Fin r → K) (_hx : x ≠ 0)
    (_hle : EffectiveSubspace.Arithmetic.Roth.Subspace.leftHandSide L T fI fF x ≤
      Real.exp (-(r + 1 / ((n : ℝ) + 1)) * finrank ℚ K *
        EffectiveSubspace.Arithmetic.Roth.Subspace.affineHeight x))
    (_hlt : stockSingleBound r R (finrank ℚ K) n *
      (1 + EffectiveSubspace.Arithmetic.Roth.Subspace.listHeight L +
        Real.log |(discr K : ℝ)| +
        ∑ v ∈ T, Real.log (Ideal.absNorm v.maximalIdeal.asIdeal)) <
      EffectiveSubspace.Arithmetic.Roth.Subspace.affineHeight x),
    ∃ y : Fin r → K, y ≠ 0 ∧ y ⬝ᵥ x = 0 ∧
      EffectiveSubspace.Arithmetic.Roth.Subspace.affineHeight y ≤
        4 ^ r * (r + 1) ^ 2 * (1 + EffectiveSubspace.Arithmetic.Roth.Subspace.listHeight L)

theorem effectiveSubspace_patched_implies_stock (h : EffectiveSubspace.Statement) :
    StockEffectiveSubspaceStatement := by
  intro r R n K _ _ L T fI fF hr hF x hx hle hlt
  refine h r R n K L T fI fF hr hF x hx hle (lt_of_le_of_lt ?_ hlt)
  have hsb :
      EffectiveSubspace.Arithmetic.Roth.Subspace.singleBound r R (finrank ℚ K) n ≤
      stockSingleBound r R (finrank ℚ K) n := by
    unfold EffectiveSubspace.Arithmetic.Roth.Subspace.singleBound stockSingleBound
    refine Nat.pow_le_pow_right (by norm_num) ?_
    refine Nat.mul_le_mul_right _ ?_
    exact Nat.pow_le_pow_right (by omega) (by omega)
  have h164 := (w403962.w560503.w164605.2.2.2.2.2.2.1 K r R L T)
  have hdiscr_nn : 0 ≤ Real.log |(discr K : ℝ)| := h164.1
  have hlist_eq :
      EffectiveSubspace.Arithmetic.Roth.Subspace.listHeight L =
      _root_.w439130.v447140.v804606.w224273 L := by
    exact congrFun (congrArg (fun f => @f K _ _ r R) w546447.w685450.2.2.2.2.2.1) L
  have hlist_nn : 0 ≤ EffectiveSubspace.Arithmetic.Roth.Subspace.listHeight L := by
    rw [hlist_eq]; exact h164.2.2.1
  have hsum_nn : 0 ≤ ∑ v ∈ T, Real.log (Ideal.absNorm v.maximalIdeal.asIdeal) := by
    refine Finset.sum_nonneg fun v _ => Real.log_nonneg ?_
    have hne : Ideal.absNorm v.maximalIdeal.asIdeal ≠ 0 :=
      Ideal.absNorm_eq_zero_iff.not.2 v.maximalIdeal.ne_bot
    exact_mod_cast Nat.one_le_iff_ne_zero.mpr hne
  have hfac_nn :
      0 ≤ 1 + EffectiveSubspace.Arithmetic.Roth.Subspace.listHeight L +
        Real.log |(discr K : ℝ)| +
        ∑ v ∈ T, Real.log (Ideal.absNorm v.maximalIdeal.asIdeal) := by
    linarith
  exact mul_le_mul_of_nonneg_right (by exact_mod_cast hsb) hfac_nn

theorem stock_effectiveSubspace_proved : StockEffectiveSubspaceStatement :=
  effectiveSubspace_patched_implies_stock w546447.w765667

/-- Master conjunction certifying all 5 unmodified stock MIT `project-11` statements from the
tightened `p11_r5_carry_pump_tightening.patch` endpoints. -/
theorem all_five_stock_project11_statements_proved :
    StockAbcStatement ∧
      StockClassGroupsStatement ∧
      StockMordellStatement ∧
      StockEffectiveRothStatement ∧
      StockEffectiveSubspaceStatement :=
  ⟨stock_abc_proved, stock_classGroups_proved, stock_mordell_proved,
    stock_effectiveRoth_proved, stock_effectiveSubspace_proved⟩

end MitProject11StatementBridge
