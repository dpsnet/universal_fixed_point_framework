/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §139 轨道即群作用轨道：`Kˣ × ℤˣ` 对 `K × K` 的 `MulAction` 与 `orbitRel = ms`

## 内容

1. `act`：`(z, ε) • (b, c) = (ε * (z * b), c / z)`；`instSmul`／`instMulAction`（单位律与复合律）。
2. `act_zero`：原点固定。
3. ★★★★ `moveK_iff_exists_act`：`moveK` 的 `∃ z ≠ 0` 写法与作用轨道写法逐点等价。
4. ★★★★ `orbitRel_iff`／`orbitRel_eq_ms`：`MulAction.orbitRel (Kˣ × ℤˣ) (K × K) = ms K`。
5. `orbitQuotEquiv`：作用轨道商 ≃ 全空间轨道商。
6. ★★★ `orbit_card_via_action`：`#(作用轨道) = 3 + #(K\*/±)`。
7. `orbit_action_verdict`：判决合取。

## 判决

1. **「轨道」不再是等价关系的名字，而是群作用的像**：`moveK` 里那个裸的 `∃ z ≠ 0` 与两个符号分支
   `b' = ±(z b)` 被合并成同一个 `SMul`——`z` 来自 `Kˣ`、`±` 来自 `ℤˣ`，二者直积成作用群。
   §132.7-b 起挂账的「`MulAction` 未形式化」由此关闭。
2. **符号位是群的第二个因子，不是关系的第二个分支**：`ℤˣ` 只作用于第一坐标，第二坐标吃 `z⁻¹`；
   `moveK` 的两个 `∨` 分支正是 `ε = ±1` 的两个取值。
3. **§138 的闭式现在挂在真轨道上**：`#(orbitRel 商) = 3 + #(K\*/±)` 经 `orbitQuotEquiv` 与
   §134 的类型级直和搬运，不再借用「标签划分」这一中间层的名字。

## 诚实边界

1. 作用群取直积 `Kˣ × ℤˣ`：`ℤˣ` 与 `Kˣ` 交换，半直积退化为直积，故未写半直积形式。
2. 稳定子未形式化：本批只给 `orbitRel = ms`；`stabilizer`／轨道-稳定子计数未做。
3. `instSmul`／`instMulAction` 于 §139 先作 `local instance`，§140 起升为**全局实例**：`K × K` 上
   `Kˣ × ℤˣ` 这条作用对任意域 `K` 一律可用（`K × K` 上本无其它同类作用，故无实例歧义）。
4. `[DecidableEq K]` 仍由 `ms`／`gtag` 一侧带入，非实质。
-/

import MUFPFormalization.ScalarAxisSplit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.OrbitAction

universe u

open MUFPF.ZeroClassFieldGeneric
open MUFPF.FieldOrbitComplete
open MUFPF.NonzeroParamSpace

variable {K : Type*} [Field K]

/-! ## 作用 -/

/-- 作用：`(z, ε) • (b, c) = (ε * (z * b), c / z)`。 -/
def act (g : Kˣ × ℤˣ) (p : K × K) : K × K :=
  (((g.2 : ℤ) : K) * ((g.1 : K) * p.1), p.2 / (g.1 : K))

instance instSmul : SMul (Kˣ × ℤˣ) (K × K) := ⟨act⟩

instance instMulAction : MulAction (Kˣ × ℤˣ) (K × K) where
  toSMul := instSmul
  one_smul := by
    intro p
    obtain ⟨a, b⟩ := p
    show act ((1 : Kˣ), (1 : ℤˣ)) (a, b) = (a, b)
    simp [act]
  mul_smul := by
    intro g h p
    obtain ⟨z1, e1⟩ := g
    obtain ⟨z2, e2⟩ := h
    obtain ⟨a, b⟩ := p
    show act ((z1, e1) * (z2, e2)) (a, b) = act (z1, e1) (act (z2, e2) (a, b))
    rw [Prod.mk_mul_mk]
    simp only [act, Prod.fst, Prod.snd, Prod.mk.injEq, Units.val_mul, Int.cast_mul]
    constructor
    · ring
    · rw [div_div, mul_comm (↑z2 : K) (↑z1 : K)]

/-- 作用在原点上是固定的。 -/
theorem act_zero (g : Kˣ × ℤˣ) : g • ((0 : K), (0 : K)) = (0, 0) := by
  show act g (0, 0) = (0, 0)
  simp [act]

/-! ## 与 `moveK` 的逐点等价 -/

