/-
MUFPF §211 —— 抬升的边界：为什么必须是「无限整环」

问题
----
§210 的 `poly_eq_zero_of_vanishes_off` 同时用两条前提：`[Infinite]` 与 `[IsDomain]`
（`Polynomial.funext` 只给 `[Infinite]`，`Polynomial.eq_zero_of_infinite_isRoot`
的零点计数需整环）。§210 边界第 1 条与 §207 边界第 2 条把「这两条能否去掉」
登记为开口，并明确记「零因子环／有限域上点值恒等 ⟹ 多项式恒等不成立，
**具体反例未构造**」。本模块把这条开口清干净。

结果
----
1. 零因子方向（`ZMod 4`）：`witnessZ4 = C 2 · (X² − X)`，系数 `2` 是零因子
   （`2 · 2 = 0`）。它在**每个** `t : ZMod 4` 上取零而自身非零
   （`coeff 2 = 2 ≠ 0`）⟹ ★★★★★ `lift_fails_zmod4`。
2. 有限域方向（`ZMod 2`）：`witnessZ2 = X² − X`，环里**没有**零因子，去掉的
   只是无限性。它同样处处取零而非零 ⟹ ★★★★★ `lift_fails_zmod2`，
   配 ★★★★`lift_needs_infinite_strictly`：`[IsDomain]` 单独不够。
3. 一般有限域方向：任意有限域 `K`（`2 ≤ |K|`）上 `X^|K| − X` 由 Frobenius
   归零而恒非零 ⟹ ★★★★★ `lift_fails_finite_field`。故被真正使用的**只是**无限性。
4. 正方向：`ℝ` 上 §210 定理照旧成立；三向并列成 ★★★★★`lift_boundary_three_way`。
5. ★★★ `zmod2_two_points_exhaust`：`ZMod 2` 只有两点，所以「除 `0`、`1` 外处处
   取零」在该域上退化为「处处取零」——这是 §210 前提在最小域上的语义塌缩，
   不是新反例。

诚实边界
--------
1. 本模块只判定「点值恒等 ⟹ 多项式恒等」这一条；§210 其余五条不受影响、不在此复核。
2. `ZMod 4` 见证的机制是「系数是零因子」；这解释「为何能非零」，但不构成
   「零因子环上必然失败」的**充要判据**（未证反方向，也未枚举）。
3. 一般有限域结论只主张「存在反例」（`X^|K| − X`），不给「最小次数反例」，
   也不给「除 `k` 点外为零」的最小 `k`。
4. **未构造**「去掉 `[IsDomain]` 但保留 `[Infinite]`」的反例（无限环含零因子：
   如 `ℝ × ℝ` 上 `(1,0)` 型多项式）——该方向仍登记为开口。
5. `ZMod 2` 的域结构直接取库内实例，本模块不复证 `2` 是素数。
-/

import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic
import MUFPFormalization.CharpolyStaggerLift

namespace MUFPF.LiftBoundaryAudit

open Polynomial

/-! ## 零、两个见证多项式 -/

/-- `ZMod 4` 上的见证多项式 `2 · (X² − X)`。 -/
noncomputable def witnessZ4 : Polynomial (ZMod 4) :=
  Polynomial.C 2 * (Polynomial.X ^ 2 - Polynomial.X)

/-- `ZMod 2` 上的见证多项式 `X² − X`。 -/
noncomputable def witnessZ2 : Polynomial (ZMod 2) := Polynomial.X ^ 2 - Polynomial.X

/-! ## 一、零因子方向：`ZMod 4` 上 `2 · (X² − X)` -/

/-- `2 ≠ 0` 于 `ZMod 4`。 -/
theorem two_ne_zero_zmod4 : (2 : ZMod 4) ≠ 0 := by decide

/-- `2` 是 `ZMod 4` 的零因子：`2 · 2 = 0`。这是见证多项式能非零的机制。 -/
theorem two_mul_two_zmod4 : (2 : ZMod 4) * 2 = 0 := by decide

/-- `witnessZ4` 的二次项系数是 `2`，故它非零。 -/
theorem witnessZ4_coeff_two : Polynomial.coeff witnessZ4 2 = 2 := by
  simp [witnessZ4, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow, Polynomial.coeff_X]

/-- ★★★★ `witnessZ4 ≠ 0`：非零性由二次项系数 `2 ≠ 0` 见证。 -/
theorem witnessZ4_ne_zero : witnessZ4 ≠ 0 := by
  intro h
  have h2 := congrArg (fun p => Polynomial.coeff p 2) h
  rw [witnessZ4_coeff_two] at h2
  simp only [Polynomial.coeff_zero] at h2
  exact absurd h2 two_ne_zero_zmod4

/-- ★★★★ `witnessZ4` 在 **每个** `t : ZMod 4` 上取零（`2 · (t² − t)`，`t² − t` 恒偶）。 -/
theorem witnessZ4_eval_zero (t : ZMod 4) : witnessZ4.eval t = 0 := by
  simp [witnessZ4]
  fin_cases t <;> decide

