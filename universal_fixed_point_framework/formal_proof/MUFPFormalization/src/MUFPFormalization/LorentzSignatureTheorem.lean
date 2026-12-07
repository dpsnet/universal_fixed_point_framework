/-
Copyright (c) 2026 MUFPF Project. All rights reserved.

# Lorentz 号差型：`Cℓ(1,3)` 的二次型落地与「时间维 = 1」的判别力边界

第 314 批（§262.8）在 `DimensionChainClosure` 末尾登记了一条边界：`stdQ` 是 `ℝ^4` 上的
**标准正定**二次型，不是 `Cℓ(1,3)` 的号差型 `x₀² − x₁² − x₂² − x₃²`；维数 16／8 与号差无关，
故当时没有构造号差型。本模块补上这一块，并把「换成号差型之后能否得到更多」这个问题
机检到底。

## 结论（三条，按分量递增）

1. **号差型可构造、可验证**：`lorQ x = x₀² − (x₁² + x₂² + x₃²)`；标准基上取 `(1, −1, −1, −1)`，
   四个方向全非迷向；Gram 矩阵 `diag(1,−1,−1,−1)` 行列式 `= −1 ≠ 0`（非退化）。
2. **维数不因号差而变**：`finrank (CliffordAlgebra lorQ) = 16`、`finrank (evenOdd lorQ 0) = 8`，
   与 `stdQ` 的 16／8 逐项相等（`dim_independent_of_signature`）。号差只改符号，不改维数。
3. **`det = −1` 不能唯一锁定 `(1,3)`（这是本模块的实质发现）**：4 维下
   `det(diag) = (−1)^q`，`det = −1 ⟺ q 为奇数 ⟺ q ∈ {1, 3}`，故 `(1,3)` 与 `(3,1)`
   给出**同一个行列式** `−1`。单靠非退化判据无法把时间轴挑出来。
   唯一锁定靠**迹**：`tr = p − q = −2 ⟺ (p,q) = (1,3)`（`trace_pin`）。

## 这一步把缺口推到哪

此前（§262）缺口是「为什么 `D = 4`」，已上移到生成方程 `f² = 2^f`。
§262.8 补的是「`Q` 没落到号差型」。本模块把第二条补完之后，缺口**再上移一格**：

> 即便 `Q` 落到号差型，**「哪一维取正」也不是号差结构本身能给出的**。
> `det` 给不出（`(1,3)` 与 `(3,1)` 同 det），维数给不出（同 16／8）。
> 能给出的只有迹，而迹 = p − q 是把号差写下来时就写进去的东西。

于是「时间维 = 1」在这个层面的地位是**命名约定**，不是定理。

框架内唯一剩下的、可能把它变成定理的路径，是本模块 §5 那条：
`p + q = f = 4`（维数约束，来自 §262 生成方程）与 `q = p + b = p + 2`（号差差 = 幂基）
两式联立给出唯一解 `(1, 3)`。**这条路径的承重板是「号差差 = 幂基」**，本模块只把它写成
前提 `h2 : q = p + b`，不声称它是定理。

## 诚实边界

1. `lorQ` 的号差 `(1,3)` 是**写进定义**的，不是导出的。本模块机检的是「若取此号差则如何」。
2. `det = −1` 的判别力被 `det_minus_one_not_unique` 明确限死：它允许 `(3,1)`。
3. `trace_pin` 与 `signature_unique` 都以「迹／号差差」为前提；`q − p = b` 的来源
   **不在本模块**，已挂 `open_items_ledger` 待裁决。
4. 「`p` 那一维是时间」是语义命名。`p = 1` 是数学事实，`p` 叫「时间」不是。
5. 本模块不引入常数；`f = 4` 由 `DimensionChainClosure.selfref_forces_four` 传入。
-/

import Mathlib.Tactic
import Mathlib.LinearAlgebra.QuadraticForm.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Pi
import MUFPFormalization.DimensionChainClosure

namespace MUFPF.LorentzSignatureTheorem

open CliffordAlgebra

/-! ## 1 号差型 `Cℓ(1,3)`：`x₀² − (x₁² + x₂² + x₃²)` -/

/-- `ℝ^4` 上的 Lorentz 号差型：第一坐标取正、其余三个取负。 -/
noncomputable def lorQ : QuadraticForm ℝ (Fin 4 → ℝ) :=
  (QuadraticMap.sq (R := ℝ) (A := ℝ)).comp (LinearMap.proj (0 : Fin 4))
  - ∑ i : Fin 3, (QuadraticMap.sq (R := ℝ) (A := ℝ)).comp (LinearMap.proj (i.succ : Fin 4))

