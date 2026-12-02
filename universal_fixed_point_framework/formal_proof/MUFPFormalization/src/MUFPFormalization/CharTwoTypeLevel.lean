/-
# §166 特征二判据的类型级化：`CharP K 2` 与「3 + k」的两支

§165 的两支（`|Kˣ|` 与 `(|K|−1)/2`）以 `(2 : K) = 0` 为分支条件，属于**命题级**开关；
本批把开关换成类型类 `CharP K 2`，并把 `(2 : K) = 0`、`(-1 : K) = 1` 两个判据桥到它，
于是「3 + k」的计数可以在 `[CharP K 2]` 与 `¬ CharP K 2` 两种类型环境下直接陈述。

内容：
1. `cast_eq_mod_two`：`(2 : K) = 0` 时任意自然数标量只依赖 `n % 2`；
2. `charP_two_of_two_eq_zero`／`charP_two_iff_two_eq_zero`：命题 ↔ 类型类；
3. `two_eq_zero_of_neg_one_eq_one`／`neg_one_eq_one_of_two_eq_zero`／
   `charP_two_iff_neg_one_eq_one`／`not_charP_two_iff_neg_one_ne_one`：三个判据等价；
4. 类型级计数：`orbit_space_ncard_of_charP_two`（`3 + (|K|−1)`）、
   `orbit_space_ncard_of_not_charP_two`（`3 + (|K|−1)/2`）；
5. 双非零轨道同型：`double_orbit_ncard_of_charP_two`（`|K|−1`）／`_of_not_charP_two`（`2(|K|−1)`）；
6. 像的基数同型：`fullInvImage_ncard_of_charP_two`／`_of_not_charP_two`（经 §165 `fullInvImageEquiv`）；
7. 判决：`charP_two_type_level_dichotomy`、`char_two_type_level_verdict`。

依赖：§162 `OrbitFiberCard`、§163 `FullInvariant`、§165 `FullInvariantImage`。
-/

import MUFPFormalization.FullInvariantImage
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.FieldOrbitComplete
open MUFPF.SupportClassFun
open MUFPF.FullInvariant
open MUFPF.FullInvariantImage
open MUFPF.OrbitFiberCard

namespace MUFPF.CharTwoTypeLevel

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. `(2 : K) = 0` 下的模 2 归约 -/

/-- `(2 : K) = 0` 时，`n` 的标量值只取决于 `n % 2`。 -/
theorem cast_eq_mod_two (h2 : (2 : K) = 0) (n : ℕ) : (n : K) = ((n % 2 : ℕ) : K) := by
  have hzero : ((2 * (n / 2) : ℕ) : K) = 0 := by
    push_cast
    rw [h2, zero_mul]
  calc (n : K) = (((n % 2 + 2 * (n / 2)) : ℕ) : K) := by rw [Nat.mod_add_div]
    _ = ((n % 2 : ℕ) : K) + ((2 * (n / 2) : ℕ) : K) := by rw [Nat.cast_add]
    _ = ((n % 2 : ℕ) : K) := by rw [hzero, add_zero]

/-! ## 2. 命题 `(2 : K) = 0` 与类型类 `CharP K 2` -/

/-- `(2 : K) = 0` ⟹ `CharP K 2`（用模 2 归约逐 `n` 判定）。 -/
theorem charP_two_of_two_eq_zero (h2 : (2 : K) = 0) : CharP K 2 :=
  ⟨fun n => by
    rw [cast_eq_mod_two h2 n]
    rcases Nat.mod_two_eq_zero_or_one n with h | h
    · rw [h, Nat.cast_zero]
      exact ⟨fun _ => Nat.dvd_iff_mod_eq_zero.mpr h, fun _ => rfl⟩
    · rw [h, Nat.cast_one]
      constructor
      · intro h1
        exact absurd h1 one_ne_zero
      · intro hd
        have hz : n % 2 = 0 := Nat.dvd_iff_mod_eq_zero.mp hd
        omega⟩

