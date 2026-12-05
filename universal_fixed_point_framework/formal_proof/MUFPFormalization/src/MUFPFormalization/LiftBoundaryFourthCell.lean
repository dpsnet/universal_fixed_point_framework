/-
MUFPF §212 —— 抬升边界的第四格：`Infinite` 是、`IsDomain` 否

问题
----
§211 把 §210 抬升引理的两条前提逐条判掉，留下一个**空格**（§211 边界第 4 条、
本模块要清的那一格）：「去掉 `[IsDomain]` 但保留 `[Infinite]`」的反例未构造，
并给出提示「无限环含零因子：如 `ℝ × ℝ` 上 `(1,0)` 型多项式」。本模块先按提示
试，结果**提示不成立**，再给出真正的第四格见证。

结果
----
1. ★★★★★ `lift_fails_prod_infinite`：任意 `[CommRing S] [Infinite S]`，
   `ZMod 4 × S` 上 `(2,0) · (X² − X)` 处处取零而 `coeff 2 = (2,0) ≠ 0`。
   第四格由此被填：环是无限的（第二因子 `S` 无限），却非整环。
2. ★★★★★ `fourth_cell_exists`：`∃ K, CommRing K ∧ Infinite K ∧ ¬ IsDomain K ∧
   抬升为假`——四格表齐了。
3. ★★★★ `prod_real_annihilator_trivial`：**§211.4 提示被证伪的机制**。
   `ℝ × ℝ` 上若 `e · (t² − t) = 0` 对**每个** `t` 成立，则 `e = 0`
   （取 `t = (2,0)` 逼 `e₁ · 2 = 0`，取 `t = (0,2)` 逼 `e₂ · 2 = 0`）。
   故 `ℝ × ℝ` 上照搬 §211 的见证形状只能得到零多项式：**两个无限整环的乘积
   不给第四格**，第四格必须有一个**有限**（周期）的零因子因子。
4. ★★★★ `hintPoly_eval_two_ne_zero`：把提示写成具体多项式
   `C (1,0) · X · (X − C (1,0))` 后，它在 `t = (2,0)` 处取 `(2,0) ≠ 0`，
   即它连「除两点外取零」都不满足。
5. ★★★★★ `lift_boundary_four_cell`：`ℝ` 真／`ZMod 2` 假／`ZMod 4` 假／
   `ZMod 4 × ℤ` 假四向并列——`[Infinite]` 与 `[IsDomain]` 在逻辑上相互独立，
   两条都是 §210 抬升引理真正用到的前提。

诚实边界
--------
1. 本模块只判定「点值恒等 ⟹ 多项式恒等」这一条；§205–§211 其余结论不在此复核。
2. `ℤ` 只是第二因子的一个实例（`lift_fails_prod_infinite` 对任意无限
   `CommRing` 成立）；`lift_fails_prod_real` 另给出 `S = ℝ`，说明第二因子是
   **域**也不救。
3. `prod_real_annihilator_trivial` 只否掉「`e · (X² − X)` 这一个形状」在
   `ℝ × ℝ` 上的可行性；**不**主张「`ℝ × ℝ` 上抬升引理成立」。后者需要把
   任意 `P` 按两个投影分解，本模块未做，登记为开口。
4. 第四格见证处处取零，故「除两点外」的两点选择在本格内不产生额外信息；
   本模块不谈「最小次数反例」。
5. `ZMod 4` 的零因子结构（`2 · 2 = 0`）沿用 §211 的实例，本模块不复证。
-/

import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic
import MUFPFormalization.LiftBoundaryAudit

namespace MUFPF.LiftBoundaryFourthCell

open Polynomial

/-! ## 一、见证：`ZMod 4 × S` 上 `(2,0) · (X² − X)` -/

/-- 第四格见证多项式：第一坐标取自 `ZMod 4` 的零因子 `2`，第二坐标取 `0`。 -/
noncomputable def witnessProd (S : Type) [CommRing S] : Polynomial (ZMod 4 × S) :=
  Polynomial.C (2, 0) * (Polynomial.X ^ 2 - Polynomial.X)

/-- `2 ≠ 0` 于 `ZMod 4`（沿用 §211 的口径，重给以便本模块自足）。 -/
theorem two_ne_zero_zmod4 : (2 : ZMod 4) ≠ 0 := by decide

