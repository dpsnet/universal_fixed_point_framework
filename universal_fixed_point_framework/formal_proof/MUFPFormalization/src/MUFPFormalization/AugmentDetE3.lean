/-
MUFPF · §226 增广行列式与 `e₃` 双侧闭式（第 278 批）

`§225` 的 `AugmentTrace` 给出了「往 `n × n` 矩阵插一个下标」的三阶迹闭式
（`tr`、`tr₂`、`tr₃`）与 `k = 3` 的六倍增量
`Φ(aug) − Φ(A) = 6 (d e₂(A) − tr(A) · cut b c + cross A b c)`，
其中 `Φ(M) = tr M³ − 3 tr M · tr M² + 2 tr M³`（`6 e₃` 的迹形态）。

本模块把同一个增量搬到**行列式侧**与**`e₃` 侧**，并在尺寸阶梯上定出可用窗口。全部命题为
「任意 `CommRing`、任意矩阵、不除法」的全称形式；唯一带除法的两条显式标为 `ℚ` 专属。

一、尺寸阶梯（三条闭式，逐级加一维）
  1. `n = 1 → 2`：`det(aug) = A₀₀ d − b₀ c₀`（`det_aug_fin_one_closed`，纯 `det_fin_two`）。
  2. `n = 2 → 3`：`det(aug)` 的九项显式展开（`det_aug_fin_two_closed`，纯 `det_fin_three` ＋ `ring`）；
     以及六倍闭式 `6 det(aug) = 6 (d e₂ − tr · cut + cross)`（`six_det_aug_fin_two`）。
  3. `n = 3 → 4`：`e₃` 侧六倍闭式
     `6 e₃(aug) = 6 (det A + (d e₂ − tr · cut + cross))`（`six_esymm3_aug_fin_three`）。

二、窗口边界（两条定界命题）
  - `n = 0 → 1` 段没有（`no_det_side_at_fin_zero`）：`1 × 1` 上 `Φ ≡ 0` 而 `det = d`。
  - `n = 1 → 2` 段**没有**行列式侧闭式：`2 × 2` 上 `Φ ≡ 0`（`no_det_side_at_fin_one`）——
    因为该段 `e₃ = 0`，`Φ` 与 `det` 不同阶。
  - `n = 3 → 4` 段行列式侧**失效**（`not_six_det_aug_fin_three`）：`A = I₃`、`b = c = 0`、`d = 1`
    时左侧 `6`、右侧 `18`。这正是 §224「`e₃ ≠ det` 当 `N = 4`」在增广链上的入口。
  - 合起来：`aug` 的尺寸是 `(n+1) × (n+1)`，`e₃ = det` 只在 `n + 1 = 3`，故
    **`det` 侧在这条阶梯上只有一个可用点 `n = 2`**；`det_side_window` 把 `n = 0, 1` 的恒零
    与 `n = 2` 的六倍闭式并成一个机检三合取。

三、两条独立路径（同一条 `n = 2 → 3` 命题的两次证明）
  - 牛顿路径：`newton3_increment` ＋ `general_form_at_two` ＋ `newton_three_trace_form`
    （`six_det_aug_fin_two`，任意 `CommRing`）。
  - 显式路径：`det_aug_fin_two_closed` ＋ `e₂ = det`（`ℚ`）＋ `ring`
    （`six_det_aug_fin_two_rat_second_path`）。
  两路径在 `ℚ` 上给出同一式子，构成互证。

四、一般 `n` 的可加归纳步
  `inc_newton3_form : Φ(aug) = Φ(A) + 6 (d e₂ − tr · cut + cross)`，对任意 `n` 成立。
  这是 §226 手算骨架里「归纳步只需 `two_e2sum`」的机检形态：`e₃` 侧的一般化缺口
  （`X − Y = tr(A) · s − t` 的分拆）不在本模块内，留作开口。

