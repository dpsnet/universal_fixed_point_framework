/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §152 作用核即特征 2 判据：忠实性 ⟺ `(−1 : K) ≠ 1`

## 内容

1. `act_one_neg`：`(1, −1) • (b,c) = (−b, c)`；`act_one_neg_eq_self_iff`、`act_one_neg_self_of_char_two`。
2. `one_neg_ne_one`：`(1,−1) ≠ 1`（在 `Kˣ × ℤˣ` 里）。
3. ★★★★ `faithful_of_ne_one`：`(−1:K) ≠ 1` 时作用忠实（逐点固定 ⟹ 群元为 1）。
4. ★★★★ `not_faithful_of_char_two`：`(−1:K) = 1` 时 `(1,−1)` 逐点固定。
5. ★★★★ `faithful_iff`：忠实 ⟺ `(−1:K) ≠ 1`。
6. ★★★★ `mem_kernel_iff`：核成员的分类——或为 `1`，或为 `(1,−1)` 且 `(−1:K) = 1`。
7. `kernel_mem_stab_of_char_two`：特征 2 下核含于每个稳定子。
8. `action_kernel_verdict`：判决合取。

## 判决

1. **§140–§142 的「特征 2 稳定子变大」不是轨道结构变化，而是核变大**：特征 2 下 `(1,−1)` 把
   `(b,c)` 送到 `(−b,c) = (b,c)`，它对**每个**点都固定，故落在所有稳定子里；奇特征下它只在两轴上固定。
   于是「一般点稳定子 1 → 2」与「群阶固定」同时发生，轨道大小因此从 `2|Kˣ|` 降到 `|Kˣ|`——
   两份表（§142）本来就该这样读：变的是分母，不是轨道。
2. **作用忠实性给出一个纯代数的特征 2 判别**：`∀ g, (∀ p, g • p = p) → g = 1` ⟺ `(−1:K) ≠ 1`。
   这比「`2 = 0`」更贴近作用层：它说的不是域的元素加法退化，而是**符号因子在 `K` 里看不见了**。
3. **核的分类是二元的**：核要么平凡，要么恰为 `{1, (1,−1)}`；不存在第三种可能。

## 诚实边界

1. 只讨论 `act` 这一个作用；`K × K` 上其它可能的作用（例如 `Kˣ` 单独作用）不在本批范围。
2. 核的基数（`Nat.card {g // ∀ p, act g p = p}`）未单独成定理：把「逐点固定」做成子类型需要
   `∀ p` 在有限型上的可判定性，本批改用 `mem_kernel_iff` 的成员分类替代。
3. 未证明「核等于所有稳定子之交」的一般陈述，只给 `⊆`（特征 2 一支）。
4. 与 §141 `orbit_card_char_two` 的连接走 `Nat.card` 口径，未在 `Fintype.card` 层重述。
-/

import MUFPFormalization.StabilizerExact
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.ActionKernel

universe u

open MUFPF.OrbitAction MUFPF.OrbitStabilizer

variable {K : Type u} [Field K]

/-! ## 符号因子 `(1, −1)` 的作用 -/

/-- ★★★★ `(1, −1)` 只把第一坐标变号。 -/
theorem act_one_neg (p : K × K) :
    act ((1 : Kˣ), (-1 : ℤˣ)) p = (-p.1, p.2) := by
  obtain ⟨b, c⟩ := p
  have hneg : (((-1 : ℤˣ)) : ℤ) = -1 := rfl
  show act ((1 : Kˣ), (-1 : ℤˣ)) (b, c) = (-b, c)
  simp only [act, Prod.fst, Prod.snd, Units.val_one, hneg, Int.cast_neg, Int.cast_one,
    neg_one_mul, one_mul, div_one]

/-- ★★★★ `(1, −1)` 固定某点 ⟺ 该点第一坐标满足 `−b = b`。 -/
theorem act_one_neg_eq_self_iff (p : K × K) :
    act ((1 : Kˣ), (-1 : ℤˣ)) p = p ↔ -p.1 = p.1 := by
  rw [act_one_neg]
  constructor
  · intro h
    exact (Prod.ext_iff.mp h).1
  · intro h
    exact Prod.ext h rfl

