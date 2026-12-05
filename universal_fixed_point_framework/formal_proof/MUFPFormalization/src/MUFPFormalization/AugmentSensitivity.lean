/-
  AugmentSensitivity.lean —— 增广末槽的灵敏度谱（§228，第 280 批）

  问题：`aug A b c d` 只往右下角加一个标量槽 `d`。各个对称函数读数对这个槽的
  灵敏度是多少？本模块给出机检答案：**一阶导数的谱恰是 `A` 的上一阶对称函数**，
  即 `∂ e_k(aug)/∂ d = e_{k-1}(A)`。三个可用实例：

    1. `k = 1`（迹）：`tr(aug)(d + t) = tr(aug)(d) + t`，斜率 `1 = e₀(A)`，任意 `n`；
    2. `k = 2`（`e₂`）：斜率 `tr A`，**任意 `n`**（经 §221 `newton_two` 双用消去 `tr₂`）；
    3. `k = 3`（`e₃`）：斜率 `e₂(A)`，`Fin 3` 上（`ℚ`，经 §226 的 `e₃` 侧闭式）；
    4. `k = n + 1`（`det`）：斜率 `det A`，`Fin 2` 上（§226 的九项闭式）。

  推论（`det A = 0` 的载体）：`det` 与 `e₃` 两个读数对 `d` **完全不灵敏**。
  框架 2+1 载体 `A = diag(0, 2)` 正是这种：`det A = 0`、`e₂(A) = 0`，
  故 `√3`（只出现在 `d = 1 + h`）进不了 `det` 与 `e₃` 读数——这解释了 §226
  实测的 `det(aug) = −6`（`√3` 系数 0）不是巧合，而是斜率结构决定的。

  反面：`det A ≠ 0` 时 `det` 必然随 `d` 动（`det_moves_of_det_ne_zero`），
  故「det 恒对 d 不灵敏」在全域上为假（`not_det_blind_general`）。

  边界：`k = 4` 及以上在 `aug` 阶梯上没有对象（`aug` 只加一槽，`e₄` 需要 `n + 1 ≥ 4`，
  即 `n ≥ 3`，而 `k = 4` 的增广增量本批未做）；上述四条覆盖 `aug` 上 `k ≤ n + 1` 的全部槽，
  但 `k = 2` 与 `k = n + 1` 的斜率式分别只在 `ℚ` 与 `Fin 2` 上给出可判形式。见笔记 §228。
-/

import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.NewtonTwo
import MUFPFormalization.NewtonFour
import MUFPFormalization.AugmentTrace
import MUFPFormalization.AugmentDetE3
import MUFPFormalization.SlotDomain

namespace MUFPF.AugmentSensitivity

open Matrix
open MUFPF.AugmentTrace
open MUFPF.NewtonTwo
open MUFPF.NewtonFour
open MUFPF.AugmentDetE3
open MUFPF.SlotDomain

section Generic

variable {R : Type*} [CommRing R]

/-- `k = 1` 槽：迹对末槽的斜率恒为 `1 = e₀(A)`，任意 `n`。 -/
theorem trace_slope {n : ℕ} (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d t : R) :
    (aug A b c (d + t)).trace = (aug A b c d).trace + t := by
  rw [trace_aug, trace_aug]
  ring

/-- `k = n + 1` 槽（`Fin 2` 上的行列式）：斜率 `det A`，任意 `CommRing`。 -/
theorem det_slope_fin_two (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 → R) (d t : R) :
    (aug A b c (d + t)).det = (aug A b c d).det + A.det * t := by
  rw [det_aug_fin_two_closed, det_aug_fin_two_closed, Matrix.det_fin_two]
  ring

/-- 斜率为零的直接推论：`det A = 0` 的载体上 `det` 对 `d` 不灵敏。 -/
theorem det_indep_of_det_zero_fin_two (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 → R)
    (d t : R) (h : A.det = 0) : (aug A b c (d + t)).det = (aug A b c d).det := by
  rw [det_slope_fin_two A b c d t, h]
  ring

/-- `k = 2` 槽的闭式（`2` 倍形式，任意 `CommRing`）：`e₂(aug) = e₂(A) + d·tr A − cut`。
    ——证明是 §221 `newton_two` 的双用：对 `A` 与对 `aug` 各写一次，后者由 §225 的
    `trace_aug`、`trace_aug_sq` 给出 `tr = trA + d`、`tr₂ = tr₂A + d² + 2·cut`，
    相减即把 `tr₂` 两边同时消掉，只剩 `d·tr A − cut`。全程不除法。 -/