导入只含 Mathlib 的 `Determinant.Basic`／`Trace` 与本库的 `NewtonTwo`／`NewtonThree`／
`NewtonFour`／`AugmentTrace`。零 `sorry`、零 `: True`、零除法（`ℚ` 两条除外）。
-/
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.NewtonTwo
import MUFPFormalization.NewtonThree
import MUFPFormalization.NewtonFour
import MUFPFormalization.AugmentTrace

namespace MUFPF.AugmentDetE3

open Matrix
open MUFPF.AugmentTrace

/-! ### 一、一般 `n` 的可加归纳步 -/

section Generic

variable {R : Type*} [CommRing R]

/-- 一般 `n → n+1` 的**可加形态**归纳步：`Φ(aug) = Φ(A) + 6 (d e₂ − tr · cut + cross)`。 -/
theorem inc_newton3_form {n : ℕ} (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    newton3Form (aug A b c d)
      = newton3Form A
        + 6 * (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c + cross A b c) := by
  have hin := newton3_increment A b c d
  linear_combination hin

/-! ### 二、尺寸阶梯的底层：`n = 1 → 2` -/

/-- `n = 0 → 1` 段没有行列式侧闭式：`1 × 1` 上 `Φ ≡ 0`（`e₃ = 0`），但 `det(aug) = d`。 -/
theorem no_det_side_at_fin_zero (A : Matrix (Fin 0) (Fin 0) R) (b c : Fin 0 → R) (d : R) :
    newton3Form (aug A b c d) = 0 := by
  simp only [newton3Form]
  simp [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply]
  ring

/-- `n = 1 → 2` 的行列式显式闭式。 -/
theorem det_aug_fin_one_closed (A : Matrix (Fin 1) (Fin 1) R) (b c : Fin 1 → R) (d : R) :
    (aug A b c d).det = A 0 0 * d - b 0 * c 0 := by
  rw [Matrix.det_fin_two]
  simp [aug]

/-- `n = 1 → 2` 段没有行列式侧闭式：该段 `2 × 2` 上 `Φ ≡ 0`（`e₃ = 0`），
`Φ` 与 `det` 不同阶。 -/
theorem no_det_side_at_fin_one (A : Matrix (Fin 1) (Fin 1) R) (b c : Fin 1 → R) (d : R) :
    newton3Form (aug A b c d) = 0 := by
  have h := MUFPF.NewtonThree.general_form_at_two (aug A b c d)
  simpa [newton3Form] using h

/-! ### 三、`n = 2 → 3`：行列式侧的显式闭式 -/

/-- `n = 2` 侧行列式的九项显式展开（不依赖任何牛顿恒等式，只用 `det_fin_three` ＋ `ring`）。 -/
theorem det_aug_fin_two_closed (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 → R) (d : R) :
    (aug A b c d).det =
      A 0 0 * (A 1 1 * d - b 1 * c 1) - A 0 1 * (A 1 0 * d - b 1 * c 0)
        + b 0 * (A 1 0 * c 1 - A 1 1 * c 0) := by
  rw [Matrix.det_fin_three]
  simp [aug]
  ring

/-- **`n = 2 → 3` 的六倍闭式（牛顿路径）**：不除法，任意 `CommRing`。 -/
theorem six_det_aug_fin_two (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 → R) (d : R) :
    6 * (aug A b c d).det
      = 6 * (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
          + cross A b c) := by
  have key : newton3Form (aug A b c d)
      = 6 * (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
          + cross A b c) := by
    have hin := newton3_increment A b c d
    have hA : newton3Form A = 0 := MUFPF.NewtonThree.general_form_at_two A
    simp only [newton3Form] at hin hA ⊢
    linear_combination hin + hA
  have hM : newton3Form (aug A b c d) = 6 * (aug A b c d).det := by
    simp only [newton3Form]
    exact MUFPF.NewtonThree.newton_three_trace_form _
  rw [← hM]
  exact key

/-! ### 四、`n = 3 → 4`：`e₃` 侧的六倍闭式 -/

/-- **`n = 3 → 4` 的 `e₃` 侧六倍闭式**：增量与 `n = 2 → 3` 逐字同形，只有基值换成 `det A`
（`3 × 3` 上 `e₃ = det`）。 -/
theorem six_esymm3_aug_fin_three (A : Matrix (Fin 3) (Fin 3) R) (b c : Fin 3 → R) (d : R) :
    6 * MUFPF.NewtonFour.esymm3FinFour (aug A b c d)
      = 6 * (A.det + (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
          + cross A b c)) := by
  have key : newton3Form (aug A b c d)
      = 6 * A.det + 6 * (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
          + cross A b c) := by
    have hin := newton3_increment A b c d
    have hA : newton3Form A = 6 * A.det := by
      simp only [newton3Form]
      exact MUFPF.NewtonThree.newton_three_trace_form A
    simp only [newton3Form] at hin hA ⊢
    linear_combination hin + hA
  have hM : 6 * MUFPF.NewtonFour.esymm3FinFour (aug A b c d) = newton3Form (aug A b c d) := by
    simp only [newton3Form]
    exact MUFPF.NewtonFour.six_esymm3_fin_four _
  rw [hM, key]
  ring

/-- **阶梯窗口三合取**：`n = 0`、`n = 1` 两段 `Φ` 恒零，`n = 2` 段六倍闭式成立。
即在机检范围内，`det` 侧恰有一个可用点。 -/
theorem det_side_window :
    (∀ (A : Matrix (Fin 0) (Fin 0) R) (b c : Fin 0 → R) (d : R), newton3Form (aug A b c d) = 0)
      ∧ (∀ (A : Matrix (Fin 1) (Fin 1) R) (b c : Fin 1 → R) (d : R),
          newton3Form (aug A b c d) = 0)
      ∧ (∀ (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 → R) (d : R),
          6 * (aug A b c d).det
            = 6 * (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
                + cross A b c)) :=
  ⟨no_det_side_at_fin_zero, no_det_side_at_fin_one, six_det_aug_fin_two⟩

end Generic

/-! ### 五、`ℚ` 专属：除法读出与第二条独立路径 -/

/-- `Fin 2` 上 `e₂ = det`（`ℚ` 上消去 `2` 后成立）。 -/
theorem e2sum_eq_det_fin_two_rat (A : Matrix (Fin 2) (Fin 2) ℚ) :
    MUFPF.NewtonTwo.e2sum A Finset.univ = A.det := by
  rw [Matrix.det_fin_two]
  have h2 := MUFPF.NewtonTwo.two_e2sum A Finset.univ
  have hd := MUFPF.NewtonThree.two_det_fin_two A
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_two,
    Matrix.det_fin_two] at h2 hd
  linarith

