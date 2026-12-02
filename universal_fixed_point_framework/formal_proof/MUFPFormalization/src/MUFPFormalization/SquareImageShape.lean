/-
# §169 平方像的形态：`sqSubgroup = ⊤ ⟺ 特征 2`、`range fullInv` 的整体集合分解、幂形闭式

§168.7 留了三条描述层的口子：特征 2 下 `sqSubgroup = ⊤` 没写成 `⊤` 形式（第 5 条）、
`Set.range fullInv` 整体拆成 `Fin 4 × K` 的子集没做（第 3 条）、平方值集不含 `0` 只做了数值
（第 2 条的一半）。本批把这三条收掉，另外**推翻了 §168.7-1 的前提判断**（见第 4 节）。

1. `zero_not_mem_sqImageSet`：`0 ∉ sqImageSet K`（单位非零 + 无零因子），
   附带 `sqImageSet_subset_nonzero`；
2. ★★★★`sqSubgroup_eq_top_of_char_two`：特征 2 下平方子群是整个 `Kˣ`
   （走 `Subgroup.index_eq_one` + `card_mul_index` + `Nat.eq_of_mul_eq_mul_left`）；
3. ★★★★`char_two_of_sqSubgroup_eq_top` / `sqSubgroup_eq_top_iff`：反向——平方子群是 `⊤`
   ⟹ `|ker| = 1`（Lagrange）⟹ `ker = ⊥`（`Subgroup.eq_bot_of_card_eq`），而 `-1 ∈ ker`，
   故 `-1 = 1`，即 `2 = 0`（接 §166）。于是「特征 2 ⟺ 每个单位都是平方」是双向的；
4. ★★★★`range_fullInv_eq`：`Set.range fullInv = {(0,0),(1,0),(2,0)} ∪ ({3} × sqImageSet K)`，
   由 §165 `mem_range_fullInv_iff` + `fin_cases` 逐标号化简；配套 `mem_range_fullInv_iff_label`
   （标号形式的成员刻画）、`disjoint_degenerate_sqImage`（两块不交）；
5. ★★★★`range_fullInv_ncard_eq_three_add_sqImageSet`（`K` 侧基数）与
   `range_fullInv_ncard_via_union`（**第二条计数路**：分解 + 不交 + `degenerate_ncard` +
   `prod_singleton_ncard`，与 §168 的 `sqSubgroup` 路互证同一等式）；
6. 第 4 节：`card_eq_pow_of_charP`（`FiniteField.card` 现成）⟹ 特征 2 下
   ★★★★`orbit_space_ncard_of_charP_two_pow`：`#轨道空间 = 2^n + 2`；特征奇 `p` 下
   ★★★★`orbit_space_ncard_of_charP_odd`：`= 3 + (p^n − 1)/2`。**只加一个 `[CharP K p]`
   参数，不动 §162 以来的任何签名**；
7. 判决 `square_image_shape_verdict`。

诚实边界（§169.7）：本批仍不涉及 `-1` 的平方性（`q mod 4`）；`ncard` 层没有写成
`Set.ncard` 的 `union` 恒等式本身，而是「分解 + 不交 + 两块基数」三件分开给；
`CharP` 与 `(2:K) = 0` 的换算仍走 §166 的桥，不在本模块内重证。

依赖：§168 `SquareImageObject`（`sqImageSet`、`sqSubgroup`／`sqKer` 的接口）、§167 `SquareImageCount`、
§166 `CharTwoTypeLevel`（`CharP` 两支计数）。
-/

import MUFPFormalization.SquareImageObject
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.FieldOrbitComplete
open MUFPF.FullInvariant
open MUFPF.FullInvariantImage
open MUFPF.CharTwoTypeLevel
open MUFPF.SquareImageCount
open MUFPF.SquareImageObject

namespace MUFPF.SquareImageShape

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 平方值集不含 `0` -/

