/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §140 稳定子三分律与轨道大小三分律：`1` / `|Kˣ|` / `2|Kˣ|`

## 内容

1. 坐标与标量：`act_fst`、`act_snd`、`smul_eq_iff`；`cast_one`、`cast_neg_one`、`cast_ne_zero`。
2. 稳定子三分律：`stab_zero_eq_top`／`stab_zero_card`（原点，`⊤`）；
   `stab_axis_iff`／`stab_axis_iff'`／`stab_axis_card_le`（轴点，`z = ε`，`≤ 2`）；
   `stab_generic_iff`／`stab_generic_eq_bot`／`stab_generic_card`（双非零点，`⊥`，前提 `−1 ≠ 1`）。
3. 轨道大小三分律：`orbit_zero_eq`／`orbit_zero_card`（`1`）；
   `orbit_axis_eq`／`axisSet_eq_image`／`orbit_axis_card`（`|Kˣ|`）；
   `orbit_generic_card`／`orbit_generic_card_two`（`|Kˣ × ℤˣ| = 2|Kˣ|`）。
4. 轨道-稳定子：`orbit_stabilizer_generic`、`orbit_stabilizer_zero`。
5. `orbit_stabilizer_verdict`：判决合取。

## 判决

1. **稳定子按零点个数三分**：原点 `stab = ⊤`；轴点 `stab ≤ 2` 且 `z = ε` 被 `ε` 唯一决定；
   双非零点 `stab = ⊥`（前提 `−1 ≠ 1`）。
2. **轨道大小按零点个数三分**：`1`、`|Kˣ|`、`2|Kˣ|`。§116 的「类大小」`1,4,4,4,4,8` 与此同源：
   `4 = |GF(5)ˣ|`、`8 = 2·|GF(5)ˣ|`。
3. **特征 2 是唯一退化点**：`−1 = 1` 时双非零点的稳定子为 `{1, (1,−1)}`，轨道降为 `|Kˣ|`。

## 诚实边界

1. 双非零点 `stab = ⊥` 需 `(−1 : K) ≠ 1`；特征 2 分支的 Lean 定理未写（数值侧已核对）。
2. 轴点稳定子只给 `≤ 2` 与 `z = ε` 刻画，未给「恰为 2」。
3. 轨道大小走 `Set.ncard` 口径，未走 `Fintype.card (orbit …)` 子类型口径。
4. 未调用 Mathlib 的轨道-稳定子定理（需 `Fintype (orbit G a)` 实例）；本批以 `ncard`×`Nat.card` 直接给出。
-/

import MUFPFormalization.OrbitAction
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.OrbitStabilizer

universe u

open MUFPF.OrbitAction

variable {K : Type u} [Field K]

/-! ## 坐标形式与标量 -/

/-- 第一坐标：`(g • (b, c)).1 = ε * (z * b)`。 -/
theorem act_fst (g : Kˣ × ℤˣ) (b c : K) :
    (g • (b, c)).1 = ((g.2 : ℤ) : K) * ((g.1 : K) * b) := rfl

/-- 第二坐标：`(g • (b, c)).2 = c / z`。 -/
theorem act_snd (g : Kˣ × ℤˣ) (b c : K) : (g • (b, c)).2 = c / (g.1 : K) := rfl

/-- 作用等式的坐标判据。 -/
theorem smul_eq_iff (g : Kˣ × ℤˣ) (b c b' c' : K) :
    g • (b, c) = (b', c') ↔
      ((g.2 : ℤ) : K) * ((g.1 : K) * b) = b' ∧ c / (g.1 : K) = c' := by
  constructor
  · intro h
    exact ⟨by simpa only [act_fst] using congrArg Prod.fst h,
      by simpa only [act_snd] using congrArg Prod.snd h⟩
  · rintro ⟨h1, h2⟩
    show act g (b, c) = (b', c')
    show ((((g.2 : ℤ) : K) * ((g.1 : K) * b)), c / (g.1 : K)) = (b', c')
    rw [h1, h2]

/-- `ℤˣ` 的单位元在 `K` 上的像为 `1`。 -/
theorem cast_one : ((((1 : ℤˣ)) : ℤ) : K) = 1 := by
  rw [show (((1 : ℤˣ)) : ℤ) = 1 from rfl, Int.cast_one]

/-- `ℤˣ` 的 `−1` 在 `K` 上的像为 `−1`。 -/
theorem cast_neg_one : ((((-1 : ℤˣ)) : ℤ) : K) = -1 := by
  rw [show (((-1 : ℤˣ)) : ℤ) = -1 from rfl, Int.cast_neg, Int.cast_one]

