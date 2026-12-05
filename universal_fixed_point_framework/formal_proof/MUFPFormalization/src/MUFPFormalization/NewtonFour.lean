/-
# §224 `NewtonFour`：`N = 4` 上的两条 Newton 定论形态

本模块把 §223（`k = 3`、`N = 3`）的定论形态推到 **`N = 4`**，并补上本 toolchain 的
结构缺口 `det_fin_four`。全程任意 `CommRing`、全程不除法。

## 1. 结构缺口

本 toolchain **无** `Matrix.det_fin_four`。此处以 `Matrix.det_succ_row_zero`
（沿第 0 行展开）＋ `Matrix.det_fin_three` 自建 24 项显式展开 `det_fin_four`。
该引理是后续所有 `N = 4` 读数的地基。

## 2. 两条定论形态（尺寸谱在 `N = 4` 处的分叉）

- `k = 3`：右侧**不能**是 `det`。§223 的 `newton_three_trace_form`
  （`tr³ − 3 tr·tr₂ + 2 tr₃ = 6 det`）依赖 `e₃ = det`，而后者只在 `N = 3` 成立。
  故 `N = 4` 的 `k = 3` 形态必须写成 `e₃` 侧：
  `six_esymm3_fin_four : 6 e₃ = tr³ − 3 tr·tr₂ + 2 tr₃`，
  其中 `esymm3FinFour` 是四个主子式之和（`e₃` 的组合定义在 `N = 4` 上的展开）。
  本批用 `not_six_det_general_fin_four` 把这个分叉机检为**证伪**：把 `e₃` 换成 `det`
  的版本在 `ℚ` 上被单位阵直接反驳（`6 ≠ 24`）。
- `k = 4`：`N = 4` 时 `e₄ = det`（§222 `esymmSum_top` 的 `N = 4` 实例），故 `k = 4`
  的右侧**正是** `24 det`：
  `newton_four_fin_four : tr⁴ − 6 tr² tr₂ + 3 tr₂² + 8 tr tr₃ − 6 tr₄ = 24 det`。
  这是本链第一条 `k ≥ 4` 且右侧为行列式的机检定理。

## 3. 特征 2 的退化（不作判据，只作影子）

`ℤ/2` 上 `6 = 2 = 0`、`3 = 1`、`24 = 0`，故两条恒等式都退化为「两边只由迹构成」：
`k = 3` 影子 `tr³ = tr·tr₂`（与 §223 `zmod_two_trace_shadow` 同式）；
`k = 4` 影子 `tr⁴ + tr₂² = 0`（`det` 从式子中整体消失）。
两者皆**不是**判据，只登记为「该环上常数塌缩后的残余等式」。

## 4. 边界自陈（五条）

1. `esymm3FinFour` 是**按定义**写出的「四个主子式之和」，与 §222 `SlotDomain.esymmSum M 3 univ`
   的同一性已由 §230 `MUFPF.E3SlotIdentity.esymm3FinFour_eq_esymmSum` **机检**
   （桥接：`univ.powersetCard 3 = univ.image (erase ·)` ＋ `Finset.sum_image` ＋ 重标到 `succAbove`）。
   本批保证的是组合对象本身满足 `k = 3` 恒等式。
2. `k = 3` 的一般 `N` 仍未机检。本批只补 `N = 4` 这一个尺寸；一般 `N` 需要「增广一维」的
   `p` 差分 ＋ `e₃` 增广闭式（见笔记 §224.7 的代数闭合，未 Lean 化）。
3. `det_fin_four` 沿第 0 行展开，依赖 `Fin.succAbove` 的具体归一；不涉及转置／列展开等其它口径。
4. 特征 2 两条影子只是实例等式，不构成「特征 2 判据」；`ZMod 2` 的域结构取实例未复证素数性。
5. 全模块无除法、无 `sorry`、无 `: True` 式登记收尾；每条形如「任意 `CommRing`、任意矩阵」的全称命题。
-/
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic

open Matrix

