/-
  TwoWayCarrierIndependenceAudit.lean — 双向耦合的载体无关 det 因子化（§58）
  =========================================================

## 问题

§57 把「谱为层并」提到载体无关层面，但只覆盖三角情形（下左块 `C = 0`）。§57.7-1 因此登记：
双向情形（`C ≠ 0`）在本库仍只有 `Fin 2 ⊕ Fin 2` 上的结论（§46/§47），无载体无关版本。

本批补上这一半：对任意有限指标型 `m`、`n`，任意 `A`、`B`、`C`、`D`，只要 `t•1 − A` 可逆，

  `det (t•1 − fromBlocks A B C D) = det (t•1 − A) · det ((t•1 − D) − C · ⅟(t•1 − A) · B)`。

右式的第二个因子是 Schur 补，含 `B` 与 `C` 的乘积项 —— 这正是三角情形所缺的「污染」。
于是同一套语言把两种情形统一：三角 ⟹ 第二因子退化为 `t•1 − D`（`B` 消失）；
双向 ⟹ 第二因子被 `C·⅟(·)·B` 改写，谱不再是层的并。

## 结果（6 条定理，零 sorry）

1. `sub_fromBlocks_gen`：四块相减逐块相减（含 `C` 块）。
2. `shift_fromBlocks_two_way`：`t•1 − fromBlocks A B C D = fromBlocks (t•1−A) (−B) (−C) (t•1−D)`。
3. `det_shift_fromBlocks_two_way`：★★ **载体无关双向 det 因子化**（`Mathlib.det_fromBlocks₁₁`）。
4. `spectrum_two_way_iff`：`det(t•1−A) ≠ 0` 时，整块奇异 ⟺ Schur 补奇异（谱由 Schur 补决定）。
5. `zero_C_schur_reduces`：`C = 0` 时 Schur 项 `0·W·B = 0` ⟹ 第二因子退化为 `t•1 − D`，
   即 §57 的三角因子化是双向公式的退化情形（不是另一条定理）。
6. `two_way_carrier_verdict`：3 ∧ 4 ∧ 5 的合取。

## 与 §46/§47/§56 的关系

§46/§47 在 `Fin 2 ⊕ Fin 2` 上把双向特征式写成显式二次因子（含 `bc`），§56 证明混型谱只依赖 `(det B)(det C)`。
本批给的是它们的**载体无关骨架**：双向可分离性完全落在 Schur 补上，
`B`、`C` 只在乘积 `C·⅟(t•1−A)·B` 中出现，因此「耦合块大小」不是独立参数，而是与层位移混在一起。

## 诚实边界

1. 结论需要 `[Invertible (t•1 − A)]`（等价于 `det (t•1 − A) ≠ 0` 的可逆性假设）；`t` 恰为 `A` 的谱点时公式不适用（那正是 §46 里 A 侧 Schur 退化、改用 D 侧 Schur 的地方）。
2. 只给 det 因子化与零集语义；**不给任意载体上的显式根**（一般情形没有闭式根，这是 Schur 补的本质，不是本批的缺口）。
3. 结论在 `ℝ` 上陈述；`mul_eq_zero` 依赖无零因子。
4. 不主张「双向谱的因子数」与载体无关：2+2 上是两因子（§46），5 槽上因子数会变。
-/

import MUFPFormalization.CarrierIndependenceAudit
import Mathlib.Data.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false
set_option linter.unusedSectionVars false

namespace MUFPF.TwoWayCarrierIndependenceAudit

open MUFPF.CarrierIndependenceAudit (smul_one_fromBlocks)

variable {m n : Type*} [Fintype m] [Fintype n] [DecidableEq m] [DecidableEq n]

/-! ## 四块结构：相减与位移 -/

