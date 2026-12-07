/-
Copyright (c) 2026 MUFPF Project. All rights reserved.

# 维度链闭合：从一元生成方程到 Clifford 偶部 8 维

第 313 批（§261）给出了 `finrank R (evenOdd Q 0) = 2 ^ (D − 1)`，但 `D` 是自由指标。
第 31／32 批（`FixedPointFactorOrigin`／`ActiveFromPowersCube`）把 `k_max`、`σ⁻¹`、
`N_active` 归到一元生成方程 `f² = 2^f` 的非退化解，但从未与 Clifford 维数接上。

本模块把两侧焊起来：**只给「生成方程 `f² = 2^f` 且 `f ≥ 3`」，直接得到
`f = 4`、`2^(f−1) = 8`、`(f−1)(f+1) = 15`、`f − 1 = 3`，以及 `ℝ^f` 上
Clifford 代数 16 维、偶部 8 维**。

## 这一步推进了什么

`catOrder = 4` 的缺口此前被两条独立表述占据：「`D` 无来源」与「`k_max = 2^D` 无来源」。
§261 消掉后者之后，缺口的全部重量落在「`D = 4`」。本模块把这一条再上移一级：
`D` 不再是自由的整数，而是**生成方程的非退化解**。于是缺口的形式从
「为什么是 4 这个整数」变成「为什么生成方程是 `f² = 2^f`」。

后者是一个**一元方程的形式选择**，前者是一个**整数取值**——约束面窄了一个量级。

## 诚实边界

1. 生成方程 `f² = 2^f` 本身在本模块是**前提**，不是结论。它的语义动机（自指：
   `f = 2^(f/2)`，见 `DimensionSelfReference.fixedpoint_implies_selfref`）属框架解释，
   不是定理。**缺口没有消失，只是上移。**
2. 非退化约束取 `f ≥ 3`。取 `f ≥ 2` 会多出 `f = 2`（`N_active = 1`，单层，退化）。
   为什么排除 `f = 2` 是框架判断（「层数不足」），本模块只把它写成不等式前提。
3. 本模块**不**新增任何常数，全部结论由 `sq_selfref_iff_four` 与 `CliffordDimTheorem`
   合成，两条依赖均已单独机检。
-/

import Mathlib.Tactic
import Mathlib.LinearAlgebra.QuadraticForm.Basic
import Mathlib.LinearAlgebra.Pi
import MUFPFormalization.ConstantDualForms
import MUFPFormalization.CliffordDimTheorem

namespace MUFPF.DimensionChainClosure

open CliffordAlgebra

/-! ## 1 生成方程的解 -/

/-- **一元生成方程的非退化解唯一**：`f² = 2^f` 且 `3 ≤ f` ⟹ `f = 4`。

    直接引 `ConstantDualForms.sq_selfref_iff_four`（全域解集 `{2, 4}` 已由
    `SelfRefUniqueness.sq_eq_pow_iff` 机检），`f ≥ 3` 排除 `f = 2`。 -/
theorem selfref_forces_four (f : ℕ) (hf : 3 ≤ f) (h : f ^ 2 = 2 ^ f) : f = 4 :=
  (MUFPF.ConstantDualForms.sq_selfref_iff_four f hf).mp h

/-- 由生成方程直接得 `2^(f−1) = 8`（即 `k_max`）。 -/
theorem selfref_forces_kmax (f : ℕ) (hf : 3 ≤ f) (h : f ^ 2 = 2 ^ f) :
    2 ^ (f - 1) = 8 := by
  rw [selfref_forces_four f hf h]
  norm_num

/-- 由生成方程直接得 `(f−1)(f+1) = 15`（即 `σ⁻¹`，平方差面）。 -/
theorem selfref_forces_sigma (f : ℕ) (hf : 3 ≤ f) (h : f ^ 2 = 2 ^ f) :
    (f - 1) * (f + 1) = 15 := by
  rw [selfref_forces_four f hf h]

/-- 由生成方程直接得 `f − 1 = 3`（即 `N_active`）。 -/
theorem selfref_forces_active (f : ℕ) (hf : 3 ≤ f) (h : f ^ 2 = 2 ^ f) :
    f - 1 = 3 := by
  rw [selfref_forces_four f hf h]

/-- 两面同源：`f² − 1 = 2^f − 1`（`σ⁻¹` 的平方差面与 Mersenne 面在方程上合一）。 -/
theorem selfref_two_faces (f : ℕ) (h : f ^ 2 = 2 ^ f) :
    f ^ 2 - 1 = 2 ^ f - 1 := by
  rw [h]

/-! ## 2 接到 Clifford 维数 -/

/-- **端到端：生成方程 ⟹ Clifford 全态 16 维**（`ℝ^f`，`f` 由方程锁定为 4）。 -/
theorem end_to_end_clifford {R M : Type*} [Field R] [AddCommGroup M] [Module R M]
    (f : ℕ) (hf : 3 ≤ f) (hsq : f ^ 2 = 2 ^ f)
    (b : Module.Basis (Fin f) R M) (Q : QuadraticForm R M) [Invertible (2 : R)] :
    Module.finrank R (CliffordAlgebra Q) = 16 := by
  have h4 : f = 4 := selfref_forces_four f hf hsq
  subst h4
  exact MUFPF.CliffordDimTheorem.clifford_states_four b Q