/-- ★★★★ `moveK` 的「裸 `∃ z ≠ 0`」写法 ⟺ 作用轨道写法。 -/
theorem moveK_iff_exists_act (b c b' c' : K) :
    moveK b c b' c' ↔ ∃ g : Kˣ × ℤˣ, g • (b, c) = (b', c') := by
  have hneg : (((-1 : ℤˣ)) : ℤ) = -1 := rfl
  constructor
  · rintro ⟨z, hz, h | h⟩
    · refine ⟨(Units.mk0 z hz, 1), ?_⟩
      show act (Units.mk0 z hz, (1 : ℤˣ)) (b, c) = (b', c')
      simp only [act, Prod.fst, Prod.snd, Units.val_mk0, Units.val_one, Int.cast_one, one_mul,
        Prod.mk.injEq]
      exact ⟨h.1.symm, h.2.symm⟩
    · refine ⟨(Units.mk0 z hz, -1), ?_⟩
      show act (Units.mk0 z hz, (-1 : ℤˣ)) (b, c) = (b', c')
      simp only [act, Prod.fst, Prod.snd, Units.val_mk0, hneg, Int.cast_neg, Int.cast_one,
        neg_one_mul, Prod.mk.injEq]
      exact ⟨h.1.symm, h.2.symm⟩
  · rintro ⟨g, hg⟩
    have hz : (g.1 : K) ≠ 0 := by
      intro h0
      have h1 : (g.1 : K) * ((g.1 : K))⁻¹ = 1 := by
        simpa using congrArg (fun u : Kˣ => (u : K)) (Units.mul_inv g.1)
      rw [h0, zero_mul] at h1
      exact one_ne_zero h1.symm
    have hgc : act g (b, c) = (b', c') := hg
    have h1 : ((g.2 : ℤ) : K) * ((g.1 : K) * b) = b' := by
      have := congrArg Prod.fst hgc
      simpa only [act, Prod.fst] using this
    have h2 : c / (g.1 : K) = c' := by
      have := congrArg Prod.snd hgc
      simpa only [act, Prod.snd] using this
    have hε : ((g.2 : ℤ) : K) = 1 ∨ ((g.2 : ℤ) : K) = -1 := by
      have h0 : ((g.2 : ℤ)) = 1 ∨ ((g.2 : ℤ)) = -1 := by
        rcases Int.units_eq_one_or g.2 with hs | hs
        · exact Or.inl (by rw [hs]; rfl)
        · exact Or.inr (by rw [hs]; rfl)
      rcases h0 with hs | hs
      · exact Or.inl (by rw [hs, Int.cast_one])
      · exact Or.inr (by rw [hs, Int.cast_neg, Int.cast_one])
    rcases hε with hε | hε
    · refine ⟨(g.1 : K), hz, Or.inl ⟨?_, h2.symm⟩⟩
      rw [← h1, hε, one_mul]
    · refine ⟨(g.1 : K), hz, Or.inr ⟨?_, h2.symm⟩⟩
      rw [← h1, hε, neg_one_mul]

/-! ## 轨道关系 = `ms` -/

/-- ★★★★ 轨道关系逐点等于 `ms`。 -/
theorem orbitRel_iff (K : Type*) [Field K] [DecidableEq K] (p q : K × K) :
    (MulAction.orbitRel (Kˣ × ℤˣ) (K × K)) p q ↔ (ms K) p q := by
  rw [MulAction.orbitRel_apply]
  constructor
  · rintro ⟨g, hg⟩
    exact moveK_symm ((moveK_iff_exists_act q.1 q.2 p.1 p.2).mpr ⟨g, hg⟩)
  · intro h
    obtain ⟨g, hg⟩ := (moveK_iff_exists_act p.1 p.2 q.1 q.2).mp h
    refine ⟨g⁻¹, ?_⟩
    calc g⁻¹ • (q.1, q.2) = g⁻¹ • (g • (p.1, p.2)) := by rw [hg]
      _ = (p.1, p.2) := inv_smul_smul g (p.1, p.2)
      _ = p := rfl

/-- ★★★★ 群作用的轨道关系恰是 `ms`。 -/
theorem orbitRel_eq_ms (K : Type*) [Field K] [DecidableEq K] :
    MulAction.orbitRel (Kˣ × ℤˣ) (K × K) = ms K :=
  Setoid.ext (orbitRel_iff K)

/-- 作用轨道商与全空间轨道商同构。 -/
def orbitQuotEquiv (K : Type*) [Field K] [DecidableEq K] :
    Quotient (MulAction.orbitRel (Kˣ × ℤˣ) (K × K)) ≃ Quotient (ms K) :=
  orbitRel_eq_ms K ▸ Equiv.refl _

/-! ## 闭式搬运 -/

/-- ★★★ `#(作用轨道) = 3 + #(K\*/±)`。 -/
theorem orbit_card_via_action (K : Type*) [Field K] [DecidableEq K] [Fintype K] :
    Fintype.card (Quotient (MulAction.orbitRel (Kˣ × ℤˣ) (K × K))) =
      3 + Fintype.card (Quotient (neSetoid K)) := by
  have e1 : Fintype.card (Quotient (MulAction.orbitRel (Kˣ × ℤˣ) (K × K))) =
      Fintype.card (Quotient (ms K)) := Fintype.card_congr (orbitQuotEquiv K)
  have e2 : Fintype.card (Quotient (ms K)) =
      Fintype.card (Fin 3 ⊕ Quotient (neSetoid K)) :=
    Fintype.card_congr (orbit_space_equiv_three_plus_ne K)
  have e3 : Fintype.card (Fin 3 ⊕ Quotient (neSetoid K)) =
      3 + Fintype.card (Quotient (neSetoid K)) := by
    rw [Fintype.card_sum, Fintype.card_fin]
  exact e1.trans (e2.trans e3)

/-- 判决合取：轨道关系归位 ∧ 逐点等价 ∧ 闭式。 -/
theorem orbit_action_verdict (K : Type*) [Field K] [DecidableEq K] [Fintype K] :
    (MulAction.orbitRel (Kˣ × ℤˣ) (K × K) = ms K) ∧
      (∀ b c b' c' : K, moveK b c b' c' ↔ ∃ g : Kˣ × ℤˣ, g • (b, c) = (b', c')) ∧
      (Fintype.card (Quotient (MulAction.orbitRel (Kˣ × ℤˣ) (K × K))) =
        3 + Fintype.card (Quotient (neSetoid K))) :=
  ⟨orbitRel_eq_ms K, moveK_iff_exists_act, orbit_card_via_action K⟩

end MUFPF.OrbitAction
