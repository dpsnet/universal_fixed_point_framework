/-
  §59 D 侧 Schur 对偶与两侧乘积守恒（第 110 批）

## 问题

§58 给出 A 侧（左上块可逆）载体无关 det 因子化，但公式在 `t` 落于 A 谱点时失效（§58.7-1）。
本批补 D 侧（右下块可逆）对偶，并把两侧公式在同一点 `t` 上的乘积对齐，
得到「层间 det 传输守恒」：`det (t•1 − A) · det (A 侧 Schur) = det (t•1 − D) · det (D 侧 Schur)`。

## 结果（6 条定理，零 sorry）

1. `neg_sandwich_two_way`：`(−B)·W·(−C) = B·W·C`（矩阵层符号整理）。
2. `schur_sign_d`：`(t•1−A) − (−B)·⅟(t•1−D)·(−C) = (t•1−A) − B·⅟(t•1−D)·C`。
3. `det_shift_fromBlocks_two_way_d`：★★ **D 侧载体无关 det 因子化**（`Mathlib.det_fromBlocks₂₂`）。
4. `spectrum_two_way_iff_d`：`det(t•1−D) ≠ 0` 时，整块奇异 ⟺ D 侧 Schur 补奇异。
5. `two_sided_product_agree`：两侧都可逆时，两个因子化给出同一 `det` ⟹ 乘积恒等。
6. `no_coupling_det` / `dual_verdict`：`B = C = 0` 时 det 退化为层积；判决合取。

## 诚实边界

1. D 侧公式需 `[Invertible (t•1 − D)]`；`t` 落于 D 谱点时仍失效。
2. 「两侧同时奇异」的公共谱点两侧公式都不可用，须用多项式连续性论证（本库未引入拓扑），未做。
3. 只给 det 因子化与乘积恒等，不给显式根、不主张因子数载体无关。
4. 在 `ℝ` 上陈述。
-/

import MUFPFormalization.TwoWayCarrierIndependenceAudit
import Mathlib.Tactic
import Mathlib.Data.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.TwoWaySchurDualAudit

open MUFPF.TwoWayCarrierIndependenceAudit
  (shift_fromBlocks_two_way det_shift_fromBlocks_two_way)

variable {m n : Type*} [Fintype m] [Fintype n] [DecidableEq m] [DecidableEq n]

/-! ## 符号整理 -/

/-- 矩阵层符号整理：`(−B)·W·(−C) = B·W·C`。 -/
theorem neg_sandwich_two_way (B : Matrix m n ℝ) (W : Matrix n n ℝ) (C : Matrix n m ℝ) :
    (-B) * W * (-C) = B * W * C := by
  ext i j
  simp [Matrix.mul_apply, Matrix.neg_apply, Matrix.neg_mul, Matrix.mul_neg, neg_neg]

/-- D 侧 Schur 项里的耦合块变号可抵消。 -/
theorem schur_sign_d (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix n n ℝ) - D)] :
    (t • (1 : Matrix m m ℝ) - A) - (-B) * ⅟(t • (1 : Matrix n n ℝ) - D) * (-C) =
      (t • (1 : Matrix m m ℝ) - A) - B * ⅟(t • (1 : Matrix n n ℝ) - D) * C := by
  rw [neg_sandwich_two_way]

/-! ## D 侧因子化 -/

/-- ★★ **D 侧载体无关 det 因子化**：展开在右下块上。 -/
theorem det_shift_fromBlocks_two_way_d (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix n n ℝ) - D)] :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) =
      Matrix.det (t • (1 : Matrix n n ℝ) - D) *
        Matrix.det ((t • (1 : Matrix m m ℝ) - A) -
          B * ⅟(t • (1 : Matrix n n ℝ) - D) * C) := by
  rw [shift_fromBlocks_two_way, Matrix.det_fromBlocks₂₂, schur_sign_d]

/-- ★★ **双向谱的 D 侧归属**：`det(t•1−D) ≠ 0` 时，整块奇异 ⟺ D 侧 Schur 补奇异。 -/
theorem spectrum_two_way_iff_d (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix n n ℝ) - D)]
    (h : Matrix.det (t • (1 : Matrix n n ℝ) - D) ≠ 0) :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) = 0 ↔
      Matrix.det ((t • (1 : Matrix m m ℝ) - A) -
        B * ⅟(t • (1 : Matrix n n ℝ) - D) * C) = 0 := by
  rw [det_shift_fromBlocks_two_way_d]
  constructor
  · intro hz
    exact (mul_eq_zero.mp hz).resolve_left h
  · intro hz
    exact mul_eq_zero.mpr (Or.inr hz)

/-! ## 两侧乘积守恒 -/

/-- ★★ **两侧乘积守恒**：两侧都可逆时，A 侧与 D 侧因子化给出同一个 `det`，
    故 `det(t•1−A)·det(A 侧 Schur) = det(t•1−D)·det(D 侧 Schur)`。
    读法：耦合对 det 的贡献在两层之间「重分配」，总量由层 det 的乘积锁定。 -/
theorem two_sided_product_agree (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix m m ℝ) - A)] [Invertible (t • (1 : Matrix n n ℝ) - D)] :
    Matrix.det (t • (1 : Matrix m m ℝ) - A) *
        Matrix.det ((t • (1 : Matrix n n ℝ) - D) -
          C * ⅟(t • (1 : Matrix m m ℝ) - A) * B) =
      Matrix.det (t • (1 : Matrix n n ℝ) - D) *
        Matrix.det ((t • (1 : Matrix m m ℝ) - A) -
          B * ⅟(t • (1 : Matrix n n ℝ) - D) * C) := by
  rw [← det_shift_fromBlocks_two_way t A B C D,
    ← det_shift_fromBlocks_two_way_d t A B C D]

/-- 无耦合时两侧公式都退化：`B = C = 0` 时 `det = det(t•1−A) · det(t•1−D)`。 -/
theorem no_coupling_det (t : ℝ) (A : Matrix m m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix m m ℝ) - A)] :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) -
        Matrix.fromBlocks A 0 0 D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) *
        Matrix.det (t • (1 : Matrix n n ℝ) - D) := by
  rw [det_shift_fromBlocks_two_way t A 0 0 D]
  simp

/-! ## 判决 -/

/-- ★★ **D 侧对偶判决**：D 侧 det 因子化 ∧ 两侧乘积守恒。 -/
theorem dual_verdict (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix m m ℝ) - A)] [Invertible (t • (1 : Matrix n n ℝ) - D)] :
    (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) =
        Matrix.det (t • (1 : Matrix n n ℝ) - D) *
          Matrix.det ((t • (1 : Matrix m m ℝ) - A) -
            B * ⅟(t • (1 : Matrix n n ℝ) - D) * C)) ∧
      (Matrix.det (t • (1 : Matrix m m ℝ) - A) *
          Matrix.det ((t • (1 : Matrix n n ℝ) - D) -
            C * ⅟(t • (1 : Matrix m m ℝ) - A) * B) =
        Matrix.det (t • (1 : Matrix n n ℝ) - D) *
          Matrix.det ((t • (1 : Matrix m m ℝ) - A) -
            B * ⅟(t • (1 : Matrix n n ℝ) - D) * C)) := by
  exact ⟨det_shift_fromBlocks_two_way_d t A B C D,
    two_sided_product_agree t A B C D⟩

end MUFPF.TwoWaySchurDualAudit
