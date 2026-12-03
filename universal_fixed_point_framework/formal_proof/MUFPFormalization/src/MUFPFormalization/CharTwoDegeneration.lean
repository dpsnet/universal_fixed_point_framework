import MUFPFormalization.UnitSignAction
import Mathlib.Tactic

/-!
# MUFPF §193 特征 2 退化档的类型级定理化（第 244 批）

§192 的轨道／稳定子／作用核三条结构定理都带前提 `(2 : K) ≠ 0`。本模块把被排除的
退化档补成类型级事实：当 `(-1 : K) = 1`（特征 2 的等价刻画）时

* 符号作用退化为平凡作用（`smul_eq_self_of_neg_one`）；
* 每条轨道塌成单点（`orbit_eq_singleton_of_neg_one`），轨长恒 1；
* 稳定子与作用核双双等于 `⊤`（`stabilizer_eq_top_of_neg_one`、`ker_eq_top_of_neg_one`）；
* `Kˣ/± ≃ Kˣ`（`signQuotEquivSelfOfNegOne`），轨道数 = `|K| − 1`；
* 轨道空间读数 `orbitCount K = 3 + (|K| − 1) = |K| + 2`。

三个双向判据（`forall_orbit_singleton_iff`、`forall_smul_eq_self_iff`、
`ker_eq_top_iff`）说明退化不是"某个域恰好如此"，而是特征 2 的充要条件。
-/

open MUFPF.UnitSignAction MUFPF.SquareSectionEquiv MUFPF.OrbitCountParam
open MUFPF.SqQuotientZMod MUFPF.FullInvariantImage MUFPF.SquareRootExistence
open MUFPF.SignCosetSplit

namespace MUFPF.CharTwoDegeneration

/-! ## §193.1 特征 2 判据与集商塌缩 -/

/-- `2 = 0` 与 `-1 = 1` 在域中等价：前者经 `neg_eq_iff_add_eq_zero` 转成加法等式。 -/
theorem neg_one_eq_one_of_two_eq_zero {K : Type} [Field K] (h : (2 : K) = 0) : (-1 : K) = 1 := by
  rw [neg_eq_iff_add_eq_zero]
  have h2 : (1 : K) + 1 = 2 := by norm_num
  rw [h2]; exact h

/-- 反向：`-1 = 1` 给出 `2 = 0`。 -/
theorem two_eq_zero_of_neg_one_eq_one {K : Type} [Field K] (h : (-1 : K) = 1) : (2 : K) = 0 := by
  have h2 : (2 : K) = 1 + 1 := by norm_num
  have h3 : (1 : K) + 1 = (-1 : K) + 1 := by rw [h]
  rw [h2, h3, neg_add_cancel]

/-- 特征判据双向：`2 = 0 ↔ -1 = 1`。 -/
theorem two_eq_zero_iff_neg_one_eq_one {K : Type} [Field K] :
    (2 : K) = 0 ↔ (-1 : K) = 1 :=
  ⟨neg_one_eq_one_of_two_eq_zero, two_eq_zero_of_neg_one_eq_one⟩

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]

/-- 退化档下 `unitSqSetoid` 就是相等关系：每个 `±` 类只剩一个元素。 -/
theorem unitSqSetoid_r_iff_eq_of_neg_one (h : (-1 : K) = 1) {z w : Kˣ} :
    (unitSqSetoid K).r z w ↔ z = w := by
  rw [unitSqSetoid_r]
  constructor
  · rintro (h1 | h1)
    · exact h1
    · rw [← neg_one_mul (w : K), h, one_mul] at h1
      exact Units.ext h1
  · intro h1; left; exact h1

/-! ## §193.2 作用平凡化 -/

/-- 退化档下取负是恒等。 -/
theorem neg_eq_self_of_neg_one (h : (-1 : K) = 1) (u : Kˣ) : -u = u := by
  apply Units.ext
  rw [val_neg_unit]
  rw [← neg_one_mul (u : K), h, one_mul]

