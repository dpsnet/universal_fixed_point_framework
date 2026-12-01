/-
  §133 轨道空间的类型级分解：`Fin 3 ⊔ 非零 ± 类`（第 184 批）

## 问题

§132 把「轨道数 = 标签数」做成了任意子集上的基数定理，§131 又把 `V × V` 上的数字写成
`3 + #(非零伪模类数)`。但这些都还是**基数**陈述：`3 + k` 里的加法是 `Nat` 加法，
「3」与「k」在类型层面有没有一个直接的和分解（`⊕`）没做，§130.7-1 的「`gtag` 像的刻画」
也一直只是判决级的一句话。

本批要问：轨道空间本身是不是**同构于** `三个退化点 ⊔ 非零 ± 类空间`？

## 做法

关键观察：`gtag` 的第二坐标是 `bc` 的 `±` 类，第一坐标只记录「零区三型」。于是按
「第二坐标是不是 `sq0`」二分就能切开：

- 第二坐标 = `sq0`（即 `bc = 0`）：可能的标签只有三个——`tag0 = (0,[0])`（原点）、
  `tag1 = (1,[0])`（`b` 轴非原点）、`tag2 = (2,[0])`（`c` 轴）。**`tag1` 是 §130/§131
  没有单独命名的那一个**：`(b, 0)`、`b ≠ 0` 的标签。
- 第二坐标 ≠ `sq0`：`b ≠ 0 ∧ c ≠ 0`，标签就是 `(1, [bc])`，`[bc]` 取遍非零 `±` 类。

故定义

    tagToSum     y = if y.2 = sq0 then inl y.1 else inr ⟨y.2, _⟩
    sumToQuot    (inl 0) = mk (0,0)  (inl 1) = mk (1,0)  (inl 2) = mk (0,1)
    sumToQuot    (inr q) = mk (1, Quotient.out q.1)
    quotToSum    q = tagToSum (gtag q.out)

`quotToSum` 用 `Quotient.out` 取代表元而不是 `Quotient.lift`：良定义性由 `ms_iff_gtag`
保证（同类 ⟹ 同 `gtag`），而这样定义可以完全避开 `Quotient.lift` 在 tactic 里的透明性问题。

## 结果

1. `tag1`：`(1,[0])`，`b` 轴非原点的标签（此前未命名）。
2. `gtag_one_zero`／`gtag_one_out`：`b` 轴与 `inr` 支的标签计算。
3. `degenPoint`／`tagToSum`／`sumToQuot`／`quotToSum` 与化简引理。
4. ★★★★ `orbit_space_equiv_three_plus`：`Quotient (ms K) ≃ Fin 3 ⊕ {q // q ≠ sq0}`。
5. `orbit_space_verdict`：判决合取。

## 判决

1. **「3 + k」不是算术巧合，是类型级直和。** 轨道空间 = `Fin 3`（三个退化轨）⊔ 非零 `±` 类空间；
   §131 的 `Nat` 版 `3 + k` 是这个同构取基数后的影子。
2. **退化轨恰好三条，第三条此前被漏记。** §130/§131 只命名了 `tag0`、`tag2`，`(1,[0])`
   （`b` 轴非原点）一直隐在「非零类」里；不单列它，`sumToQuot (inl 1)` 就没有对应点。
3. **完全不变量收束到一处**：`Quotient (ms K) ≃ Fin 3 ⊕ (K*/±)`——左端是轨道空间，
   右端是可数结构，这是「可计数的完全不变量」的类型级形态。

## 诚实边界

1. 只做类型级同构，**没有**做 `MulAction`／轨道-稳定子（`K* × {±1}` 的作用仍未形式化）。
2. `[DecidableEq K]` 仍是前提（`sqSetoid` 的商与 `if` 的判定都要它）。
3. 右端 `{q // q ≠ sq0}` 仍是商类型，未进一步刻画成「`K∖{0}` 模 `±`」的具体子类型同构。
4. `quotToSum` 经 `Quotient.out` 定义（`Classical.choice`），故是 `noncomputable`；
   若要求可计算实现，需回到 `Quotient.lift`，见 §133 踩坑记录。
