/-
§220  混合块 `e₂` 的归约：把「一般 `m+n`、`B ≠ 0 ∧ C ≠ 0` 的闭式」压成一条与块结构无关的
通用矩阵恒等式（Newton k=2）

背景：§219 已给 `N−1` 槽（任意块矩阵，`B`、`C` 不进入）与 `C = 0`（块上三角）的 `N−2` 槽；
`B ≠ 0 ∧ C ≠ 0` 的混合块在数值侧（`s249_num.py`）定论为
    `e₂(M) = e₂(A) + e₂(D) + trA·trD − tr(BC)`，
但 Lean 侧仍缺机检（§219.7 边界一）。本模块不绕过该缺口，而是把它**定位**成一条
与块结构完全无关的通用恒等式：

    (Newton k=2)  `2 * M.charpoly.coeff (N − 2) = (tr M)² − tr(M²)`

理由纯代数：设 `P = trA`、`Q = trD`、`TA = tr(A²)`、`TD = tr(D²)`、`S = tr(BC)`，
由 §219 的 `tr M = P + Q` 与 `tr(M²) = TA + 2S + TD`，Newton k=2 对 `M` 给出
`2 e₂(M) = (P+Q)² − (TA + 2S + TD) = (P²−TA) + (Q²−TD) + 2PQ − 2S`；
再把 `P²−TA = 2 e₂(A)`、`Q²−TD = 2 e₂(D)` 代入即得闭式。故缺口**不是**块结构的缺口，
而是同一族通用恒等式的缺口：证一次即可覆盖任意 `m`、`n`。

本模块交付四件机检 ＋ 两件边界证伪：
 一、`newton_two_fin_two`：`N = 2` 时 Newton k=2 无条件成立（归约假设非空的最小见证）。
 二、`newton_two_fails_fin_zero`：`N = 0` 时该恒等式**失效**（`N−2` 下溢）。
 二′、`newton_two_fails_fin_one`：`N = 1` 时亦失效（`M = 1` 反例），
      两件合起来把前提域压成**紧的**「`2 ≤ N`」，不能无条件写成 `card n − 2`。
 三、`e2_fromBlocks_of_newton`：把 `M`、`A`、`D` 三条 Newton 实例合成混合块闭式
     （纯代数，无条件；但以 Newton 为假设 —— **不声称闭合**）。
 四、`e2_iff_newton`：在同一组 `A`、`D` Newton 实例下，混合块闭式 ⟺ `M` 的 Newton 实例，
     即归约是**紧的**：缺口既不多也不少，恰为 Newton k=2。
 五、`e2_triangular_upper`：`B = 0`（右上为零）时 `N−2` 槽的无条件闭式，
     与 §219 的 `C = 0` 互补，补齐「一侧为零」的两个位置。

未做（记账，不作断言）：Newton k=2 的通用机检。两条已定位路线登记在 §220.9：
 (a) `Matrix.charpoly_coeff_eq_sum_minors`（`k = 2`）＋ `powersetCard 2` 在 `m ⊕ n` 上的
     三分裂（需 `Finset.powersetCard_sup` 类工具与「子集 ↔ 有序对」双重计数）；
 (b) `charpolyRev = det (1 + X • M)`（`Matrix.reverse_charpoly`）展开到
     `Matrix.det_piecewise_one_eq_submatrix_det`，再对每个二元子集用 `Finset.equivFin`
     把子矩阵落到 `det_fin_two`。
-/
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic
import MUFPFormalization.BlockE2Split

namespace MUFPF.MixedBlockE2

open MUFPF.BlockE2Split
open Matrix Polynomial

set_option linter.style.haveILetI false

variable {R : Type*} [CommRing R]

/-! ### 一、`N = 2`：Newton k=2 的无条件见证 -/