/-- ★★★★ 桥一：`CharP K 2 ↔ (2 : K) = 0`。 -/
theorem charP_two_iff_two_eq_zero : CharP K 2 ↔ (2 : K) = 0 :=
  ⟨fun _ => CharP.cast_eq_zero K 2, charP_two_of_two_eq_zero⟩

/-! ## 3. 命题 `(-1 : K) = 1` 与类型类 `CharP K 2` -/

/-- `(-1 : K) = 1` ⟹ `(2 : K) = 0`。 -/
theorem two_eq_zero_of_neg_one_eq_one (h : (-1 : K) = 1) : (2 : K) = 0 := by
  have h1 : (1 : K) + 1 = 0 := by
    have hc := neg_add_cancel (1 : K)
    rwa [h] at hc
  have h2 : (2 : K) = (1 : K) + 1 := by norm_num
  rw [h2]
  exact h1

/-- `(2 : K) = 0` ⟹ `(-1 : K) = 1`。 -/
theorem neg_one_eq_one_of_two_eq_zero (h2 : (2 : K) = 0) : (-1 : K) = 1 := by
  calc (-1 : K) = -1 + (2 : K) := by rw [h2, add_zero]
    _ = 1 := by norm_num

/-- ★★★★ 桥二：`CharP K 2 ↔ (-1 : K) = 1`。 -/
theorem charP_two_iff_neg_one_eq_one : CharP K 2 ↔ (-1 : K) = 1 :=
  ⟨fun _ => neg_one_eq_one_of_two_eq_zero (CharP.cast_eq_zero K 2),
   fun h => charP_two_of_two_eq_zero (two_eq_zero_of_neg_one_eq_one h)⟩

/-- 否定版：`¬ CharP K 2 ↔ (-1 : K) ≠ 1`。 -/
theorem not_charP_two_iff_neg_one_ne_one : ¬ CharP K 2 ↔ (-1 : K) ≠ 1 :=
  ⟨fun h h1 => h (charP_two_iff_neg_one_eq_one.mpr h1),
   fun h1 hc => h1 (charP_two_iff_neg_one_eq_one.mp hc)⟩

/-! ## 4. 类型级计数：轨道空间 -/

/-- ★★★★ 类型级·特征二（`[CharP K 2]`）：`#轨道空间 = 3 + (|K| − 1)`。 -/
theorem orbit_space_ncard_of_charP_two [CharP K 2] :
    Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) :=
  orbit_space_ncard_char_two (neg_one_eq_one_of_two_eq_zero (CharP.cast_eq_zero K 2))

/-- ★★★★ 类型级·非特征二（`¬ CharP K 2`）：`#轨道空间 = 3 + (|K| − 1)/2`。 -/
theorem orbit_space_ncard_of_not_charP_two (h : ¬ CharP K 2) :
    Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) / 2 :=
  orbit_space_ncard_odd (fun h1 => h (charP_two_iff_neg_one_eq_one.mpr h1))

/-! ## 5. 类型级计数：双非零轨道 -/

/-- ★★★★ 类型级·特征二：双非零轨道点数 `= |K| − 1`。 -/
theorem double_orbit_ncard_of_charP_two [CharP K 2] {p : K × K} (h3 : classOf p = 3) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = Fintype.card K - 1 :=
  double_orbit_ncard_char_two_pure
    (neg_one_eq_one_of_two_eq_zero (CharP.cast_eq_zero K 2)) h3

/-- ★★★★ 类型级·非特征二：双非零轨道点数 `= 2(|K| − 1)`。 -/
theorem double_orbit_ncard_of_not_charP_two (h : ¬ CharP K 2) {p : K × K}
    (h3 : classOf p = 3) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = 2 * (Fintype.card K - 1) :=
  double_orbit_ncard_odd_pure (fun h1 => h (charP_two_iff_neg_one_eq_one.mpr h1)) h3

/-! ## 6. 类型级计数：完全不变量的像 -/

