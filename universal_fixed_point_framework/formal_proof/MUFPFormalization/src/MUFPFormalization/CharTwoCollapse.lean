/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §141 特征 2 分支：`±` 退化为相等、`stab` 降为 `z = 1`、轨道降为 `|Kˣ|`

## 内容

1. 判据：`neg_one_eq_one_iff_two_eq_zero`（`−1 = 1 ⟺ 2 = 0`）。
2. `±` 伪模类退化：`sqRel_eq_eq`、`sqClass_eq_iff_eq`、`sqQuotEquivSelf : Quotient (sqSetoid K) ≃ K`、
   `sqQuot_card_char_two`。
3. `K*` 上的 `±` 退化：`neRel_eq_eq`、`neQuotEquivNeZero : Quotient (neSetoid K) ≃ K*`、
   `neZeroEquivUnits : K* ≃ Kˣ`、`neQuot_card_char_two`、`orbit_card_char_two : #轨道 = 3 + |Kˣ|`。
4. 稳定子与轨道：`stab_generic_iff_char_two`（成员资格恰是 `z = 1`）、`stabEquivUnitsInt`、
   `stab_generic_card_char_two`（`= 2`）、`orbit_generic_eq_image_char_two`、
   `orbit_generic_card_char_two`（`= |Kˣ|`）。
5. `char_two_collapse_verdict`：判决合取。

## 判决

§140 的「特征 2 是唯一退化点」由数值观察升为定理：`−1 = 1` 时 `ε` 不再区分（`±1` 在 `K` 中同像），
于是双非零稳定子从 `⊥` 涨到 `{1} × ℤˣ`（基数 2）、轨道从 `2|Kˣ|` 降到 `|Kˣ|`、`K*/±` 塌成 `K*`，
故 `3 + k` 的 `k` 在特征 2 取 `|K*|`、在奇特征取 `|K*|/2`——两种情形是同一句 `3 + #(K*/±)` 的两个特化。

## 诚实边界

1. 只处理双非零分支：原点与单零点的稳定子/轨道在 `§140` 已是无条件定理，特征 2 下不变。
2. `2` 的写法用 `(2 : K)`，未引入 `CharP K 2` 类型类；判据以 `−1 = 1` 形式给，二者等价。
3. 计数一律走 `Nat.card` 口径（对无限域返回 0）；`[Fintype K]` 版本由 `Nat.card_eq_fintype_card` 转写，
   与 `§138` `fullOrbitCardClosed` 的 `Fintype.card` 口径分别成立（两处商类型实例不同，不强行联立）。
-/

import MUFPFormalization.ScalarAxisSplit
import MUFPFormalization.OrbitStabilizer
import MUFPFormalization.FiniteOrbitCount
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.CharTwoCollapse

universe u

open MUFPF.OrbitAction MUFPF.OrbitStabilizer MUFPF.FieldOrbitComplete MUFPF.NonzeroParamSpace
  MUFPF.ScalarAxisSplit

variable {K : Type u} [Field K]

/-! ## 特征 2 判据 -/

/-- `−1 = 1` ⟺ `2 = 0`。 -/
theorem neg_one_eq_one_iff_two_eq_zero : ((-1 : K) = 1) ↔ ((2 : K) = 0) := by
  rw [show (2 : K) = 1 + 1 by norm_num]
  exact neg_eq_iff_add_eq_zero

/-! ## `±` 伪模类退化为相等 -/

/-- 特征 2 时 `±` 关系就是相等。 -/
theorem sqRel_eq_eq (h : (-1 : K) = 1) {a b : K} : sqRel a b ↔ a = b := by
  constructor
  · rintro (h' | h')
    · exact h'
    · calc a = -b := h'
        _ = (-1 : K) * b := (neg_one_mul b).symm
        _ = 1 * b := by rw [h]
        _ = b := one_mul b
  · intro h'
    exact Or.inl h'

/-- 特征 2 时 `sqClass` 相等就是相等。 -/
theorem sqClass_eq_iff_eq (h : (-1 : K) = 1) (a b : K) :
    sqClass K a = sqClass K b ↔ a = b := by
  rw [sqClass_eq_iff]
  exact sqRel_eq_eq h

/-- ★★★ 特征 2 时 `±` 类空间塌回 `K`。 -/
noncomputable def sqQuotEquivSelf (h : (-1 : K) = 1) : Quotient (sqSetoid K) ≃ K where
  toFun := Quotient.lift id (fun a b hab => (sqRel_eq_eq h).mp hab)
  invFun := sqClass K
  left_inv := by
    intro x
    refine Quotient.inductionOn x ?_
    intro a
    rfl
  right_inv := by
    intro a
    rfl

