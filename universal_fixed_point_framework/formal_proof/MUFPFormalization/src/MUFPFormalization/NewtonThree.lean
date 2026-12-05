/-
# §223 `k = 3` 的定论形态：`N = 3` 上的 Newton 三次恒等式

## 定位

§222 把「`k` 次系数槽 = `(−1)^k e_k`」的**可用域**机检为充要判据
`coeff (N − k) = (−1)^k e_k ⟺ (k ≤ N ∨ det = 0)`，并在 `N = 2` 上给出 `k = 3` 的
**退化形态**：`e₃ = 0` 强制 `tr·det − tr·tr(M²) + tr(M³) = 0`（`SlotDomain.newton_three_fin_two_form`）。
本批把同一句话在 `N = 3` 上说完整：`e₃ = det` 不再退化，Newton 三次恒等式取**定论形态**

  `tr(M)³ − 3·tr(M)·tr(M²) + 2·tr(M³) = 6·det M`，

且**全程不除法**（`6` 的逆不出现）。除以 `6` 的形式只在 `6` 可逆处成立（`ℚ` 版单列）。

## 为什么是整数倍形式

Newton 递推的标准写法是 `3 e₃ = e₂ p₁ − e₁ p₂ + p₃`，但 `e₂` 只在 `2` 可逆处才等于
`(p₁² − p₂)/2`（§221 的 `two_e2sum` 是整数倍形式，§222 的 `ℤ/4` 见证说明 `2` 不可消去）。
故本批一律发布**整数倍**形式 `6 e₃ = p₁³ − 3 p₁ p₂ + 2 p₃`：它不预设任何可逆性，
在任意 `CommRing` 上成立；可除性作为**单独一条**只在 `ℚ` 上给出。

## 与 §222 的接口

`N = 3` 上 `e₃ = det` 不需重证：`SlotDomain.esymmSum_top` 给出
`esymmSum M (card n) univ = M.det`，`card (Fin 3) = 3` 定义相等。本批只负责
**迹侧**（`p₁, p₂, p₃` 的坐标展开）与**两侧装配**，以及三条边界见证。

## 边界（本批自陈）

1. 只做 `N = 3`（`Fin 3`）。`N ≥ 4` 需 `det_fin_four` 类展开，本 toolchain 无
   `Matrix.det_fin_four`，须先补 Laplace 展开引理，本批未做。
2. 只做 `k = 3`。一般 `k` 的 Newton 递推（`k e_k = ∑ (−1)^{i−1} e_{k−i} p_i`）未机检。
3. `ℤ/2` 上的「影子形式」（`6 = 0`、`3 = 1`、`2 = 0`，恒等式退化为 `p₁³ = p₁ p₂`）
   只说明**系数退化**，不构成特征 2 的独立判据。
4. `ℤ/6` 上 `6` 不可消去只给**存在性见证**，不给「何时代数等式可除以 6」的一般判据。
5. 本批**删掉**了草稿里一条 `2 det = p₁² − p₂`（`N = 3`）：机检直接判假——`2 e₂ = p₁² − p₂`
   在 `N = 3` 成立的是 `e₂`（三主子式之和）与 `det` 无关；`e₂ = det` 只在 `N = 2` 成立。
   保留在笔记里作「凭直觉写下的伪恒等式」反例。
-/
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.SlotDomain

set_option linter.style.haveILetI false

namespace MUFPF.NewtonThree

open Matrix

variable {R : Type*} [CommRing R]

/-! ### 一、`N = 3` 上 `e₃ = det`（接 §222 的两端槽） -/

/-- `N = 3` 时三阶基本对称式就是行列式（`Fintype.card (Fin 3) = 3` 定义相等）。 -/
theorem esymmSum_three_eq_det (M : Matrix (Fin 3) (Fin 3) R) :
    MUFPF.SlotDomain.esymmSum M 3 Finset.univ = M.det :=
  MUFPF.SlotDomain.esymmSum_top M

/-! ### 二、Newton 三次恒等式的定论形态（不除法） -/

/-- **`N = 3` 的 Newton 三次恒等式**：`p₁³ − 3 p₁ p₂ + 2 p₃ = 6 e₃ = 6 det`。

`p_i = tr(M^i)`。等价于 `6 e₃ = p₁³ − 3 p₁ p₂ + 2 p₃`，对任意 `CommRing` 成立，
**不预设 `2`、`3`、`6` 的任何可逆性**。 -/
theorem newton_three_trace_form (M : Matrix (Fin 3) (Fin 3) R) :
    M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace = 6 * M.det := by
  rw [Matrix.det_fin_three]
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, Fin.sum_univ_three]
  ring

/-- 同一恒等式的 `e₃` 侧写法。 -/
theorem six_esymmSum_three (M : Matrix (Fin 3) (Fin 3) R) :
    6 * MUFPF.SlotDomain.esymmSum M 3 Finset.univ
      = M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace := by
  rw [esymmSum_three_eq_det]
  exact (newton_three_trace_form M).symm

