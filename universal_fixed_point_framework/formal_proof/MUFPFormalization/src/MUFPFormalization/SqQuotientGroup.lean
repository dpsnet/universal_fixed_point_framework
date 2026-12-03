/-
# `SqQuotientGroup`（§187，第 238 批）：`Kˣ/H` 从「指数 2 的命题」升成「阶 2 的群对象」

## 定位

§178 把平方判别压成 `±` 对里的二选一，并在 `sqSubgroup_index_eq_two` 的注释里写下
「`H.index = 2`（等价于 `Kˣ/H ≅ ℤ/2`）」。但那一侧只有**指数**是机检的，`Kˣ/H`
本身**没有作为群对象出现过**：`⧸` 只给类型，群结构要 `H.Normal`。
本批补齐这一层：`Kˣ` 交换 ⟹ 任何子群正规（`Subgroup.normal_of_isMulCommutative`），
于是 `sqQuotient K := Kˣ ⧸ sqSubgroup K` 自带群结构，随后把四条不变量机检：

* 阶：`Nat.card (sqQuotient K) = 2`（`H.index = 2` 经 `Subgroup.index_eq_card` 平移）；
* 指数 2：`∀ x, x * x = 1`（Lagrange + 阶 2）；
* 非平凡：`Nontrivial (sqQuotient K)`；
* 核：`(QuotientGroup.mk' H).ker = H`（商映射恰好把 `H` 打回单位）。

## 结果

1. `sqQuotient`：商群类型（`abbrev`）；
2. `sqSubgroupNormal`：`(sqSubgroup K).Normal`（全局 instance，不需要 `h2`）；
3. ★★★★★`sqQuotient_card`：`(2:K) ≠ 0 → Nat.card (sqQuotient K) = 2`；
4. ★★★★★`sqQuotient_mul_self`：同前提出 `∀ x, x * x = 1`；
5. ★★★★`sqQuotient_nontrivial`；
6. ★★★★`sqQuotient_ker`：`(mk' H).ker = H`；
7. ★★★★`eq_of_ne_one`：阶 2 的群里非单位元唯一（下批 `≃* ZMod 2` 的枢纽引理）；
8. ★★★★★`sq_quotient_group_verdict`：五合取判决。

## 诚实边界（§187.6）

- 只到「阶 2 的群」这一层：**与 `ZMod 2` 的 `MulEquiv` 没有构造**（需要「阶 2 群同构于 `ℤ/2`」
  的显式同态），本批不声称 `≅ ℤ/2` 已闭合；
- `Kˣ` 交换使正规性免费，故群结构**不需要** `(2:K) ≠ 0`；`h2` 只在三条不变量里出现；
- 商群元素仍是 `Quotient`，**没有可计算代表元**；
- `K` 的 `F₂`-向量空间结构、`Fin n` 参数化、`squareTest`/`squareMemDecidable` 的 `decide`
  一致性、§182 的商群同构照旧挂账（同构本批只推进到「群对象 + 阶」）。
-/

import MUFPFormalization.SquarePairDichotomy
import Mathlib.GroupTheory.IndexNormal
import Mathlib.Tactic

set_option linter.style.haveILetI false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquarePairDichotomy

namespace MUFPF.SqQuotientGroup

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 商群对象与正规性 -/

/-- 平方子群对应的商**群** `Kˣ/H`（不只是商类型）。 -/
abbrev sqQuotient (K : Type u) [Field K] : Type u := Kˣ ⧸ sqSubgroup K

/-- 平方子群在交换群 `Kˣ` 里自动正规：商类型因此自带群结构。 -/
instance sqSubgroupNormal (K : Type u) [Field K] : (sqSubgroup K).Normal :=
  Subgroup.normal_of_isMulCommutative _

/-- 商映射：`Kˣ → Kˣ/H`。 -/
def sqQuotientMk (K : Type u) [Field K] : Kˣ →* sqQuotient K :=
  QuotientGroup.mk' (sqSubgroup K)

/-- ★★★★ 商映射的核恰好是平方子群：商只把 `H` 打成单位。 -/
theorem sqQuotient_ker : (sqQuotientMk K).ker = sqSubgroup K :=
  QuotientGroup.ker_mk' (sqSubgroup K)

/-! ## 2. 阶与指数 -/

/-- ★★★★★ 奇特征：商群的阶为 2。 -/
theorem sqQuotient_card (h2 : (2 : K) ≠ 0) : Nat.card (sqQuotient K) = 2 := by
  show Nat.card (Kˣ ⧸ sqSubgroup K) = 2
  rw [← Subgroup.index_eq_card (sqSubgroup K)]
  exact sqSubgroup_index_eq_two (K := K) h2