/-- 特征 2 下 `(1, −1)` 固定每一点。 -/
theorem act_one_neg_self_of_char_two (h : (-1 : K) = 1) (p : K × K) :
    act ((1 : Kˣ), (-1 : ℤˣ)) p = p := by
  rw [act_one_neg_eq_self_iff]
  show -p.1 = p.1
  rw [← neg_one_mul, h, one_mul]

/-- 奇特征下 `−b = b` 只能当 `b = 0`。 -/
theorem neg_eq_self_iff_eq_zero (h : (-1 : K) ≠ 1) (b : K) : -b = b ↔ b = 0 := by
  constructor
  · intro hb
    have hsum : b + b = 0 := (neg_eq_iff_add_eq_zero).mp hb
    have h2 : (2 : K) * b = 0 := by rw [two_mul]; exact hsum
    rcases mul_eq_zero.mp h2 with hz | hb0
    · exact absurd (MUFPF.CharTwoCollapse.neg_one_eq_one_iff_two_eq_zero.mpr hz) h
    · exact hb0
  · intro hb
    rw [hb, neg_zero]

/-- ★★★★ 符号因子 `(1,−1)` 固定某点 ⟺ `(−1:K) = 1` 或该点落在纵轴（第一坐标为零）。 -/
theorem mem_stab_one_neg_iff (p : K × K) :
    ((1 : Kˣ), (-1 : ℤˣ)) ∈ MulAction.stabilizer (Kˣ × ℤˣ) p ↔
      ((-1 : K) = 1 ∨ p.1 = 0) := by
  rw [MulAction.mem_stabilizer_iff]
  show act ((1 : Kˣ), (-1 : ℤˣ)) p = p ↔ ((-1 : K) = 1 ∨ p.1 = 0)
  rw [act_one_neg_eq_self_iff]
  constructor
  · intro hb
    by_cases hc : (-1 : K) = 1
    · exact Or.inl hc
    · exact Or.inr ((neg_eq_self_iff_eq_zero hc p.1).mp hb)
  · rintro (hc | hb)
    · rw [← neg_one_mul, hc, one_mul]
    · rw [hb, neg_zero]

/-- `(1,−1)` 不是单位元。 -/
theorem one_neg_ne_one : ((1 : Kˣ), (-1 : ℤˣ)) ≠ (1 : Kˣ × ℤˣ) := by
  intro h
  have h2 : ((-1 : ℤˣ)) = (1 : ℤˣ) := congrArg Prod.snd h
  have h3 : ((-1 : ℤ)) = (1 : ℤ) := congrArg (fun u : ℤˣ => (u : ℤ)) h2
  norm_num at h3

/-! ## 忠实性判别 -/

/-- `ℤˣ` 的 `−1` 落到 `ℤ` 仍是 `−1`。 -/
theorem unitsInt_neg_one : (((-1 : ℤˣ)) : ℤ) = -1 := rfl

/-- ★★★★ 奇特征（`(−1:K) ≠ 1`）下作用忠实。 -/
theorem faithful_of_ne_one (h : (-1 : K) ≠ 1) :
    ∀ g : Kˣ × ℤˣ, (∀ p : K × K, act g p = p) → g = 1 := by
  intro g hg
  obtain ⟨z, e⟩ := g
  -- 第二坐标 `(0,1)` 定出 `z = 1`
  have h2 : (1 : K) / (z : K) = 1 := by
    have := congrArg Prod.snd (hg ((0 : K), (1 : K)))
    simpa only [act, Prod.snd, mul_zero, zero_div] using this
  have hz : (z : K) = 1 := ((div_eq_one_iff_eq (Units.ne_zero z)).mp h2).symm
  -- 第一坐标 `(1,0)` 定出 `e` 的 `K`-像为 1
  have h1 : (((e : ℤ) : K)) = 1 := by
    have hh := congrArg Prod.fst (hg ((1 : K), (0 : K)))
    simp only [act, Prod.fst, zero_div, mul_one, hz, one_mul] at hh
    exact hh
  -- `e = ±1`；负支与 `(−1:K) ≠ 1` 冲突
  have he1 : e = 1 := by
    rcases Int.units_eq_one_or e with hs | hs
    · exact hs
    · exfalso
      rw [hs] at h1
      rw [unitsInt_neg_one, Int.cast_neg, Int.cast_one] at h1
      exact h h1
  subst he1
  exact Prod.ext (Units.ext hz) rfl

