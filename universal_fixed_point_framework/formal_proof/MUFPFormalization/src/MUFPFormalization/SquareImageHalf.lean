/-
# `SquareImageHalf`（§177，第 228 批）：平方值集的势 = `(q−1)/2`——「k」这一半有了对象层基数

## 定位

§167 已经证过 `|(Kˣ)²| = (|K|−1)/2`（`card_sqSubgroup_odd_eq_half`），§168 又证过
「平方值集与平方子群等势」（`sqImageSet_ncard_eq`），但**两者从未接起来**：
「`sqImageSet` 的势 = `(q−1)/2`」一直是 §171.6-2／§172.6-2 的挂账。
本批把这条接上，于是「3 + k」里的 `k` 不再只是记号，而是**对象层可数的集合**，
其基数有以 `|K|` 为唯一参数的闭式；并把该闭式在类型级（`[CharP K p]` + `p ≠ 2`）重述。

## 结果

1. ★★★★`one_mem_sqImageSet`：`1 ∈ sqImageSet K`（故值集非空、势为正）；
2. ★★★★`sqImageSet_ncard_pos`：`0 < (sqImageSet K).ncard`；
3. ★★★★`sqImageSet_ncard_eq_half`：`(2:K) ≠ 0 → (sqImageSet K).ncard = (|K| − 1)/2`；
4. ★★★★`two_mul_sqImageSet_ncard`：`(2:K) ≠ 0 → 2·(sqImageSet K).ncard = |K| − 1`；
5. ★★★★`sqImageSet_ncard_eq_of_char_two`：`(2:K) = 0 → (sqImageSet K).ncard = |K| − 1`；
6. ★★★★`sqImageSet_ncard_eq_half_of_charP_ne_two`：类型级 `[CharP K p] → p ≠ 2 →` 上式；
7. ★★★★`sqImageSet_ncard_eq_of_charP_two`：类型级 `[CharP K 2] →` 特征 2 式；
8. ★★★★`sqImageSet_half_verdict`：五合取判决。

## 诚实边界（§177.6）

- 「哪些 `c` 是平方」的**判别**仍不在本模块内：这里只给集合的基数，不给成员判定（`IsSquare` 未作载体）；
- `sqImageSet` 是 `K` 侧对象，其成员判定仍走 `∃ z : Kˣ`，未引入二次特征标；
- `Fin n` 参数化、`(p, n)` 唯一性、`degenerate_ncard` 一般化照旧挂账。
-/

import MUFPFormalization.SquareImageObject
import MUFPFormalization.CharPBridge
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.CharPBridge
open MUFPF.FullInvariantImage
open MUFPF.SquareRootExistence

namespace MUFPF.SquareImageHalf

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 非空与正性 -/

/-- ★★★★ `1` 在平方值集里（见证 `z = 1`）。 -/
theorem one_mem_sqImageSet : (1 : K) ∈ sqImageSet K := by
  refine ⟨1, ?_⟩
  simp

/-- ★★★★ 平方值集的势为正。 -/
theorem sqImageSet_ncard_pos : 0 < (sqImageSet K).ncard :=
  Nat.pos_of_ne_zero (Set.ncard_ne_zero_of_mem one_mem_sqImageSet (Set.toFinite _))

/-! ## 2. 势的闭式（两档） -/

/-- ★★★★ 奇特征：平方值集的势 `= (|K| − 1)/2`。 -/
theorem sqImageSet_ncard_eq_half (h2 : (2 : K) ≠ 0) :
    (sqImageSet K).ncard = (Fintype.card K - 1) / 2 := by
  rw [← Nat.card_coe_set_eq, sqImageSet_ncard_eq, card_sqSubgroup_odd_eq_half (K := K) h2]

/-- ★★★★ 奇特征：`2·|S| = |K| − 1`（不出现除法，便于接计数）。 -/
theorem two_mul_sqImageSet_ncard (h2 : (2 : K) ≠ 0) :
    2 * (sqImageSet K).ncard = Fintype.card K - 1 := by
  rw [← Nat.card_coe_set_eq, sqImageSet_ncard_eq, ← card_units_nat_eq]
  exact two_mul_card_sqSubgroup_of_odd (K := K) h2

/-- ★★★★ 特征 2：平方值集的势 `= |K| − 1`。 -/
theorem sqImageSet_ncard_eq_of_char_two (h2 : (2 : K) = 0) :
    (sqImageSet K).ncard = Fintype.card K - 1 := by
  rw [← Nat.card_coe_set_eq, sqImageSet_ncard_eq, card_sqSubgroup_char_two_eq (K := K) h2]

/-! ## 3. 类型级重述（`[CharP K p]` + `p ≠ 2`） -/

/-- ★★★★ 类型级奇特征：`p ≠ 2` 时平方值集的势 `= (|K| − 1)/2`。 -/
theorem sqImageSet_ncard_eq_half_of_charP_ne_two {p : ℕ} [CharP K p] (hp : p ≠ 2) :
    (sqImageSet K).ncard = (Fintype.card K - 1) / 2 :=
  sqImageSet_ncard_eq_half (K := K) (two_ne_zero_of_charP_ne_two (K := K) hp)

/-- ★★★★ 类型级特征 2：`[CharP K 2]` 时平方值集的势 `= |K| − 1`。 -/
theorem sqImageSet_ncard_eq_of_charP_two {p : ℕ} [CharP K p] (hp : p = 2) :
    (sqImageSet K).ncard = Fintype.card K - 1 := by
  subst hp
  exact sqImageSet_ncard_eq_of_char_two (K := K) (two_eq_zero_of_charP_two (K := K))

/-! ## 4. 判决 -/

/-- ★★★★ 五合取判决：非空 / 正性 / 奇特征两式 / 特征 2 式 / 类型级奇特征式。 -/
theorem sqImageSet_half_verdict :
    ((1 : K) ∈ sqImageSet K) ∧
    (0 < (sqImageSet K).ncard) ∧
    (∀ (_h2 : (2 : K) ≠ 0), (sqImageSet K).ncard = (Fintype.card K - 1) / 2) ∧
    (∀ (_h2 : (2 : K) ≠ 0), 2 * (sqImageSet K).ncard = Fintype.card K - 1) ∧
    (∀ (_h2 : (2 : K) = 0), (sqImageSet K).ncard = Fintype.card K - 1) :=
  ⟨one_mem_sqImageSet, sqImageSet_ncard_pos,
   fun h2 => sqImageSet_ncard_eq_half h2,
   fun h2 => two_mul_sqImageSet_ncard h2,
   fun h2 => sqImageSet_ncard_eq_of_char_two h2⟩

end MUFPF.SquareImageHalf