-/

import MUFPFormalization.GridTagCount
import MUFPFormalization.FieldOrbitComplete
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.OrbitImageDecomposition

open MUFPF.FieldOrbitComplete
open MUFPF.ZeroClassFieldGeneric
open MUFPF.GridTagCount

universe u

variable {K : Type*} [Field K] [DecidableEq K]

/-- `b` 轴非原点的标签 `(1,[0])`——§130/§131 未命名的第三个退化点。 -/
def tag1 (K : Type*) [Field K] : Fin 3 × Quotient (sqSetoid K) := ((1 : Fin 3), sq0 K)

/-- `gtag (1,0) = tag1`。 -/
theorem gtag_one_zero (K : Type*) [Field K] [DecidableEq K] :
    gtag K ((1 : K), (0 : K)) = tag1 K := by
  rw [gtag_of_ne_fst (K := K) (b := 1) (c := 0) one_ne_zero, mul_zero]
  rfl

/-- `gtag (1, Quotient.out q) = (1, q)`。 -/
theorem gtag_one_out (K : Type*) [Field K] [DecidableEq K] (q : Quotient (sqSetoid K)) :
    gtag K ((1 : K), Quotient.out q) = ((1 : Fin 3), q) := by
  rw [gtag_of_ne_fst (K := K) (b := 1) (c := Quotient.out q) one_ne_zero, one_mul]
  exact congrArg (fun x => ((1 : Fin 3), x)) (Quotient.out_eq q)

/-- `gtag (0,1) = tag2`。 -/
theorem gtag_zero_one (K : Type*) [Field K] [DecidableEq K] :
    gtag K ((0 : K), (1 : K)) = tag2 K :=
  gtag_zero_of_ne (K := K) (c := (1 : K)) one_ne_zero

/-- 三个退化点：`0 ↦ (0,0)`、`1 ↦ (1,0)`、`2 ↦ (0,1)`（按 `val` 判，便于 `simp` 归约）。 -/
def degenPoint (K : Type*) [Field K] (i : Fin 3) : K × K :=
  if (i : ℕ) = 0 then ((0 : K), (0 : K))
  else if (i : ℕ) = 1 then ((1 : K), (0 : K))
  else ((0 : K), (1 : K))