/-- ★★★★ 特征 2 下作用不忠实：`(1,−1)` 逐点固定。 -/
theorem not_faithful_of_char_two (h : (-1 : K) = 1) :
    ¬ ∀ g : Kˣ × ℤˣ, (∀ p : K × K, act g p = p) → g = 1 := by
  intro hf
  exact one_neg_ne_one (hf _ (fun p => act_one_neg_self_of_char_two h p))

/-- ★★★★ 忠实 ⟺ `(−1:K) ≠ 1`。 -/
theorem faithful_iff :
    (∀ g : Kˣ × ℤˣ, (∀ p : K × K, act g p = p) → g = 1) ↔ (-1 : K) ≠ 1 := by
  constructor
  · intro hf
    by_contra h
    exact not_faithful_of_char_two h hf
  · intro h
    exact faithful_of_ne_one h

/-! ## 核的分类 -/

/-- ★★★★ 核只有两种成员：`1`，或特征 2 下的 `(1,−1)`。 -/
theorem mem_kernel_iff (g : Kˣ × ℤˣ) :
    (∀ p : K × K, act g p = p) ↔
      g = 1 ∨ (g = ((1 : Kˣ), (-1 : ℤˣ)) ∧ (-1 : K) = 1) := by
  constructor
  · intro hg
    obtain ⟨z, e⟩ := g
    have h2 : (1 : K) / (z : K) = 1 := by
      have := congrArg Prod.snd (hg ((0 : K), (1 : K)))
      simpa only [act, Prod.snd, mul_zero, zero_div] using this
    have hz : (z : K) = 1 := ((div_eq_one_iff_eq (Units.ne_zero z)).mp h2).symm
    have hz1 : z = 1 := Units.ext hz
    subst hz1
    have h1 : (((e : ℤ) : K)) = 1 := by
      have hh := congrArg Prod.fst (hg ((1 : K), (0 : K)))
      simp only [act, Prod.fst, zero_div, mul_one, one_mul, Units.val_one] at hh
      exact hh
    rcases Int.units_eq_one_or e with hs | hs
    · exact Or.inl (by rw [hs]; rfl)
    · refine Or.inr ⟨by rw [hs], ?_⟩
      rw [hs] at h1
      rw [unitsInt_neg_one, Int.cast_neg, Int.cast_one] at h1
      exact h1
  · rintro (h | ⟨h, hc⟩)
    · subst h
      intro p
      exact one_smul (Kˣ × ℤˣ) p
    · subst h
      exact fun p => act_one_neg_self_of_char_two hc p

/-- 特征 2 下核含于每个稳定子。 -/
theorem kernel_mem_stab_of_char_two (h : (-1 : K) = 1) (p : K × K) :
    ((1 : Kˣ), (-1 : ℤˣ)) ∈ MulAction.stabilizer (Kˣ × ℤˣ) p :=
  MulAction.mem_stabilizer_iff.mpr (act_one_neg_self_of_char_two h p)

/-- 判决合取：符号因子作用 ∧ 忠实性判别 ∧ 核分类 ∧ 核含于稳定子 ∧ 符号因子固定判别。 -/
theorem action_kernel_verdict :
    (∀ p : K × K, act ((1 : Kˣ), (-1 : ℤˣ)) p = (-p.1, p.2)) ∧
      ((∀ g : Kˣ × ℤˣ, (∀ p : K × K, act g p = p) → g = 1) ↔ (-1 : K) ≠ 1) ∧
      (∀ g : Kˣ × ℤˣ, (∀ p : K × K, act g p = p) ↔
        g = 1 ∨ (g = ((1 : Kˣ), (-1 : ℤˣ)) ∧ (-1 : K) = 1)) ∧
      ((-1 : K) = 1 → ∀ p : K × K,
        ((1 : Kˣ), (-1 : ℤˣ)) ∈ MulAction.stabilizer (Kˣ × ℤˣ) p) ∧
      (∀ p : K × K, ((1 : Kˣ), (-1 : ℤˣ)) ∈ MulAction.stabilizer (Kˣ × ℤˣ) p ↔
        ((-1 : K) = 1 ∨ p.1 = 0)) :=
  ⟨act_one_neg, faithful_iff, mem_kernel_iff, kernel_mem_stab_of_char_two,
    mem_stab_one_neg_iff⟩

end MUFPF.ActionKernel