/-- `ℤˣ` 在域中的像恒不为零。 -/
theorem cast_ne_zero (e : ℤˣ) : ((e : ℤ) : K) ≠ 0 := by
  rcases Int.units_eq_one_or e with h | h
  · rw [h, cast_one]; exact one_ne_zero
  · rw [h, cast_neg_one]; exact neg_ne_zero.mpr one_ne_zero

/-! ## 稳定子三分律 -/

/-- 原点的稳定子是全群。 -/
theorem stab_zero_eq_top :
    MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (0 : K)) = ⊤ := by
  ext g
  simp [MulAction.mem_stabilizer_iff, act_zero]

/-- 轴点的稳定子判据：`ε * (z * b) = b`。 -/
theorem stab_axis_iff (b : K) (hb : b ≠ 0) (g : Kˣ × ℤˣ) :
    g ∈ MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K)) ↔
      ((g.2 : ℤ) : K) * ((g.1 : K) * b) = b := by
  rw [MulAction.mem_stabilizer_iff, smul_eq_iff]
  exact ⟨fun h => h.1, fun h => ⟨h, by simp⟩⟩

/-- ★★★ 轴点稳定子的精确刻画：`z = ε`（`ε` 唯一决定 `z`）。 -/
theorem stab_axis_iff' (b : K) (hb : b ≠ 0) (g : Kˣ × ℤˣ) :
    g ∈ MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K)) ↔
      (g.1 : K) = ((g.2 : ℤ) : K) := by
  rw [stab_axis_iff b hb]
  constructor
  · intro h
    have h1 : ((g.2 : ℤ) : K) * (g.1 : K) = 1 := by
      have h' : (((g.2 : ℤ) : K) * (g.1 : K)) * b = 1 * b := by
        rw [mul_assoc, h, one_mul]
      exact mul_right_cancel₀ hb h'
    rcases Int.units_eq_one_or g.2 with hs | hs
    · rw [hs, cast_one] at h1 ⊢
      simpa using h1
    · rw [hs, cast_neg_one] at h1 ⊢
      simp only [neg_one_mul] at h1
      exact neg_eq_iff_eq_neg.mp h1
  · intro h
    have h1 : ((g.2 : ℤ) : K) * (g.1 : K) = 1 := by
      rcases Int.units_eq_one_or g.2 with hs | hs
      · rw [hs, cast_one] at h ⊢
        rw [one_mul]
        exact h
      · rw [hs, cast_neg_one] at h ⊢
        simp only [neg_one_mul]
        rw [h]
        simp
    rw [← mul_assoc, h1, one_mul]

/-- 轴点稳定子至多两元（`g ↦ g.2` 单射入 `ℤˣ`）。 -/
theorem stab_axis_card_le (b : K) (hb : b ≠ 0) :
    Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K))) ≤ 2 := by
  have hZ : Nat.card ℤˣ = 2 := by
    rw [Nat.card_eq_fintype_card (α := ℤˣ), Fintype.card_units_int]
  haveI : Finite ℤˣ := Finite.of_fintype ℤˣ
  have hinj : Function.Injective
      (fun g : MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K)) => (g.1).2) := by
    intro g h hgh
    have hg : (((g.1).1 : Kˣ) : K) = ((((g.1).2 : ℤˣ) : ℤ) : K) := by
      have h := g.2
      rw [stab_axis_iff' b hb] at h
      exact h
    have hh : (((h.1).1 : Kˣ) : K) = ((((h.1).2 : ℤˣ) : ℤ) : K) := by
      have h := h.2
      rw [stab_axis_iff' b hb] at h
      exact h
    have hgh' : ((g.1).2 : ℤˣ) = ((h.1).2 : ℤˣ) := hgh
    refine Subtype.ext (Prod.ext (Units.ext ?_) hgh')
    show (((g.1).1 : Kˣ) : K) = (((h.1).1 : Kˣ) : K)
    calc (((g.1).1 : Kˣ) : K) = ((((g.1).2 : ℤˣ) : ℤ) : K) := hg
      _ = ((((h.1).2 : ℤˣ) : ℤ) : K) := by rw [hgh']
      _ = (((h.1).1 : Kˣ) : K) := hh.symm
  have hle := Nat.card_le_card_of_injective _ hinj
  rwa [hZ] at hle

/-- 双非零点的稳定子判据：`z = 1` 且 `ε = 1`。 -/
theorem stab_generic_iff (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (g : Kˣ × ℤˣ) :
    g ∈ MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K)) ↔
      g.1 = 1 ∧ ((g.2 : ℤ) : K) = 1 := by
  rw [MulAction.mem_stabilizer_iff, smul_eq_iff]
  constructor
  · rintro ⟨h1, h2⟩
    have h2' : c = c * (g.1 : K) := (div_eq_iff (Units.ne_zero g.1)).mp h2
    have hu : (g.1 : K) = 1 :=
      mul_left_cancel₀ hc (by rw [mul_one]; exact h2'.symm)
    have h1' : ((g.2 : ℤ) : K) * b = b := by
      simpa [hu] using h1
    exact ⟨Units.ext hu, mul_right_cancel₀ hb (by simpa using h1')⟩
  · rintro ⟨h1, hε⟩
    refine ⟨?_, ?_⟩
    · rw [h1, hε]; simp
    · rw [h1]; simp

/-- ★★★★ 特征不为 2 时，双非零点的稳定子平凡。 -/
theorem stab_generic_eq_bot (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K)) = ⊥ := by
  rw [Subgroup.eq_bot_iff_forall]
  intro g hg
  rw [stab_generic_iff b c hb hc] at hg
  obtain ⟨h1, hε⟩ := hg
  refine Prod.ext h1 ?_
  rcases Int.units_eq_one_or g.2 with hs | hs
  · rw [hs]; rfl
  · exfalso
    rw [hs, cast_neg_one] at hε
    exact h2 hε

/-- 双非零点稳定子的基数（特征不为 2）。 -/
theorem stab_generic_card (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K))) = 1 := by
  rw [stab_generic_eq_bot b c hb hc h2]
  exact Subgroup.card_bot

/-- 原点稳定子的基数等于群阶。 -/
theorem stab_zero_card :
    Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (0 : K))) = Nat.card (Kˣ × ℤˣ) := by
  rw [stab_zero_eq_top]
  exact Subgroup.card_top

