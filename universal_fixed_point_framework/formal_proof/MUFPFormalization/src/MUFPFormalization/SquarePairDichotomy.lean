/-
# `SquarePairDichotomy`（§178，第 229 批）：`±` 对里恰好一元是平方——判别降到「逐对选代表」

## 定位

§170–§177 把「平方根计数」「平方值集的势」全部机检，但**「哪些 `c` 是平方」始终没有结构化回答**：
只有「`-1` 是否平方」被 §170–§171 闭成 `4 ∣ q−1` 判据，一般 `c` 仍空白。
本批不再追逐元判别，而把判别的**粒度**降一级：证明在 `(2:K) ≠ 0` 且 `-1 ∉ S` 时，
对每个非零 `x`，`x` 与 `-x` **恰好有一个**在 `S` 里（`(-x) ∈ S ↔ x ∉ S`）。
于是「`c` 是否平方」只剩「在 `±` 对里选哪一元」——这正是 §114 的 `±` 标号商，
即判别是从 `Kˣ` 到 `Kˣ/±` 的一个截面，而不是逐元函数。

## 结果

1. ★★★★`mem_sqImageSet_iff_mem_sqSubgroup`：`(z:K) ∈ S ↔ z ∈ H`（把 `K` 侧与群侧成员对齐）；
2. ★★★★`sqSubgroup_index_eq_two`：`(2:K) ≠ 0 → H.index = 2`；
3. ★★★★★`neg_mem_sqImageSet_iff_not`：`(2:K) ≠ 0 → (-1:K) ∉ S → (-x ∈ S ↔ x ∉ S)`；
4. ★★★★`exactly_one_mem`：同上前提下 `(x ∈ S ∧ -x ∉ S) ∨ (x ∉ S ∧ -x ∈ S)`；
5. ★★★★`mem_or_neg_mem`：同上前提下 `x ∈ S ∨ -x ∈ S`；
6. ★★★★`mul_mem_sqImageSet`：`S` 对乘法封闭；
7. ★★★★`neg_mem_sqImageSet_iff_of_neg_one_mem`：`-1 ∈ S → (-x ∈ S ↔ x ∈ S)`（整对同侧）；
8. ★★★★`sq_pair_dichotomy_verdict`：五合取判决。

## 诚实边界（§178.6）

- `-1 ∉ S` 的前提在本模块里作为**假设**接收（§170 已给 `¬ 4 ∣ q−1 → -1 ∉ S` 的机检形式，
  但本批不重复接那条链，也不断言「何时 `-1 ∉ S`」）；
- 「选哪个代表」这个**截面函数**本身没有构造（需要二次特征或枚举），本批只证「二选一」这一结构事实；
- `K` 的 `F₂`-向量空间结构、`Fin n` 参数化、`(p, n)` 唯一性照旧挂账。
-/

import MUFPFormalization.SquareImageHalf
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SquareImageHalf

namespace MUFPF.SquarePairDichotomy

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. `K` 侧与群侧成员对齐 -/

/-- ★★★★ `(z:K)` 在平方值集里 ⟺ `z` 在平方子群里。 -/
theorem mem_sqImageSet_iff_mem_sqSubgroup (z : Kˣ) :
    ((z : K) ∈ sqImageSet K) ↔ z ∈ sqSubgroup K := by
  constructor
  · rintro ⟨w, hw⟩
    have hz : z = sqUnits K w := Units.ext hw
    rw [hz]
    exact (mem_sqSubgroup_iff (K := K) (sqUnits K w)).2 ⟨w, rfl⟩
  · intro hz
    obtain ⟨w, hw⟩ := (mem_sqSubgroup_iff (K := K) z).1 hz
    exact ⟨w, by rw [← hw]; rfl⟩

/-- ★★★★ `-1` 在值集里 ⟺ `-1` 在子群里。 -/
theorem neg_one_mem_sqImageSet_iff :
    ((-1 : K) ∈ sqImageSet K) ↔ (-1 : Kˣ) ∈ sqSubgroup K :=
  mem_sqImageSet_iff_mem_sqSubgroup (K := K) (-1)

/-! ## 2. 奇特征下指数为 2 -/

/-- ★★★★ 奇特征：平方子群的指数为 2（等价于 `Kˣ/H ≅ ℤ/2`）。 -/
theorem sqSubgroup_index_eq_two (h2 : (2 : K) ≠ 0) : (sqSubgroup K).index = 2 := by
  have hc := (sqSubgroup K).card_mul_index
  have hk := ker_card_mul_range_card (K := K)
  rw [ker_card_of_odd (K := K) h2] at hk
  have key : Nat.card ↥(sqSubgroup K) * (sqSubgroup K).index
      = Nat.card ↥(sqSubgroup K) * 2 := by
    rw [hc, ← hk, Nat.mul_comm]
  exact Nat.eq_of_mul_eq_mul_left Nat.card_pos key

/-! ## 3. `±` 二分（`-1` 非平方时两侧互补） -/