/-! ### 三、`N = 2` 与 `N = 3` 的交叉一致性 -/

/-- `N = 2` 上 `2 det = p₁² − p₂`（此尺寸 `e₂ = det`，与 `N = 3` 不同）。 -/
theorem two_det_fin_two (M : Matrix (Fin 2) (Fin 2) R) :
    2 * M.det = M.trace ^ 2 - (M * M).trace := by
  simp only [Matrix.det_fin_two, Matrix.trace_fin_two, Matrix.mul_apply, Fin.sum_univ_two]
  ring

/-- **一般式在 `N = 2` 的读数恰为 `e₃ = 0`**：由 §222 的 `newton_three_fin_two_form`
（`p₁ det − p₁ p₂ + p₃ = 0`）与 `p₁² − 2 det − p₂ = 0` 推得
`p₁³ − 3 p₁ p₂ + 2 p₃ = 2·(p₁ det − p₁ p₂ + p₃) + p₁·(p₁² − 2 det − p₂) = 0`。

即两个尺寸不冲突：`N = 2` 侧是 `N = 3` 侧在 `e₃ = 0` 处的**退化**。 -/
theorem general_form_at_two (M : Matrix (Fin 2) (Fin 2) R) :
    M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace = 0 := by
  have hnf := MUFPF.SlotDomain.newton_three_fin_two_form M
  have hdet := two_det_fin_two M
  have hzero : M.trace ^ 2 - 2 * M.det - (M * M).trace = 0 := by
    rw [hdet]; ring
  calc M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace
      = 2 * (M.trace * M.det - M.trace * (M * M).trace + (M * M * M).trace)
          + M.trace * (M.trace ^ 2 - 2 * M.det - (M * M).trace) := by ring
    _ = 0 := by rw [hnf, hzero]; ring

/-! ### 四、边界见证：`6` 的地位 -/

/-- `ℚ` 上 `6` 可逆，除法形式成立（唯一一条带除法的版本）。 -/
theorem esymmSum_three_rat (M : Matrix (Fin 3) (Fin 3) ℚ) :
    MUFPF.SlotDomain.esymmSum M 3 Finset.univ
      = (M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace) / 6 := by
  have h := six_esymmSum_three M
  field_simp
  linarith [h]

/-- `ℤ/2` 上的系数影子：`6 = 0`、`3 = 1`、`2 = 0`，恒等式退化为 `p₁³ = p₁ p₂`。 -/
theorem zmod_two_trace_shadow (M : Matrix (Fin 3) (Fin 3) (ZMod 2)) :
    M.trace ^ 3 = M.trace * (M * M).trace := by
  have h := newton_three_trace_form M
  have h3 : (3 : ZMod 2) = 1 := by decide
  have h2 : (2 : ZMod 2) = 0 := by decide
  have h6 : (6 : ZMod 2) = 0 := by decide
  simp only [h3, h2, h6, one_mul, zero_mul, add_zero] at h
  exact sub_eq_zero.mp h

/-- `N = 1` 上 k=3 的左侧恒为零（`a³ − 3a³ + 2a³ = 0`）。 -/
theorem trace_form_fin_one_zero (M : Matrix (Fin 1) (Fin 1) R) :
    M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace = 0 := by
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply]
  simp
  ring

/-- `N = 1` 上 k=3 恒等式 ⟺ `6 det = 0`（与 §222 判据「`k > N` 时须 `det = 0`」一致）。 -/
theorem trace_form_fin_one_iff (M : Matrix (Fin 1) (Fin 1) R) :
    (M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace = 6 * M.det)
      ↔ 6 * M.det = 0 := by
  rw [trace_form_fin_one_zero M]
  exact ⟨fun h => h.symm, fun h => h.symm⟩

/-- `ℚ` 上的反例：`N = 1`、`M = 1` 时左侧为 `0`、右侧为 `6`，恒等式不成立。 -/
theorem trace_form_fin_one_fails_rat :
    ¬ ((1 : Matrix (Fin 1) (Fin 1) ℚ).trace ^ 3
        - 3 * (1 : Matrix (Fin 1) (Fin 1) ℚ).trace * ((1 : Matrix (Fin 1) (Fin 1) ℚ) * 1).trace
        + 2 * ((1 : Matrix (Fin 1) (Fin 1) ℚ) * 1 * 1).trace
        = 6 * (1 : Matrix (Fin 1) (Fin 1) ℚ).det) := by
  rw [trace_form_fin_one_zero]
  simp

/-- `ℤ/6` 上 `6` 不可消去：`6x = 6y` 成立而 `x ≠ y`（除法形式在零因子环上无意义）。 -/
theorem six_mul_not_cancelable_zmod_six :
    ∃ x y : ZMod 6, 6 * x = 6 * y ∧ x ≠ y := by
  refine ⟨0, 1, ?_, ?_⟩
  · decide
  · decide

end MUFPF.NewtonThree