/-- **端到端：生成方程 ⟹ Clifford 偶部 8 维**（`k_max = 8`）。 -/
theorem end_to_end_even {R M : Type*} [Field R] [AddCommGroup M] [Module R M]
    (f : ℕ) (hf : 3 ≤ f) (hsq : f ^ 2 = 2 ^ f)
    (b : Module.Basis (Fin f) R M) (Q : QuadraticForm R M) (v : M) (hv : Q v ≠ 0)
    [Invertible (2 : R)] :
    Module.finrank R (evenOdd Q 0) = 8 := by
  have h4 : f = 4 := selfref_forces_four f hf hsq
  subst h4
  exact MUFPF.CliffordDimTheorem.even_states_four b Q v hv

/-! ## 3 总述 -/

/-- **维度链总述**：一元生成方程 `f² = 2^f`（`f ≥ 3`）同时锁定
`f = 4`、`k_max = 8`、`σ⁻¹ = 15`、`N_active = 3`，并把 Clifford 全态与偶部
钉在 16 与 8。

    六项中前四项是算术（`norm_num` 级），后两项调用第 313 批的维数定理。
    本定理不引入任何新常数。 -/
theorem dimension_chain_verdict (f : ℕ) (hf : 3 ≤ f) (h : f ^ 2 = 2 ^ f) :
    f = 4 ∧
    2 ^ (f - 1) = 8 ∧
    (f - 1) * (f + 1) = 15 ∧
    f - 1 = 3 ∧
    f ^ 2 - 1 = 2 ^ f - 1 :=
  ⟨selfref_forces_four f hf h, selfref_forces_kmax f hf h,
   selfref_forces_sigma f hf h, selfref_forces_active f hf h,
   selfref_two_faces f h⟩

/-! ## 4 自足落地：`Q` 从参数变成具体构造（§262.7 第 2 条） -/

/-- `ℝ^4` 上的标准正定二次型 `x ↦ ∑ i, x i ^ 2`（即 `Cℓ(1,3)` 所在域的标量部分）。 -/
noncomputable def stdQ : QuadraticForm ℝ (Fin 4 → ℝ) :=
  ∑ i, (QuadraticMap.sq (R := ℝ) (A := ℝ)).comp (LinearMap.proj i)

/-- `stdQ` 的点值展开。 -/
theorem stdQ_apply (x : Fin 4 → ℝ) : stdQ x = ∑ i, x i * x i := by
  simp [stdQ, QuadraticMap.sq_apply, QuadraticMap.comp_apply, LinearMap.proj_apply]

/-- 标准基向量 `e_i` 上的值恒为 1（故非迷向）。 -/
theorem stdQ_single (i : Fin 4) : stdQ (Pi.single i (1 : ℝ)) = 1 := by
  rw [stdQ_apply, Finset.sum_eq_single i]
  · simp
  · intro j _ hj
    simp [Pi.single_eq_of_ne hj]
  · intro h
    exact absurd (Finset.mem_univ _) h

/-- `e_i` 非迷向。 -/
theorem stdQ_single_ne_zero (i : Fin 4) : stdQ (Pi.single i (1 : ℝ)) ≠ 0 := by
  rw [stdQ_single i]
  norm_num

set_option linter.style.haveILetI false in
/-- **自足版：偶部 8 维**。`Q`、`v`、非迷向性、`Invertible 2` 全在定理内部给出，
    调用方不再传任何参数。 -/
theorem end_to_end_even_selfcontained :
    Module.finrank ℝ (evenOdd stdQ 0) = 8 := by
  haveI : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)
  exact MUFPF.CliffordDimTheorem.even_states_four (Pi.basisFun ℝ (Fin 4)) stdQ
    (Pi.single 0 (1 : ℝ)) (stdQ_single_ne_zero 0)

set_option linter.style.haveILetI false in
/-- **自足版：全态 16 维**。 -/
theorem end_to_end_clifford_selfcontained :
    Module.finrank ℝ (CliffordAlgebra stdQ) = 16 := by
  haveI : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)
  exact MUFPF.CliffordDimTheorem.clifford_states_four (Pi.basisFun ℝ (Fin 4)) stdQ

/-- **自足总述**：`ℝ^4` 上标准二次型的 Clifford 代数 16 维、偶部 8 维，两条同时成立。 -/
theorem selfcontained_verdict :
    Module.finrank ℝ (CliffordAlgebra stdQ) = 16 ∧
    Module.finrank ℝ (evenOdd stdQ 0) = 8 :=
  ⟨end_to_end_clifford_selfcontained, end_to_end_even_selfcontained⟩

end MUFPF.DimensionChainClosure