/-- `t² − t` 在 `ZMod 4` 上恒偶：这是第一坐标能配 `2` 归零的算术原因。 -/
theorem zmod4_two_mul_sq_sub_self (c : ZMod 4) : (2 : ZMod 4) * (c ^ 2 - c) = 0 := by
  fin_cases c <;> decide

/-- `witnessProd` 的二次项系数是 `(2,0)`。 -/
theorem witnessProd_coeff_two (S : Type) [CommRing S] :
    Polynomial.coeff (witnessProd S) 2 = ((2, 0) : ZMod 4 × S) := by
  simp [witnessProd, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow, Polynomial.coeff_X]

/-- ★★★★ `(2,0) ≠ 0`：非零性只由第一坐标见证，**与第二因子无关**。 -/
theorem two_zero_ne_zero_prod (S : Type) [CommRing S] : ((2, 0) : ZMod 4 × S) ≠ 0 := by
  intro h
  have h1 : (2 : ZMod 4) = 0 := by simpa using congrArg Prod.fst h
  exact absurd h1 two_ne_zero_zmod4

/-- ★★★★ `witnessProd` 在每个点取零：第一坐标靠 `2 · (c² − c) = 0`，第二坐标靠因子 `0`。 -/
theorem witnessProd_eval_zero (S : Type) [CommRing S] (t : ZMod 4 × S) :
    (witnessProd S).eval t = 0 := by
  obtain ⟨c, s⟩ := t
  simp [witnessProd, zmod4_two_mul_sq_sub_self]

/-- ★★★★★ **第四格反例（一般形态）**：`ZMod 4 × S`（`S` 无限）上抬升引理为假。
    无限性来自 `S`，非整环性来自 `ZMod 4` 的零因子——两条前提互不蕴含。 -/