theorem two_e2sum_aug_closed {n : ℕ} (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    2 * e2sum (aug A b c d) Finset.univ
      = 2 * e2sum A Finset.univ + 2 * (d * A.trace - cut b c) := by
  have h1 : 2 * e2sum A Finset.univ = A.trace ^ 2 - (A * A).trace := by
    simpa [e2sum] using newton_two A
  have h2 : 2 * e2sum (aug A b c d) Finset.univ
      = (aug A b c d).trace ^ 2 - (aug A b c d * aug A b c d).trace := by
    simpa [e2sum] using newton_two (aug A b c d)
  have hpoly : (A.trace + d) ^ 2 - ((A * A).trace + d ^ 2 + 2 * cut b c)
      = (A.trace ^ 2 - (A * A).trace) + 2 * (d * A.trace - cut b c) := by ring
  rw [h2, trace_aug, trace_aug_sq, hpoly, ← h1]

end Generic

/-- 反面：`det A ≠ 0` 且 `t ≠ 0` 时 `det` 必然移动（`ℚ` 上可判）。 -/
theorem det_moves_of_det_ne_zero (A : Matrix (Fin 2) (Fin 2) ℚ) (b c : Fin 2 → ℚ)
    (d t : ℚ) (h1 : A.det ≠ 0) (h2 : t ≠ 0) :
    (aug A b c (d + t)).det ≠ (aug A b c d).det := by
  intro hc
  rw [det_slope_fin_two A b c d t] at hc
  have hz : A.det * t = 0 := by linarith
  exact h1 ((mul_eq_zero.mp hz).resolve_right h2)

/-- 证伪「`det` 恒对末槽不灵敏」：取 `A = 1`（`det = 1`）、`b = c = 0`、`d = 0`、`t = 1`。 -/
theorem not_det_blind_general :
    ¬ (∀ (A : Matrix (Fin 2) (Fin 2) ℚ) (b c : Fin 2 → ℚ) (d t : ℚ),
        (aug A b c (d + t)).det = (aug A b c d).det) := by
  intro h
  have hm := det_moves_of_det_ne_zero (1 : Matrix (Fin 2) (Fin 2) ℚ) (fun _ => 0) (fun _ => 0)
    0 1 (by simp [Matrix.det_one]) (by norm_num)
  exact hm (h 1 (fun _ => 0) (fun _ => 0) 0 1)

/-- `k = 3` 槽（`Fin 3` 上的 `e₃`）：斜率 `e₂(A)`，经 §226 的 `ℚ` 版 `e₃` 闭式。 -/
theorem six_e3_slope_fin_three (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ)
    (d t : ℚ) :
    esymm3FinFour (aug A b c (d + t)) = esymm3FinFour (aug A b c d) + e2sum A Finset.univ * t := by
  rw [esymm3_aug_fin_three_rat A b c (d + t), esymm3_aug_fin_three_rat A b c d]
  ring

/-- `k = 2` 槽的闭式（`ℚ` 上可除 `2`）：`e₂(aug) = e₂(A) + d·tr A − cut`。 -/
theorem e2sum_aug_closed {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (b c : Fin n → ℚ) (d : ℚ) :
    e2sum (aug A b c d) Finset.univ = e2sum A Finset.univ + d * A.trace - cut b c := by
  have h := two_e2sum_aug_closed A b c d
  linarith

/-- `k = 2` 槽的斜率：`e₂(aug)` 对末槽的一阶增量恰为 `tr A · t`，任意 `n`。 -/
theorem e2sum_slope {n : ℕ} (A : Matrix (Fin n) (Fin n) ℚ) (b c : Fin n → ℚ) (d t : ℚ) :
    e2sum (aug A b c (d + t)) Finset.univ
      = e2sum (aug A b c d) Finset.univ + A.trace * t := by
  rw [e2sum_aug_closed A b c (d + t), e2sum_aug_closed A b c d]
  ring

/-- 框架 2+1 载体的 `A` 槽：`diag(0, 2)`（`det = 0`、`e₂ = 0`）。 -/
def carrierA : Matrix (Fin 2) (Fin 2) ℚ := Matrix.diagonal ![(0 : ℚ), 2]

/-- 框架 2+1 载体的 `b` 槽。 -/
def carrierB : Fin 2 → ℚ := fun _ => 3

/-- 框架 2+1 载体的 `c` 槽。 -/
def carrierC : Fin 2 → ℚ := fun _ => 1

/-- 载体 `A` 槽的 `e₂`：因 `e₂ = det` 在 `Fin 2` 上，读数即 `0`。 -/
theorem e2sum_carrierA : e2sum carrierA Finset.univ = 0 := by
  rw [e2sum_eq_det_fin_two_rat carrierA, Matrix.det_fin_two]
  simp [carrierA]

/-- 载体上 `det` 对 `d` 不灵敏：恒为 `−6`（`√3` 无法进入这个读数）。 -/
theorem det_carrier_indep (d : ℚ) :
    (aug carrierA carrierB carrierC d).det = -6 := by
  rw [det_aug_fin_two_closed]
  simp [carrierA, carrierB, carrierC]
  norm_num

/-- 载体上 `e₃(aug)`：`3 × 3` 上 `e₃ = det`（§222 `esymmSum_top`），故同样冻结在 `−6`。
    ——注意这正是 §226 的「`e₃ = det` 只在 `n + 1 = 3`」：在 `n = 2` 的载体上，
    `e₃` 读数与 `det` 读数**是同一个数**，不是两个独立的读数。 -/
theorem e3_carrier_indep (d : ℚ) :
    esymmSum (aug carrierA carrierB carrierC d) 3 Finset.univ = -6 := by
  have h := esymmSum_top (aug carrierA carrierB carrierC d)
  simpa using h.trans (det_carrier_indep d)

/-- 载体上迹对 `d` 的读数：`tr = 2 + d`，`d` 的系数是 `1`（唯一带 `√3` 的读数）。 -/
theorem trace_carrier (d : ℚ) :
    (aug carrierA carrierB carrierC d).trace = 2 + d := by
  rw [trace_aug, Matrix.trace_fin_two]
  simp [carrierA]

/-- 三个读数在载体上的灵敏度分工（合取）：`det` 与 `e₃` 冻结在 `−6`，迹按 `1` 移动。 -/
theorem carrier_blind :
    (∀ d : ℚ, (aug carrierA carrierB carrierC d).det = -6)
    ∧ (∀ d : ℚ, esymmSum (aug carrierA carrierB carrierC d) 3 Finset.univ = -6)
    ∧ (∀ d t : ℚ,
        (aug carrierA carrierB carrierC (d + t)).trace
          = (aug carrierA carrierB carrierC d).trace + t) :=
  ⟨det_carrier_indep, e3_carrier_indep,
    fun d t => trace_slope carrierA carrierB carrierC d t⟩

end MUFPF.AugmentSensitivity
