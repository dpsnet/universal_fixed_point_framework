/-
# `SquareRootExistence`（§175，第 226 批）：计数刻画存在性 + `[CharP K 2]` 类型级桥 + `c = 0` 特例

## 定位

§174 给出「势 ∈ {0,2}（奇）／≤ 1（特征 2）」，但**「0 还是 2」与「有没有根」是不是同一件事**
没有机检；`c = 0` 的势 = 1 只有 `≤ 2` 覆盖；§173／§174 的特征 2 结论都挂在假设式
`h : (-1:K) = 1` 上，未升到类型级 `[CharP K 2]`。本批三件一起做：

1. **类型级桥**：`[CharP K 2] → (2:K) = 0 → (-1:K) = 1`，于是 §173／§174 的特征 2 结论
   可以按实例重述（`ncard = 1`、`≤ 1`）；
2. **计数 ⇔ 存在**：奇特征非零 `c` 下 `势 = 2 ↔ ∃ z, z*z = c`；特征 2 下 `势 = 1 ↔ ∃ z, z*z = c`；
   两支都补 `势 = 0 ↔ ¬ ∃`；
3. **`c = 0`**：`{y | y*y = 0} = {0}`、势 = 1（§174.6-2）。

## 语义

两条「计数 ⇔ 存在」合起来是本线目前能说的最强结论：**平方根个数不是独立自由度**，
它完全由「`c` 是否平方」决定，且判据分档只取决于特征（奇：2；特征 2：1）。
剩下的唯一空白是「怎么判 `c` 是否平方」——那需要二次特征，纯内生口径不可用（§174.6-1 照旧）。

## 诚实边界（§175.6）

- `[CharP K 2]` 只用 `CharP.cast_eq_zero_iff` 一步落到 `(2:K) = 0`；**没有**引入 `K` 的
  `F₂`-向量空间结构（§166 残余照旧）；
- 「哪些 `c` 是平方」的判别未做，`IsSquare` 未被当作载体使用（避免把外部判别装置当内生生成源）；
- `CharP K p`（奇 `p`）一侧未做：`(-1:K) ≠ 1` 从 `p ≠ 2` 推出需要对域的特征是素数这一事实，
  本批未机检，仍用 `h2 : (-1:K) ≠ 1` 的假设式；
- `Fin n` 参数化、`(p, n)` 唯一性、`degenerate_ncard` 一般化，照旧挂账。
-/

import MUFPFormalization.SquareRootBound
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.CharTwoCollapse
open MUFPF.SquareRootBound
open MUFPF.UnitRootCount

namespace MUFPF.SquareRootExistence

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 类型级桥：`[CharP K 2] → (-1:K) = 1` -/

/-- ★★★★ 特征 2（类型类形式）下 `(2:K) = 0`。 -/
theorem two_eq_zero_of_charP_two [CharP K 2] : (2 : K) = 0 :=
  (CharP.cast_eq_zero_iff K 2 2).mpr (dvd_refl 2)

/-- ★★★★ 特征 2（类型类形式）下 `(-1:K) = 1`——把 §173／§174 的假设式升成实例。 -/
theorem neg_one_eq_one_of_charP_two [CharP K 2] : (-1 : K) = 1 :=
  neg_one_eq_one_iff_two_eq_zero.mpr (two_eq_zero_of_charP_two (K := K))

/-! ## 2. `c = 0` 的特例 -/

/-- ★★★★ `{y | y*y = 0} = {0}`。 -/
theorem sq_eq_zero_set_eq_singleton : {y : K | y * y = 0} = {0} := by
  ext y
  simp only [Set.mem_ofPred_eq, Set.mem_singleton_iff]
  exact mul_self_eq_zero

/-- ★★★★ `c = 0` 时解集势 = 1（§174.6-2 的缺口）。 -/
theorem ncard_sq_roots_zero : {y : K | y * y = 0}.ncard = 1 := by
  rw [sq_eq_zero_set_eq_singleton, Set.ncard_singleton]

/-! ## 3. 计数 ⇔ 存在 -/

