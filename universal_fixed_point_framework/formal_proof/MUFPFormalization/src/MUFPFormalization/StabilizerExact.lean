/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §142 轴点稳定子的精确基数、第二轴与 Mathlib 轨道-稳定子对接

## 内容

1. `unitOfInt`：`ℤˣ → Kˣ` 的标准嵌入；`stabAxisEquiv : stab ((b,0)) ≃ ℤˣ`（`g ↦ g.2`）；
   ★★★★ `stab_axis_card_eq_two : |stab ((b,0))| = 2`——**无条件**（不要求 `(−1:K) ≠ 1`）。
2. 第二轴点 `(0, c)`：`orbit_second_axis_eq`（轨道 = 第一坐标为 0、第二坐标非零的点集）、
   `secondAxisSet_eq_image`、`orbit_second_axis_card = |Kˣ|`；
   `stab_second_axis_iff`（成员资格恰 `z = 1`）、`stabSecondAxisEquiv`、`stab_second_axis_card = 2`。
3. 轴点分支的轨道-稳定子等式 `orbit_stabilizer_axis`。
4. Mathlib 轨道-稳定子定理的实例化 `mathlib_orbit_stabilizer`，以及用它反读
   `Fintype.card (orbit)` 的 `mathlib_orbit_card_generic`（与 §140 的 `ncard` 结果逐项一致）。
5. 四型 × 两特征总表 `stabilizer_orbit_table`／`stabilizer_orbit_table_char_two` 与判决。

## 判决

1. **轴点稳定子恰为 2，且与特征无关**——§140 只给 `≤ 2`（`g ↦ g.2` 单射入 `ℤˣ`），本批补出下界
   并把两边做成等价：`z` 被 `ε` 的 `K`-像唯一决定，故反向只需 `cast ε ≠ 0`，而它对 `ε = ±1` 恒成立。
   特征 2 下 `stab` 的两点是 `(1,1)` 与 `(1,−1)`（`ε` 仍区分它们），奇特征下是 `(1,1)` 与 `(−1,−1)`。
2. **第二轴与第一轴同尺寸、稳定子同阶**（轨道 `|Kˣ|`、稳定子 `2`），但两者**不同轨**：
   第一轴轨道是 `q.2 = 0` 层、第二轴是 `q.1 = 0` 层，群作用不交换两坐标（`act_fst`／`act_snd` 结构不对称）。
3. **Mathlib 轨道-稳定子定理可直接实例化**（需 `[Fintype (orbit …)]`、`[Fintype (stabilizer …)]`），
   本批给出一条与 `ncard` 口径互证的读数：`Fintype.card (orbit (b,c)) = 2·|Kˣ|`。

## 诚实边界

1. `stabAxisEquiv` 的单射性依赖 `stab_axis_iff'`（`z = ε` 的 `K`-等式），不是「第二坐标自由」。
2. Mathlib 实例化需 `[Fintype K] [DecidableEq K]`（`orbit`／`stabilizer` 的 `Fintype` 由 `K × K` 的有限性经子类型传下）。
3. 总表只覆盖四种点型；更高阶载体、更大群作用未涉及。
4. 仍未证奇特征计数公式 `2·#(K*/±) = |K| − 1`——留作后续批次。
-/

import MUFPFormalization.OrbitStabilizer
import MUFPFormalization.CharTwoCollapse
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.StabilizerExact

universe u

open MUFPF.OrbitAction MUFPF.OrbitStabilizer

variable {K : Type u} [Field K]

/-- `Nat.card ℤˣ = 2`。 -/
theorem card_unitsInt : Nat.card ℤˣ = 2 := by
  rw [Nat.card_eq_fintype_card (α := ℤˣ), Fintype.card_units_int]

/-- `ℤˣ` 的标准嵌入：`ε ↦ (cast ε : K)`，其值非零。 -/
noncomputable def unitOfInt (e : ℤˣ) : Kˣ := Units.mk0 (((e : ℤ) : K)) (cast_ne_zero e)

/-- `unitOfInt` 的取值。 -/
theorem unitOfInt_val (e : ℤˣ) : ((unitOfInt (K := K) e : Kˣ) : K) = ((e : ℤ) : K) :=
  Units.val_mk0 _

