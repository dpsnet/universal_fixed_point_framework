import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.AugmentTrace
import MUFPFormalization.AugmentDetE3
import MUFPFormalization.E3SumInsert
import MUFPFormalization.SlotDomain
import MUFPFormalization.XMinusY

/-!
# §236 `E3AugIncrement`：增广 `e₃` 的增量式（M3 的 `n = 2` 档）

账本 M3 的标的物是 §224.7 第四式 `e₃(M) = e₃(A) + d·e₂(A) − X + Y` 与 §233 消去式
`X − Y = tr(A)·cut − cross` 的合成：

  `e₃(aug A b c d) = e₃(A) + d·e₂(A) − tr(A)·cut b c + cross A b c`

§226 已给**六倍形式**（`six_det_aug_fin_two`、`six_esymm3_aug_fin_three`，任意 `CommRing`、
不除法）。本批去掉六倍因子，给出 `n = 2` 档的直接式并取载体读数。

## 1. 为什么 `n = 2` 档能去六倍

`Fin 2` 上没有三元子集，故 `e₃(A) = 0` 无条件成立（§222 `esymmSum_three_fin_two`）；
`e₂(A)` 只剩唯一主子式 `twoDet A 0 1`（§235 已机检 `twoDet` 与 2×2 子式 `det` 同值）。
于是第四式左端退化为 `det(aug)`，右端的三项全部显式。全程只用 `det_fin_three` 与 `ring`。

## 2. `d` 的线性项即灵敏度谱

`e₃` 对末槽 `d` 的差分恰为 `d·e₂(A)`：`cut`、`cross`、`tr(A)` 都不含 `d`，故差分把常数项消掉。
这与 §228 的 `∂e_k(aug)/∂d = e_{k−1}(A)` 在 `k = 3` 上同值，可视为该谱的独立复核
（§228 走迹／行列式侧，本批走主子式侧）。

## 3. 载体读数

`A = diag(0, 2)`、`b ≡ 3`、`c ≡ 1`、`d = 1`（`ℚ` 上）：`e₂(A) = 0`、`tr = 2`、`cut = 6`、
`cross = 6`，故 `e₃(aug) = 0 − 2·6 + 6 = −6`。**读数与 `d = 1 + h` 的 `h` 无关**，因为乘在
`d` 上的系数 `e₂(A)` 为零——这是 §231 M8 定论（`e₃` 冻结归因于 `e₂(A) = 0`）在增广侧的同构现象。

## 4. 边界自陈（四条）

1. 本模块只做 `n = 2` 档。`n = 3` 档（4×4 `esymm3FinFour`）未过：`succAbove` 索引使
   `aug` 的 `dite` 展开后目标过大，`ring` 在 24 项上炸开；需先证 `aug` 在 `succAbove` 索引下的
   四分块取值引理（`castSucc ↔ succAbove` 桥），把目标压到可 `ring` 的规模再做。
2. 一般 `n` 未做：`esymmSum` 用 `Finset` 枚举，与 §235 的 `![x,p,q]` 固定序之间缺一条
   `equivFin` 桥；这是 M3 收口的核心缺口，已登记。
3. 不用除法、不用六倍因子，对任意 `CommRing` 成立。
4. 无占位证明、无 `: True` 式登记收尾。
-/
open Matrix

namespace MUFPF.E3AugIncrement

variable {R : Type*} [CommRing R]

/-- **`n = 2` 档增量式（直接形态，无六倍因子）**：
`e₃(aug) = e₃(A) + d·e₂(A) − tr(A)·cut + cross`，其中 `e₃(A) = 0`、`e₂(A) = twoDet A 0 1`。 -/
theorem e3_aug_fin_two (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 -> R) (d : R) :
    (MUFPF.AugmentTrace.aug A b c d).det
      = MUFPF.E3SumInsert.twoDet A 0 1 * d
        - A.trace * MUFPF.AugmentTrace.cut b c
        + MUFPF.AugmentTrace.cross A b c := by
  rw [MUFPF.AugmentDetE3.det_aug_fin_two_closed, MUFPF.E3SumInsert.twoDet,
    Matrix.trace_fin_two, MUFPF.AugmentTrace.cut, MUFPF.AugmentTrace.cross]
  simp only [Fin.sum_univ_two]
  ring

/-- **末槽灵敏度（`k = 3` 档）**：`e₃` 对 `d` 的差分 = `d · e₂(A)`。 -/
theorem e3_aug_fin_two_slope (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 -> R) (d : R) :
    (MUFPF.AugmentTrace.aug A b c d).det - (MUFPF.AugmentTrace.aug A b c 0).det
      = MUFPF.E3SumInsert.twoDet A 0 1 * d := by
  rw [e3_aug_fin_two, e3_aug_fin_two]
  ring

/-- **载体 2+1 的读数**：`A = diag(0,2)`、`b ≡ 3`、`c ≡ 1`、`d = 1` 给 `e₃(aug) = −6`，
与 `h` 无关（`e₂(A) = 0`）。 -/
theorem carrier_e3_minus_six :
    (MUFPF.AugmentTrace.aug (Matrix.diagonal (fun i : Fin 2 => ![0, 2] i) : Matrix (Fin 2) (Fin 2) ℚ)
      (fun _ => 3) (fun _ => 1) 1).det = -6 := by
  rw [e3_aug_fin_two]
  simp [MUFPF.E3SumInsert.twoDet, MUFPF.AugmentTrace.cut, MUFPF.AugmentTrace.cross,
    Matrix.diagonal_apply, Fin.sum_univ_two]
  norm_num

end MUFPF.E3AugIncrement
