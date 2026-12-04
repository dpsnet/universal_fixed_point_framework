/-
# 读数的分辨率：刻度、相似不变、以及不完整

## 问题

§206 给出「前两阶系数对耦合失明」，§207 给出「盲 ⟺ 谱读数差恒为常数」。
两批都只回答「盲不盲」。本批问另一半：**读数究竟按什么刻度分辨载体**，
以及**读数对载体的不变量层级到哪一层为止**。

## 结果

1. `coeff_sub_coeff_eq`：`P = Q + R ⟹ P.coeff k − Q.coeff k = R.coeff k`。
   于是「读数差」在系数层就是逐项的 `R.coeff k`。
2. ★★★★★ `coeff_eq_iff`：`P.coeff k = Q.coeff k ↔ R.coeff k = 0`
   —— **盲集被精确刻画**：`{k | 盲}` 恰是偏移多项式的系数支撑补集。
3. `coeff_eq_of_natDegree_lt`：`k > natDegree R ⟹ 第 k 阶必盲`。
4. ★★★★ `coeff_natDegree_ne`：`R ≠ 0 ⟹ 第 natDegree R 阶必不盲`（首项系数非零）。
5. ★★★★★ `grading`：`R ≠ 0` 时盲窗**恰为** `{k | k > natDegree R}` 的上下界两侧
   —— 界以上全盲，界上必见。界以内的「洞」（`R.coeff k = 0` 但 `k < natDegree R`）
   由 2 逐阶判定，不再需要猜测。
6. `charpoly_eq_of_eval`：把 `det (t • 1 − M)` 的点值差接成多项式差（`[IsDomain] [Infinite]`）。
7. ★★★★★ `charpoly_conj`：`(⅟P * M * P).charpoly = M.charpoly`
   —— **读数对相似不变**：换载体时只要换的是相似变换，读数一个字都不变。
8. ★★★★ `nilp_charpoly_eq_zero`：`!![0,1;0,0]` 与零矩阵的读数相同（都是 `X²`）。
9. ★★★★ `no_conj_zero`：`!![0,1;0,0]` 不可能被相似变换送到零矩阵。
10. ★★★★★ `readout_not_complete`：同读数、不同载体、且两者不相似
   —— 读数不构成载体的完全不变量。

## 诚实边界

1. 本模块仍是「读数 ↔ 载体」的结构定理，**不涉及 `√3` 清偿，不生产生成链**。
2. 盲集本身由 `coeff_eq_iff` 精确给出（`R.coeff k = 0`），但**本模块不预测具体哪个 `k` 是洞**；
   洞的位置只能由具体 `Δ` 计算（数值复核 `s238_num.py` 在 36 个 `Δ ≠ 0` 样本里实测到 1 例洞：
   `3+3 #0` 在 `deg Δ` 以内的第 3 阶仍相等）。
3. `charpoly_conj` 用的是 `[Invertible P]` 形式（可逆矩阵的显式逆 `⅟P`）；
   未改写为 `IsUnit P.det` 形式，两形式间未给桥。
4. 相似不变只对**同一 `α` 上的** `n × n` 矩阵成立；跨载体尺寸（不同 `n`）不适用。
5. `nilp_charpoly_eq_zero`／`no_conj_zero`／`readout_not_complete` 都在 `Fin 2` 上给出，
   是显式反例，未给「哪些不变量可分离同读数类」的一般判据（如需秩判据须上 `Field` + `Matrix.rank`）。
6. 「同读数 ⟹ 相似」的**反方向**（在代数闭域上）本模块未证；故不能宣称读数恰好等于相似类，
   只能说读数至少把相似类压成一点、且压得比相似类更扁。
-/

import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Algebra.Group.Invertible.Defs
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic
import MUFPFormalization.CharpolyBlindAudit

namespace MUFPF.ReadoutGrading

open Matrix

variable {α : Type*} [CommRing α]

/-! ### 一、系数层：读数差就是 `R` 的逐项系数 -/

theorem coeff_sub_coeff_eq {P Q R : Polynomial α} (k : ℕ) (h : P = Q + R) :
    P.coeff k - Q.coeff k = R.coeff k := by
  rw [h, Polynomial.coeff_add]
  ring

theorem coeff_eq_iff {P Q R : Polynomial α} (k : ℕ) (h : P = Q + R) :
    P.coeff k = Q.coeff k ↔ R.coeff k = 0 := by
  constructor
  · intro hk
    have key := coeff_sub_coeff_eq (R := R) k h
    rw [hk, sub_self] at key
    exact key.symm
  · intro hk
    have key := coeff_sub_coeff_eq (R := R) k h
    rw [hk] at key
    exact sub_eq_zero.mp key

theorem coeff_eq_of_natDegree_lt {P Q R : Polynomial α} (k : ℕ) (h : P = Q + R)
    (hk : R.natDegree < k) : P.coeff k = Q.coeff k := by
  rw [h, Polynomial.coeff_add, Polynomial.coeff_eq_zero_of_natDegree_lt hk, add_zero]

theorem coeff_natDegree_ne {P Q R : Polynomial α} (h : P = Q + R) (hR : R ≠ 0) :
    P.coeff R.natDegree ≠ Q.coeff R.natDegree := by
  have hp : R.coeff R.natDegree ≠ 0 := by
    rw [Polynomial.coeff_natDegree]
    exact Polynomial.leadingCoeff_ne_zero.mpr hR
  intro hEq
  have hsub := coeff_sub_coeff_eq (R := R) R.natDegree h
  rw [hEq, sub_self] at hsub
  exact hp hsub.symm