/-- **第二条独立路径**：`n = 2` 六倍闭式由显式展开 ＋ `e₂ = det` 直接算出，
不经过 `newton3_increment`／`general_form_at_two`／`newton_three_trace_form`。 -/
theorem six_det_aug_fin_two_rat_second_path (A : Matrix (Fin 2) (Fin 2) ℚ)
    (b c : Fin 2 → ℚ) (d : ℚ) :
    6 * (aug A b c d).det
      = 6 * (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
          + cross A b c) := by
  rw [det_aug_fin_two_closed, e2sum_eq_det_fin_two_rat, Matrix.det_fin_two,
    Matrix.trace_fin_two]
  simp only [cut, cross, Fin.sum_univ_two]
  ring

/-- `ℚ` 上的除法读出（`6` 可逆，六倍式可解出 `e₃` 本身）。 -/
theorem esymm3_aug_fin_three_rat (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d : ℚ) :
    MUFPF.NewtonFour.esymm3FinFour (aug A b c d)
      = A.det + (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
          + cross A b c) := by
  have h := six_esymm3_aug_fin_three A b c d
  exact mul_left_cancel₀ (by norm_num : (6 : ℚ) ≠ 0) h

/-! ### 六、证伪：行列式侧的窗口在 `n = 3 → 4` 关闭 -/