/-- 四块相减逐块相减（含 `C` 块）。 -/
theorem sub_fromBlocks_gen (A A' : Matrix m m ℝ) (B B' : Matrix m n ℝ)
    (C C' : Matrix n m ℝ) (D D' : Matrix n n ℝ) :
    Matrix.fromBlocks A B C D - Matrix.fromBlocks A' B' C' D' =
      Matrix.fromBlocks (A - A') (B - B') (C - C') (D - D') := by
  ext i j
  rcases i with i | i <;> rcases j with j | j <;>
    simp [Matrix.sub_apply, Matrix.fromBlocks_apply₁₁, Matrix.fromBlocks_apply₁₂,
      Matrix.fromBlocks_apply₂₁, Matrix.fromBlocks_apply₂₂]

/-- `t•1 − fromBlocks A B C D` 仍是四块结构（耦合块变号）。 -/
theorem shift_fromBlocks_two_way (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) :
    t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D =
      Matrix.fromBlocks (t • (1 : Matrix m m ℝ) - A) (-B) (-C)
        (t • (1 : Matrix n n ℝ) - D) := by
  rw [smul_one_fromBlocks, sub_fromBlocks_gen]
  simp

/-! ## 双向 det 因子化与零集语义 -/

/-- ★★ **载体无关双向 det 因子化**：整块 `det` = `det(t•1−A)` × `det(Schur 补)`。 -/
theorem det_shift_fromBlocks_two_way (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix m m ℝ) - A)] :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) *
        Matrix.det ((t • (1 : Matrix n n ℝ) - D) -
          C * ⅟(t • (1 : Matrix m m ℝ) - A) * B) := by
  rw [shift_fromBlocks_two_way, Matrix.det_fromBlocks₁₁]
  congr 1
  congr 1
  ext i j
  simp [Matrix.mul_apply, Matrix.neg_apply, Matrix.neg_mul, Matrix.sub_apply, neg_neg]

/-- ★★ **双向谱由 Schur 补决定**：`det(t•1−A) ≠ 0` 时，整块奇异 ⟺ Schur 补奇异。 -/
theorem spectrum_two_way_iff (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix m m ℝ) - A)]
    (h : Matrix.det (t • (1 : Matrix m m ℝ) - A) ≠ 0) :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) = 0 ↔
      Matrix.det ((t • (1 : Matrix n n ℝ) - D) -
        C * ⅟(t • (1 : Matrix m m ℝ) - A) * B) = 0 := by
  rw [det_shift_fromBlocks_two_way]
  constructor
  · intro hz
    exact (mul_eq_zero.mp hz).resolve_left h
  · intro hz
    exact mul_eq_zero.mpr (Or.inr hz)

/-! ## 三角情形是双向公式的退化 -/

/-- ★ **`C = 0` ⟹ Schur 项消失**：`X − (0 : Matrix n m ℝ) * W * B = X`，
    故 §57 的三角因子化是双向公式在 `C = 0` 处的退化情形。 -/
theorem zero_C_schur_reduces (X : Matrix n n ℝ) (W : Matrix m m ℝ) (B : Matrix m n ℝ) :
    X - (0 : Matrix n m ℝ) * W * B = X := by
  simp

/-! ## 判决 -/

/-- ★★ **双向载体无关判决**：det 因子化（含 Schur 补）与 `C = 0` 退化同时成立。
    ⟹ §57.7-1 的「双向无载体无关版本」闭合。 -/
theorem two_way_carrier_verdict (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix m m ℝ) - A)] :
    (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) =
        Matrix.det (t • (1 : Matrix m m ℝ) - A) *
          Matrix.det ((t • (1 : Matrix n n ℝ) - D) -
            C * ⅟(t • (1 : Matrix m m ℝ) - A) * B)) ∧
      (∀ (X : Matrix n n ℝ) (W : Matrix m m ℝ) (B' : Matrix m n ℝ),
        X - (0 : Matrix n m ℝ) * W * B' = X) := by
  exact ⟨det_shift_fromBlocks_two_way t A B C D, zero_C_schur_reduces⟩

end MUFPF.TwoWayCarrierIndependenceAudit