/-- 标签到直和：第二坐标是否为零类。 -/
noncomputable def tagToSum (K : Type*) [Field K] (y : Fin 3 × Quotient (sqSetoid K)) :
    Fin 3 ⊕ {q : Quotient (sqSetoid K) // q ≠ sq0 K} :=
  if h : y.2 = sq0 K then Sum.inl y.1 else Sum.inr ⟨y.2, h⟩

/-- 直和到轨道空间。 -/
noncomputable def sumToQuot (K : Type*) [Field K] [DecidableEq K] :
    Fin 3 ⊕ {q : Quotient (sqSetoid K) // q ≠ sq0 K} → Quotient (ms K)
  | Sum.inl i => Quotient.mk (ms K) (degenPoint K i)
  | Sum.inr q => Quotient.mk (ms K) ((1 : K), Quotient.out q.1)

/-- 轨道空间到直和：取代表元后读标签（良定义性由 `ms_iff_gtag` 保证）。 -/
noncomputable def quotToSum (K : Type*) [Field K] [DecidableEq K] :
    Quotient (ms K) → Fin 3 ⊕ {q : Quotient (sqSetoid K) // q ≠ sq0 K} :=
  fun q => tagToSum K (gtag K q.out)

/-! ## 化简引理 -/

theorem quotToSum_eq_out (K : Type*) [Field K] [DecidableEq K] (q : Quotient (ms K)) :
    quotToSum K q = tagToSum K (gtag K q.out) := rfl

theorem quotToSum_mk (K : Type*) [Field K] [DecidableEq K] (p : K × K) :
    quotToSum K (Quotient.mk (ms K) p) = tagToSum K (gtag K p) := by
  rw [quotToSum_eq_out]
  have hrel : ms K (Quotient.mk (ms K) p).out p :=
    Quotient.exact (Quotient.out_eq (Quotient.mk (ms K) p))
  have hgt : gtag K (Quotient.mk (ms K) p).out = gtag K p := (ms_iff_gtag K _ p).mp hrel
  rw [hgt]

theorem sumToQuot_inl (K : Type*) [Field K] [DecidableEq K] (i : Fin 3) :
    sumToQuot K (Sum.inl i) = Quotient.mk (ms K) (degenPoint K i) := rfl

theorem sumToQuot_inr (K : Type*) [Field K] [DecidableEq K]
    (q : {q : Quotient (sqSetoid K) // q ≠ sq0 K}) :
    sumToQuot K (Sum.inr q) = Quotient.mk (ms K) ((1 : K), Quotient.out q.1) := rfl

theorem degenPoint_zero (K : Type*) [Field K] :
    degenPoint K (0 : Fin 3) = ((0 : K), (0 : K)) := by simp [degenPoint]

theorem degenPoint_one (K : Type*) [Field K] :
    degenPoint K (1 : Fin 3) = ((1 : K), (0 : K)) := by simp [degenPoint]

theorem degenPoint_two (K : Type*) [Field K] :
    degenPoint K (2 : Fin 3) = ((0 : K), (1 : K)) := by simp [degenPoint]

theorem tagToSum_inl (K : Type*) [Field K] (y : Fin 3 × Quotient (sqSetoid K))
    (h : y.2 = sq0 K) : tagToSum K y = Sum.inl y.1 := by
  simp only [tagToSum]
  split
  · rfl
  · exact absurd h ‹_›

theorem tagToSum_inr (K : Type*) [Field K] (y : Fin 3 × Quotient (sqSetoid K))
    (h : y.2 ≠ sq0 K) : tagToSum K y = Sum.inr ⟨y.2, h⟩ := by
  simp only [tagToSum]
  split
  · exact absurd ‹_› h
  · rfl

theorem quotToSum_tag0 (K : Type*) [Field K] [DecidableEq K] :
    tagToSum K (tag0 K) = Sum.inl (0 : Fin 3) := by
  rw [tagToSum_inl K _ rfl]
  rfl

theorem quotToSum_tag1 (K : Type*) [Field K] [DecidableEq K] :
    tagToSum K (tag1 K) = Sum.inl (1 : Fin 3) := by
  rw [tagToSum_inl K _ rfl]
  rfl

theorem quotToSum_tag2 (K : Type*) [Field K] [DecidableEq K] :
    tagToSum K (tag2 K) = Sum.inl (2 : Fin 3) := by
  rw [tagToSum_inl K _ rfl]
  rfl

/-! ## 代表元层面：`sumToQuot ∘ tagToSum ∘ gtag` 还原代表元 -/

/-- 核心计算：`sumToQuot (tagToSum (gtag p)) = mk p`。 -/
theorem sumToQuot_tagToSum_gtag (K : Type*) [Field K] [DecidableEq K] (p : K × K) :
    sumToQuot K (tagToSum K (gtag K p)) = Quotient.mk (ms K) p := by
  obtain ⟨b, c⟩ := p
  by_cases hb : b = 0
  · subst hb
    by_cases hc : c = 0
    · subst hc
      rw [gtag_zero_zero, quotToSum_tag0, sumToQuot_inl, degenPoint_zero]
    · rw [gtag_zero_of_ne (K := K) hc, quotToSum_tag2, sumToQuot_inl, degenPoint_two]
      refine Quotient.sound ((ms_iff_gtag K ((0 : K), (1 : K)) ((0 : K), c)).mpr ?_)
      rw [gtag_zero_one, gtag_zero_of_ne (K := K) hc]
  · by_cases hc : c = 0
    · subst hc
      have hz : sqClass K (b * (0 : K)) = sq0 K := by rw [mul_zero]; rfl
      rw [gtag_of_ne_fst (K := K) hb, hz,
        show ((1 : Fin 3), sq0 K) = tag1 K from rfl, quotToSum_tag1, sumToQuot_inl,
        degenPoint_one]
      refine Quotient.sound ((ms_iff_gtag K ((1 : K), (0 : K)) (b, (0 : K))).mpr ?_)
      rw [gtag_one_zero (K := K), gtag_of_ne_fst (K := K) hb, mul_zero]
      rfl
    · have hbc : b * c ≠ 0 := mul_ne_zero hb hc
      have hcls : sqClass K (b * c) ≠ sq0 K := by
        intro h
        exact hbc ((sqClass_zero_eq_iff (b * c)).mp h)
      rw [gtag_of_ne_fst (K := K) hb,
        tagToSum_inr K ((1 : Fin 3), sqClass K (b * c)) hcls, sumToQuot_inr]
      refine Quotient.sound
        ((ms_iff_gtag K ((1 : K), Quotient.out (sqClass K (b * c))) (b, c)).mpr ?_)
      rw [gtag_one_out, gtag_of_ne_fst (K := K) hb]

/-! ## 两侧互逆 -/

/-- 右逆：`quotToSum ∘ sumToQuot = id`。 -/
theorem quotToSum_sumToQuot (K : Type*) [Field K] [DecidableEq K] :
    ∀ s : Fin 3 ⊕ {q : Quotient (sqSetoid K) // q ≠ sq0 K},
      quotToSum K (sumToQuot K s) = s := by
  intro s
  rcases s with i | q
  · have h0 : quotToSum K (sumToQuot K (Sum.inl i)) = Sum.inl i := by
      rw [sumToQuot_inl, quotToSum_mk]
      by_cases hi : (i : ℕ) = 0
      · rw [show degenPoint K i = ((0 : K), (0 : K)) from by simp [degenPoint, hi],
          gtag_zero_zero, quotToSum_tag0]
        exact congrArg Sum.inl (Fin.ext (by simpa using hi.symm))
      · by_cases hi1 : (i : ℕ) = 1
        · rw [show degenPoint K i = ((1 : K), (0 : K)) from by simp [degenPoint, hi, hi1],
            gtag_one_zero, quotToSum_tag1]
          exact congrArg Sum.inl (Fin.ext (by simpa using hi1.symm))
        · rw [show degenPoint K i = ((0 : K), (1 : K)) from by simp [degenPoint, hi, hi1],
            gtag_zero_one, quotToSum_tag2]
          exact congrArg Sum.inl (Fin.ext (by omega))
    exact h0
  · rw [sumToQuot_inr, quotToSum_mk, gtag_one_out, tagToSum_inr K ((1 : Fin 3), q.1) q.2]

/-- 左逆：`sumToQuot ∘ quotToSum = id`。 -/
theorem sumToQuot_quotToSum (K : Type*) [Field K] [DecidableEq K] :
    ∀ q : Quotient (ms K), sumToQuot K (quotToSum K q) = q := by
  intro q
  rw [quotToSum_eq_out, sumToQuot_tagToSum_gtag, Quotient.out_eq]

/-- ★★★★ 轨道空间 ≃ `Fin 3 ⊔ 非零 ± 类空间`（类型级「3 + k」）。 -/
noncomputable def orbit_space_equiv_three_plus (K : Type*) [Field K] [DecidableEq K] :
    Quotient (ms K) ≃ Fin 3 ⊕ {q : Quotient (sqSetoid K) // q ≠ sq0 K} where
  toFun := quotToSum K
  invFun := sumToQuot K
  left_inv := sumToQuot_quotToSum K
  right_inv := quotToSum_sumToQuot K

/-- 判决合取。 -/
theorem orbit_space_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K],
        Nonempty (Quotient (ms K) ≃ Fin 3 ⊕ {q : Quotient (sqSetoid K) // q ≠ sq0 K})) :=
  fun {K} _ _ => ⟨orbit_space_equiv_three_plus K⟩

end MUFPF.OrbitImageDecomposition