/-- ★★★★★ 奇特征且 `-1 ∉ S`：`-x ∈ S ↔ x ∉ S`——`±` 对里恰好一元是平方。 -/
theorem neg_mem_sqImageSet_iff_not (h2 : (2 : K) ≠ 0)
    (hneg : (-1 : K) ∉ sqImageSet K) (z : Kˣ) :
    ((-(z : K)) ∈ sqImageSet K) ↔ ¬ ((z : K) ∈ sqImageSet K) := by
  have hH : (-1 : Kˣ) ∉ sqSubgroup K := by
    intro h
    exact hneg (neg_one_mem_sqImageSet_iff (K := K).2 h)
  have hm := Subgroup.mul_mem_iff_of_index_two (sqSubgroup_index_eq_two (K := K) h2)
    (a := (-1 : Kˣ)) (b := z)
  have hcoe : (((-1 : Kˣ) * z : Kˣ) : K) = -(z : K) := by
    rw [Units.val_mul]
    simp
  rw [← hcoe, mem_sqImageSet_iff_mem_sqSubgroup, mem_sqImageSet_iff_mem_sqSubgroup, hm]
  simp [hH]

/-- ★★★★ 同上前提下：`x` 与 `-x` 中恰好一元在 `S` 里。 -/
theorem exactly_one_mem (h2 : (2 : K) ≠ 0)
    (hneg : (-1 : K) ∉ sqImageSet K) {x : K} (hx : x ≠ 0) :
    (x ∈ sqImageSet K ∧ -x ∉ sqImageSet K) ∨
    (x ∉ sqImageSet K ∧ -x ∈ sqImageSet K) := by
  have key := neg_mem_sqImageSet_iff_not (K := K) h2 hneg (Units.mk0 x hx)
  have hcoe : ((Units.mk0 x hx : Kˣ) : K) = x := rfl
  rw [hcoe] at key
  by_cases h : x ∈ sqImageSet K
  · exact Or.inl ⟨h, fun hn => (key.mp hn) h⟩
  · exact Or.inr ⟨h, key.mpr h⟩

/-- ★★★★ 同上前提下：非零元与其相反数至少一元在 `S` 里。 -/
theorem mem_or_neg_mem (h2 : (2 : K) ≠ 0)
    (hneg : (-1 : K) ∉ sqImageSet K) {x : K} (hx : x ≠ 0) :
    x ∈ sqImageSet K ∨ -x ∈ sqImageSet K := by
  rcases exactly_one_mem (K := K) h2 hneg hx with ⟨h, _⟩ | ⟨_, h⟩
  · exact Or.inl h
  · exact Or.inr h

/-! ## 4. `-1` 是平方时整对同侧 -/

/-- ★★★★ `S` 对乘法封闭。 -/
theorem mul_mem_sqImageSet {x y : K} (hx : x ∈ sqImageSet K) (hy : y ∈ sqImageSet K) :
    x * y ∈ sqImageSet K := by
  obtain ⟨a, rfl⟩ := hx
  obtain ⟨b, rfl⟩ := hy
  exact ⟨a * b, by rw [Units.val_mul]; ring⟩

/-- ★★★★ `-1 ∈ S` 时 `-x ∈ S ↔ x ∈ S`（整对同侧）。 -/
theorem neg_mem_sqImageSet_iff_of_neg_one_mem (h : (-1 : K) ∈ sqImageSet K) (x : K) :
    (-x) ∈ sqImageSet K ↔ x ∈ sqImageSet K := by
  constructor
  · intro hx
    have : (-1 : K) * (-x) ∈ sqImageSet K := mul_mem_sqImageSet h hx
    simpa using this
  · intro hx
    have : (-1 : K) * x ∈ sqImageSet K := mul_mem_sqImageSet h hx
    simpa using this

/-! ## 5. 判决 -/

/-- ★★★★ 五合取判决：成员对齐 / 指数 2 / 互补 / 恰好一元 / 整对同侧。 -/
theorem sq_pair_dichotomy_verdict :
    (∀ z : Kˣ, ((z : K) ∈ sqImageSet K ↔ z ∈ sqSubgroup K)) ∧
    (∀ (_h2 : (2 : K) ≠ 0), (sqSubgroup K).index = 2) ∧
    (∀ (_h2 : (2 : K) ≠ 0) (_hneg : (-1 : K) ∉ sqImageSet K) (z : Kˣ),
      ((-(z : K)) ∈ sqImageSet K ↔ ¬ ((z : K) ∈ sqImageSet K))) ∧
    (∀ (_h2 : (2 : K) ≠ 0) (_hneg : (-1 : K) ∉ sqImageSet K) {x : K}, x ≠ 0 →
      (x ∈ sqImageSet K ∧ -x ∉ sqImageSet K) ∨
      (x ∉ sqImageSet K ∧ -x ∈ sqImageSet K)) ∧
    (∀ (_h : (-1 : K) ∈ sqImageSet K) (x : K),
      ((-x) ∈ sqImageSet K ↔ x ∈ sqImageSet K)) :=
  ⟨fun z => mem_sqImageSet_iff_mem_sqSubgroup z,
   fun h2 => sqSubgroup_index_eq_two h2,
   fun h2 hneg z => neg_mem_sqImageSet_iff_not h2 hneg z,
   fun h2 hneg {x : K} (hx : x ≠ 0) => exactly_one_mem h2 hneg hx,
   fun h x => neg_mem_sqImageSet_iff_of_neg_one_mem h x⟩

end MUFPF.SquarePairDichotomy