/-- ★★★ 特征 2 时 `±` 类数 = `|K|`（`Nat.card` 口径）。 -/
theorem sqQuot_card_nat (h : (-1 : K) = 1) :
    Nat.card (Quotient (sqSetoid K)) = Nat.card K :=
  Nat.card_congr (sqQuotEquivSelf h)

/-- ★★★ 特征 2 时 `±` 类数 = `|K|`（有限域口径）。 -/
theorem sqQuot_card_char_two [Fintype K] (h : (-1 : K) = 1) :
    Nat.card (Quotient (sqSetoid K)) = Fintype.card K := by
  rw [sqQuot_card_nat h, Nat.card_eq_fintype_card (α := K)]

/-! ## `K*` 上的 `±` 退化 -/

/-- 特征 2 时 `K*` 上的 `±` 关系就是相等。 -/
theorem neRel_eq_eq (h : (-1 : K) = 1) {a b : {x : K // x ≠ 0}} :
    neRel K a b ↔ a = b := by
  constructor
  · rintro (h' | h')
    · exact Subtype.ext h'
    · have hb : (a : K) = (b : K) := by
        calc (a : K) = -(b : K) := h'
          _ = (-1 : K) * (b : K) := (neg_one_mul (b : K)).symm
          _ = 1 * (b : K) := by rw [h]
          _ = (b : K) := one_mul (b : K)
      exact Subtype.ext hb
  · intro h'
    exact Or.inl (by rw [h'])

/-- ★★★★ 特征 2 时 `K*/±` 塌成 `K*`。 -/
noncomputable def neQuotEquivNeZero (h : (-1 : K) = 1) :
    Quotient (neSetoid K) ≃ {x : K // x ≠ 0} where
  toFun := Quotient.lift id (fun a b hab => (neRel_eq_eq h).mp hab)
  invFun := neClass K
  left_inv := by
    intro x
    refine Quotient.inductionOn x ?_
    intro a
    rfl
  right_inv := by
    intro a
    rfl

/-- `K*` 与 `Kˣ` 的显式对应。 -/
def neZeroEquivUnits : {x : K // x ≠ 0} ≃ Kˣ where
  toFun x := Units.mk0 x.1 x.2
  invFun u := ⟨(u : K), Units.ne_zero u⟩
  left_inv := by
    intro x
    exact Subtype.ext rfl
  right_inv := by
    intro u
    exact Units.ext rfl

/-- ★★★ 特征 2 时非零 `±` 类数 = `|Kˣ|`（`Nat.card` 口径）。 -/
theorem neQuot_card_nat (h : (-1 : K) = 1) :
    Nat.card (Quotient (neSetoid K)) = Nat.card Kˣ :=
  (Nat.card_congr (neQuotEquivNeZero h)).trans (Nat.card_congr neZeroEquivUnits)

/-- ★★★ 特征 2 时非零 `±` 类数 = `|Kˣ|`（有限域口径）。 -/
theorem neQuot_card_char_two [DecidableEq K] [Fintype K] (h : (-1 : K) = 1) :
    Nat.card (Quotient (neSetoid K)) = Fintype.card Kˣ := by
  rw [neQuot_card_nat h, Nat.card_eq_fintype_card (α := Kˣ)]

/-- ★★★★ 特征 2 的轨道闭式：`#轨道 = 3 + |Kˣ|`（有限域口径；无限域两侧同为无穷，
`Nat.card` 口径下不可加，故不陈述）。 -/
theorem orbit_card_char_two [DecidableEq K] [Fintype K] (h : (-1 : K) = 1) :
    Nat.card (Quotient (ms K)) = 3 + Fintype.card Kˣ := by
  rw [Nat.card_congr (orbit_space_equiv_three_plus_ne K), Nat.card_sum, Nat.card_fin,
    neQuot_card_nat h, Nat.card_eq_fintype_card (α := Kˣ)]

/-! ## 双非零分支：稳定子与轨道 -/

/-- ★★★★ 特征 2 时双非零点的稳定子恰是 `z = 1`。 -/
theorem stab_generic_iff_char_two (b c : K) (hb : b ≠ 0) (hc : c ≠ 0)
    (h : (-1 : K) = 1) (g : Kˣ × ℤˣ) :
    g ∈ MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K)) ↔ g.1 = 1 := by
  rw [stab_generic_iff b c hb hc]
  constructor
  · rintro ⟨h1, -⟩
    exact h1
  · intro h1
    refine ⟨h1, ?_⟩
    rcases Int.units_eq_one_or g.2 with hs | hs
    · rw [hs, cast_one]
    · rw [hs, cast_neg_one]
      exact h

/-- 特征 2 时双非零稳定子与 `ℤˣ` 的显式等价。 -/
noncomputable def stabEquivUnitsInt (b c : K) (hb : b ≠ 0) (hc : c ≠ 0)
    (h : (-1 : K) = 1) :
    MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K)) ≃ ℤˣ where
  toFun g := (g.1).2
  invFun e := ⟨((1 : Kˣ), e),
    (stab_generic_iff_char_two b c hb hc h ((1 : Kˣ), e)).mpr rfl⟩
  left_inv := by
    intro g
    refine Subtype.ext (Prod.ext ?_ rfl)
    exact ((stab_generic_iff_char_two b c hb hc h (g.1)).mp g.2).symm
  right_inv := by
    intro e
    rfl

/-- ★★★★ 特征 2 时双非零稳定子基数为 `2`。 -/
theorem stab_generic_card_char_two (b c : K) (hb : b ≠ 0) (hc : c ≠ 0)
    (h : (-1 : K) = 1) :
    Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K))) = 2 := by
  have hZ : Nat.card ℤˣ = 2 := by
    rw [Nat.card_eq_fintype_card (α := ℤˣ), Fintype.card_units_int]
  rw [← hZ]
  exact Nat.card_congr (stabEquivUnitsInt b c hb hc h)

