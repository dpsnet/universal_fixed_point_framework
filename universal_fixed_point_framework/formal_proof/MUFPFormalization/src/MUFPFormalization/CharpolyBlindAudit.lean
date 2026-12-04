/-
# 系数盲：前两阶特征多项式系数对耦合完全失明

## 问题

§205 的数值复核（`s235_num.py` 段 C）给出：对 2+2／1+3／2+3／3+3／2+4 各种分裂，
耦合块的谱在最高两阶系数上与原矩阵**逐系数相等**（`[t^N] = 1`、`[t^{N-1}] = −tr M`）。
§205.5 诚实边界第 3 条把这条登记为「数值核对，模块内无对应定理，不得当定理引用」。
本模块把这条从数值升为定理，并顺带给出「盲只到二阶」的具体反例。

## 结果

1. `trace_fromBlocks_add`：`trace (fromBlocks A B C D) = trace A + trace D`，
   **与 B、C 无关** —— 这是失明的唯一根源。
2. `coeff_card_eq_one`：`charpoly.coeff (card m) = 1`（首一）。
3. `coeff_card_sub_one`：`charpoly.coeff (card m − 1) = −trace M`。
4. ★★★★★ `top_two_coeff_trace_determined`：同尺寸、同迹的两个矩阵，前两阶系数逐项相等
   —— 与两个矩阵其余一切（含耦合）无关。
5. ★★★★★ `coupled_top_two_blind`：`fromBlocks A B C D` 与 `fromBlocks A 0 0 D` 的前两阶
   系数逐项相等；即**任何** `m+n` 分裂上，单看前两阶系数无法判别耦合是否存在。
6. `eval_charpoly_det`／`scalar_eq_smul_one`／`eval_charpoly_det_smul`：把 §205 用的
   `det (t • 1 − M)` 读数接回特征多项式（`= charpoly.eval t`）。
7. ★★★★ `blindness_stops_at_two`：存在同迹 2×2 矩阵对，前两阶系数相等而零阶系数
   （= ± det）不等。故「系数盲」的宽度**恰为 2**，不是全部。

## 诚实边界

1. 本模块不生产任何生成链，只把 §205 数值观察定理化；不涉及 `√3` 清偿。
2. `top_two_coeff_trace_determined` 需要 `[Nontrivial α]`（首一性用 `charpoly_natDegree_eq_dim`）；
   零环上 `natDegree` 退化，未经检查。
3. `coeff_card_sub_one` 需要 `[Nonempty m]`（Mathlib `trace_eq_neg_charpoly_coeff` 的前提）。
4. `blindness_stops_at_two` 是**存在性**反例（`ℚ` 上 2×2），不是「任意耦合都改变零阶系数」
   的全称命题 —— 后者为假（取 `B = 0` 或耦合使 `det` 不变时零阶系数可相同）。
5. 本模块**不**回答「第 `N−2` 阶系数是否必然受耦合影响」；§205 数值显示混型 `K` 反对角时
   该项可为零，故那是条件性的，未在此定理化。
6. 「盲」是就**系数**而言；谱（根）当然随耦合改变（§204／§205 的四读数表即是），
   两者不可混说。
-/

import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic

namespace MUFPF.CharpolyBlindAudit

open Matrix

variable {α : Type*} [CommRing α]

/-! ### 一、迹对耦合失明 -/

theorem trace_fromBlocks_add {m n : Type*} [Fintype m] [Fintype n]
    (A : Matrix m m α) (B : Matrix m n α) (C : Matrix n m α) (D : Matrix n n α) :
    (Matrix.fromBlocks A B C D).trace = A.trace + D.trace := by
  simp [Matrix.trace, Fintype.sum_sum_type, Matrix.fromBlocks_apply₁₁,
    Matrix.fromBlocks_apply₂₂]

/-! ### 二、最高两阶系数 -/

theorem coeff_card_eq_one {m : Type*} [Fintype m] [DecidableEq m] [Nontrivial α]
    (M : Matrix m m α) : M.charpoly.coeff (Fintype.card m) = 1 := by
  rw [← Matrix.charpoly_natDegree_eq_dim M]
  exact (Matrix.charpoly_monic M).leadingCoeff

theorem coeff_card_sub_one {m : Type*} [Fintype m] [DecidableEq m] [Nonempty m]
    (M : Matrix m m α) : M.charpoly.coeff (Fintype.card m - 1) = -M.trace := by
  rw [Matrix.trace_eq_neg_charpoly_coeff M]
  ring