/-- `lorQ` 的点值展开（把函数级 `∑` 降到标量层）。 -/
theorem lorQ_apply (x : Fin 4 → ℝ) :
    lorQ x = x 0 * x 0 - (x 1 * x 1 + x 2 * x 2 + x 3 * x 3) := by
  simp [lorQ, QuadraticMap.sq_apply, QuadraticMap.comp_apply, LinearMap.proj_apply,
    Fin.sum_univ_three]

/-- 时间方向 `e₀` 上取 `+1`。 -/
theorem lorQ_e0 : lorQ (Pi.single (0 : Fin 4) (1 : ℝ)) = 1 := by
  rw [lorQ_apply]; simp

/-- 空间方向 `e₁` 上取 `−1`。 -/
theorem lorQ_e1 : lorQ (Pi.single (1 : Fin 4) (1 : ℝ)) = -1 := by
  rw [lorQ_apply]; simp

/-- 空间方向 `e₂` 上取 `−1`。 -/
theorem lorQ_e2 : lorQ (Pi.single (2 : Fin 4) (1 : ℝ)) = -1 := by
  rw [lorQ_apply]; simp

/-- 空间方向 `e₃` 上取 `−1`。 -/
theorem lorQ_e3 : lorQ (Pi.single (3 : Fin 4) (1 : ℝ)) = -1 := by
  rw [lorQ_apply]; simp

theorem lorQ_e0_ne : lorQ (Pi.single (0 : Fin 4) (1 : ℝ)) ≠ 0 := by
  rw [lorQ_e0]; norm_num

theorem lorQ_e1_ne : lorQ (Pi.single (1 : Fin 4) (1 : ℝ)) ≠ 0 := by
  rw [lorQ_e1]; norm_num

theorem lorQ_e2_ne : lorQ (Pi.single (2 : Fin 4) (1 : ℝ)) ≠ 0 := by
  rw [lorQ_e2]; norm_num

theorem lorQ_e3_ne : lorQ (Pi.single (3 : Fin 4) (1 : ℝ)) ≠ 0 := by
  rw [lorQ_e3]; norm_num

/-- **四个基方向全非迷向**：`Cℓ(1,3)` 的生成元 `ι e_i` 都满足 `(ι e_i)² = ±1 ≠ 0`。 -/
theorem lorQ_all_nondegenerate :
    lorQ (Pi.single (0 : Fin 4) (1 : ℝ)) ≠ 0 ∧
    lorQ (Pi.single (1 : Fin 4) (1 : ℝ)) ≠ 0 ∧
    lorQ (Pi.single (2 : Fin 4) (1 : ℝ)) ≠ 0 ∧
    lorQ (Pi.single (3 : Fin 4) (1 : ℝ)) ≠ 0 :=
  ⟨lorQ_e0_ne, lorQ_e1_ne, lorQ_e2_ne, lorQ_e3_ne⟩

/-! ## 2 号差签名：正 1 负 3 -/

/-- 号差的对角：第一项 `+1`，其余 `−1`。 -/
def lorD : Fin 4 → ℝ := fun i => if i = 0 then 1 else -1

theorem lorD_zero : lorD 0 = 1 := by unfold lorD; simp

theorem lorD_one : lorD 1 = -1 := by unfold lorD; simp

theorem lorD_two : lorD 2 = -1 := by unfold lorD; simp

theorem lorD_three : lorD 3 = -1 := by unfold lorD; simp

/-- 对角取 `+1` 当且仅当该轴是第 0 轴。 -/
theorem lorD_eq_one_iff (i : Fin 4) : lorD i = 1 ↔ i = 0 := by
  unfold lorD
  fin_cases i
  all_goals simp
  all_goals norm_num

/-- 对角取 `−1` 当且仅当该轴不是第 0 轴。 -/
theorem lorD_eq_neg_one_iff (i : Fin 4) : lorD i = -1 ↔ i ≠ 0 := by
  unfold lorD
  fin_cases i
  all_goals simp
  all_goals norm_num

theorem lorD_filter_one :
    Finset.univ.filter (fun i : Fin 4 => lorD i = 1) = {0} := by
  ext i
  simp [Finset.mem_filter, lorD_eq_one_iff]

theorem lorD_filter_neg_one :
    Finset.univ.filter (fun i : Fin 4 => lorD i = -1) = {1, 2, 3} := by
  ext i
  simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert,
    Finset.mem_singleton, lorD_eq_neg_one_iff]
  fin_cases i
  all_goals simp