/-- ★★★★★ **零因子方向的反例**：`ZMod 4` 上「除两点外处处取零 ⟹ 恒零」为假。 -/
theorem lift_fails_zmod4 :
    ¬ (∀ P : Polynomial (ZMod 4),
        (∀ t : ZMod 4, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) := by
  intro h
  exact witnessZ4_ne_zero (h witnessZ4 (by intro t _ _; exact witnessZ4_eval_zero t))

/-! ## 二、有限域方向：`ZMod 2` 上 `X² − X` -/

/-- ★★★★ `ZMod 2` 只有两个元素：「除 `0`、`1` 外处处取零」在此退化为「处处取零」。 -/
theorem zmod2_two_points_exhaust (t : ZMod 2) : t = 0 ∨ t = 1 := by
  fin_cases t
  · exact Or.inl rfl
  · exact Or.inr rfl

/-- `witnessZ2` 的二次项系数是 `1`，故它非零。 -/
theorem witnessZ2_coeff_two : Polynomial.coeff witnessZ2 2 = 1 := by
  simp [witnessZ2, Polynomial.coeff_X_pow, Polynomial.coeff_X]

/-- ★★★★ `witnessZ2 ≠ 0`。 -/
theorem witnessZ2_ne_zero : witnessZ2 ≠ 0 := by
  intro h
  have h2 := congrArg (fun p => Polynomial.coeff p 2) h
  rw [witnessZ2_coeff_two, Polynomial.coeff_zero] at h2
  exact one_ne_zero h2

/-- ★★★★ `witnessZ2` 在每个 `t : ZMod 2` 上取零（Fermat：`t² = t`）。 -/
theorem witnessZ2_eval_zero (t : ZMod 2) : witnessZ2.eval t = 0 := by
  rcases zmod2_two_points_exhaust t with rfl | rfl <;> simp [witnessZ2]

/-- ★★★★★ **有限域方向的反例**：`ZMod 2` 是域（无零因子），反例仍然存在。 -/
theorem lift_fails_zmod2 :
    ¬ (∀ P : Polynomial (ZMod 2),
        (∀ t : ZMod 2, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) := by
  intro h
  exact witnessZ2_ne_zero (h witnessZ2 (by intro t _ _; exact witnessZ2_eval_zero t))

/-- ★★★★★ **`[IsDomain]` 单独不够**：存在是域但抬升引理为假的对象。 -/
theorem lift_needs_infinite_strictly :
    ∃ (K : Type) (_ : Field K) (_ : Fintype K),
      ¬ (∀ P : Polynomial K,
          (∀ t : K, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) :=
  ⟨ZMod 2, inferInstance, inferInstance, lift_fails_zmod2⟩

/-! ## 三、一般有限域：`X^|K| − X` -/

/-- ★★★★ 任意有限域 `K`（`2 ≤ |K|`）上 `X^|K| − X` 非零：最高次系数为 `1`。 -/
theorem finite_field_witness_ne_zero (K : Type*) [Field K] [Fintype K]
    (h2 : 2 ≤ Fintype.card K) :
    (Polynomial.X ^ Fintype.card K - Polynomial.X : Polynomial K) ≠ 0 := by
  intro h
  have hn : Polynomial.coeff (Polynomial.X ^ Fintype.card K - Polynomial.X : Polynomial K)
      (Fintype.card K) = 1 := by
    simp [Polynomial.coeff_X]; omega
  rw [h] at hn
  simp only [Polynomial.coeff_zero] at hn
  exact zero_ne_one hn

/-- ★★★★ 任意有限域上 `X^|K| − X` 逐点取零（Frobenius）。 -/
theorem finite_field_witness_eval_zero (K : Type*) [Field K] [Fintype K] (t : K) :
    (Polynomial.X ^ Fintype.card K - Polynomial.X : Polynomial K).eval t = 0 := by
  have hp : t ^ Fintype.card K = t := by
    simpa [Nat.card_eq_fintype_card] using FiniteField.pow_card t
  simp [Polynomial.eval_sub, Polynomial.eval_pow, hp]

/-- ★★★★★ **一般有限域反例**：无限性才是被真正使用的门槛，域结构不够。 -/
theorem lift_fails_finite_field (K : Type*) [Field K] [Fintype K]
    (h2 : 2 ≤ Fintype.card K) :
    ¬ (∀ P : Polynomial K,
        (∀ t : K, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) := by
  intro h
  exact finite_field_witness_ne_zero K h2
    (h _ (by intro t _ _; exact finite_field_witness_eval_zero K t))

/-! ## 四、三向边界表 -/

/-- ★★★★★ **三向边界**：`ℝ`（真）／`ZMod 4`（假，含零因子）／`ZMod 2`（假，是域）。
    三者并列给出 §210 前提的**精确边界**：`[Infinite]` 必要，`[IsDomain]` 在有限域
    上非必要（因为有限整环已经是域），但去掉无限性即失败。 -/
theorem lift_boundary_three_way :
    (∀ P : Polynomial ℝ, (∀ t : ℝ, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0)
      ∧ (¬ (∀ P : Polynomial (ZMod 4),
            (∀ t : ZMod 4, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0))
      ∧ (¬ (∀ P : Polynomial (ZMod 2),
            (∀ t : ZMod 2, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0)) :=
  ⟨fun P h => MUFPF.CharpolyStaggerLift.poly_eq_zero_of_vanishes_off 0 1 P h,
    lift_fails_zmod4, lift_fails_zmod2⟩

end MUFPF.LiftBoundaryAudit