/-! ## 轨道大小三分律 -/

/-- 原点的轨道是单点集。 -/
theorem orbit_zero_eq : MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)) = {(0, 0)} := by
  ext q
  rw [MulAction.mem_orbit_iff]
  constructor
  · rintro ⟨g, hg⟩
    rw [← hg, act_zero]
    exact Set.mem_singleton _
  · intro hq
    rw [Set.mem_singleton_iff] at hq
    exact ⟨1, by rw [hq]; exact act_zero 1⟩

/-- 原点轨道大小 `= 1`。 -/
theorem orbit_zero_card :
    (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))).ncard = 1 := by
  rw [orbit_zero_eq, Set.ncard_singleton]

/-- 轴点轨道恰是「第二坐标为零、第一坐标非零」的点集。 -/
theorem orbit_axis_eq (b : K) (hb : b ≠ 0) :
    MulAction.orbit (Kˣ × ℤˣ) ((b : K), (0 : K)) = {q : K × K | q.2 = 0 ∧ q.1 ≠ 0} := by
  ext q
  rw [MulAction.mem_orbit_iff]
  constructor
  · rintro ⟨g, hg⟩
    rw [← hg]
    exact ⟨by rw [act_snd, zero_div], by
      rw [act_fst]
      exact mul_ne_zero (cast_ne_zero g.2) (mul_ne_zero (Units.ne_zero g.1) hb)⟩
  · rintro ⟨hq2, hq1⟩
    obtain ⟨q1, q2⟩ := q
    have hq2' : q2 = 0 := hq2
    have hq1' : q1 ≠ 0 := hq1
    have hz : q1 / b ≠ 0 := div_ne_zero hq1' hb
    refine ⟨(Units.mk0 (q1 / b) hz, 1), ?_⟩
    show act (Units.mk0 (q1 / b) hz, (1 : ℤˣ)) (b, 0) = (q1, q2)
    rw [hq2']
    simp only [act, Prod.fst, Prod.snd, Units.val_mk0, Units.val_one, Int.cast_one, one_mul,
      zero_div, Prod.mk.injEq]
    exact ⟨div_mul_cancel₀ (b := b) q1 hb, trivial⟩

/-- 上述点集是 `Kˣ` 在 `u ↦ (u * b, 0)` 下的像。 -/
theorem axisSet_eq_image (b : K) (hb : b ≠ 0) :
    {q : K × K | q.2 = 0 ∧ q.1 ≠ 0} =
      (fun u : Kˣ => ((u : K) * b, (0 : K))) '' Set.univ := by
  ext q
  constructor
  · rintro ⟨hq2, hq1⟩
    obtain ⟨q1, q2⟩ := q
    have hq2' : q2 = 0 := hq2
    have hq1' : q1 ≠ 0 := hq1
    have hz : q1 / b ≠ 0 := div_ne_zero hq1' hb
    refine ⟨Units.mk0 (q1 / b) hz, Set.mem_univ _, ?_⟩
    rw [hq2']
    simp only [Prod.mk.injEq, Units.val_mk0]
    exact ⟨div_mul_cancel₀ (b := b) q1 hb, trivial⟩
  · rintro ⟨u, -, hu⟩
    rw [← hu]
    exact ⟨rfl, mul_ne_zero (Units.ne_zero u) hb⟩

/-- ★★★ 轴点轨道大小 `= |Kˣ|`。 -/
theorem orbit_axis_card (b : K) (hb : b ≠ 0) :
    (MulAction.orbit (Kˣ × ℤˣ) ((b : K), (0 : K))).ncard = Nat.card Kˣ := by
  have hinj : Function.Injective (fun u : Kˣ => ((u : K) * b, (0 : K))) := by
    intro u v huv
    have h : (u : K) * b = (v : K) * b := by
      have := congrArg Prod.fst huv
      simpa only [Prod.fst] using this
    exact Units.ext (mul_right_cancel₀ hb h)
  rw [orbit_axis_eq b hb, axisSet_eq_image b hb,
    Set.ncard_image_of_injective _ hinj, Set.ncard_univ]

/-- ★★★★ 双非零点轨道：群自由作用，大小 `= |Kˣ × ℤˣ|`（特征不为 2）。 -/
theorem orbit_generic_card (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    (MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard = Nat.card (Kˣ × ℤˣ) := by
  have himg : MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K)) =
      (fun g : Kˣ × ℤˣ => g • ((b : K), (c : K))) '' Set.univ := by
    ext q
    rw [MulAction.mem_orbit_iff]
    constructor
    · rintro ⟨g, hg⟩
      exact ⟨g, Set.mem_univ g, hg⟩
    · rintro ⟨g, -, hg⟩
      exact ⟨g, hg⟩
  have hinj : Function.Injective (fun g : Kˣ × ℤˣ => g • ((b : K), (c : K))) := by
    intro g h hgh
    have hgh' : g • ((b : K), (c : K)) = h • ((b : K), (c : K)) := hgh
    have hmem : h⁻¹ * g ∈ MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K)) := by
      rw [MulAction.mem_stabilizer_iff, mul_smul, hgh', inv_smul_smul]
    rw [stab_generic_eq_bot b c hb hc h2, Subgroup.mem_bot] at hmem
    calc g = h * (h⁻¹ * g) := by rw [← mul_assoc, mul_inv_cancel, one_mul]
      _ = h := by rw [hmem, mul_one]
  rw [himg, Set.ncard_image_of_injective _ hinj, Set.ncard_univ]

/-- 双非零点轨道大小 `= 2 |Kˣ|`（特征不为 2）。 -/
theorem orbit_generic_card_two (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    (MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard = 2 * Nat.card Kˣ := by
  have hZ : Nat.card ℤˣ = 2 := by
    rw [Nat.card_eq_fintype_card (α := ℤˣ), Fintype.card_units_int]
  rw [orbit_generic_card b c hb hc h2, Nat.card_prod, hZ, mul_comm]

/-! ## 轨道-稳定子 -/

/-- ★★★★ 双非零分支的轨道-稳定子等式：`|orbit| · |stab| = |G|`。 -/
theorem orbit_stabilizer_generic (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    (MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard *
      Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K))) = Nat.card (Kˣ × ℤˣ) := by
  rw [orbit_generic_card b c hb hc h2, stab_generic_card b c hb hc h2, mul_one]

/-- 原点分支的轨道-稳定子等式：`1 · |G| = |G|`。 -/
theorem orbit_stabilizer_zero :
    (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))).ncard *
      Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (0 : K))) = Nat.card (Kˣ × ℤˣ) := by
  rw [orbit_zero_card, stab_zero_card, one_mul]

/-! ## 判决 -/

/-- 判决合取：稳定子三分 ∧ 轨道大小三分。 -/
theorem orbit_stabilizer_verdict (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) (h2 : (-1 : K) ≠ 1) :
    (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((0 : K), (0 : K))) = Nat.card (Kˣ × ℤˣ)) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K))) = 1) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (0 : K))) ≤ 2) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))).ncard = 1) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (0 : K))).ncard = Nat.card Kˣ) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard = 2 * Nat.card Kˣ) :=
  ⟨stab_zero_card, stab_generic_card b c hb hc h2, stab_axis_card_le b hb, orbit_zero_card,
    orbit_axis_card b hb, orbit_generic_card_two b c hb hc h2⟩

end MUFPF.OrbitStabilizer