/-- 退化档下符号同态 `ℤ/2 → Kˣ` 恒等于 `1`。 -/
theorem toSign_eq_one_of_neg_one (h : (-1 : K) = 1) (z : Multiplicative (ZMod 2)) :
    toSign K z = 1 := by
  rcases mult_zmod_two_eq_one_or z with hz | hz
  · rw [hz]; exact toSign_one
  · rw [hz, toSign_ofAdd_one]
    exact Units.ext h

/-- 退化档下作用恒等：每个群元素都固定每个单位。 -/
theorem smul_eq_self_of_neg_one (h : (-1 : K) = 1) (z : Multiplicative (ZMod 2))
    (u : Kˣ) : z • u = u := by
  show toSign K z * u = u
  rw [toSign_eq_one_of_neg_one h z, one_mul]

/-! ## §193.3 轨道塌成单点 -/

/-- 退化档下每条轨道都是单点集。 -/
theorem orbit_eq_singleton_of_neg_one (h : (-1 : K) = 1) (u : Kˣ) :
    MulAction.orbit (Multiplicative (ZMod 2)) u = {u} := by
  ext v
  rw [mem_orbit, Set.mem_singleton_iff]
  constructor
  · rintro (h1 | h1)
    · exact h1
    · rw [h1]; exact neg_eq_self_of_neg_one h u
  · intro h1; left; exact h1

