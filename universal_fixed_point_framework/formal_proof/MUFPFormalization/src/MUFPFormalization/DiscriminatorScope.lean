/-
# `DiscriminatorScope`（§190，第 241 批）：判别器的有效域与 `decide` 层对齐

## 定位

§187–§189 把「哪些单位是平方」收成一条机检等价链：
`x ∈ S ⟺ x ∈ H ⟺ mk x = 1 ⟺ toZMod2 h2 (mk x) = 1 ⟺ x^d = 1 ⟺ squareTest = true`。
但这条链从头到尾挂着同一个前提 `h2 : (2:K) ≠ 0`，§188.6-3 与 §189.5-2 把它记成两条边界：
① 特征 2 档该同构**为假**，但只作散文；② `squareTest`（Bool 函数）与 §186 的
`squareMemDecidable`（`DecidablePred`）之间没有一条机检等式。

本批把这两条一起收掉：把 `h2` 从「技术前提」变成**双向判据的有效域边界**，
并把两条判别器在 `decide` 层钉成同一个 Bool。

## 结果

1. ★★★★`sqQuotient_subsingleton_of_char_two`：特征 2 ⟹ 平方子群是 `⊤` ⟹ 商群单点；
2. ★★★★`sqQuotient_card_char_two`：特征 2 ⟹ `Nat.card (sqQuotient K) = 1`；
3. ★★★★★`no_mulEquiv_zmod_two_of_char_two`：特征 2 ⟹ **不存在** `Kˣ/H ≃* Multiplicative (ZMod 2)`
   （阶 1 ≠ 2，真否定而非缺口）；
4. ★★★★★`mulEquiv_zmod_two_iff`：`Nonempty (Kˣ/H ≃* Multiplicative (ZMod 2)) ↔ (2:K) ≠ 0`
   ——正向是 §188 的构造，反向是第 3 条的逆否，故 `h2` 是**必要且充分**条件；
5. ★★★★`decide_mem_iff_squareTest`：`DecidablePred` 实例的 `decide` 与 `squareTest` 同真；
6. ★★★★★`squareTest_eq_decide`：两者**作为 Bool 相等**（不是仅同真）；
7. ★★★★`sqQuotient_card_ne_two_of_char_two`：特征 2 下商阶 `≠ 2`（第 3 条的直接读数）；
8. ★★★★★`discriminator_scope_verdict`：六合取判决。

## 诚实边界

- 特征 2 一侧只判「不同构」，**不**主张「商群是 `PUnit` 意义上的规范平凡对象」——
  `Subsingleton` + 非空即够用，未把商类型与 `PUnit` 等价化；
- 双向判据用的是 `Nonempty (≃*)`（存在性），不是「唯一同构」；唯一性未机检；
- `squareTest_eq_decide` 对齐的是**真值**，不动复杂度（`d` 仍是 `|K|` 量级）；
- `h2` 仍是两条判别器的参数（`squareTest`、`squareMemDecidable` 都带它），本批只证
  「这个参数恰好等价于同构存在」，没有把它从签名里去掉；
- `Nat.card` 口径、`Fintype.card` 换算、`Classical` 非可计算性照旧挂账。
-/

import MUFPFormalization.SqQuotientZMod
import MUFPFormalization.SqQuotientGroup
import MUFPFormalization.SquareImageShape
import MUFPFormalization.HalfExpParity
import MUFPFormalization.EulerCriterion
import MUFPFormalization.CriterionCharacterBridge
import Mathlib.Tactic

set_option linter.style.haveILetI false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SqQuotientGroup
open MUFPF.SqQuotientZMod
open MUFPF.SquareImageShape
open MUFPF.HalfExpParity
open MUFPF.EulerCriterion

namespace MUFPF.DiscriminatorScope

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 特征 2 档：商群平凡 -/

/-- ★★★★ 特征 2：平方子群是整个 `Kˣ`，故商群是单点。 -/
theorem sqQuotient_subsingleton_of_char_two (h2z : (2 : K) = 0) :
    Subsingleton (sqQuotient K) := by
  have htop : sqSubgroup K = ⊤ := sqSubgroup_eq_top_of_char_two (K := K) h2z
  exact QuotientGroup.subsingleton_iff.mpr htop

/-- ★★★★ 特征 2：商群阶为 1（`Subsingleton` + 非空）。 -/
theorem sqQuotient_card_char_two (h2z : (2 : K) = 0) :
    Nat.card (sqQuotient K) = 1 :=
  Nat.card_eq_one_iff_unique.mpr
    ⟨sqQuotient_subsingleton_of_char_two (K := K) h2z, ⟨1⟩⟩