/-- ★★★★ 势 = 0 ⟺ 无根。 -/
theorem ncard_sq_roots_eq_zero_iff (c : K) :
    {y : K | y * y = c}.ncard = 0 ↔ ¬ ∃ z : K, z * z = c := by
  constructor
  · rintro h ⟨z, hz⟩
    have hmem : z ∈ {y : K | y * y = c} := hz
    exact Set.ncard_ne_zero_of_mem hmem (Set.toFinite _) h
  · intro h
    have hne : ¬ ({y : K | y * y = c} : Set K).Nonempty := by
      rintro ⟨z, hz⟩
      exact h ⟨z, hz⟩
    rw [Set.not_nonempty_iff_eq_empty] at hne
    rw [hne, Set.ncard_empty]

/-- ★★★★ 奇特征 + `c ≠ 0`：势 = 2 ⟺ 有根。 -/
theorem ncard_sq_roots_eq_two_iff_exists {c : K} (h2 : (-1 : K) ≠ 1) (hc : c ≠ 0) :
    {y : K | y * y = c}.ncard = 2 ↔ ∃ z : K, z * z = c := by
  constructor
  · intro h
    by_contra hno
    have h0 : {y : K | y * y = c}.ncard = 0 := (ncard_sq_roots_eq_zero_iff c).mpr hno
    omega
  · rintro ⟨z, hz⟩
    exact ncard_sq_roots_eq_two_of_root h2 hc hz

/-- ★★★★ 特征 2：势 = 1 ⟺ 有根。 -/
theorem ncard_sq_roots_eq_one_iff_exists_char_two (h : (-1 : K) = 1) (c : K) :
    {y : K | y * y = c}.ncard = 1 ↔ ∃ z : K, z * z = c := by
  constructor
  · intro hcard
    by_contra hno
    have h0 : {y : K | y * y = c}.ncard = 0 := (ncard_sq_roots_eq_zero_iff c).mpr hno
    omega
  · rintro ⟨z, hz⟩
    have hle : {y : K | y * y = c}.ncard ≤ 1 := ncard_sq_roots_char_two_le_one h c
    have hpos : 0 < {y : K | y * y = c}.ncard := by
      have hne0 : {y : K | y * y = c}.ncard ≠ 0 :=
        Set.ncard_ne_zero_of_mem hz (Set.toFinite _)
      omega
    omega

/-! ## 4. 结论总表 -/

/-- ★★★★ 特征 2（类型级）：势 ≤ 1、势 = 1 ⟺ 有根、且 `x² = ±1` 均唯一。 -/
theorem square_root_verdict_charP_two [CharP K 2] :
    (∀ c : K, {y : K | y * y = c}.ncard ≤ 1) ∧
    (∀ c : K, ({y : K | y * y = c}.ncard = 1 ↔ ∃ z : K, z * z = c)) ∧
    ({y : K | y * y = 1}.ncard = 1) ∧
    ({y : K | y * y = -1}.ncard = 1) := by
  have h := neg_one_eq_one_of_charP_two (K := K)
  exact ⟨fun c => ncard_sq_roots_char_two_le_one h c,
         fun c => ncard_sq_roots_eq_one_iff_exists_char_two h c,
         ncard_sq_eq_one_of_char_two h,
         ncard_sq_eq_neg_one_of_char_two h⟩

/-- ★★★★ 奇特征：势 = 0 ⟺ 无根、势 = 2 ⟺ 有根、`c = 0` 势 = 1。 -/
theorem square_root_verdict_odd (h2 : (-1 : K) ≠ 1) :
    (∀ c : K, c ≠ 0 → ({y : K | y * y = c}.ncard = 0 ↔ ¬ ∃ z : K, z * z = c)) ∧
    (∀ c : K, c ≠ 0 → ({y : K | y * y = c}.ncard = 2 ↔ ∃ z : K, z * z = c)) ∧
    ({y : K | y * y = 0}.ncard = 1) :=
  ⟨fun c _ => ncard_sq_roots_eq_zero_iff c,
   fun c hc => ncard_sq_roots_eq_two_iff_exists h2 hc,
   ncard_sq_roots_zero⟩

end MUFPF.SquareRootExistence