/-- `N = 2`（`Fin 2`）时 Newton k=2 无条件成立：
`2 · e₂ = (tr M)² − tr(M²)`（左侧 `e₂ = charpoly.coeff 0 = det M`）。
作用是给 §220 的归约假设一个**非空见证**：Newton k=2 在小尺寸下为真，不是空前提。 -/
theorem newton_two_fin_two (M : Matrix (Fin 2) (Fin 2) R) :
    2 * M.charpoly.coeff (Fintype.card (Fin 2) - 2) = M.trace ^ 2 - (M * M).trace := by
  have hc : M.charpoly.coeff 0 = M.det := by
    rw [Matrix.det_eq_sign_charpoly_coeff M]
    simp
  have hcard : Fintype.card (Fin 2) - 2 = 0 := by norm_num
  have htr : M.trace = M 0 0 + M 1 1 := Matrix.trace_fin_two M
  have hdet : M.det = M 0 0 * M 1 1 - M 0 1 * M 1 0 := Matrix.det_fin_two M
  have hsq : (M * M).trace
      = (M 0 0 * M 0 0 + M 0 1 * M 1 0) + (M 1 0 * M 0 1 + M 1 1 * M 1 1) := by
    rw [Matrix.trace_fin_two]
    simp [Matrix.mul_apply, Fin.sum_univ_two]
  rw [hcard, hc, htr, hdet, hsq]
  ring

/-! ### 二、边界证伪：`N = 0` 时 Newton k=2 失效 -/

/-- `N = 0`（`Fin 0`）时恒等式失效：`charpoly = 1` 给出 `2·1 = 2`，而右侧 `0² − 0 = 0`，
在 `ℤ` 上 `2 ≠ 0`。故 Newton k=2 的通用陈述必须限制在 `2 ≤ N`，
不能写成无条件的 `card n − 2`（与 §214 的 `Fin 0` 边界同址）。 -/
theorem newton_two_fails_fin_zero (M : Matrix (Fin 0) (Fin 0) ℤ) :
    ¬ (2 * M.charpoly.coeff (Fintype.card (Fin 0) - 2)
        = M.trace ^ 2 - (M * M).trace) := by
  have hcard : Fintype.card (Fin 0) - 2 = 0 := rfl
  rw [hcard]
  simp [Matrix.trace]

/-- `N = 1`（`Fin 1`）时恒等式同样失效：取 `M = 1`，`charpoly 1 = X − 1` 给出
`2·coeff 0 = −2`，而 `tr 1 = 1`、`tr (1·1) = 1`，右侧 `1² − 1 = 0`，在 `ℤ` 上 `−2 ≠ 0`。
与上一条件合起来给出**紧的**前提域：Newton k=2 恰在 `2 ≤ N` 成立，`N = 0` 与 `N = 1` 都不成立。 -/
theorem newton_two_fails_fin_one :
    ¬ (2 * (1 : Matrix (Fin 1) (Fin 1) ℤ).charpoly.coeff (Fintype.card (Fin 1) - 2)
        = (1 : Matrix (Fin 1) (Fin 1) ℤ).trace ^ 2
          - ((1 : Matrix (Fin 1) (Fin 1) ℤ) * (1 : Matrix (Fin 1) (Fin 1) ℤ)).trace) := by
  have hcard : Fintype.card (Fin 1) - 2 = 0 := rfl
  have hc : (1 : Matrix (Fin 1) (Fin 1) ℤ).charpoly.coeff 0 = -1 := by
    rw [Matrix.charpoly_one]
    norm_num
  have htr : (1 : Matrix (Fin 1) (Fin 1) ℤ).trace = 1 := by
    rw [Matrix.trace_fin_one]
    norm_num
  have hmul : (1 : Matrix (Fin 1) (Fin 1) ℤ) * (1 : Matrix (Fin 1) (Fin 1) ℤ)
      = (1 : Matrix (Fin 1) (Fin 1) ℤ) := one_mul 1
  have hsqt : ((1 : Matrix (Fin 1) (Fin 1) ℤ) * (1 : Matrix (Fin 1) (Fin 1) ℤ)).trace = 1 := by
    rw [hmul, htr]
  rw [hcard, hc, htr, hsqt]
  norm_num

/-! ### 三、归约：三条 Newton 实例 ⟹ 混合块闭式 -/

/-- **归约定理**：若 `M = fromBlocks A B C D`、`A`、`D` 各自满足 Newton k=2，
则 `M` 的 `N−2` 次系数（写成 `2·` 形式以避开除以二）等于
`2 · (e₂(A) + e₂(D) + trA·trD − tr(BC))`。

