/-
  §130 全局完全不变量：零区三型 × 非零伪模类（第 181 批）

## 问题

§129 把「零区恰三轨」做成了域级定理，但同节诚实边界 2 留了一句：`ztag` 在非零类上恒取 `1`，
所以它**不是全局不变量**——只能分类零类。§127.3 又留下「标号 = 完全不变量去掉支撑第一坐标」
这句判决只是文字。两者合起来问的是同一个问题：把「零区三型」与「非零类的 `±` 伪模类」拼起来，
能不能得到**全域**完全不变量，并且这个拼接在任意域上都成立？

## 做法

零类的不变量是 `ztag`（三点）；非零类的不变量应是 `bc` 的**符号类**：

    sqRel a b := a = b ∨ a = -b

因为移动 `(b, c) ↦ (z b, c/z)` 使 `bc ↦ bc`，符号支 `(b, c) ↦ (-(z b), c/z)` 使 `bc ↦ -(bc)`，
故 `bc` 只在 `±` 内可变。于是全局标签取

    gtag p = (ztag 的 Fin 3 化, sqClass (p.1 * p.2))

主定理 `moveK_iff_ztag_and_sq`：**任意域上、零类非零类一起**，
`moveK b c b' c' ⟺ (ztag 相等 ∧ sqRel (b'c') (bc))`。

关键点是不需要任何额外假设：`bc ≠ 0` 时 `sqRel` 自动把 `b'c'` 钉在非零，
从而 `b' ≠ 0 ∧ c' ≠ 0` 可除；`bc = 0` 时 `sqRel` 退化为恒真（`0 = 0`），只剩 `ztag`。

## 结果

1. `sqRel`／`sqSetoid`／`sqClass`：`bc` 的 `±` 伪模类；`sqClass_eq_iff`、`sqRel_iff_sq`
   （`sqRel a b ⟺ a² = b²`）。
2. `moveK_prod`：移动把 `bc` 送到 `bc` 或 `-bc`（`sqRel` 前向）。
3. `moveK_ztag`：移动保持三值标签（零类非零类**一起**；§129 只在零类证过）。
4. `moveK_of_sqRel_of_ne`：`b, c ≠ 0` 且 `b'c' = ±bc` ⟹ 可移动（`z = b'/b`，符号支 `z = -(b'/b)`）。
5. ★★★ `moveK_iff_ztag_and_sq`：全局完全判据（无附加假设）。
6. `sq_blind_on_zero`：零类上 `sqRel` 恒真，故零类的判据**只剩** `ztag`（§129 与 §130 的接缝）。
7. ★★★★ `gtag`／`moveK_iff_gtag`：`gtag` 是全域完全不变量。
8. `ms`／`ms_iff_gtag`／`orbitLabel`／`orbitLabel_injective`：轨道商到「三型 × 伪模类」的标签**单射**。
9. `moveK_iff_sq_of_ne`：非零类上 `moveK ⟺ (b'c')² = (bc)²`（§129 遗留 1 的正面形式）。
10. `global_invariant_verdict`：判决合取。

## 判决

1. **完全不变量是「三点 × `±` 类」，不是「支撑 × 符号」**：`gtag` 的两个坐标分别吃零区与
   非零区；§116 的 `tagR`／`tagC`（支撑 + 符号标号）是同一结构的**加粗**编码
   （支撑四支把 `ztag` 三支加粗，符号标号把 `±` 类再按值取商）。
2. **`±` 类不是「模长」**：`sqRel` 只在 `±` 内取商，`bc` 与 `-bc` 同类、`bc` 与 `2bc` 不同类；
   §120 的 `normSq_not_complete`（模长**错**）由此得到结构解释——模长把 `bc` 与 `-bc` 并了、
   又把 `2bc` 分了，方向恰好反了。