/-- ★★★★ `0` 不在平方值集中（单位非零，域无零因子）。 -/
theorem zero_not_mem_sqImageSet : (0 : K) ∉ sqImageSet K := by
  rintro ⟨z, hz⟩
  have hz0 : (z : K) * (z : K) = 0 := hz.symm
  rcases mul_eq_zero.1 hz0 with h | h
  · exact Units.ne_zero z h
  · exact Units.ne_zero z h

/-! ## 2. 特征 2 ⟺ 平方子群是整个单位群 -/

/-- ★★★★ 特征 2：每个单位都是平方，`sqSubgroup = ⊤`。 -/
theorem sqSubgroup_eq_top_of_char_two (h2 : (2 : K) = 0) : sqSubgroup K = ⊤ := by
  rw [← Subgroup.index_eq_one]
  have h := (sqSubgroup K).card_mul_index
  have hc : Nat.card ↥(sqSubgroup K) = Nat.card Kˣ := card_sqSubgroup_of_char_two h2
  rw [hc] at h
  have hpos : 0 < Nat.card Kˣ := Nat.card_pos
  refine Nat.eq_of_mul_eq_mul_left hpos ?_
  rw [mul_one]
  exact h

/-- ★★★★ 反向：平方子群是 `⊤` 时 `ker` 平凡，而 `-1 ∈ ker`，故特征为 2。 -/
theorem char_two_of_sqSubgroup_eq_top (htop : sqSubgroup K = ⊤) : (2 : K) = 0 := by
  have hcard : Nat.card ↥(sqKer K) = 1 := by
    have h := ker_card_mul_range_card (K := K)
    rw [htop, Subgroup.card_top] at h
    have hpos : 0 < Nat.card Kˣ := Nat.card_pos
    refine Nat.eq_of_mul_eq_mul_right hpos ?_
    rw [one_mul]
    exact h
  have hbot : sqKer K = ⊥ := Subgroup.eq_bot_of_card_eq (H := sqKer K) hcard
  have hmem : (-1 : Kˣ) ∈ (⊥ : Subgroup Kˣ) := by
    rw [← hbot]
    exact (mem_ker_iff (K := K) (-1)).2 (by simp)
  have hone : (-1 : Kˣ) = 1 := Subgroup.mem_bot.1 hmem
  apply two_eq_zero_of_neg_one_eq_one
  have hval : ((-1 : Kˣ) : K) = ((1 : Kˣ) : K) := congrArg (fun u : Kˣ => (u : K)) hone
  simpa using hval

/-- ★★★★ 「每个单位都是平方」⟺ 特征是 2（两支合成）。 -/
theorem sqSubgroup_eq_top_iff : sqSubgroup K = ⊤ ↔ (2 : K) = 0 :=
  ⟨char_two_of_sqSubgroup_eq_top, sqSubgroup_eq_top_of_char_two⟩

/-! ## 3. `Set.range fullInv` 的整体集合分解 -/

/-- ★★★★ 像的集合层分解：三个退化点 ∪ `{3}` 上方的平方值集。 -/
theorem range_fullInv_eq (K : Type u) [Field K] [Fintype K] [DecidableEq K] :
    Set.range (fullInv (K := K)) =
      ({(0, 0), (1, 0), (2, 0)} : Set (Fin 4 × K)) ∪
        Set.prod ({3} : Set (Fin 4)) (sqImageSet K) := by
  ext v
  obtain ⟨i, y⟩ := v
  rw [mem_range_fullInv_iff]
  fin_cases i <;> simp [Set.prod, sqImageSet]

/-- 分解式的成员刻画（便于引用）。 -/
theorem mem_range_fullInv_iff' (v : Fin 4 × K) :
    v ∈ Set.range (fullInv (K := K)) ↔
      v ∈ ({(0, 0), (1, 0), (2, 0)} : Set (Fin 4 × K)) ∪
        Set.prod ({3} : Set (Fin 4)) (sqImageSet K) := by
  rw [range_fullInv_eq]

/-- ★★★ 平方值集落在非零元中（与三个退化点的第二坐标 `0` 分开）。 -/
theorem sqImageSet_subset_nonzero : sqImageSet K ⊆ {x : K | x ≠ 0} := by
  rintro x ⟨z, rfl⟩
  exact mul_ne_zero (Units.ne_zero z) (Units.ne_zero z)