/-- ★★★★ 特征 2：商阶 `≠ 2`——§188 的阶 2 结论在该档失效的直接读数。 -/
theorem sqQuotient_card_ne_two_of_char_two (h2z : (2 : K) = 0) :
    Nat.card (sqQuotient K) ≠ 2 := by
  rw [sqQuotient_card_char_two (K := K) h2z]
  norm_num

/-- ★★★★★ 特征 2：**不存在** `Kˣ/H ≃* Multiplicative (ZMod 2)`（真否定）。 -/
theorem no_mulEquiv_zmod_two_of_char_two (h2z : (2 : K) = 0) :
    ¬ Nonempty (sqQuotient K ≃* Multiplicative (ZMod 2)) := by
  rintro ⟨e⟩
  have hcard : Nat.card (sqQuotient K) = Nat.card (Multiplicative (ZMod 2)) :=
    Nat.card_congr e.toEquiv
  rw [sqQuotient_card_char_two (K := K) h2z, mult_zmod_two_card] at hcard
  exact absurd hcard (by norm_num)

/-! ## 2. 双向判据：`h2` 是有效域边界 -/

/-- ★★★★★ 同构存在 ⟺ 特征为奇：`h2` 由前提升为**充要**判据。 -/
theorem mulEquiv_zmod_two_iff :
    Nonempty (sqQuotient K ≃* Multiplicative (ZMod 2)) ↔ (2 : K) ≠ 0 := by
  constructor
  · intro h
    by_contra hz
    exact no_mulEquiv_zmod_two_of_char_two (K := K) hz h
  · intro h2
    exact ⟨sqQuotientMulEquivZMod2 (K := K) h2⟩

/-! ## 3. `squareTest` 与 `squareMemDecidable` 在 `decide` 层同值 -/

/-- ★★★★ 判定类实例的 `decide` 与 `squareTest` 同真。 -/
theorem decide_mem_iff_squareTest (h2 : (2 : K) ≠ 0) (x : K) :
    @decide (x ∈ sqImageSet K) (squareMemDecidable (K := K) h2 x) = true ↔
      squareTest h2 x = true := by
  rw [@decide_eq_true_iff (x ∈ sqImageSet K) (squareMemDecidable (K := K) h2 x)]
  exact (squareTest_eq_true_iff (K := K) h2 x).symm

/-- ★★★★★ 两条判别器**作为 Bool 相等**（不是仅同真）。 -/
theorem squareTest_eq_decide (h2 : (2 : K) ≠ 0) (x : K) :
    squareTest h2 x = @decide (x ∈ sqImageSet K) (squareMemDecidable (K := K) h2 x) := by
  rw [Bool.eq_iff_iff]
  constructor
  · intro h
    exact (@decide_eq_true_iff (x ∈ sqImageSet K)
      (squareMemDecidable (K := K) h2 x)).mpr ((squareTest_eq_true_iff (K := K) h2 x).mp h)
  · intro h
    exact (squareTest_eq_true_iff (K := K) h2 x).mpr
      ((@decide_eq_true_iff (x ∈ sqImageSet K)
        (squareMemDecidable (K := K) h2 x)).mp h)

/-! ## 4. 判决 -/

/-- ★★★★★ 六合取：特征 2 档的平凡化 / 阶 1 / 阶 ≠ 2 / 不同构 / 双向判据 / `decide` 层同值。 -/
theorem discriminator_scope_verdict :
    ((2 : K) = 0 → Subsingleton (sqQuotient K)) ∧
    ((2 : K) = 0 → Nat.card (sqQuotient K) = 1) ∧
    ((2 : K) = 0 → Nat.card (sqQuotient K) ≠ 2) ∧
    ((2 : K) = 0 → ¬ Nonempty (sqQuotient K ≃* Multiplicative (ZMod 2))) ∧
    (Nonempty (sqQuotient K ≃* Multiplicative (ZMod 2)) ↔ (2 : K) ≠ 0) ∧
    (∀ (h2 : (2 : K) ≠ 0) (x : K),
      squareTest h2 x = @decide (x ∈ sqImageSet K) (squareMemDecidable (K := K) h2 x)) :=
  ⟨fun h => sqQuotient_subsingleton_of_char_two (K := K) h,
   fun h => sqQuotient_card_char_two (K := K) h,
   fun h => sqQuotient_card_ne_two_of_char_two (K := K) h,
   fun h => no_mulEquiv_zmod_two_of_char_two (K := K) h,
   mulEquiv_zmod_two_iff (K := K),
   fun h2 x => squareTest_eq_decide (K := K) h2 x⟩

end MUFPF.DiscriminatorScope