/-- ★★★★ 特征 2 时双非零轨道恰是 `z ↦ (z b, c / z)` 的像。 -/
theorem orbit_generic_eq_image_char_two (b c : K) (hb : b ≠ 0) (hc : c ≠ 0)
    (h : (-1 : K) = 1) :
    MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K)) =
      (fun z : Kˣ => (((z : K) * b), c / (z : K))) '' Set.univ := by
  ext q
  rw [MulAction.mem_orbit_iff]
  constructor
  · rintro ⟨g, hg⟩
    have he : ((g.2 : ℤ) : K) = 1 := by
      rcases Int.units_eq_one_or g.2 with hs | hs
      · rw [hs, cast_one]
      · rw [hs, cast_neg_one]
        exact h
    refine ⟨g.1, Set.mem_univ _, ?_⟩
    rw [← hg]
    refine Prod.ext ?_ ?_
    · rw [act_fst, he, one_mul]
    · rw [act_snd]
  · rintro ⟨z, -, hz⟩
    refine ⟨(z, (1 : ℤˣ)), ?_⟩
    rw [← hz]
    refine Prod.ext ?_ ?_
    · rw [act_fst, cast_one, one_mul]
    · rw [act_snd]

/-- ★★★★ 特征 2 时双非零轨道大小为 `|Kˣ|`。 -/
theorem orbit_generic_card_char_two (b c : K) (hb : b ≠ 0) (hc : c ≠ 0)
    (h : (-1 : K) = 1) :
    (MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard = Nat.card Kˣ := by
  have hinj : Function.Injective (fun z : Kˣ => (((z : K) * b), c / (z : K))) := by
    intro z z' hzz
    have h2 : c / (z : K) = c / (z' : K) := by
      have hh := congrArg Prod.snd hzz
      simpa only [Prod.snd] using hh
    have hcz : c / (z : K) ≠ 0 := div_ne_zero hc (Units.ne_zero z)
    have step : (c / (z : K)) * (z : K) = (c / (z : K)) * (z' : K) := by
      rw [div_mul_cancel₀ c (Units.ne_zero z), h2, div_mul_cancel₀ c (Units.ne_zero z')]
    exact Units.ext (mul_left_cancel₀ hcz step)
  rw [orbit_generic_eq_image_char_two b c hb hc h,
    Set.ncard_image_of_injective _ hinj, Set.ncard_univ]

/-! ## 判决 -/

/-- 判决合取：`±` 塌成相等、稳定子 `z = 1`、轨道 `|Kˣ|`、计数 `3 + |Kˣ|`。 -/
theorem char_two_collapse_verdict [DecidableEq K] [Fintype K] (b c : K) (hb : b ≠ 0)
    (hc : c ≠ 0) (h : (-1 : K) = 1) :
    (∀ a b' : K, sqClass K a = sqClass K b' ↔ a = b') ∧
      (Nat.card (Quotient (sqSetoid K)) = Fintype.card K) ∧
      (Nat.card (Quotient (neSetoid K)) = Fintype.card Kˣ) ∧
      (Nat.card (Quotient (ms K)) = 3 + Fintype.card Kˣ) ∧
      (Nat.card (MulAction.stabilizer (Kˣ × ℤˣ) ((b : K), (c : K))) = 2) ∧
      ((MulAction.orbit (Kˣ × ℤˣ) ((b : K), (c : K))).ncard = Nat.card Kˣ) :=
  ⟨fun a b' => sqClass_eq_iff_eq h a b', sqQuot_card_char_two h, neQuot_card_char_two h,
    orbit_card_char_two h, stab_generic_card_char_two b c hb hc h,
    orbit_generic_card_char_two b c hb hc h⟩

end MUFPF.CharTwoCollapse