theorem lift_fails_prod_infinite (S : Type) [CommRing S] [Infinite S] :
    ¬ (∀ P : Polynomial (ZMod 4 × S),
        (∀ t : ZMod 4 × S, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) := by
  intro h
  have hP : witnessProd S = 0 := h _ (by intro t _ _; exact witnessProd_eval_zero S t)
  apply two_zero_ne_zero_prod S
  have hc := congrArg (fun p => Polynomial.coeff p 2) hP
  rw [witnessProd_coeff_two, Polynomial.coeff_zero] at hc
  exact hc

/-- ★★★★ 第二因子取 `ℝ`（无限**域**）也不救。 -/
theorem lift_fails_prod_real :
    ¬ (∀ P : Polynomial (ZMod 4 × ℝ),
        (∀ t : ZMod 4 × ℝ, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) :=
  lift_fails_prod_infinite ℝ

/-! ## 二、第四格的存在性（四格表补齐） -/

/-- ★★★★ `ZMod 4 × ℤ` 非整环：`(2,0) · (0,1) = 0` 而两因子皆非零。 -/
theorem not_isDomain_prod : ¬ IsDomain (ZMod 4 × ℤ) := by
  intro h
  have hz : ((2, 0) : ZMod 4 × ℤ) * ((0, 1) : ZMod 4 × ℤ) =
      ((2, 0) : ZMod 4 × ℤ) * 0 := by simp
  have hb : ((0, 1) : ZMod 4 × ℤ) ≠ 0 := by
    intro h1
    have h2 : (1 : ℤ) = 0 := by simpa using congrArg Prod.snd h1
    exact absurd h2 (by decide)
  refine hb (@mul_left_cancel₀ (ZMod 4 × ℤ) _ _ h.toIsCancelMulZero.toIsLeftCancelMulZero
    ((2, 0) : ZMod 4 × ℤ) ((0, 1) : ZMod 4 × ℤ) 0 (two_zero_ne_zero_prod ℤ) hz)

/-- ★★★★★ **第四格被填**：存在无限、非整环、且抬升为假的对象。 -/
theorem fourth_cell_exists :
    ∃ (K : Type) (_ : CommRing K) (_ : Infinite K), ¬ IsDomain K ∧
      ¬ (∀ P : Polynomial K,
          (∀ t : K, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) :=
  ⟨ZMod 4 × ℤ, inferInstance, inferInstance, not_isDomain_prod, lift_fails_prod_infinite ℤ⟩

/-! ## 三、`ℝ × ℝ` 提示的证伪 -/

/-- ★★★★ **机制**：`ℝ × ℝ` 上 `e · (t² − t) = 0` 若对每个 `t` 成立，则 `e = 0`。
    取 `t = (2,0)` 得 `e₁ · 2 = 0`，取 `t = (0,2)` 得 `e₂ · 2 = 0`，`ℝ` 无零因子。
    故「两个无限整环的乘积」上照搬 §211 见证形状**只能得到零**。 -/
theorem prod_real_annihilator_trivial (e : ℝ × ℝ)
    (h : ∀ t : ℝ × ℝ, e * (t ^ 2 - t) = 0) : e = 0 := by
  have key2 : ((2 : ℝ), (0 : ℝ)) ^ 2 - ((2 : ℝ), (0 : ℝ)) = ((2 : ℝ), (0 : ℝ)) := by norm_num
  have key0 : ((0 : ℝ), (2 : ℝ)) ^ 2 - ((0 : ℝ), (2 : ℝ)) = ((0 : ℝ), (2 : ℝ)) := by norm_num
  have hA : e * ((2 : ℝ), 0) = 0 := by
    have hh := h ((2 : ℝ), 0)
    simpa only [key2] using hh
  have hB : e * ((0 : ℝ), 2) = 0 := by
    have hh := h ((0 : ℝ), 2)
    simpa only [key0] using hh
  have h1 : e.1 * 2 = 0 := by
    have hh := congrArg (fun p : ℝ × ℝ => p.1) hA
    calc e.1 * 2 = (e * ((2 : ℝ), 0)).1 := by simp
      _ = 0 := hh
  have h2 : e.2 * 2 = 0 := by
    have hh := congrArg (fun p : ℝ × ℝ => p.2) hB
    calc e.2 * 2 = (e * ((0 : ℝ), 2)).2 := by simp
      _ = 0 := hh
  have e1 : e.1 = 0 := (mul_eq_zero.mp h1).resolve_right (by norm_num)
  have e2 : e.2 = 0 := (mul_eq_zero.mp h2).resolve_right (by norm_num)
  exact Prod.ext e1 e2

/-- §211.4 提示写成的具体多项式：`C (1,0) · X · (X − C (1,0))`。 -/
noncomputable def hintPoly : Polynomial (ℝ × ℝ) :=
  Polynomial.C ((1, 0) : ℝ × ℝ) * Polynomial.X *
    (Polynomial.X - Polynomial.C ((1, 0) : ℝ × ℝ))

/-- ★★★★ **提示不成立**：该形状在 `t = (2,0)` 处取 `(2,0) ≠ 0`，
    连「除 `0`、`1` 外处处取零」都不满足。 -/
theorem hintPoly_eval_two_ne_zero : hintPoly.eval ((2 : ℝ), 0) ≠ 0 := by
  simp [hintPoly]
  norm_num

/-! ## 四、四格表 -/

/-- ★★★★★ **四格表齐**：`ℝ`（真）／`ZMod 2`（假，有限整环）／`ZMod 4`（假，有限非整环）／
    `ZMod 4 × ℤ`（假，无限非整环）。`[Infinite]` 与 `[IsDomain]` 互不蕴含，
    且两条都是 §210 抬升引理真正用到的前提。 -/
theorem lift_boundary_four_cell :
    (∀ P : Polynomial ℝ, (∀ t : ℝ, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0)
      ∧ (¬ (∀ P : Polynomial (ZMod 2),
            (∀ t : ZMod 2, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0))
      ∧ (¬ (∀ P : Polynomial (ZMod 4),
            (∀ t : ZMod 4, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0))
      ∧ (¬ (∀ P : Polynomial (ZMod 4 × ℤ),
            (∀ t : ZMod 4 × ℤ, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0)) :=
  ⟨fun P h => MUFPF.CharpolyStaggerLift.poly_eq_zero_of_vanishes_off 0 1 P h,
    MUFPF.LiftBoundaryAudit.lift_fails_zmod2,
    MUFPF.LiftBoundaryAudit.lift_fails_zmod4,
    lift_fails_prod_infinite ℤ⟩

end MUFPF.LiftBoundaryFourthCell