namespace MUFPF.NewtonFour

variable {R : Type*} [CommRing R]

/-- `Fin 4` 上行列式的 24 项显式展开（本 toolchain 无 `Matrix.det_fin_four`）。 -/
theorem det_fin_four (A : Matrix (Fin 4) (Fin 4) R) :
    A.det =
      A 0 0 * (A 1 1 * A 2 2 * A 3 3 - A 1 1 * A 2 3 * A 3 2 - A 1 2 * A 2 1 * A 3 3
              + A 1 2 * A 2 3 * A 3 1 + A 1 3 * A 2 1 * A 3 2 - A 1 3 * A 2 2 * A 3 1)
      - A 0 1 * (A 1 0 * A 2 2 * A 3 3 - A 1 0 * A 2 3 * A 3 2 - A 1 2 * A 2 0 * A 3 3
              + A 1 2 * A 2 3 * A 3 0 + A 1 3 * A 2 0 * A 3 2 - A 1 3 * A 2 2 * A 3 0)
      + A 0 2 * (A 1 0 * A 2 1 * A 3 3 - A 1 0 * A 2 3 * A 3 1 - A 1 1 * A 2 0 * A 3 3
              + A 1 1 * A 2 3 * A 3 0 + A 1 3 * A 2 0 * A 3 1 - A 1 3 * A 2 1 * A 3 0)
      - A 0 3 * (A 1 0 * A 2 1 * A 3 2 - A 1 0 * A 2 2 * A 3 1 - A 1 1 * A 2 0 * A 3 2
              + A 1 1 * A 2 2 * A 3 0 + A 1 2 * A 2 0 * A 3 1 - A 1 2 * A 2 1 * A 3 0) := by
  rw [Matrix.det_succ_row_zero, Fin.sum_univ_four]
  simp only [Matrix.det_fin_three]
  simp [Fin.succAbove_of_castSucc_lt, Fin.succAbove_of_le_castSucc, Fin.succAbove_zero]
  ring

/-- `Fin 4` 的迹显式化。 -/
theorem trace_fin_four (A : Matrix (Fin 4) (Fin 4) R) :
    A.trace = A 0 0 + A 1 1 + A 2 2 + A 3 3 := by
  simp [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_four]

/-- `N = 4` 上的 `e₃`：四个主子式之和（按组合定义展开）。 -/
def esymm3FinFour (M : Matrix (Fin 4) (Fin 4) R) : R :=
  (M.submatrix (Fin.succAbove (3 : Fin 4)) (Fin.succAbove (3 : Fin 4))).det
    + (M.submatrix (Fin.succAbove (2 : Fin 4)) (Fin.succAbove (2 : Fin 4))).det
    + (M.submatrix (Fin.succAbove (1 : Fin 4)) (Fin.succAbove (1 : Fin 4))).det
    + (M.submatrix (Fin.succAbove (0 : Fin 4)) (Fin.succAbove (0 : Fin 4))).det

/-- `N = 4` 上 `k = 3` 的定论形态：右侧是 `6 e₃`（不是 `6 det`）。 -/
theorem six_esymm3_fin_four (M : Matrix (Fin 4) (Fin 4) R) :
    6 * esymm3FinFour M
      = M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace := by
  simp only [esymm3FinFour, Matrix.det_fin_three]
  simp [Fin.succAbove_of_castSucc_lt, Fin.succAbove_of_le_castSucc, Fin.succAbove_zero,
    Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_four]
  ring

/-- `N = 4` 上 `k = 4` 的定论形态：`e₄ = det`，故右侧是 `24 det`。 -/
theorem newton_four_fin_four (M : Matrix (Fin 4) (Fin 4) R) :
    M.trace ^ 4 - 6 * M.trace ^ 2 * (M * M).trace + 3 * (M * M).trace ^ 2
        + 8 * M.trace * (M * M * M).trace - 6 * (M * M * M * M).trace = 24 * M.det := by
  rw [det_fin_four]
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_four]
  ring