theorem grading {P Q R : Polynomial α} (h : P = Q + R) (hR : R ≠ 0) :
    (∀ k, R.natDegree < k → P.coeff k = Q.coeff k) ∧
      P.coeff R.natDegree ≠ Q.coeff R.natDegree :=
  ⟨fun k hk => coeff_eq_of_natDegree_lt k h hk, coeff_natDegree_ne h hR⟩

/-! ### 二、把点值差接成多项式差 -/

theorem charpoly_eq_of_eval {m : Type*} [Fintype m] [DecidableEq m] [IsDomain α] [Infinite α]
    {M M' : Matrix m m α} {R : Polynomial α}
    (h : ∀ t : α, (t • (1 : Matrix m m α) - M).det
      = (t • (1 : Matrix m m α) - M').det + R.eval t) :
    M.charpoly = M'.charpoly + R := by
  apply Polynomial.funext
  intro t
  rw [Polynomial.eval_add, ← MUFPF.CharpolyBlindAudit.eval_charpoly_det_smul M t,
    ← MUFPF.CharpolyBlindAudit.eval_charpoly_det_smul M' t]
  exact h t

/-! ### 三、读数对相似不变 -/

theorem conj_shift {m : Type*} [Fintype m] [DecidableEq m] (t : α)
    (M P : Matrix m m α) [Invertible P] :
    ⅟P * (t • (1 : Matrix m m α) - M) * P = t • (1 : Matrix m m α) - ⅟P * M * P := by
  rw [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_smul, Matrix.smul_mul, mul_one,
    invOf_mul_self]

theorem det_conj {m : Type*} [Fintype m] [DecidableEq m] (t : α)
    (M P : Matrix m m α) [Invertible P] :
    (t • (1 : Matrix m m α) - ⅟P * M * P).det = (t • (1 : Matrix m m α) - M).det := by
  rw [← conj_shift t M P, Matrix.det_mul, Matrix.det_mul]
  rw [show (⅟P).det * (t • (1 : Matrix m m α) - M).det * P.det
      = ((⅟P).det * P.det) * (t • (1 : Matrix m m α) - M).det from by ring]
  rw [← Matrix.det_mul, invOf_mul_self, Matrix.det_one, one_mul]

theorem charpoly_conj {m : Type*} [Fintype m] [DecidableEq m] (M P : Matrix m m α)
    [Invertible P] [IsDomain α] [Infinite α] :
    (⅟P * M * P).charpoly = M.charpoly := by
  apply Polynomial.funext
  intro t
  rw [← MUFPF.CharpolyBlindAudit.eval_charpoly_det_smul (⅟P * M * P) t,
    ← MUFPF.CharpolyBlindAudit.eval_charpoly_det_smul M t]
  exact det_conj t M P

/-! ### 四、读数不完整：同读数而不同载体 -/

theorem nilp_charpoly_eq_zero [IsDomain α] [Infinite α] :
    (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α).charpoly
      = (0 : Matrix (Fin 2) (Fin 2) α).charpoly := by
  apply Polynomial.funext
  intro t
  rw [← MUFPF.CharpolyBlindAudit.eval_charpoly_det_smul (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) t,
    ← MUFPF.CharpolyBlindAudit.eval_charpoly_det_smul (0 : Matrix (Fin 2) (Fin 2) α) t]
  simp [Matrix.det_fin_two, Matrix.det_one]
  ring

/-- 一般形态：只要 `P * Q = 1`（矩阵环里单向逆即可），非零的 `!![0,1;0,0]` 不能被夹送到零。 -/
theorem no_conj_zero_aux [Nontrivial α] (P Q : Matrix (Fin 2) (Fin 2) α)
    (hP : P * Q = 1) :
    Q * (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) * P ≠ 0 := by
  intro h
  have hmul : P * (Q * (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) * P) * Q
      = (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) := by
    calc P * (Q * (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) * P) * Q
        = P * Q * (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) * (P * Q) := by
          noncomm_ring
      _ = (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) := by rw [hP]; simp
  have hM : (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) = 0 := by
    rw [← hmul, h]; simp
  have hentry : (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) 0 1 = (1 : α) := by simp
  have hzero : (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) 0 1 = 0 := by rw [hM]; simp
  exact one_ne_zero (hentry.symm.trans hzero)

theorem no_conj_zero [Nontrivial α] (P : Matrix (Fin 2) (Fin 2) α) [Invertible P] :
    ⅟P * (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) * P ≠ 0 :=
  no_conj_zero_aux P ⅟P (mul_invOf_self P)

theorem readout_not_complete [IsDomain α] [Infinite α] :
    ∃ M M' : Matrix (Fin 2) (Fin 2) α, M.charpoly = M'.charpoly ∧ M ≠ M' ∧
      ∀ (P Q : Matrix (Fin 2) (Fin 2) α), P * Q = 1 → Q * M * P ≠ M' := by
  refine ⟨!![0, 1; 0, 0], 0, nilp_charpoly_eq_zero, ?_, ?_⟩
  · intro hEq
    have hentry : (!![0, 1; 0, 0] : Matrix (Fin 2) (Fin 2) α) 0 1 = (1 : α) := by simp
    have hzero : (0 : Matrix (Fin 2) (Fin 2) α) 0 1 = (0 : α) := by simp
    rw [hEq] at hentry
    exact one_ne_zero (hentry.symm.trans hzero)
  · intro P Q hP
    exact no_conj_zero_aux P Q hP

end MUFPF.ReadoutGrading