/-- ★★★★ 像基数 = 轨道空间基数（§165 等势的计数形式）。 -/
theorem fullInvImage_ncard_eq_orbit_space :
    Nat.card ↥(Set.range (fullInv (K := K))) = Nat.card (Quotient (ms K)) :=
  (Nat.card_congr (fullInvImageEquiv (K := K))).symm

/-- ★★★★ 类型级·特征二：像的基数 `= 3 + (|K| − 1)`。 -/
theorem fullInvImage_ncard_of_charP_two [CharP K 2] :
    Nat.card ↥(Set.range (fullInv (K := K))) = 3 + (Fintype.card K - 1) := by
  rw [fullInvImage_ncard_eq_orbit_space]
  exact orbit_space_ncard_of_charP_two (K := K)

/-- ★★★★ 类型级·非特征二：像的基数 `= 3 + (|K| − 1)/2`。 -/
theorem fullInvImage_ncard_of_not_charP_two (h : ¬ CharP K 2) :
    Nat.card ↥(Set.range (fullInv (K := K))) = 3 + (Fintype.card K - 1) / 2 := by
  rw [fullInvImage_ncard_eq_orbit_space]
  exact orbit_space_ncard_of_not_charP_two h

/-! ## 7. 判决 -/

/-- ★★★★ 二分判词：`CharP K 2` 的两种类型环境下计数的完整二分，且开关本身可由 `(-1 : K) = 1` 判定。 -/
theorem charP_two_type_level_dichotomy :
    ((2 : K) = 0 ↔ CharP K 2) ∧
      (((-1 : K) = 1) ↔ CharP K 2) ∧
      (CharP K 2 → Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1)) ∧
      (¬ CharP K 2 → Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) / 2) ∧
      (CharP K 2 →
        Nat.card ↥(Set.range (fullInv (K := K))) = 3 + (Fintype.card K - 1)) ∧
      (¬ CharP K 2 →
        Nat.card ↥(Set.range (fullInv (K := K))) = 3 + (Fintype.card K - 1) / 2) := by
  refine ⟨charP_two_iff_two_eq_zero.symm, charP_two_iff_neg_one_eq_one.symm, ?_, ?_, ?_, ?_⟩
  · intro hc
    exact @orbit_space_ncard_of_charP_two K _ _ _ hc
  · exact orbit_space_ncard_of_not_charP_two
  · intro hc
    exact @fullInvImage_ncard_of_charP_two K _ _ _ hc
  · exact fullInvImage_ncard_of_not_charP_two

/-- 判决合取：三条桥、两条类型级计数、两条轨道计数、两条像计数、判决本身。 -/
theorem char_two_type_level_verdict :
    (CharP K 2 ↔ (2 : K) = 0) ∧
      (CharP K 2 ↔ (-1 : K) = 1) ∧
      (¬ CharP K 2 ↔ ((-1 : K) ≠ 1)) ∧
      (CharP K 2 → Nat.card ↥(Set.range (fullInv (K := K))) = 3 + (Fintype.card K - 1)) ∧
      (¬ CharP K 2 →
        Nat.card ↥(Set.range (fullInv (K := K))) = 3 + (Fintype.card K - 1) / 2) ∧
      (∀ p : K × K, classOf p = 3 → CharP K 2 →
        Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = Fintype.card K - 1) ∧
      (∀ p : K × K, classOf p = 3 → ¬ CharP K 2 →
        Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = 2 * (Fintype.card K - 1)) := by
  refine ⟨charP_two_iff_two_eq_zero, charP_two_iff_neg_one_eq_one,
    not_charP_two_iff_neg_one_ne_one, ?_, ?_, ?_, ?_⟩
  · intro hc
    exact @fullInvImage_ncard_of_charP_two K _ _ _ hc
  · exact fullInvImage_ncard_of_not_charP_two
  · intro p h3 hc
    exact @double_orbit_ncard_of_charP_two K _ _ _ hc p h3
  · intro p h3 h
    exact double_orbit_ncard_of_not_charP_two h h3

end MUFPF.CharTwoTypeLevel
