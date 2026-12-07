/-
Copyright (c) 2026 MUFPF Project. All rights reserved.

# Clifford 代数维数与偶部取半：`k_max = 2^(D-1)` 的定理级来源

本模块把第 312 批（§260）定位的唯一承重前提 `k_max = 2^D` 从「公设级」推进到
「定理级」：不依赖 PBW 定理，只借 Mathlib 既有的两条事实

1. `CliffordAlgebra.equivExterior`（`Contraction.lean` L353）：`CliffordAlgebra Q ≃ₗ[R] ExteriorAlgebra R M`；
2. `Module.Basis.ExteriorAlgebra`（`ExteriorAlgebra/Basis.lean` L30）：外部代数的基以 `Finset Idx` 为指标，

即可得 `finrank R (CliffordAlgebra Q) = 2 ^ Fintype.card Idx`。

第二步「取半」不能用 `equivExterior`（它是改二次型的模同构，不保 `ZMod 2` 分级），
故另走 `ι v` 乘法路线：取非迷向 `v`（`Q v ≠ 0`），用 `evenOdd_mul_le` 得
`evenOdd 0 → evenOdd 1` 与 `evenOdd 1 → evenOdd 0` 两个线性映射，用
`ι_sq_scalar` 证其互逆，从而偶部与奇部同维；再由 `evenOdd_isCompl`
的直和分解得 `2 * finrank even = finrank Clifford`，最终 `finrank even = 2^(D-1)`。

对 `D = 4` 即 `16 = 2^4` 与 `8 = 2^3`，这正是 `k_max = 8` 的来源。

## 诚实边界

- 本模块只机检「维数计数」。`spaceLayerDim = 3`／`timeLayerDim = 1`／
  `catOrder = 4` 这些**层数**本身仍由 `SpacetimeDimensionTwoPostulates` 以 `def`
  给定，本模块不导出「为何恰是 3 + 1」。
- 「取半」需非迷向向量（`Q v ≠ 0`）；对退化二次型本路线不适用（`(Q v)⁻¹` 不存在）。
- `FiniteDimensional` 在 `finrank_even` 中由 `finrank_clifford` 给出的正值
  经 `FiniteDimensional.of_finrank_pos` 内部补出，非外部假设。
-/

import Mathlib.LinearAlgebra.CliffordAlgebra.Contraction
import Mathlib.LinearAlgebra.CliffordAlgebra.Grading
import Mathlib.LinearAlgebra.CliffordAlgebra.Even
import Mathlib.LinearAlgebra.ExteriorAlgebra.Basis
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Defs
import Mathlib.Data.Real.Basic

namespace MUFPF.CliffordDimTheorem

open CliffordAlgebra

variable {R M Idx : Type*} [Field R] [AddCommGroup M] [Module R M]
  [Fintype Idx] [DecidableEq Idx] [LinearOrder Idx]

/-! ## 1 外部代数的维数 -/

omit [DecidableEq Idx] in
/-- 外部代数的维数是指标集基数以 2 为底的幂。 -/
theorem finrank_exterior (b : Module.Basis Idx R M) :
    Module.finrank R (ExteriorAlgebra R M) = 2 ^ Fintype.card Idx := by
  rw [Module.finrank_eq_card_basis b.ExteriorAlgebra]
  simp [Fintype.card_finset]

/-! ## 2 Clifford 代数的维数 -/

omit [DecidableEq Idx] in
/-- **Clifford 代数的维数**：`finrank R (CliffordAlgebra Q) = 2 ^ D`。

绕过 PBW：经 `equivExterior` 转到外部代数，再用其基指标为 `Finset Idx`。 -/
theorem finrank_clifford (b : Module.Basis Idx R M) (Q : QuadraticForm R M)
    [Invertible (2 : R)] :
    Module.finrank R (CliffordAlgebra Q) = 2 ^ Fintype.card Idx := by
  rw [LinearEquiv.finrank_eq (CliffordAlgebra.equivExterior Q)]
  exact finrank_exterior b

/-! ## 3 偶部与奇部同维（`ι v` 乘法路线） -/

variable (Q : QuadraticForm R M)

/-- 左乘 `ι v`：偶部 → 奇部。 -/
noncomputable def evenToOdd (v : M) : evenOdd Q 0 →ₗ[R] evenOdd Q 1 where
  toFun x := ⟨CliffordAlgebra.ι Q v * (x : CliffordAlgebra Q), by
    have h := evenOdd_mul_le Q 1 0 (Submodule.mul_mem_mul (ι_mem_evenOdd_one Q v) x.2)
    simpa using h⟩
  map_add' x y := by
    ext
    simp only [AddMemClass.coe_add, mul_add]
  map_smul' r x := by
    ext
    simp