/-- 退化档下轨长恒为 1（对照 §192 非退化档的 `orbit_ncard_two`）。 -/
theorem orbit_ncard_one_of_neg_one (h : (-1 : K) = 1) (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1 := by
  rw [orbit_eq_singleton_of_neg_one h]
  exact Set.ncard_singleton u

/-! ## §193.4 稳定子与作用核双双顶满 -/

/-- 退化档下每个点的稳定子都是整个作用群。 -/
theorem stabilizer_eq_top_of_neg_one (h : (-1 : K) = 1) (u : Kˣ) :
    MulAction.stabilizer (Multiplicative (ZMod 2)) u = ⊤ := by
  ext z
  constructor
  · intro _; exact Subgroup.mem_top z
  · intro _; rw [MulAction.mem_stabilizer_iff]; exact smul_eq_self_of_neg_one h z u

/-- 退化档下作用核是整个作用群：作用是平凡同态。 -/
theorem ker_eq_top_of_neg_one (h : (-1 : K) = 1) : (toSign K).ker = ⊤ := by
  ext z
  constructor
  · intro _; exact Subgroup.mem_top z
  · intro _; rw [MonoidHom.mem_ker]; exact toSign_eq_one_of_neg_one h z

/-! ## §193.5 商与计数 -/

/-- 退化档下 `Kˣ/±` 与 `Kˣ` 同构：`±` 商不再折叠任何东西。 -/
noncomputable def signQuotEquivSelfOfNegOne (h : (-1 : K) = 1) :
    Quotient (unitSqSetoid K) ≃ Kˣ where
  toFun q := Quotient.liftOn q (fun u => u) (by
    intro a b hab
    exact (unitSqSetoid_r_iff_eq_of_neg_one h).1 hab)
  invFun u := Quotient.mk (unitSqSetoid K) u
  left_inv q := by
    induction q using Quotient.inductionOn with
    | h u => rfl
  right_inv u := rfl

/-- 退化档下 `±` 商基数等于 `|K| − 1`（对照非退化档的 `(q−1)/2`）。 -/
theorem signQuotient_ncard_of_neg_one (h : (-1 : K) = 1) :
    Nat.card (Quotient (unitSqSetoid K)) = Fintype.card K - 1 := by
  rw [Nat.card_congr (signQuotEquivSelfOfNegOne h)]
  exact card_units_nat_eq

/-- 退化档下作用轨道数等于 `|K| − 1`。 -/
theorem orbit_quotient_ncard_neg_one (h : (-1 : K) = 1) :
    Nat.card (Quotient (MulAction.orbitRel (Multiplicative (ZMod 2)) Kˣ))
      = Fintype.card K - 1 := by
  rw [Nat.card_congr (orbitQuotEquivSignQuot (K := K))]
  exact signQuotient_ncard_of_neg_one h

/-- 退化档下的轨道空间读数：`orbitCount K = 3 + (|K| − 1)`。 -/
theorem orbitCount_neg_one (h : (-1 : K) = 1) :
    orbitCount K = 3 + (Fintype.card K - 1) := by
  rw [orbitCount_eq_three_add_action_orbits, orbit_quotient_ncard_neg_one h]

/-- 同一读数的紧形式：`orbitCount K = |K| + 2`。 -/
theorem orbitCount_neg_one_eq_card_add_two (h : (-1 : K) = 1) :
    orbitCount K = Fintype.card K + 2 := by
  have hpos : 0 < Fintype.card K := Fintype.card_pos
  rw [orbitCount_neg_one h]
  omega

/-- `CharP K 2` 直接给出同一计数（不显式传 `-1 = 1`）。 -/
theorem orbitCount_charP_two [CharP K 2] : orbitCount K = Fintype.card K + 2 :=
  orbitCount_neg_one_eq_card_add_two (neg_one_eq_one_of_charP_two (K := K))

/-! ## §193.6 三个双向判据：退化 ⟺ 特征 2 -/

/-- 全部轨道都是单点集 ⟺ `-1 = 1`。反向取 `u = 1`，`-1` 落在 `orbit 1 = {1}` 里。 -/
theorem forall_orbit_singleton_iff :
    (∀ u : Kˣ, MulAction.orbit (Multiplicative (ZMod 2)) u = {u}) ↔ (-1 : K) = 1 := by
  constructor
  · intro H
    have h1 : (-1 : Kˣ) ∈ MulAction.orbit (Multiplicative (ZMod 2)) (1 : Kˣ) := by
      rw [mem_orbit]
      exact Or.inr rfl
    rw [H 1, Set.mem_singleton_iff] at h1
    have h2 : ((-1 : Kˣ) : K) = ((1 : Kˣ) : K) := Units.ext_iff.1 h1
    simpa [val_neg_unit] using h2
  · intro h u
    exact orbit_eq_singleton_of_neg_one h u

/-- 作用恒等 ⟺ `-1 = 1`。反向取 `z = ofAdd 1`、`u = 1`。 -/
theorem forall_smul_eq_self_iff :
    (∀ (z : Multiplicative (ZMod 2)) (u : Kˣ), z • u = u) ↔ (-1 : K) = 1 := by
  constructor
  · intro H
    have h1 := H (Multiplicative.ofAdd 1) (1 : Kˣ)
    change toSign K (Multiplicative.ofAdd 1) * 1 = 1 at h1
    rw [toSign_ofAdd_one, mul_one] at h1
    exact Units.ext_iff.1 h1
  · intro h z u
    exact smul_eq_self_of_neg_one h z u

/-- 作用核顶满 ⟺ `-1 = 1`。 -/
theorem ker_eq_top_iff : (toSign K).ker = ⊤ ↔ (-1 : K) = 1 := by
  constructor
  · intro H
    have h1 : Multiplicative.ofAdd (1 : ZMod 2) ∈ (toSign K).ker := by
      rw [H]; exact Subgroup.mem_top _
    rw [MonoidHom.mem_ker, toSign_ofAdd_one] at h1
    exact Units.ext_iff.1 h1
  · intro h
    exact ker_eq_top_of_neg_one h

/-! ## §193.7 汇总判据 -/

/-- §193 五合取：判据等价、轨长 1、稳定子顶满、核顶满、读数 `|K| + 2`。 -/
theorem char_two_degeneration_verdict :
    ((∀ u : Kˣ, MulAction.orbit (Multiplicative (ZMod 2)) u = {u}) ↔ (-1 : K) = 1)
    ∧ ((toSign K).ker = ⊤ ↔ (-1 : K) = 1)
    ∧ (∀ (_h : (-1 : K) = 1) (u : Kˣ),
        (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1)
    ∧ (∀ (_h : (-1 : K) = 1) (u : Kˣ),
        MulAction.stabilizer (Multiplicative (ZMod 2)) u = ⊤)
    ∧ (∀ (_h : (-1 : K) = 1), orbitCount K = Fintype.card K + 2) :=
  ⟨forall_orbit_singleton_iff, ker_eq_top_iff, orbit_ncard_one_of_neg_one,
    stabilizer_eq_top_of_neg_one, orbitCount_neg_one_eq_card_add_two⟩

end MUFPF.CharTwoDegeneration