/-! ## 轴点稳定子的显式等价 -/

/-- ★★★★ 轴点稳定子与 `ℤˣ` 的显式等价：`g ↦ g.2`，逆为 `ε ↦ (unitOfInt ε, ε)`。

不要求 `(−1 : K) ≠ 1`：`z` 被 `ε` 的 `K`-像唯一决定，故 `g ↦ g.2` 始终单射；
反向只需 `cast ε ≠ 0`（对 `ε = ±1` 恒成立）。 -/
noncomputable def stabAxisEquiv (b : K) (hb : b ≠ 0) :
    MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K)) ≃ ℤˣ where
  toFun g := (g.1).2
  invFun e := ⟨(unitOfInt (K := K) e, e), by
    rw [stab_axis_iff' b hb]
    exact unitOfInt_val e⟩
  left_inv g := by
    refine Subtype.ext (Prod.ext (Units.ext ?_) rfl)
    show ((unitOfInt (K := K) ((g.1).2) : Kˣ) : K) = (((g.1).1 : Kˣ) : K)
    rw [unitOfInt_val]
    exact ((stab_axis_iff' b hb g.1).mp g.2).symm
  right_inv e := rfl

/-- ★★★★ 轴点稳定子的基数恰为 `2`——**无条件**（与特征无关）。 -/
theorem stab_axis_card_eq_two (b : K) (hb : b ≠ 0) :
    Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K))) = 2 := by
  rw [Nat.card_congr (stabAxisEquiv b hb), card_unitsInt]

/-- 轴点分支的轨道-稳定子等式：`|Kˣ| · 2 = |G|`。 -/
theorem orbit_stabilizer_axis (b : K) (hb : b ≠ 0) :
    (MulAction.orbit (Kˣ × ℤˣ) ((b : K), (0 : K))).ncard *
      Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K))) = Nat.card (Kˣ × ℤˣ) := by
  rw [orbit_axis_card b hb, stab_axis_card_eq_two b hb, Nat.card_prod, card_unitsInt,
    mul_comm]

/-! ## 第二轴点 `(0, c)` -/