/-- ★★★★ 像的标号刻画：`3` 上方是平方值集，其余标号上方只有 `0`。 -/
theorem mem_range_fullInv_iff_label (v : Fin 4 × K) :
    v ∈ Set.range (fullInv (K := K)) ↔
      (v.1 = 3 ∧ v.2 ∈ sqImageSet K) ∨ (v.1 ≠ 3 ∧ v.2 = 0) := by
  obtain ⟨i, y⟩ := v
  rw [mem_range_fullInv_iff']
  fin_cases i <;> simp [Set.prod, sqImageSet]

/-- ★★★ 分解的两块互不相交（标号 `3` 与 `0/1/2` 不同）。 -/
theorem disjoint_degenerate_sqImage :
    Disjoint ({(0, 0), (1, 0), (2, 0)} : Set (Fin 4 × K))
      (Set.prod ({3} : Set (Fin 4)) (sqImageSet K)) := by
  rw [Set.disjoint_left]
  rintro ⟨i, y⟩ hi hj
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq, Set.prod,
    Set.mem_ofPred_eq] at hi hj
  rcases hi with ⟨rfl, -⟩ | ⟨rfl, -⟩ | ⟨rfl, -⟩ <;> exact absurd hj.1 (by decide)

/-- ★★★★ 像的基数（`K` 侧值集版本）：`|range| = 3 + |sqImageSet|`。 -/
theorem range_fullInv_ncard_eq_three_add_sqImageSet :
    Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqImageSet K) := by
  rw [sqImageSet_ncard_eq]
  exact fullInvRange_ncard_eq_three_add_sqSubgroup

/-- ★★★ 退化块恰有三个点（`0/1/2` 标号各一个）。 -/
theorem degenerate_ncard :
    Nat.card ↥({(0, 0), (1, 0), (2, 0)} : Set (Fin 4 × K)) = 3 := by
  rw [Nat.card_coe_set_eq]
  rw [show ({(0, 0), (1, 0), (2, 0)} : Set (Fin 4 × K)) =
      insert (0, 0) (insert (1, 0) ({(2, 0)})) from rfl]
  rw [Set.ncard_insert_of_notMem, Set.ncard_insert_of_notMem, Set.ncard_singleton]
  norm_num
  all_goals simp

/-- ★★★ 单点与平方值集的积与其自身等势（`{3} × S ≃ S`）。 -/
theorem prod_singleton_ncard :
    Nat.card ↥(Set.prod ({3} : Set (Fin 4)) (sqImageSet K)) = Nat.card ↥(sqImageSet K) := by
  have e : ↥(Set.prod ({3} : Set (Fin 4)) (sqImageSet K)) ≃ ↥(sqImageSet K) :=
  { toFun := fun p => ⟨p.1.2, p.2.2⟩
    invFun := fun y => ⟨(3, y.1), by
      simp only [Set.prod, Set.mem_ofPred_eq, Set.mem_singleton_iff]
      exact ⟨trivial, y.2⟩⟩
    left_inv := by
      rintro ⟨⟨i, y⟩, hi⟩
      simp only [Set.prod, Set.mem_ofPred_eq, Set.mem_singleton_iff] at hi
      obtain ⟨rfl, -⟩ := hi
      rfl
    right_inv := by
      rintro ⟨y, hy⟩
      rfl }
  exact Nat.card_congr e

/-- ★★★★ 第二条计数路：由集合分解 + 互不相交 + 两块基数直接相加（与 §168 的
`sqSubgroup` 路互证：两条路给出同一等式）。 -/
theorem range_fullInv_ncard_via_union :
    Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqImageSet K) := by
  rw [Nat.card_coe_set_eq, range_fullInv_eq,
    Set.ncard_union_eq (disjoint_degenerate_sqImage (K := K))]
  rw [← Nat.card_coe_set_eq, ← Nat.card_coe_set_eq, degenerate_ncard, prod_singleton_ncard]

/-! ## 4. 特征把阶钉成幂形：`|K| = p^n`，两支轨道空间的闭式