/-- 证伪：`N = 4` 上 `k = 3` 的右侧不能写成 `det`（单位阵即反驳）。 -/
theorem not_six_det_general_fin_four :
    ¬ (∀ M : Matrix (Fin 4) (Fin 4) ℚ,
        6 * M.det = M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace) := by
  intro h
  have h1 := h 1
  simp [Matrix.det_one, Matrix.trace_one, Fintype.card_fin] at h1
  norm_num at h1

/-- 特征 2 影子（`k = 3`）：`tr³ = tr · tr₂`，与 §223 `zmod_two_trace_shadow` 同式。 -/
theorem six_esymm3_fin_four_zmod_two_shadow (M : Matrix (Fin 4) (Fin 4) (ZMod 2)) :
    M.trace ^ 3 = M.trace * (M * M).trace := by
  have h := six_esymm3_fin_four M
  have h6 : (6 : ZMod 2) = 0 := by decide
  have h3 : (3 : ZMod 2) = 1 := by decide
  have h2 : (2 : ZMod 2) = 0 := by decide
  rw [h6, h3, h2] at h
  simp only [zero_mul, one_mul] at h
  simp only [add_zero] at h
  exact sub_eq_zero.mp h.symm

/-- 特征 2 影子（`k = 4`）：`tr⁴ + tr₂² = 0`，`det` 从式子中整体消失。 -/
theorem newton_four_fin_four_zmod_two_shadow (M : Matrix (Fin 4) (Fin 4) (ZMod 2)) :
    M.trace ^ 4 + (M * M).trace ^ 2 = 0 := by
  have h := newton_four_fin_four M
  have h6 : (6 : ZMod 2) = 0 := by decide
  have h24 : (24 : ZMod 2) = 0 := by decide
  have h3 : (3 : ZMod 2) = 1 := by decide
  have h8 : (8 : ZMod 2) = 0 := by decide
  rw [h6, h24, h3, h8] at h
  simp only [zero_mul, one_mul] at h
  simp only [sub_zero, add_zero] at h
  simpa using h

/-- `N = 4` 上 `det` 与 §222 的零号槽同一：`coeff 0 = det`（符号 `(-1)^4 = 1`）。 -/
theorem charpoly_coeff_zero_fin_four (M : Matrix (Fin 4) (Fin 4) R) :
    M.charpoly.coeff 0 = M.det := by
  have h := Matrix.det_eq_sign_charpoly_coeff M
  rw [Fintype.card_fin] at h
  have hs : (-1 : R) ^ 4 = 1 := by norm_num
  rw [hs, one_mul] at h
  exact h.symm

/-- 把 `k = 4` 的定论形态改写成 §222 的槽语言：`24 · coeff 0` 侧。 -/
theorem newton_four_slot_zero (M : Matrix (Fin 4) (Fin 4) R) :
    24 * M.charpoly.coeff 0
      = M.trace ^ 4 - 6 * M.trace ^ 2 * (M * M).trace + 3 * (M * M).trace ^ 2
        + 8 * M.trace * (M * M * M).trace - 6 * (M * M * M * M).trace := by
  rw [charpoly_coeff_zero_fin_four]
  exact (newton_four_fin_four M).symm

/-- `ℤ/12` 上 `24 = 0`：`k = 4` 恒等式退化为「行列式从式子中消失」，与 §223 的
`six_mul_not_cancelable_zmod_six` 同一机制。 -/
theorem newton_four_fin_four_zmod_twelve_det_blind (M : Matrix (Fin 4) (Fin 4) (ZMod 12)) :
    M.trace ^ 4 - 6 * M.trace ^ 2 * (M * M).trace + 3 * (M * M).trace ^ 2
        + 8 * M.trace * (M * M * M).trace - 6 * (M * M * M * M).trace = 0 := by
  have h := newton_four_fin_four M
  have h24 : (24 : ZMod 12) = 0 := by decide
  rw [h24] at h
  simpa using h

end MUFPF.NewtonFour