/-- 左乘 `ι v` 再乘 `(Q v)⁻¹`：奇部 → 偶部。 -/
noncomputable def oddToEven (v : M) : evenOdd Q 1 →ₗ[R] evenOdd Q 0 where
  toFun y := ⟨(Q v)⁻¹ • (CliffordAlgebra.ι Q v * (y : CliffordAlgebra Q)), by
    have h := evenOdd_mul_le Q 1 1 (Submodule.mul_mem_mul (ι_mem_evenOdd_one Q v) y.2)
    have h1 : (1 : ZMod 2) + 1 = 0 := by decide
    rw [h1] at h
    exact Submodule.smul_mem _ _ h⟩
  map_add' x y := by
    ext
    simp only [AddMemClass.coe_add, mul_add, smul_add]
  map_smul' r x := by
    ext
    show (Q v)⁻¹ • (CliffordAlgebra.ι Q v * (r • (x : CliffordAlgebra Q))) =
      r • ((Q v)⁻¹ • (CliffordAlgebra.ι Q v * (x : CliffordAlgebra Q)))
    rw [mul_smul_comm, smul_comm]

omit [Fintype Idx] [DecidableEq Idx] [LinearOrder Idx] in
/-- 一侧互逆：`oddToEven ∘ evenToOdd = id`（`Q v ≠ 0`）。 -/
theorem oddToEven_evenToOdd (v : M) (hv : Q v ≠ 0) (x : evenOdd Q 0) :
    oddToEven Q v (evenToOdd Q v x) = x := by
  apply Subtype.ext
  simp only [oddToEven, evenToOdd, LinearMap.coe_mk, AddHom.coe_mk]
  rw [← mul_assoc, ι_sq_scalar, Algebra.algebraMap_eq_smul_one, smul_mul_assoc, smul_smul,
    inv_mul_cancel₀ hv, one_smul, one_mul]

omit [Fintype Idx] [DecidableEq Idx] [LinearOrder Idx] in
/-- 另一侧：`evenToOdd ∘ oddToEven = id`（`Q v ≠ 0`）。 -/
theorem evenToOdd_oddToEven (v : M) (hv : Q v ≠ 0) (y : evenOdd Q 1) :
    evenToOdd Q v (oddToEven Q v y) = y := by
  apply Subtype.ext
  simp only [oddToEven, evenToOdd, LinearMap.coe_mk, AddHom.coe_mk]
  rw [mul_smul_comm, ← mul_assoc, ι_sq_scalar, Algebra.algebraMap_eq_smul_one, smul_mul_assoc,
    smul_smul, inv_mul_cancel₀ hv, one_smul, one_mul]

omit [Fintype Idx] [DecidableEq Idx] [LinearOrder Idx] in
/-- 偶部与奇部的线性等价（需存在非迷向向量）。 -/
noncomputable def evenOddEquiv (v : M) (hv : Q v ≠ 0) :
    evenOdd Q 0 ≃ₗ[R] evenOdd Q 1 where
  toFun := evenToOdd Q v
  invFun := oddToEven Q v
  left_inv := fun x => oddToEven_evenToOdd Q v hv x
  right_inv := fun y => evenToOdd_oddToEven Q v hv y
  map_add' := (evenToOdd Q v).map_add
  map_smul' := (evenToOdd Q v).map_smul

omit [Fintype Idx] [DecidableEq Idx] [LinearOrder Idx] in
/-- **偶部与奇部同维**。 -/
theorem finrank_even_eq_finrank_odd (v : M) (hv : Q v ≠ 0) :
    Module.finrank R (evenOdd Q 0) = Module.finrank R (evenOdd Q 1) :=
  LinearEquiv.finrank_eq (evenOddEquiv Q v hv)

/-! ## 4 直和取半 -/

omit [Fintype Idx] [DecidableEq Idx] [LinearOrder Idx] in
/-- **取半恒等**：`2 * finrank even = finrank Clifford`。 -/
theorem two_mul_finrank_even (v : M) (hv : Q v ≠ 0)
    [FiniteDimensional R (CliffordAlgebra Q)] :
    2 * Module.finrank R (evenOdd Q 0) = Module.finrank R (CliffordAlgebra Q) := by
  have h := Submodule.finrank_add_eq_of_isCompl (evenOdd_isCompl Q)
  have he := finrank_even_eq_finrank_odd Q v hv
  omega

/-! ## 5 偶部维数 `= 2^(D-1)` -/

omit [DecidableEq Idx] in
/-- **偶部维数**：`finrank R (evenOdd Q 0) = 2 ^ (D - 1)`。