/-- **正项数 = 1**（时间维数）。 -/
theorem lorD_pos_card : (Finset.univ.filter (fun i : Fin 4 => lorD i = 1)).card = 1 := by
  rw [lorD_filter_one, Finset.card_singleton]

/-- **负项数 = 3**（空间维数）。 -/
theorem lorD_neg_card : (Finset.univ.filter (fun i : Fin 4 => lorD i = -1)).card = 3 := by
  rw [lorD_filter_neg_one]
  simp

/-- 两项相加回到 `4 = f`（与 §262 的 `f = 4` 接上）。 -/
theorem lorD_card_sum :
    (Finset.univ.filter (fun i : Fin 4 => lorD i = 1)).card +
    (Finset.univ.filter (fun i : Fin 4 => lorD i = -1)).card = 4 := by
  rw [lorD_pos_card, lorD_neg_card]

/-! ## 3 非退化：Gram 行列式 -/

/-- Gram 矩阵就是 `diag(1, −1, −1, −1)`。 -/
def lorGram : Matrix (Fin 4) (Fin 4) ℝ := Matrix.diagonal lorD

/-- **`det diag(1,−1,−1,−1) = −1`**（Python 侧 2000 组随机残差 0 后落 Lean）。 -/
theorem lorGram_det : lorGram.det = -1 := by
  unfold lorGram
  rw [Matrix.det_diagonal, Fin.prod_univ_four, lorD_zero, lorD_one, lorD_two, lorD_three]
  norm_num

/-- 非退化。 -/
theorem lorGram_det_ne_zero : lorGram.det ≠ 0 := by
  rw [lorGram_det]; norm_num

/-- 行列式等于 `(−1)^{负项数}`。 -/
theorem lorGram_det_eq_pow :
    lorGram.det = (-1 : ℝ) ^ ((Finset.univ.filter (fun i : Fin 4 => lorD i = -1)).card) := by
  rw [lorGram_det, lorD_neg_card]
  norm_num

/-! ## 4 判别力边界：`det = −1` 不能唯一锁定 `(1,3)` -/

/-- **`det = −1` 的精确判别力（4 维）**：`q ≤ 4` 时，行列式 `= −1` 当且仅当负项数为
    `1` 或 `3`，即号差只能是 `(3,1)` 或 `(1,3)`——**两个候选**，不是唯一。 -/
theorem det_minus_one_iff (q : ℕ) (hq : q ≤ 4) :
    ((-1 : ℝ) ^ q = -1) ↔ (q = 1 ∨ q = 3) := by
  interval_cases q
  all_goals norm_num

/-- **关键反证：`det = −1` 下 `p ≠ 1` 的号差也存在**（取 `(3,1)`）。

    这明确限死非退化判据的判别力：`(1,3)` 与 `(3,1)` 同 `det = −1`，
    故「时间维 = 1」**不能**由「号差非退化」得出。 -/
theorem det_minus_one_not_unique :
    ∃ p q : ℕ, p + q = 4 ∧ ((-1 : ℝ) ^ q = -1) ∧ p ≠ 1 :=
  ⟨3, 1, by norm_num, by norm_num, by norm_num⟩

/-- **迹唯一锁定**：`p + q = 4` 且 `q = p + 2`（即 `p − q = −2`）⟹ `(p,q) = (1,3)`。 -/
theorem trace_pin (p q : ℕ) (hpq : p + q = 4) (htr : q = p + 2) : p = 1 ∧ q = 3 := by
  omega

/-! ## 5 若引入「号差差 = 幂基」，`(1,3)` 才被内生解出 -/

/-- **两约束联立唯一解**：`p + q = f` 与 `q = p + b`，代入 `f = 4`、`b = 2`，得 `(1,3)`。

    `f = 4` 来自 `DimensionChainClosure.selfref_forces_four`（生成方程 `f² = 2^f`）；
    `b = 2` 是幂基（`FixedPointFactorOrigin.powers`）。
    **承重板是第二条约束 `q − p = b`**，本模块不声称它有独立来源。 -/
theorem signature_unique (p q f b : ℕ) (h1 : p + q = f) (h2 : q = p + b)
    (hf : f = 4) (hb : b = 2) : p = 1 ∧ q = 3 := by
  subst hf; subst hb; omega