3. **拼接点在 `bc = 0`**：`sq_blind_on_zero` 说明零类上第二坐标不携带信息，
   故 §129 的零类三轨是全局判据在 `bc = 0` 上的退化，§128 的「3 + 非零伪模类数」
   是 `gtag` 像的基数公式的定性版。
4. **非零类完全性是免费的**：不需要「平方根存在」假设——`(bc)²` 相等直接给出 `b'c' = ±bc`
   （差积展开 + 无零因子），`z` 由域除法构造，故 §129 诚实边界 1 关闭。

## 诚实边界

1. `gtag` 的像不是全空间 `Fin 3 × K/±`：`ztag = 0` 或 `2` 只配 `bc = 0` 的类，
   `ztag = 1` 才配任意 `±` 类。本批只证单射，不给像的显式刻画（属下一批）。
2. 不给 `MulAction` 结构：`z ↦ (z b, c/z)` 的作用、稳定子、轨道-稳定子定理均未做。
3. 参数化计数（`Fin n × Fin n` 上 `card = 3 + k`）仍未写；本批只给判据，不给计数。
4. `[DecidableEq K]` 仍是技术前提（`ztag` 用 `if`），非实质。
-/

import MUFPFormalization.ZeroClassFieldGeneric
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.FieldOrbitComplete

universe u

open MUFPF.ZeroClassFieldGeneric

variable {K : Type*} [Field K]

/-! ## `bc` 的 `±` 伪模类 -/

/-- `bc` 的符号类：`a` 与 `b` 同类 ⟺ `a = b` 或 `a = -b`。 -/
def sqRel (a b : K) : Prop := a = b ∨ a = -b

/-- `sqRel` 自反。 -/
theorem sqRel_refl (a : K) : sqRel a a := Or.inl rfl

/-- `sqRel` 对称。 -/
theorem sqRel_symm {a b : K} (h : sqRel a b) : sqRel b a := by
  rcases h with h | h
  · exact Or.inl h.symm
  · exact Or.inr (by rw [h]; simp)

/-- `sqRel` 传递。 -/
theorem sqRel_trans {a b c : K} (h1 : sqRel a b) (h2 : sqRel b c) : sqRel a c := by
  rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
  · exact Or.inl (h1.trans h2)
  · exact Or.inr (by rw [h1, h2])
  · exact Or.inr (by rw [h1, h2])
  · exact Or.inl (by rw [h1, h2, neg_neg])

/-- `±` 伪模类的等价关系。 -/
def sqSetoid (K : Type*) [Field K] : Setoid K where
  r a b := sqRel a b
  iseqv := ⟨fun a => sqRel_refl a, fun h => sqRel_symm h, fun h1 h2 => sqRel_trans h1 h2⟩

/-- `x` 的 `±` 类。 -/
def sqClass (K : Type*) [Field K] (x : K) : Quotient (sqSetoid K) :=
  Quotient.mk (sqSetoid K) x

/-- `sqClass` 相等 ⟺ `±` 同类。 -/
theorem sqClass_eq_iff (K : Type*) [Field K] (a b : K) :
    sqClass K a = sqClass K b ↔ sqRel a b :=
  Quotient.eq

/-- `±` 同类 ⟺ 平方相等（域上无零因子）。 -/
theorem sqRel_iff_sq {a b : K} : sqRel a b ↔ a ^ 2 = b ^ 2 := by
  constructor
  · rintro (h | h)
    · rw [h]
    · rw [h, neg_sq]
  · intro h
    have h0 : (a - b) * (a + b) = 0 := by
      have hfac : (a - b) * (a + b) = a ^ 2 - b ^ 2 := by ring
      rw [hfac, h, sub_self]
    rcases mul_eq_zero.mp h0 with h1 | h1
    · exact Or.inl (sub_eq_zero.mp h1)
    · exact Or.inr (by linear_combination h1)

/-! ## 移动对 `bc` 的作用 -/

