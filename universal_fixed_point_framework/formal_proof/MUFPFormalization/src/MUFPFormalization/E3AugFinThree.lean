import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.AugmentTrace
import MUFPFormalization.AugmentDetE3
import MUFPFormalization.NewtonFour
import MUFPFormalization.E3SumInsert

/-!
# §237 `E3AugFinThree`：增广 `e₃` 增量式的 `n = 3` 档

§236 只做到 `n = 2` 档：`esymm3FinFour` 的 `succAbove` 索引与 `aug` 的 `dite` 撞在一起，
`simp only [aug]` 匹配不上，`ring` 在 24 项上抛 `Application type mismatch`。

本批的钥匙是 `simp` 的 `decide` 扩展：
`simp (config := { decide := true }) [aug, Fin.succAbove]`。
`Fin.succAbove` 的定义是 `if i.castSucc < p then i.castSucc else i.succ`，其谓词是 `Fin` 的比较；
`Matrix.det_fin_three` 展开后索引已全部落在 `0 / 1 / 2` 这些具体数上，故谓词是 `decide` 可判定的。
默认 `simp` 不求值这类 `if`，`aug` 的 `dite` 因此悬空；打开 `decide` 后两级条件一起化简，
目标从「24 项带条件式」降为「24 项纯多项式」，`ring` 随即闭合。

## 结构读法（三条，各自可核）

1. `esymm3FinFour` 的四项按 `succAbove 3 / 2 / 1 / 0` 取主子式；`succAbove 3` 是 `last`，
   其像全落在 `Fin 3` 块内，故该项恰为 `det A`（`Fin.castSucc_lt_last` 可证谓词为真）。
2. 其余三项各跳过 `A` 的一个指标，等价于「`A` 去掉该指标的 2×2 增广」的 `det`。
   把三项按 `e3_aug_fin_two`（§236）展开，得到
   `Σ_m [twoDet(A_omit m)·d − tr(A_omit m)·cut_omit m + cross_omit m]`。
3. 对 `n = 3`，`Σ_m tr(A_omit m)·cut_omit m = 2D + X`、`Σ_m cross_omit m = 2D + Y`，
   其中 `D = Σ_i A_ii b_i c_i`、`X = Σ_{i≠j} A_ii b_j c_j`、`Y = Σ_{i≠j} A_ij b_j c_i`。
   两式里的 `2D` 同值反号，相减即消，剩下 `−X + Y = −(tr A · cut − cross)`（§233）。
   这就是「三个 2×2 增量式相加即为 4×4 增量式」的代数原因，也是本批为何能一次 `ring` 闭合。

## 边界自陈（三条）

1. 本模块只做 `n = 3` 一档。一般 `n` 仍缺 §236.5 的三条归约引理（`e3_sum_split_last`、
   `aug_submatrix_block`、`triple_cycle`），未机检。
2. 上面的第 2、3 条是**读数解释**，不是机检对象：模块里只有整块的 `e3_aug_fin_three`
   与载体读数，没有「三项分别展开」的中间定理。若要把解释升成定理，需先造
   「舍去第 m 个指标」的 `Fin 2 → Fin 3` 嵌入与 `submatrix` 的 reindex 桥。
3. 载体 `A = diag(0,2,1)` 上 `e2Fin3 A = 2 ≠ 0`，故 `e₃` 随 `d` 移动，与 §236 的
   `e₂(A) = 0` 情形不同；本模块不主张「`n = 3` 也冻结」。
-/

open Matrix

namespace MUFPF.E3AugFinThree

variable {R : Type*} [CommRing R]

/-- `Fin 3` 上的 `e₂`：三个 2×2 主子式之和。 -/
def e2Fin3 (A : Matrix (Fin 3) (Fin 3) R) : R :=
  A 0 0 * A 1 1 - A 0 1 * A 1 0 + A 0 0 * A 2 2 - A 0 2 * A 2 0
    + A 1 1 * A 2 2 - A 1 2 * A 2 1

/-- **`n = 3` 档增量式**：`e₃(aug) = e₃(A) + d·e₂(A) − tr(A)·cut + cross`，任意 `CommRing`。 -/
theorem e3_aug_fin_three (A : Matrix (Fin 3) (Fin 3) R) (b c : Fin 3 -> R) (d : R) :
    MUFPF.NewtonFour.esymm3FinFour (MUFPF.AugmentTrace.aug A b c d)
      = A.det + d * e2Fin3 A
        - A.trace * MUFPF.AugmentTrace.cut b c
        + MUFPF.AugmentTrace.cross A b c := by
  simp only [MUFPF.NewtonFour.esymm3FinFour, MUFPF.AugmentTrace.cut,
    MUFPF.AugmentTrace.cross, e2Fin3, Matrix.det_fin_three, Matrix.trace, Matrix.diag,
    Fin.sum_univ_three]
  simp (config := { decide := true }) [MUFPF.AugmentTrace.aug, Fin.succAbove]
  ring

/-- **末槽灵敏度（`k = 3` 档，`n = 3`）**：差分 = `d · e₂(A)`。 -/
theorem e3_aug_fin_three_slope (A : Matrix (Fin 3) (Fin 3) R) (b c : Fin 3 -> R) (d : R) :
    MUFPF.NewtonFour.esymm3FinFour (MUFPF.AugmentTrace.aug A b c d)
      - MUFPF.NewtonFour.esymm3FinFour (MUFPF.AugmentTrace.aug A b c 0)
      = e2Fin3 A * d := by
  rw [e3_aug_fin_three, e3_aug_fin_three]
  ring

/-- **载体读数**：`A = diag(0,2,1)`、`b = (3,1,0)`、`c = (1,1,1)`、`d = 1` 给 `e₃ = −8`。 -/
theorem carrier_e3_fin_three_minus_eight :
    MUFPF.NewtonFour.esymm3FinFour
      (MUFPF.AugmentTrace.aug
        (Matrix.diagonal ![0, 2, 1] : Matrix (Fin 3) (Fin 3) ℚ)
        ![3, 1, 0] ![1, 1, 1] 1) = -8 := by
  rw [e3_aug_fin_three]
  simp [e2Fin3, MUFPF.AugmentTrace.cut, MUFPF.AugmentTrace.cross,
    Matrix.trace, Matrix.diag, Matrix.diagonal_apply, Fin.sum_univ_three,
    Fin.prod_univ_three]
  norm_num

/-- **载体分量读数**：`e₂ = 2`、`tr = 3`、`cut = 4`、`cross = 2`。 -/
theorem carrier_fin_three_components :
    let A : Matrix (Fin 3) (Fin 3) ℚ := Matrix.diagonal ![0, 2, 1]
    let b : Fin 3 → ℚ := ![3, 1, 0]
    let c : Fin 3 → ℚ := ![1, 1, 1]
    e2Fin3 A = 2 ∧ A.trace = 3 ∧ MUFPF.AugmentTrace.cut b c = 4
      ∧ MUFPF.AugmentTrace.cross A b c = 2 := by
  dsimp only
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    simp [e2Fin3, MUFPF.AugmentTrace.cut, MUFPF.AugmentTrace.cross, Matrix.trace, Matrix.diag,
      Matrix.diagonal_apply, Fin.sum_univ_three] <;> norm_num

end MUFPF.E3AugFinThree