§168.7-1 曾说「机检『特征 2 ⟹ `|K| = 2^d`』要把前提从 `Field + Fintype` 加厚到
`FiniteField`」。**这条前提判断是错的**：本 toolchain 的 Mathlib 里没有 `FiniteField` 类，
但 `FieldTheory/Finite/Basic.lean:253` 有命名空间 `FiniteField` 下的定理
`card (p : ℕ) [CharP K p] : ∃ n : ℕ+, Nat.Prime p ∧ Fintype.card K = p ^ (n : ℕ)`。
所以只要**加一个 `[CharP K p]` 参数**（§166 已把 `CharP` 建成类型级开关），幂形就是现成的，
根本不牵动 §162 以来的其余签名。本批据此把两支轨道空间的闭式写成 `n` 的函数。 -/

/-- ★★★★ 特征 `p` 的有限域，阶是 `p` 的幂（`n` 为素域上的维数）。 -/
theorem card_eq_pow_of_charP (p : ℕ) (hc : CharP K p) :
    ∃ n : ℕ+, Fintype.card K = p ^ (n : ℕ) := by
  obtain ⟨n, -, h⟩ := @FiniteField.card K _ _ p hc
  exact ⟨n, h⟩

/-- ★★★★ 特征 2 的有限域，阶是 `2` 的幂。 -/
theorem card_eq_two_pow_of_charP_two (hc : CharP K 2) :
    ∃ n : ℕ+, Fintype.card K = 2 ^ (n : ℕ) :=
  card_eq_pow_of_charP (K := K) 2 hc

/-- ★★★★ 特征 2：轨道空间 `= 2^n + 2`（只有 `2^n` 与维数 `n` 进式）。 -/
theorem orbit_space_ncard_of_charP_two_pow (hc : CharP K 2) :
    ∃ n : ℕ+, Nat.card (Quotient (ms K)) = 2 ^ (n : ℕ) + 2 := by
  obtain ⟨n, hn⟩ := card_eq_two_pow_of_charP_two (K := K) hc
  refine ⟨n, ?_⟩
  rw [@orbit_space_ncard_of_charP_two K _ _ _ hc, hn]
  have hpos : 0 < 2 ^ (n : ℕ) := pow_pos (by norm_num : (0 : ℕ) < 2) _
  omega

/-- ★★★★ 奇特征 `p`：轨道空间 `= 3 + (p^n − 1)/2`。 -/
theorem orbit_space_ncard_of_charP_odd (p : ℕ) (hc : CharP K p) (hp : p ≠ 2) :
    ∃ n : ℕ+, Nat.card (Quotient (ms K)) = 3 + (p ^ (n : ℕ) - 1) / 2 := by
  obtain ⟨n, hn⟩ := card_eq_pow_of_charP (K := K) p hc
  refine ⟨n, ?_⟩
  have hnot : ¬ CharP K 2 := fun h2 => hp (CharP.eq K hc h2)
  rw [orbit_space_ncard_of_not_charP_two (K := K) hnot, hn]

/-! ## 5. 判决 -/

/-- ★★★★ 判决：平方像的形态画像（零不在值集、`⊤` 判据两侧、集合层分解、`K` 侧基数）。 -/
theorem square_image_shape_verdict :
    ((0 : K) ∉ sqImageSet K) ∧
      ((2 : K) = 0 → sqSubgroup K = ⊤) ∧
      (sqSubgroup K = ⊤ ↔ (2 : K) = 0) ∧
      (Set.range (fullInv (K := K)) =
        ({(0, 0), (1, 0), (2, 0)} : Set (Fin 4 × K)) ∪
          Set.prod ({3} : Set (Fin 4)) (sqImageSet K)) ∧
      (Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqImageSet K)) :=
  ⟨zero_not_mem_sqImageSet, sqSubgroup_eq_top_of_char_two, sqSubgroup_eq_top_iff,
    range_fullInv_eq K, range_fullInv_ncard_eq_three_add_sqImageSet⟩

end MUFPF.SquareImageShape