/-- 阶 2 的群是初等交换的：每元自乘得 1（二点枚举 + 消去律，不走 `Fintype`）。 -/
theorem sqQuotient_mul_self (h2 : (2 : K) ≠ 0) (x : sqQuotient K) : x * x = 1 := by
  obtain ⟨a, b, hab, huniv⟩ :=
    Nat.card_eq_two_iff.mp (sqQuotient_card (K := K) h2)
  have hmem : ∀ y : sqQuotient K, y = a ∨ y = b := by
    intro y
    have h : y ∈ ({a, b} : Set (sqQuotient K)) := by rw [huniv]; trivial
    simpa using h
  have hone : (1 : sqQuotient K) = a ∨ (1 : sqQuotient K) = b := hmem 1
  have aux : ∀ y : sqQuotient K, (∀ z : sqQuotient K, z = y ∨ z = 1) → y * y = 1 := by
    intro y hy
    rcases hy (y * y) with h | h
    · have h' : y * y = y * 1 := by rw [mul_one]; exact h
      have hy1 : y = 1 := mul_left_cancel h'
      rw [hy1]; simp
    · exact h
  rcases hone with h1a | h1b
  · have hb : ∀ z : sqQuotient K, z = b ∨ z = 1 := by
      intro z
      rcases hmem z with h | h
      · right; rw [h, ← h1a]
      · left; exact h
    rcases hmem x with hx | hx
    · rw [hx, ← h1a]; simp
    · rw [hx]; exact aux b hb
  · have ha : ∀ z : sqQuotient K, z = a ∨ z = 1 := by
      intro z
      rcases hmem z with h | h
      · left; exact h
      · right; rw [h, ← h1b]
    rcases hmem x with hx | hx
    · rw [hx]; exact aux a ha
    · rw [hx, ← h1b]; simp

/-- ★★★★ 商群非平凡（由二点枚举直接给见证）。 -/
theorem sqQuotient_nontrivial (h2 : (2 : K) ≠ 0) : Nontrivial (sqQuotient K) := by
  obtain ⟨a, b, hab, _⟩ := Nat.card_eq_two_iff.mp (sqQuotient_card (K := K) h2)
  exact ⟨a, b, hab⟩

/-- ★★★★ 阶 2 的群里非单位元唯一：两个非单位元必相等（`ZMod 2` 同构的枢纽引理）。 -/
theorem eq_of_ne_one (h2 : (2 : K) ≠ 0) {x y : sqQuotient K} (hx : x ≠ 1) (hy : y ≠ 1) :
    x = y := by
  obtain ⟨a, b, hab, huniv⟩ := Nat.card_eq_two_iff.mp (sqQuotient_card (K := K) h2)
  have hmem : ∀ z : sqQuotient K, z = a ∨ z = b := by
    intro z
    have h : z ∈ ({a, b} : Set (sqQuotient K)) := by rw [huniv]; trivial
    simpa using h
  have hone : (1 : sqQuotient K) = a ∨ (1 : sqQuotient K) = b := hmem 1
  rcases hone with h1a | h1b
  · have key : ∀ z : sqQuotient K, z ≠ 1 → z = b := by
      intro z hz
      rcases hmem z with h | h
      · exact absurd (by rw [h, ← h1a] : z = 1) hz
      · exact h
    rw [key x hx, key y hy]
  · have key : ∀ z : sqQuotient K, z ≠ 1 → z = a := by
      intro z hz
      rcases hmem z with h | h
      · exact h
      · exact absurd (by rw [h, ← h1b] : z = 1) hz
    rw [key x hx, key y hy]

/-! ## 3. 判决 -/


/-- ★★★★★ 五合取：商群对象、阶 2、自乘单位、非平凡、指数即商群阶。 -/
theorem sq_quotient_group_verdict (h2 : (2 : K) ≠ 0) :
    Nat.card (sqQuotient K) = 2 ∧
    (∀ x : sqQuotient K, x * x = 1) ∧
    Nontrivial (sqQuotient K) ∧
    (sqQuotientMk K).ker = sqSubgroup K ∧
    (sqSubgroup K).index = Nat.card (sqQuotient K) :=
  ⟨sqQuotient_card (K := K) h2,
   sqQuotient_mul_self (K := K) h2,
   sqQuotient_nontrivial (K := K) h2,
   sqQuotient_ker (K := K),
   (Subgroup.index_eq_card (sqSubgroup K)).symm⟩

end MUFPF.SqQuotientGroup