/-- 第二轴点的轨道恰是「第一坐标为零、第二坐标非零」的点集。 -/
theorem orbit_second_axis_eq (c : K) (hc : c ≠ 0) :
    MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (c : K)) = {q : K × K | q.1 = 0 ∧ q.2 ≠ 0} := by
  ext q
  rw [MulAction.mem_orbit_iff]
  constructor
  · rintro ⟨g, hg⟩
    rw [← hg]
    exact ⟨by rw [act_fst, mul_zero, mul_zero], by
      rw [act_snd]
      exact div_ne_zero hc (Units.ne_zero g.1)⟩
  · rintro ⟨hq1, hq2⟩
    obtain ⟨q1, q2⟩ := q
    have hq1' : q1 = 0 := hq1
    have hq2' : q2 ≠ 0 := hq2
    have hz : c / q2 ≠ 0 := div_ne_zero hc hq2'
    refine ⟨(Units.mk0 (c / q2) hz, 1), ?_⟩
    show act (Units.mk0 (c / q2) hz, (1 : ℤˣ)) (0, c) = (q1, q2)
    rw [hq1']
    simp only [act, Prod.fst, Prod.snd, Units.val_mk0, Units.val_one, Int.cast_one, one_mul,
      mul_zero, Prod.mk.injEq]
    refine ⟨trivial, ?_⟩
    rw [div_div_eq_mul_div, mul_comm, mul_div_cancel_right₀ q2 hc]

/-- 上述点集是 `u ↦ (0, c/u)` 在 `Kˣ` 上的像。 -/
theorem secondAxisSet_eq_image (c : K) (hc : c ≠ 0) :
    {q : K × K | q.1 = 0 ∧ q.2 ≠ 0} =
      (fun u : Kˣ => ((0 : K), c / (u : K))) '' Set.univ := by
  ext q
  constructor
  · rintro ⟨hq1, hq2⟩
    obtain ⟨q1, q2⟩ := q
    have hq1' : q1 = 0 := hq1
    have hq2' : q2 ≠ 0 := hq2
    have hz : c / q2 ≠ 0 := div_ne_zero hc hq2'
    refine ⟨Units.mk0 (c / q2) hz, Set.mem_univ _, ?_⟩
    rw [hq1']
    simp only [Prod.mk.injEq, Units.val_mk0]
    refine ⟨trivial, ?_⟩
    rw [div_div_eq_mul_div, mul_comm, mul_div_cancel_right₀ q2 hc]
  · rintro ⟨u, -, hu⟩
    rw [← hu]
    exact ⟨rfl, div_ne_zero hc (Units.ne_zero u)⟩

/-- ★★★ 第二轴点轨道大小 `= |Kˣ|`。 -/
theorem orbit_second_axis_card (c : K) (hc : c ≠ 0) :
    (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (c : K))).ncard = Nat.card Kˣ := by
  have hinj : Function.Injective (fun u : Kˣ => ((0 : K), c / (u : K))) := by
    intro u v huv
    have h : c / (u : K) = c / (v : K) := by
      have := congrArg Prod.snd huv
      simpa only [Prod.snd] using this
    have h' : c * (v : K) = c * (u : K) :=
      (div_eq_div_iff (Units.ne_zero u) (Units.ne_zero v)).mp h
    exact Units.ext (mul_left_cancel₀ hc h').symm
  rw [orbit_second_axis_eq c hc, secondAxisSet_eq_image c hc,
    Set.ncard_image_of_injective _ hinj, Set.ncard_univ]

/-- ★★★★ 第二轴点稳定子的成员资格：恰为 `z = 1`（`ε` 不受限）。 -/
theorem stab_second_axis_iff (c : K) (hc : c ≠ 0) (g : Kˣ × ℤˣ) :
    g ∈ MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (c : K)) ↔ g.1 = 1 := by
  rw [MulAction.mem_stabilizer_iff, smul_eq_iff]
  constructor
  · rintro ⟨-, h2⟩
    have h2' : c = c * (g.1 : K) := (div_eq_iff (Units.ne_zero g.1)).mp h2
    have h4 : c * (g.1 : K) = c * 1 := by rw [mul_one]; exact h2'.symm
    exact Units.ext (mul_left_cancel₀ hc h4)
  · intro h1
    refine ⟨?_, ?_⟩
    · rw [h1]; simp
    · rw [h1]; simp

/-- ★★★★ 第二轴点稳定子与 `ℤˣ` 的显式等价：`g ↦ g.2`，逆为 `ε ↦ (1, ε)`。 -/
noncomputable def stabSecondAxisEquiv (c : K) (hc : c ≠ 0) :
    MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (c : K)) ≃ ℤˣ where
  toFun g := (g.1).2
  invFun e := ⟨((1 : Kˣ), e), (stab_second_axis_iff c hc _).mpr rfl⟩
  left_inv g := by
    refine Subtype.ext (Prod.ext (Units.ext ?_) rfl)
    have h := (stab_second_axis_iff c hc g.1).mp g.2
    show (((1 : Kˣ) : K)) = (((g.1).1 : Kˣ) : K)
    rw [h]
  right_inv e := rfl

/-- ★★★★ 第二轴点稳定子的基数恰为 `2`。 -/
theorem stab_second_axis_card (c : K) (hc : c ≠ 0) :
    Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (c : K))) = 2 := by
  rw [Nat.card_congr (stabSecondAxisEquiv c hc), card_unitsInt]

/-- 第二轴分支的轨道-稳定子等式：`|Kˣ| · 2 = |G|`。 -/
theorem orbit_stabilizer_second_axis (c : K) (hc : c ≠ 0) :
    (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (c : K))).ncard *
      Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (c : K))) = Nat.card (Kˣ × ℤˣ) := by
  rw [orbit_second_axis_card c hc, stab_second_axis_card c hc, Nat.card_prod, card_unitsInt]

/-! ## Mathlib 轨道-稳定子对接 -/

/-- ★★★★ Mathlib 轨道-稳定子定理在本作用上的实例化（`Nat.card` 口径）。

