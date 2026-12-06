/-
# XMinusY：`X − Y = tr(A)·cut − cross` 的机检化（§233）

§224.7 的第四式

    e₃(M) = e₃(A) + d·e₂(A) − X + Y

把「对角对求和」`X` 与「非对角对求和」`Y` 分开记账，装配时需要

    X − Y = tr(A)·cut − cross。

§232.5 已在数值上发现该式成立（2+2 载体 `6 = 2·6 − 6`），并判定
「`X`、`Y` 各自分拆」不是必需，可整块消去。用户 2026-12-06 裁决
「M6 可消去，就改变消去等级做必要调整」。本模块即把该消去形态机检化：

* `xTerm_eq`         — `X` 化为 `tr(A)·cut − Σ A_ii b_i c_i`；
* `cross_eq`         — `cross` 化为 `Y + Σ A_ii b_i c_i`；
* `xTerm_sub_yTerm`  — 两式相减，对角项互相抵掉（**M6 消去形态**）；
* `six_e3_aug_xy`    — 与 §226 `six_esymm3_aug_fin_three` 装配，得
                       `6·e₃(aug) = 6·(det A + d·e₂(A) − (X − Y))`，
                       即 §224.7 第四式在 `n = 3`（`aug` 为 4×4）的机检形态；
* `carrier_cut` / `carrier_cross` / `carrier_xy` — 框架 2+2 载体读数。

依赖：§232 `PairOffDiag.pair_prod` 与 `PairOffDiag.diag_offdiag_split`，
`cut` / `cross` 取 §225 `AugmentTrace` 的定义，装配式取 §226 `AugmentDetE3`。
-/
import Mathlib.Data.Finset.Prod
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.PairOffDiag
import MUFPFormalization.NewtonTwo
import MUFPFormalization.NewtonFour
import MUFPFormalization.AugmentTrace
import MUFPFormalization.AugmentDetE3

open Finset

namespace MUFPF.XMinusY

variable {n : Nat} {R : Type*} [CommRing R]

/-- 对角对求和 `X = Σ_{i≠j} A_ii b_j c_j`。 -/
def xTerm (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) : R :=
  ∑ p ∈ Finset.univ.offDiag, A p.1 p.1 * (b p.2 * c p.2)

/-- 非对角对求和 `Y = Σ_{i≠j} A_ij b_j c_i`。 -/
def yTerm (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) : R :=
  ∑ p ∈ Finset.univ.offDiag, A p.1 p.2 * (b p.2 * c p.1)

/-- `X = tr(A)·cut − Σ A_ii b_i c_i`：非对角对求和的行分裂。 -/
theorem xTerm_eq (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) :
    xTerm A b c
      = (∑ i, A i i) * MUFPF.AugmentTrace.cut b c - ∑ i, A i i * (b i * c i) := by
  rw [xTerm, MUFPF.PairOffDiag.pair_prod (s := Finset.univ)
    (f := fun i => A i i) (g := fun j => b j * c j)]
  simp [MUFPF.AugmentTrace.cut]

/-- `cross = Y + Σ A_ii b_i c_i`：`cross` 的全对求和按对角/非对角分裂。 -/
theorem cross_eq (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) :
    MUFPF.AugmentTrace.cross A b c = yTerm A b c + ∑ i, A i i * (b i * c i) := by
  rw [MUFPF.AugmentTrace.cross, MUFPF.PairOffDiag.diag_offdiag_split (s := Finset.univ)
    (F := fun p : Fin n × Fin n => A p.1 p.2 * b p.2 * c p.1)]
  simp [yTerm, mul_assoc]

/-- **M6 消去形态**：`X − Y = tr(A)·cut − cross`。对角项在两条通路中同现，相减即消。 -/
theorem xTerm_sub_yTerm (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) :
    xTerm A b c - yTerm A b c
      = (∑ i, A i i) * MUFPF.AugmentTrace.cut b c - MUFPF.AugmentTrace.cross A b c := by
  rw [xTerm_eq, cross_eq]
  ring

/-- §224.7 第四式的 `n = 3` 机检形态：`6·e₃(aug) = 6·(det A + d·e₂(A) − (X − Y))`。 -/
theorem six_e3_aug_xy (A : Matrix (Fin 3) (Fin 3) Rat) (b c : Fin 3 -> Rat) (d : Rat) :
    6 * MUFPF.NewtonFour.esymm3FinFour (MUFPF.AugmentTrace.aug A b c d)
      = 6 * (A.det + d * MUFPF.NewtonTwo.e2sum A Finset.univ
          - (xTerm A b c - yTerm A b c)) := by
  rw [MUFPF.AugmentDetE3.six_esymm3_aug_fin_three, xTerm_sub_yTerm]
  simp only [Matrix.trace, Matrix.diag]
  ring

/-- 框架 2+2 载体：`b = 3`、`c = 1` 给 `cut = 6`。 -/
theorem carrier_cut :
    MUFPF.AugmentTrace.cut (fun _ : Fin 2 => (3:Rat)) (fun _ : Fin 2 => (1:Rat)) = 6 := by
  simp [MUFPF.AugmentTrace.cut]
  norm_num

/-- 框架 2+2 载体：`A = diag(0,2)`、`b = 3`、`c = 1` 给 `cross = 6`。 -/
theorem carrier_cross :
    MUFPF.AugmentTrace.cross (Matrix.diagonal ![(0:Rat), 2])
      (fun _ : Fin 2 => 3) (fun _ : Fin 2 => 1) = 6 := by
  simp [MUFPF.AugmentTrace.cross, Matrix.diagonal]
  norm_num

/-- 框架 2+2 载体读数：`X − Y = 6 = 2·6 − 6`。 -/
theorem carrier_xy :
    xTerm (Matrix.diagonal ![(0:Rat), 2]) (fun _ : Fin 2 => 3) (fun _ : Fin 2 => 1)
      - yTerm (Matrix.diagonal ![(0:Rat), 2]) (fun _ : Fin 2 => 3) (fun _ : Fin 2 => 1) = 6 := by
  rw [xTerm_sub_yTerm, carrier_cut, carrier_cross]
  simp [Matrix.diagonal]
  norm_num

end MUFPF.XMinusY