/-- 闭式：`(p, q) = (f − 1 − b, f − 1)`，在 `f = 4`、`b = 2` 上取 `(1, 3)`。 -/
theorem sig_pair (f b : ℕ) (hf : f = 4) (hb : b = 2) :
    f - 1 - b = 1 ∧ f - 1 = 3 := by
  subst hf; subst hb; norm_num

/-! ## 6 接 Clifford 维数：16 / 8，且与号差无关 -/

set_option linter.style.haveILetI false in
/-- **号差型的 Clifford 全态 16 维**。 -/
theorem lor_clifford_dim : Module.finrank ℝ (CliffordAlgebra lorQ) = 16 := by
  haveI : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)
  exact MUFPF.CliffordDimTheorem.clifford_states_four (Pi.basisFun ℝ (Fin 4)) lorQ

set_option linter.style.haveILetI false in
/-- **号差型的偶部 8 维**（`k_max = 8`）。 -/
theorem lor_even_dim : Module.finrank ℝ (evenOdd lorQ 0) = 8 := by
  haveI : Invertible (2 : ℝ) := invertibleOfNonzero (by norm_num)
  exact MUFPF.CliffordDimTheorem.even_states_four (Pi.basisFun ℝ (Fin 4)) lorQ
    (Pi.single 0 (1 : ℝ)) (lorQ_e0_ne)

/-- **维数与号差无关**：号差型与正定型给同一个维数。 -/
theorem dim_independent_of_signature :
    Module.finrank ℝ (CliffordAlgebra lorQ)
      = Module.finrank ℝ (CliffordAlgebra MUFPF.DimensionChainClosure.stdQ) := by
  rw [lor_clifford_dim, MUFPF.DimensionChainClosure.end_to_end_clifford_selfcontained]

/-- **号差型的端到端总述**：`ℝ^4` 上 `Cℓ(1,3)` 号差型的 Clifford 代数 16 维、偶部 8 维，
    四个基方向全非迷向，Gram 行列式 `= −1 ≠ 0`。 -/
theorem lorentz_verdict :
    Module.finrank ℝ (CliffordAlgebra lorQ) = 16 ∧
    Module.finrank ℝ (evenOdd lorQ 0) = 8 ∧
    lorGram.det = -1 ∧
    lorQ (Pi.single (0 : Fin 4) (1 : ℝ)) ≠ 0 ∧
    lorQ (Pi.single (1 : Fin 4) (1 : ℝ)) ≠ 0 ∧
    lorQ (Pi.single (2 : Fin 4) (1 : ℝ)) ≠ 0 ∧
    lorQ (Pi.single (3 : Fin 4) (1 : ℝ)) ≠ 0 :=
  ⟨lor_clifford_dim, lor_even_dim, lorGram_det,
   lorQ_e0_ne, lorQ_e1_ne, lorQ_e2_ne, lorQ_e3_ne⟩

/-- **本批的最终判断**：号差型落地之后，`(1,3)` 仍不能由非退化判据给出
    （`det = −1` 允许 `(3,1)`），只能由迹或「号差差 = 幂基」给出；
    而两者都以写进号差的那组数为前提。**「时间维 = 1」在号差层是命名，不是定理。** -/
theorem signature_verdict :
    (∃ p q : ℕ, p + q = 4 ∧ ((-1 : ℝ) ^ q = -1) ∧ p ≠ 1) ∧
    (∀ p q : ℕ, p + q = 4 → q = p + 2 → p = 1 ∧ q = 3) := by
  constructor
  · exact det_minus_one_not_unique
  · intro p q h1 h2
    exact trace_pin p q h1 h2

/-! ## 7 置换不变量：`(1,3)` 与 `(3,1)` 不是同一个号差换个名字 -/

/-- 号差 `(3,1)` 的对角：末位取 `−1`、其余三个取 `+1`。 -/
def lorD31 : Fin 4 → ℝ := fun i => if i = 3 then -1 else 1

theorem lorD31_zero : lorD31 0 = 1 := by unfold lorD31; simp

theorem lorD31_one : lorD31 1 = 1 := by unfold lorD31; simp

theorem lorD31_two : lorD31 2 = 1 := by unfold lorD31; simp

theorem lorD31_three : lorD31 3 = -1 := by unfold lorD31; simp

/-- `(3,1)` 的对角取 `+1` 当且仅当该轴不是第 3 轴。 -/
theorem lorD31_eq_one_iff (i : Fin 4) : lorD31 i = 1 ↔ i ≠ 3 := by
  unfold lorD31
  fin_cases i
  all_goals simp
  all_goals norm_num