`FiniteDimensional` 不列为前提：由 `finrank_clifford` 的正值经
`FiniteDimensional.of_finrank_pos` 内部补出。 -/
theorem finrank_even (b : Module.Basis Idx R M) (v : M) (hv : Q v ≠ 0)
    [Invertible (2 : R)] (hD : 1 ≤ Fintype.card Idx) :
    Module.finrank R (evenOdd Q 0) = 2 ^ (Fintype.card Idx - 1) := by
  have hpos : 0 < Module.finrank R (CliffordAlgebra Q) := by
    rw [finrank_clifford b Q]
    exact pow_pos (by norm_num) _
  have : FiniteDimensional R (CliffordAlgebra Q) := FiniteDimensional.of_finrank_pos hpos
  have h2 := two_mul_finrank_even Q v hv (M := M) (R := R)
  rw [finrank_clifford b Q] at h2
  have hD' : 2 ^ Fintype.card Idx = 2 * 2 ^ (Fintype.card Idx - 1) := by
    conv_lhs => rw [show Fintype.card Idx = (Fintype.card Idx - 1) + 1 by omega]
    rw [pow_succ']
  rw [hD'] at h2
  exact Nat.mul_left_cancel (by norm_num) h2

/-! ## 6 `D = 4` 落地：`16` 与 `8` -/

omit [DecidableEq Idx] in
/-- `D = 4` 时 Clifford 代数共 16 维（= 全部 Clifford 态计数）。 -/
theorem clifford_states_four (b : Module.Basis (Fin 4) R M) (Q : QuadraticForm R M)
    [Invertible (2 : R)] :
    Module.finrank R (CliffordAlgebra Q) = 16 := by
  rw [finrank_clifford b Q]
  norm_num

omit [DecidableEq Idx] in
/-- **`D = 4` 时偶部 8 维**：即 `k_max = 8 = 2^(4-1)`。 -/
theorem even_states_four (b : Module.Basis (Fin 4) R M) (Q : QuadraticForm R M)
    (v : M) (hv : Q v ≠ 0) [Invertible (2 : R)] :
    Module.finrank R (evenOdd Q 0) = 8 := by
  rw [finrank_even Q b v hv (by norm_num)]
  norm_num

/-! ## 7 `R = ℝ`、`M = Fin 4 → ℝ` 的落地 -/

set_option linter.style.haveILetI false in
/-- `ℝ⁴` 上 Clifford 代数 16 维（= Cℓ(1,3) 的全态计数）。 -/
theorem clifford_states_four_real (b : Module.Basis (Fin 4) ℝ (Fin 4 → ℝ))
    (Q : QuadraticForm ℝ (Fin 4 → ℝ)) :
    Module.finrank ℝ (CliffordAlgebra Q) = 16 := by
  haveI : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)
  exact clifford_states_four b Q

set_option linter.style.haveILetI false in
/-- **`ℝ⁴` 上偶部 8 维**：`k_max = 8`。 -/
theorem even_states_four_real (b : Module.Basis (Fin 4) ℝ (Fin 4 → ℝ))
    (Q : QuadraticForm ℝ (Fin 4 → ℝ)) (v : Fin 4 → ℝ) (hv : Q v ≠ 0) :
    Module.finrank ℝ (CliffordAlgebra.evenOdd Q 0) = 8 := by
  haveI : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)
  exact even_states_four b Q v hv

/-! ## 7 消掉调用方的 `[FiniteDimensional]` 前提（§262.7 第 1 条） -/

omit [DecidableEq Idx] in
/-- **Clifford 代数自动有限维**：只要给定基 `b`，`FiniteDimensional` 不需外部前提。

    由 `finrank_clifford` 给 `finrank = 2 ^ card Idx > 0`，经
    `FiniteDimensional.of_finrank_pos` 反推。 -/
theorem finiteDimensional_clifford (b : Module.Basis Idx R M) [Invertible (2 : R)] :
    FiniteDimensional R (CliffordAlgebra Q) := by
  have hpos : 0 < Module.finrank R (CliffordAlgebra Q) := by
    rw [finrank_clifford b Q]
    exact pow_pos (by norm_num) _
  exact FiniteDimensional.of_finrank_pos hpos

set_option linter.style.haveILetI false in
omit [DecidableEq Idx] in
/-- **取半恒等（无前提版）**：`2 * finrank even = finrank Clifford`，`FiniteDimensional`
    由 `finiteDimensional_clifford` 内部补出，调用方不再需要提供。 -/
theorem two_mul_finrank_even' (b : Module.Basis Idx R M) (v : M) (hv : Q v ≠ 0)
    [Invertible (2 : R)] :
    2 * Module.finrank R (evenOdd Q 0) = Module.finrank R (CliffordAlgebra Q) := by
  haveI := finiteDimensional_clifford Q b
  exact two_mul_finrank_even Q v hv

end MUFPF.CliffordDimTheorem
