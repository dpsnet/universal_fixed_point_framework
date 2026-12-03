/-
# `CriterionCharacterBridge`（§189，第 240 批）：判别路径对齐

## 定位

§184（`EulerCriterion`）给了**逐元幂等式**判别：`x ∈ S ⟺ x^d = 1`（`d = halfExp K`），
并给了可判定的 `squareTest h2 x := decide (x^d = 1)`。
§187–§188 给了**商群层**判别：`toZMod2 : Kˣ/H →* Multiplicative (ZMod 2)`，
`x ↦ 1` 当且仅当 `x` 落在平方类里。

两条路径此前只是「口头同源」（§188.6-5 把它列为边界）。本批把桥机检出来：
单位 `u : Kˣ` 的**商类**、它的**幂等式**、以及 `squareTest` 的**布尔值**三点同值。

## 结果

1. ★★★★`sqQuotientMk_eq_one_iff`：商映射打成单位 ⟺ `u` 是平方（`K` 里看）；
2. ★★★★★`toZMod2_mk_eq_one_iff`：二次特征取 1 ⟺ `u` 是平方；
3. ★★★★`toZMod2_mk_eq_one_iff_mem`：同上，改写成 `u ∈ sqSubgroup K`；
4. ★★★★★`toZMod2_mk_eq_one_iff_pow`：二次特征取 1 ⟺ `u^d = 1`（Euler 判据接入）；
5. ★★★★★`squareTest_eq_true_iff_char`：`squareTest h2 u = true` ⟺ 二次特征取 1；
6. ★★★★`toZMod2_mk_eq_ofAdd_one_iff`：二次特征取 `ofAdd 1` ⟺ `u` 不是平方；
7. ★★★★★`criterion_character_verdict`：五合取判决。

## 诚实边界（§189.6）

- 桥只在**单位** `u : Kˣ` 上；`K` 里的 `0` 不在定义域（`0` 也不能取 `toZMod2`）；
- `h2` 仍是前提（`toZMod2` 与 `squareTest` 都带它）；
- 本批不证「两条判别在特征 2 档也一致」——特征 2 时商平凡（§187.4、§188.6-3），
  `toZMod2` 不存在；
- `squareTest` 仍是 `decide` 包一层（非多项式时间，`d` 是 `|K|` 量级），本批只对齐**真值**，不对齐**复杂度**；
- `Nat.card` 口径、`Fintype.card` 换算、`Classical` 非可计算性照旧挂账。
-/

import MUFPFormalization.SqQuotientGroup
import MUFPFormalization.SqQuotientZMod
import MUFPFormalization.EulerCriterion
import Mathlib.Tactic

set_option linter.style.haveILetI false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SquarePairDichotomy
open MUFPF.SqQuotientGroup
open MUFPF.SqQuotientZMod
open MUFPF.EulerCriterion

namespace MUFPF.CriterionCharacterBridge

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 商映射与平方集 -/