theorem top_two_coeff_trace_determined {m : Type*} [Fintype m] [DecidableEq m] [Nontrivial α]
    [Nonempty m] (M M' : Matrix m m α) (h : M.trace = M'.trace) :
    M.charpoly.coeff (Fintype.card m) = M'.charpoly.coeff (Fintype.card m) ∧
      M.charpoly.coeff (Fintype.card m - 1) = M'.charpoly.coeff (Fintype.card m - 1) := by
  constructor
  · rw [coeff_card_eq_one M, coeff_card_eq_one M']
  · rw [coeff_card_sub_one M, coeff_card_sub_one M', h]

theorem coupled_top_two_blind {m n : Type*} [Fintype m] [DecidableEq m] [Fintype n]
    [DecidableEq n] [Nontrivial α] [Nonempty m]
    (A : Matrix m m α) (B : Matrix m n α) (C : Matrix n m α) (D : Matrix n n α) :
    (Matrix.fromBlocks A B C D).charpoly.coeff (Fintype.card (m ⊕ n)) =
        (Matrix.fromBlocks A (0 : Matrix m n α) (0 : Matrix n m α) D).charpoly.coeff
          (Fintype.card (m ⊕ n)) ∧
      (Matrix.fromBlocks A B C D).charpoly.coeff (Fintype.card (m ⊕ n) - 1) =
        (Matrix.fromBlocks A (0 : Matrix m n α) (0 : Matrix n m α) D).charpoly.coeff
          (Fintype.card (m ⊕ n) - 1) := by
  have : Nonempty (m ⊕ n) := ⟨Sum.inl (Classical.arbitrary m)⟩
  refine top_two_coeff_trace_determined _ _ ?_
  rw [trace_fromBlocks_add A B C D, trace_fromBlocks_add A 0 0 D]

/-! ### 三、与 §205 的 `det (t • 1 − M)` 读数对接 -/

theorem eval_charpoly_det {m : Type*} [Fintype m] [DecidableEq m]
    (M : Matrix m m α) (t : α) :
    M.charpoly.eval t = (Matrix.scalar m t - M).det :=
  Matrix.eval_charpoly M t

theorem scalar_eq_smul_one {m : Type*} [Fintype m] [DecidableEq m] (t : α) :
    Matrix.scalar m t = t • (1 : Matrix m m α) := by
  rw [Matrix.smul_one_eq_diagonal]
  simp [Matrix.scalar, Matrix.diagonal]

theorem eval_charpoly_det_smul {m : Type*} [Fintype m] [DecidableEq m]
    (M : Matrix m m α) (t : α) :
    (t • (1 : Matrix m m α) - M).det = M.charpoly.eval t := by
  rw [← scalar_eq_smul_one (m := m) t, eval_charpoly_det M t]

/-! ### 四、盲只到二阶：同迹而零阶系数不同 -/

theorem blindness_stops_at_two :
    ∃ M M' : Matrix (Fin 2) (Fin 2) ℚ,
      M.trace = M'.trace ∧
        M.charpoly.coeff 2 = M'.charpoly.coeff 2 ∧
          M.charpoly.coeff 1 = M'.charpoly.coeff 1 ∧
            M.charpoly.coeff 0 ≠ M'.charpoly.coeff 0 := by
  refine ⟨!![0, 1; 1, 2], !![0, 0; 0, 2], ?_, ?_, ?_, ?_⟩
  · simp [Matrix.trace, Fin.sum_univ_two]
  · exact (top_two_coeff_trace_determined _ _
      (by simp [Matrix.trace, Fin.sum_univ_two])).1
  · exact (top_two_coeff_trace_determined _ _
      (by simp [Matrix.trace, Fin.sum_univ_two])).2
  · have h₁ : (!![0, 1; 1, 2] : Matrix (Fin 2) (Fin 2) ℚ).charpoly.coeff 0 = -1 := by
      have h := Matrix.det_eq_sign_charpoly_coeff (!![0, 1; 1, 2] : Matrix (Fin 2) (Fin 2) ℚ)
      rw [Matrix.det_fin_two] at h
      norm_num at h
      simpa using h.symm
    have h₂ : (!![0, 0; 0, 2] : Matrix (Fin 2) (Fin 2) ℚ).charpoly.coeff 0 = 0 := by
      have h := Matrix.det_eq_sign_charpoly_coeff (!![0, 0; 0, 2] : Matrix (Fin 2) (Fin 2) ℚ)
      rw [Matrix.det_fin_two] at h
      norm_num at h
      simpa using h.symm
    rw [h₁, h₂]
    norm_num

end MUFPF.CharpolyBlindAudit