/-- **证伪：`det` 侧闭式在 `n = 3 → 4` 上失效**。反例 `A = I₃`、`b = c = 0`、`d = 1`：
左侧 `6 · det I₄ = 6`，右侧 `6 · (1 · e₂(I₃)) = 6 · 3 = 18`。 -/
theorem not_six_det_aug_fin_three :
    ¬ (∀ (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d : ℚ),
        6 * (aug A b c d).det
          = 6 * (d * MUFPF.NewtonTwo.e2sum A Finset.univ - A.trace * cut b c
              + cross A b c)) := by
  intro h
  have hinst := h 1 (0 : Fin 3 → ℚ) (0 : Fin 3 → ℚ) (1 : ℚ)
  have haug : aug (1 : Matrix (Fin 3) (Fin 3) ℚ) (0 : Fin 3 → ℚ) (0 : Fin 3 → ℚ) (1 : ℚ)
      = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [aug]
  have hdet : (aug (1 : Matrix (Fin 3) (Fin 3) ℚ) (0 : Fin 3 → ℚ) (0 : Fin 3 → ℚ)
      (1 : ℚ)).det = 1 := by
    rw [haug, Matrix.det_one]
  have htr : (1 : Matrix (Fin 3) (Fin 3) ℚ).trace = 3 := by
    simp [Matrix.trace_one]
  have hcut : cut (0 : Fin 3 → ℚ) (0 : Fin 3 → ℚ) = 0 := by
    simp [cut]
  have hcr : cross (1 : Matrix (Fin 3) (Fin 3) ℚ) (0 : Fin 3 → ℚ) (0 : Fin 3 → ℚ) = 0 := by
    simp [cross]
  have he2 : MUFPF.NewtonTwo.e2sum (1 : Matrix (Fin 3) (Fin 3) ℚ) Finset.univ = 3 := by
    have h2 : 2 * MUFPF.NewtonTwo.e2sum (1 : Matrix (Fin 3) (Fin 3) ℚ) Finset.univ
        = (1 : Matrix (Fin 3) (Fin 3) ℚ).trace ^ 2
          - Matrix.trace ((1 : Matrix (Fin 3) (Fin 3) ℚ) * 1) := by
      simpa [MUFPF.NewtonTwo.e2sum] using
        MUFPF.NewtonTwo.newton_two (1 : Matrix (Fin 3) (Fin 3) ℚ)
    simp [Matrix.trace_one] at h2
    linarith
  rw [hdet, htr, hcut, hcr] at hinst
  simp only [one_mul, mul_zero, sub_zero, add_zero] at hinst
  rw [he2] at hinst
  norm_num at hinst


/-! ### 七、载体的有理切片（`A = diag(0,2)`、`b = 3`、`c = 1`） -/

/-- 同一切片上 `6 · det(aug) = -36`。 -/
theorem carrier_fin_two_rat :
    6 * (aug (Matrix.diagonal ![0, 2]) (fun _ => 3) (fun _ => 1) (1 : ℚ)).det = -36 := by
  rw [det_aug_fin_two_closed]
  simp
  norm_num

/-- 同一切片上 `d e₂ - tr · cut + cross = -6`。 -/
theorem carrier_fin_two_rat_increment :
    (1 : ℚ) * MUFPF.NewtonTwo.e2sum (Matrix.diagonal ![0, 2]) Finset.univ
        - (Matrix.diagonal ![0, 2]).trace * cut (fun _ : Fin 2 => 3) (fun _ : Fin 2 => 1)
        + cross (Matrix.diagonal ![0, 2]) (fun _ : Fin 2 => 3) (fun _ : Fin 2 => 1) = -6 := by
  rw [e2sum_eq_det_fin_two_rat, Matrix.det_fin_two, Matrix.trace_fin_two]
  simp [Matrix.diagonal_apply, cut, cross, Fin.sum_univ_two]
  norm_num
end MUFPF.AugmentDetE3