/-- ★★★★ 商映射 `Kˣ → Kˣ/H` 把 `u` 打成单位 ⟺ `u` 在 `K` 里是平方。 -/
theorem sqQuotientMk_eq_one_iff (x : Kˣ) :
    sqQuotientMk K x = 1 ↔ (x : K) ∈ sqImageSet K := by
  rw [show sqQuotientMk K x = ((x : Kˣ) : sqQuotient K) from
    QuotientGroup.mk'_apply (sqSubgroup K) x]
  rw [QuotientGroup.eq_one_iff]
  exact (mem_sqImageSet_iff_mem_sqSubgroup x).symm

/-- ★★★★★ 二次特征取 `1` ⟺ `u` 是平方。 -/
theorem toZMod2_mk_eq_one_iff (h2 : (2 : K) ≠ 0) (x : Kˣ) :
    toZMod2 (K := K) h2 (sqQuotientMk K x) = 1 ↔ (x : K) ∈ sqImageSet K := by
  rw [toZMod2_eq_one_iff, sqQuotientMk_eq_one_iff]

/-- ★★★★ 同上，改写成子群成员资格。 -/
theorem toZMod2_mk_eq_one_iff_mem (h2 : (2 : K) ≠ 0) (x : Kˣ) :
    toZMod2 (K := K) h2 (sqQuotientMk K x) = 1 ↔ x ∈ sqSubgroup K := by
  rw [toZMod2_mk_eq_one_iff]
  exact mem_sqImageSet_iff_mem_sqSubgroup x

/-- ★★★★★ Euler 判据接入：二次特征取 `1` ⟺ `u^d = 1`。 -/
theorem toZMod2_mk_eq_one_iff_pow (h2 : (2 : K) ≠ 0) (x : Kˣ) :
    toZMod2 (K := K) h2 (sqQuotientMk K x) = 1 ↔ (x : K) ^ halfExp K = 1 := by
  rw [toZMod2_mk_eq_one_iff, mem_sqImageSet_iff_pow_half (K := K) h2]

/-- ★★★★★ 两条判别路径的真值对齐：`squareTest` ⟺ 二次特征取 `1`。 -/
theorem squareTest_eq_true_iff_char (h2 : (2 : K) ≠ 0) (x : Kˣ) :
    squareTest h2 (x : K) = true ↔ toZMod2 (K := K) h2 (sqQuotientMk K x) = 1 := by
  rw [squareTest_eq_true_iff, toZMod2_mk_eq_one_iff]

/-! ## 2. 非平方一侧 -/

/-- ★★★★ 二次特征取 `ofAdd 1` ⟺ `u` 不是平方。 -/
theorem toZMod2_mk_eq_ofAdd_one_iff (h2 : (2 : K) ≠ 0) (x : Kˣ) :
    toZMod2 (K := K) h2 (sqQuotientMk K x) = Multiplicative.ofAdd 1 ↔
      (x : K) ∉ sqImageSet K := by
  constructor
  · intro h hx
    have h1 : toZMod2 (K := K) h2 (sqQuotientMk K x) = 1 :=
      (toZMod2_mk_eq_one_iff (K := K) h2 x).mpr hx
    rw [h1] at h
    exact ofAdd_one_ne_one h.symm
  · intro hx
    rcases mult_zmod_two_eq_one_or (toZMod2 (K := K) h2 (sqQuotientMk K x)) with h1 | h1
    · exact absurd ((toZMod2_mk_eq_one_iff (K := K) h2 x).mp h1) hx
    · exact h1

/-! ## 3. 判决 -/

/-- ★★★★★ 五合取：商映射、特征、幂等式、`squareTest`、非平方一侧全部同值。 -/
theorem criterion_character_verdict (h2 : (2 : K) ≠ 0) :
    (∀ x : Kˣ, sqQuotientMk K x = 1 ↔ (x : K) ∈ sqImageSet K) ∧
    (∀ x : Kˣ, toZMod2 (K := K) h2 (sqQuotientMk K x) = 1 ↔ (x : K) ^ halfExp K = 1) ∧
    (∀ x : Kˣ, squareTest h2 (x : K) = true ↔
      toZMod2 (K := K) h2 (sqQuotientMk K x) = 1) ∧
    (∀ x : Kˣ, toZMod2 (K := K) h2 (sqQuotientMk K x) = Multiplicative.ofAdd 1 ↔
      (x : K) ∉ sqImageSet K) ∧
    (∀ x : Kˣ, x ∈ sqSubgroup K ↔ toZMod2 (K := K) h2 (sqQuotientMk K x) = 1) :=
  ⟨fun x => sqQuotientMk_eq_one_iff (K := K) x,
   fun x => toZMod2_mk_eq_one_iff_pow (K := K) h2 x,
   fun x => squareTest_eq_true_iff_char (K := K) h2 x,
   fun x => toZMod2_mk_eq_ofAdd_one_iff (K := K) h2 x,
   fun x => (toZMod2_mk_eq_one_iff_mem (K := K) h2 x).symm⟩

end MUFPF.CriterionCharacterBridge