/-- ★ 移动把 `bc` 送到 `bc` 或 `-bc`。 -/
theorem moveK_prod {b c b' c' : K} (h : moveK b c b' c') : sqRel (b' * c') (b * c) := by
  rcases h with ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · left
    rw [hb, hc]
    field_simp
  · right
    rw [hb, hc]
    field_simp

/-- ★★ 非零类：`bc` 只差一个符号 ⟹ 可移动。 -/
theorem moveK_of_sqRel_of_ne {b c b' c' : K} (hb : b ≠ 0) (hc : c ≠ 0)
    (hs : sqRel (b' * c') (b * c)) : moveK b c b' c' := by
  have hbc : b * c ≠ 0 := mul_ne_zero hb hc
  have hb' : b' ≠ 0 := by
    rintro h0
    rw [h0, zero_mul] at hs
    rcases hs with h | h
    · exact hbc h.symm
    · exact hbc (neg_eq_zero.mp h.symm)
  have hc' : c' ≠ 0 := by
    rintro h0
    rw [h0, mul_zero] at hs
    rcases hs with h | h
    · exact hbc h.symm
    · exact hbc (neg_eq_zero.mp h.symm)
  rcases hs with hs | hs
  · refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨(div_mul_cancel₀ b' hb).symm, ?_⟩⟩
    have key : c / (b' / b) = b * c / b' := by field_simp
    rw [key, ← hs]
    field_simp
  · refine ⟨-(b' / b), neg_ne_zero.mpr (div_ne_zero hb' hb), Or.inr ⟨?_, ?_⟩⟩
    · have hgoal : -(-(b' / b) * b) = b' := by
        rw [neg_mul, neg_neg, div_mul_cancel₀ b' hb]
      exact hgoal.symm
    · have key : c / (-(b' / b)) = -(b * c) / b' := by field_simp
      rw [key, hs.symm]
      field_simp

section Decidable

variable [DecidableEq K]

/-! ## 移动保持三值标签 -/

/-- ★★ 移动保持三值标签（零类与非零类一起）。 -/
theorem moveK_ztag {b c b' c' : K} (h : moveK b c b' c') :
    ztag (b, c) = ztag (b', c') := by
  have hfst : b = 0 ↔ b' = 0 := moveK_fst_zero_iff h
  have hsnd : c = 0 ↔ c' = 0 := moveK_snd_zero_iff h
  by_cases hb : b = 0
  · have hb' : b' = 0 := hfst.mp hb
    by_cases hc : c = 0
    · have hc' : c' = 0 := hsnd.mp hc
      rw [ztag_eq_zero_iff.mpr ⟨hb, hc⟩, ztag_eq_zero_iff.mpr ⟨hb', hc'⟩]
    · have hc' : c' ≠ 0 := fun hh => hc (hsnd.mpr hh)
      rw [ztag_eq_two_iff.mpr ⟨hb, hc⟩, ztag_eq_two_iff.mpr ⟨hb', hc'⟩]
  · have hb' : b' ≠ 0 := fun hh => hb (hfst.mpr hh)
    rw [ztag_eq_one_iff.mpr hb, ztag_eq_one_iff.mpr hb']

/-! ## 主定理：全局完全判据 -/

/-- ★★★ 任意域上（零类与非零类一起）：可移动 ⟺ 三值标签相等且 `bc` 同类。 -/
theorem moveK_iff_ztag_and_sq {b c b' c' : K} :
    moveK b c b' c' ↔ (ztag (b, c) = ztag (b', c') ∧ sqRel (b' * c') (b * c)) := by
  constructor
  · intro h
    exact ⟨moveK_ztag h, moveK_prod h⟩
  · rintro ⟨ht, hs⟩
    by_cases hb : b = 0
    · by_cases hc : c = 0
      · have ht0 : ztag (b, c) = 0 := ztag_eq_zero_iff.mpr ⟨hb, hc⟩
        have ht' : ztag (b', c') = 0 := by rw [← ht]; exact ht0
        obtain ⟨hb', hc'⟩ := ztag_eq_zero_iff.mp ht'
        simp only [Prod.fst, Prod.snd] at hb' hc'
        refine ⟨1, one_ne_zero, Or.inl ⟨?_, ?_⟩⟩
        · rw [hb', hb]; ring
        · rw [hc', hc]; simp
      · have ht2 : ztag (b, c) = 2 := ztag_eq_two_iff.mpr ⟨hb, hc⟩
        have ht' : ztag (b', c') = 2 := by rw [← ht]; exact ht2
        obtain ⟨hb', hc'⟩ := ztag_eq_two_iff.mp ht'
        simp only [Prod.fst, Prod.snd] at hb' hc'
        refine ⟨c / c', div_ne_zero hc hc', Or.inl ⟨?_, ?_⟩⟩
        · rw [hb, hb']; ring
        · field_simp
    · have ht1 : ztag (b, c) = 1 := ztag_eq_one_iff.mpr hb
      have ht' : ztag (b', c') = 1 := by rw [← ht]; exact ht1
      have hb' : b' ≠ 0 := ztag_eq_one_iff.mp ht'
      by_cases hc : c = 0
      · have hz : b' * c' = 0 := by
          rcases hs with h | h
          · rw [h, hc, mul_zero]
          · rw [h, hc, mul_zero, neg_zero]
        have hc' : c' = 0 := (mul_eq_zero.mp hz).resolve_left hb'
        refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨(div_mul_cancel₀ b' hb).symm, ?_⟩⟩
        rw [hc, hc', zero_div]
      · exact moveK_of_sqRel_of_ne hb hc hs

/-- ★★ 零类上 `±` 类恒同（第二坐标不携带信息）。 -/
theorem sq_blind_on_zero {b c b' c' : K} (h : b * c = 0) (h' : b' * c' = 0) :
    (ztag (b, c) = ztag (b', c') ∧ sqRel (b' * c') (b * c)) ↔ ztag (b, c) = ztag (b', c') := by
  constructor
  · exact fun hs => hs.1
  · intro ht
    refine ⟨ht, Or.inl ?_⟩
    rw [h, h']

/-! ## 全局标签 -/

/-- 全局标签：`(零区三型, bc 的 ± 类)`。 -/
def gtag (K : Type*) [Field K] [DecidableEq K] (p : K × K) :
    Fin 3 × Quotient (sqSetoid K) :=
  (⟨ztag p, ztag_lt_three p⟩, sqClass K (p.1 * p.2))

/-- ★★★★ `gtag` 是全域完全不变量。 -/
theorem moveK_iff_gtag (K : Type*) [Field K] [DecidableEq K] (b c b' c' : K) :
    moveK b c b' c' ↔ gtag K (b, c) = gtag K (b', c') := by
  rw [moveK_iff_ztag_and_sq]
  constructor
  · rintro ⟨h1, h2⟩
    exact Prod.ext (Fin.ext h1) (((sqClass_eq_iff K (b' * c') (b * c)).mpr h2).symm)
  · intro h
    refine ⟨congrArg Fin.val (congrArg Prod.fst h), ?_⟩
    exact (sqClass_eq_iff K (b' * c') (b * c)).mp (congrArg Prod.snd h).symm

/-- 移动关系作为 `K × K` 上的等价关系。 -/
def ms (K : Type*) [Field K] [DecidableEq K] : Setoid (K × K) where
  r p q := moveK p.1 p.2 q.1 q.2
  iseqv := ⟨fun p => moveK_refl p.1 p.2,
    fun {p q} h => moveK_symm h,
    fun {p q r} h1 h2 => moveK_trans h1 h2⟩

/-- ★★ 轨道等价 ⟺ 全局标签相等。 -/
theorem ms_iff_gtag (K : Type*) [Field K] [DecidableEq K] (p q : K × K) :
    (ms K).r p q ↔ gtag K p = gtag K q :=
  moveK_iff_gtag K p.1 p.2 q.1 q.2

/-- 轨道商上的全局标签（`Quotient.liftOn`）。 -/
noncomputable def orbitLabel (K : Type*) [Field K] [DecidableEq K] :
    Quotient (ms K) → Fin 3 × Quotient (sqSetoid K) :=
  fun q => Quotient.liftOn q (gtag K) (fun p q h => (ms_iff_gtag K p q).mp h)

/-- ★★★ 全局标签在轨道商上单射：不同轨道取不同标签。 -/
theorem orbitLabel_injective (K : Type*) [Field K] [DecidableEq K] :
    Function.Injective (orbitLabel K) := by
  intro a b hab
  have h1 : gtag K (Quotient.out a) = orbitLabel K a := by
    conv_rhs => rw [← Quotient.out_eq a]
    rfl
  have h2 : gtag K (Quotient.out b) = orbitLabel K b := by
    conv_rhs => rw [← Quotient.out_eq b]
    rfl
  have hgt : gtag K (Quotient.out a) = gtag K (Quotient.out b) := by
    rw [h1, h2]
    exact hab
  calc a = Quotient.mk (ms K) (Quotient.out a) := (Quotient.out_eq a).symm
    _ = Quotient.mk (ms K) (Quotient.out b) := Quotient.sound ((ms_iff_gtag K _ _).mpr hgt)
    _ = b := Quotient.out_eq b

/-! ## 非零类的平方形式 -/

/-- ★★★ 非零类上：可移动 ⟺ `(b'c')² = (bc)²`。 -/
theorem moveK_iff_sq_of_ne {b c b' c' : K} (h : b * c ≠ 0) (h' : b' * c' ≠ 0) :
    moveK b c b' c' ↔ (b' * c') ^ 2 = (b * c) ^ 2 := by
  rw [moveK_iff_ztag_and_sq, sqRel_iff_sq]
  constructor
  · rintro ⟨_, hs⟩
    exact hs
  · intro hs
    have hb : b ≠ 0 := fun h0 => h (by rw [h0, zero_mul])
    have hb' : b' ≠ 0 := fun h0 => h' (by rw [h0, zero_mul])
    exact ⟨by rw [ztag_eq_one_iff.mpr hb, ztag_eq_one_iff.mpr hb'], hs⟩

end Decidable

/-! ## 判决 -/

/-- 判决合取。 -/
theorem global_invariant_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K] (b c b' c' : K),
        moveK b c b' c' ↔ (ztag (b, c) = ztag (b', c') ∧ sqRel (b' * c') (b * c)))
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (p q : K × K),
        (ms K).r p q ↔ gtag K p = gtag K q)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K], Function.Injective (orbitLabel K))
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] {b c b' c' : K}, b * c ≠ 0 → b' * c' ≠ 0 →
        (moveK b c b' c' ↔ (b' * c') ^ 2 = (b * c) ^ 2))
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] {b c b' c' : K}, b * c = 0 → b' * c' = 0 →
        ((ztag (b, c) = ztag (b', c') ∧ sqRel (b' * c') (b * c)) ↔
          ztag (b, c) = ztag (b', c')))
    ∧ (∀ {K : Type u} [Field K], ∀ a b : K, sqRel a b ↔ a ^ 2 = b ^ 2) :=
  ⟨fun b c b' c' => moveK_iff_ztag_and_sq,
    fun p q => ms_iff_gtag _ p q,
    fun {K'} [Field K'] [DecidableEq K'] => orbitLabel_injective K',
    fun h h' => moveK_iff_sq_of_ne h h',
    fun h h' => sq_blind_on_zero h h',
    fun a b => sqRel_iff_sq⟩

end MUFPF.FieldOrbitComplete