`orbit`／`stabilizer` 的 `Fintype` 实例由 `K × K` 的有限性经子类型传下，
故 `mul_action` 的计数等式可直接引用。 -/
theorem mathlib_orbit_stabilizer [Fintype K] [DecidableEq K] (p : K × K) :
    Nat.card (MulAction.orbit (Kˣ × ℤˣ) p) * Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) p) =
      Nat.card (Kˣ × ℤˣ) := by
  haveI : Fintype (MulAction.orbit (Kˣ × ℤˣ) p) := Set.Finite.fintype (Set.toFinite _)
  haveI : Fintype (MulAction.stabilizer (Kˣ × ℤˣ) p) := Set.Finite.fintype (Set.toFinite _)
  rw [Nat.card_eq_fintype_card (α := MulAction.orbit (Kˣ × ℤˣ) p),
    Nat.card_eq_fintype_card (α := MulAction.stabilizer (Kˣ × ℤˣ) p),
    Nat.card_eq_fintype_card (α := Kˣ × ℤˣ)]
  exact MulAction.card_orbit_mul_card_stabilizer_eq_card_group (G := Kˣ × ℤˣ) (X := K × K) p

/-- ★★★★ Mathlib 定理 + §140 的 `ncard` 读数，反读出子类型基数口径的轨道大小。 -/
theorem mathlib_orbit_card_generic [Fintype K] [DecidableEq K] (b c : K) (hb : b ≠ 0)
    (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    Nat.card (MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))) = 2 * Nat.card Kˣ := by
  rw [Nat.card_coe_set_eq, orbit_generic_card_two b c hb hc h2]

/-! ## 总表 -/

/-- ★★★★ 奇特征四型稳定子/轨道总表。 -/
theorem stabilizer_orbit_table (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (0 : K))) = Nat.card (Kˣ × ℤˣ)) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K))) = 2) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (c : K))) = 2) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K))) = 1) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))).ncard = 1) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (0 : K))).ncard = Nat.card Kˣ) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (c : K))).ncard = Nat.card Kˣ) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard = 2 * Nat.card Kˣ) :=
  ⟨stab_zero_card, stab_axis_card_eq_two b hb, stab_second_axis_card c hc,
    stab_generic_card b c hb hc h2, orbit_zero_card, orbit_axis_card b hb,
    orbit_second_axis_card c hc, orbit_generic_card_two b c hb hc h2⟩

/-- ★★★★ 特征 2 四型稳定子/轨道总表。 -/
theorem stabilizer_orbit_table_char_two (b c : K) (hb : b ≠ 0) (hc : c ≠ 0)
    (h2 : (-1 : K) = 1) :
    (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (0 : K))) = Nat.card (Kˣ × ℤˣ)) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K))) = 2) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (c : K))) = 2) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K))) = 2) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))).ncard = 1) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (0 : K))).ncard = Nat.card Kˣ) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (c : K))).ncard = Nat.card Kˣ) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard = Nat.card Kˣ) :=
  ⟨stab_zero_card, stab_axis_card_eq_two b hb, stab_second_axis_card c hc,
    MUFPF.CharTwoCollapse.stab_generic_card_char_two b c hb hc h2, orbit_zero_card,
    orbit_axis_card b hb, orbit_second_axis_card c hc,
    MUFPF.CharTwoCollapse.orbit_generic_card_char_two b c hb hc h2⟩

/-- 判决合取：轴点恰 `2`、两支轨道-稳定子等式。 -/
theorem stabilizer_exact_verdict (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) :
    (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K))) = 2) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (c : K))) = 2) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (0 : K))).ncard * 2 = Nat.card (Kˣ × ℤˣ)) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (c : K))).ncard * 2 = Nat.card (Kˣ × ℤˣ)) := by
  refine ⟨stab_axis_card_eq_two b hb, stab_second_axis_card c hc, ?_, ?_⟩
  · have := orbit_stabilizer_axis b hb
    rw [stab_axis_card_eq_two b hb] at this
    exact this
  · have := orbit_stabilizer_second_axis c hc
    rw [stab_second_axis_card c hc] at this
    exact this

end MUFPF.StabilizerExact