即：混合块闭式的全部障碍就是 Newton k=2 本身，与 `B`、`C` 的取值无关。 -/
theorem e2_fromBlocks_of_newton {m n : Type*} [Fintype m] [Fintype n]
    [DecidableEq m] [DecidableEq n]
    (A : Matrix m m R) (B : Matrix m n R) (C : Matrix n m R) (D : Matrix n n R)
    (hM : 2 * (fromBlocks A B C D).charpoly.coeff (Fintype.card m + Fintype.card n - 2)
      = (fromBlocks A B C D).trace ^ 2 - ((fromBlocks A B C D) * (fromBlocks A B C D)).trace)
    (hA : 2 * A.charpoly.coeff (Fintype.card m - 2) = A.trace ^ 2 - (A * A).trace)
    (hD : 2 * D.charpoly.coeff (Fintype.card n - 2) = D.trace ^ 2 - (D * D).trace) :
    2 * (fromBlocks A B C D).charpoly.coeff (Fintype.card m + Fintype.card n - 2)
      = 2 * (A.charpoly.coeff (Fintype.card m - 2) + D.charpoly.coeff (Fintype.card n - 2)
          + A.trace * D.trace - (B * C).trace) := by
  rw [hM, trace_fromBlocks A B C D, trace_sq_fromBlocks A B C D]
  linear_combination -hA - hD

/-- **归约的紧性**：在同一组 `A`、`D` Newton 实例下，混合块闭式与 `M` 的 Newton 实例等价。
故 §219.7 边界一留下的缺口既不多也不少，恰好是 Newton k=2。 -/
theorem e2_iff_newton {m n : Type*} [Fintype m] [Fintype n]
    [DecidableEq m] [DecidableEq n]
    (A : Matrix m m R) (B : Matrix m n R) (C : Matrix n m R) (D : Matrix n n R)
    (hA : 2 * A.charpoly.coeff (Fintype.card m - 2) = A.trace ^ 2 - (A * A).trace)
    (hD : 2 * D.charpoly.coeff (Fintype.card n - 2) = D.trace ^ 2 - (D * D).trace) :
    (2 * (fromBlocks A B C D).charpoly.coeff (Fintype.card m + Fintype.card n - 2)
        = 2 * (A.charpoly.coeff (Fintype.card m - 2) + D.charpoly.coeff (Fintype.card n - 2)
            + A.trace * D.trace - (B * C).trace))
      ↔ (2 * (fromBlocks A B C D).charpoly.coeff (Fintype.card m + Fintype.card n - 2)
        = (fromBlocks A B C D).trace ^ 2
            - ((fromBlocks A B C D) * (fromBlocks A B C D)).trace) := by
  constructor
  · intro h
    rw [h, trace_fromBlocks A B C D, trace_sq_fromBlocks A B C D]
    linear_combination hA + hD
  · intro h
    rw [h, trace_fromBlocks A B C D, trace_sq_fromBlocks A B C D]
    linear_combination -hA - hD

/-! ### 四、`B = 0`：`N−2` 槽的无条件闭式（与 §219 的 `C = 0` 互补） -/

/-- **右上为零的三角闭式**：`B = 0` 时 `charpoly` 仍是两块 `charpoly` 之积
（Mathlib `charpoly_fromBlocks_zero₁₂`），于是 `N−2` 次系数 = `e₂(A) + e₂(D) + trA·trD`。
§219 的 `charpoly_e2_triangular` 处理 `C = 0`；本定理补齐另一个零位置。 -/
theorem e2_triangular_upper {m n : Type*} [Fintype m] [Fintype n] [Nontrivial R]
    [DecidableEq m] [DecidableEq n] [Nonempty m] [Nonempty n]
    (A : Matrix m m R) (C : Matrix n m R) (D : Matrix n n R)
    (hm : 2 ≤ Fintype.card m) (hn : 2 ≤ Fintype.card n) :
    (fromBlocks A 0 C D).charpoly.coeff (Fintype.card m + Fintype.card n - 2)
      = A.charpoly.coeff (Fintype.card m - 2) + D.charpoly.coeff (Fintype.card n - 2)
        + A.trace * D.trace := by
  rw [Matrix.charpoly_fromBlocks_zero₁₂ A C D]
  exact coeff_mul_char_A_D A D hm hn

end MUFPF.MixedBlockE2