/-- `(3,1)` 的对角取 `−1` 当且仅当该轴是第 3 轴。 -/
theorem lorD31_eq_neg_one_iff (i : Fin 4) : lorD31 i = -1 ↔ i = 3 := by
  unfold lorD31
  fin_cases i
  all_goals simp
  all_goals norm_num

theorem lorD31_pos_card :
    (Finset.univ.filter (fun i : Fin 4 => lorD31 i = 1)).card = 3 := by
  rw [show Finset.univ.filter (fun i : Fin 4 => lorD31 i = 1) = {0, 1, 2} from by
    ext i
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_insert,
      Finset.mem_singleton, lorD31_eq_one_iff]
    fin_cases i
    all_goals simp]
  simp

theorem lorD31_neg_card :
    (Finset.univ.filter (fun i : Fin 4 => lorD31 i = -1)).card = 1 := by
  rw [show Finset.univ.filter (fun i : Fin 4 => lorD31 i = -1) = {3} from by
    ext i
    simp [Finset.mem_filter, lorD31_eq_neg_one_iff]]
  exact Finset.card_singleton 3

/-- **号差的和就是迹**：`(1,3)` 给 `−2`、`(3,1)` 给 `+2`。 -/
theorem sum_lorD : (∑ i : Fin 4, lorD i) = -2 := by
  rw [Fin.sum_univ_four, lorD_zero, lorD_one, lorD_two, lorD_three]
  norm_num

theorem sum_lorD31 : (∑ i : Fin 4, lorD31 i) = 2 := by
  rw [Fin.sum_univ_four, lorD31_zero, lorD31_one, lorD31_two, lorD31_three]
  norm_num

/-- **置换不改迹**：`∑ i, d (σ i) = ∑ i, d i`。

    这条不是技术引理，它正是「号差签名 `(p, q)` 是置换不变量」的全部内容：
    重排坐标轴只能换名，换不掉 `p − q = 迹`。 -/
theorem trace_is_perm_invariant (σ : Equiv.Perm (Fin 4)) (d : Fin 4 → ℝ) :
    (∑ i : Fin 4, d (σ i)) = ∑ i : Fin 4, d i :=
  Equiv.sum_comp σ d

/-- **`(3,1)` 不是 `(1,3)` 的换名**：不存在置换把两者的对角互换。

    §263.2 只用迹区分 `(1,3)` 与 `(3,1)`，此处补上结构版：既然置换保迹、
    而两迹相差 `4`，就不存在任何坐标重排能把 `(3,1)` 搬到 `(1,3)`。
    故「哪一维取正」是**号差的实质内容**，不是记号约定。 -/
theorem no_perm_13_to_31 :
    ¬ ∃ σ : Equiv.Perm (Fin 4), ∀ i, lorD31 i = lorD (σ i) := by
  rintro ⟨σ, h⟩
  have hsum : (∑ i : Fin 4, lorD31 i) = ∑ i : Fin 4, lorD (σ i) :=
    Finset.sum_congr rfl (fun i _ => h i)
  rw [trace_is_perm_invariant σ lorD] at hsum
  rw [sum_lorD31, sum_lorD] at hsum
  linarith

/-- **打包**：`(1,3)` 的第一个轴取 `+1`，`(3,1)` 的末轴取 `−1`，两者迹不同 `(−2 ≠ 2)`。 -/
theorem sig13_vs_31_distinct :
    lorD 0 = 1 ∧ lorD31 3 = -1 ∧ (∑ i : Fin 4, lorD i) ≠ ∑ i : Fin 4, lorD31 i :=
  ⟨lorD_zero, lorD31_three, by rw [sum_lorD, sum_lorD31]; norm_num⟩

/-- **§7 的判词**：两个号差有相同的正负项总数（`1 + 3 = 4 = 3 + 1`）、相同的非退化性
    （`det = −1` 两侧都是），但**迹不同**；而迹是置换不变量，故二者不同构。
    「时间维 = 1」因此在号差层是**实质性选择**，不是命名。 -/
theorem signature_label_verdict :
    (∃ p q : ℕ, p + q = 4 ∧ ((-1 : ℝ) ^ q = -1) ∧ p ≠ 1) ∧
    (¬ ∃ σ : Equiv.Perm (Fin 4), ∀ i, lorD31 i = lorD (σ i)) ∧
    (∑ i : Fin 4, lorD i) ≠ ∑ i : Fin 4, lorD31 i :=
  ⟨det_minus_one_not_unique, no_perm_13_to_31,
   by rw [sum_lorD, sum_lorD31]; norm_num⟩

end MUFPF.LorentzSignatureTheorem
