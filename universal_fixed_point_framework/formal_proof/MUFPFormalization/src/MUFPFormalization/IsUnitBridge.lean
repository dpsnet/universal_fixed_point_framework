/-
MUFPF §218 —— 可逆口径的桥：`[Invertible P]` ⟷ `IsUnit P.det`

问题
----
§208 边界第 1 条原文：「`charpoly_conj` 用 `[Invertible P]` 形式，未换 `IsUnit P.det`，两形式间无桥」。
`[Invertible P]` 是**实例**（须事先给出逆），`IsUnit P.det` 是**命题**（可现证）。
数学上两者等价（矩阵可逆 ⟺ 行列式是单位），但 §208 只落下了实例形式，
于是「用 det 是单位来判可逆」这条每次都要现场造实例。本节把桥架起来。

结果
----
1. ★★★★ `invertible_iff_isUnit_det`：`Nonempty (Invertible P) ↔ IsUnit P.det`。
2. ★★★★★ `charpoly_conj_of_isUnit`：**只需 `IsUnit P.det`**，就存在 `Q` 使
   `Q * P = 1`、`P * Q = 1`、`(Q * M * P).charpoly = M.charpoly`。
   即 §208 的读数不变性不再要求预置实例。
3. ★★★★ `det_conj_of_isUnit`：同一 `Q` 下的**点值版**（`t • 1 − QMQ` 的行列式）。
4. ★★★ `not_isUnit_two_int`：`¬ IsUnit (2 : ℤ)`。
5. ★★★★ `int_det_two_not_unit`：`!![2,0;0,1]` 在 `ℤ` 上 `det = 2` 非单位。
6. ★★★★★ `no_left_inverse_int_two`：该 `P` 在 `ℤ` 上**连左逆都没有**——
   说明 `IsUnit P.det` 是真门槛，不是记号问题。
7. ★★★★ `int_conj_example`：`P = !![1,1;0,1]`（`det = 1`）在 `ℤ` 上给出具体 `Q`。
8. ★★★★★ `isUnit_gate`：`¬ IsUnit P.det → ¬ Nonempty (Invertible P)`（前提不可去）。
9. ★★★★ 框架域 ℝ：`real_isUnit_iff_ne_zero`（`IsUnit x ↔ x ≠ 0`）＋
   `charpoly_conj_of_det_ne_zero`（只需 `det ≠ 0`）。
10. ★★★★★ 四格闸门：§207 的四个耦合块 `bo`／`bd`／`co`／`cd` 在 ℝ 上行列式
    `−1/9`／`2/15`／`−4/25`／`3/14` 全部非零，故 §208 读数不变性对四格**无条件可用**。

机制
----
「实例」是证明义务，「单位」是可判定命题。矩阵环上二者由 `det` 连接：
`det` 把乘法变乘法、把 `1` 变 `1`，于是「有逆」与「det 是单位」同真同假（在交换环上）。
桥的方向是 `IsUnit → 实例`（`Matrix.invertibleOfIsUnitDet`）；反方向由
`Matrix.isUnit_det_of_invertible` 给出。整数上 `2` 非单位，故闸门在 `ℤ` 上真的关。

诚实边界
--------
1. 本模块只搬 `Invertible ↔ IsUnit det` 与 §208 的读数为**存在形式**；
   不把 `⅟P` 写成无实例的记号（Lean 的 `⅟` 本身要求实例，故结论取 `∃ Q` 形式）。
2. `charpoly_conj_of_isUnit` 沿用 §208 原前提 `IsDomain α` ＋ `Infinite α`；
   §211／§212 已说明这两条是真门槛，本节不动它们。
3. `Q` 的唯一性未论（只需存在）；也未证 `Q = P⁻¹` 的记号一致（`⅟` 与 `⁻¹` 在本库未统一）。
4. 具体反例只在 `ℤ` 与 `Fin 2` 上，未做一般 `n` 的实例化；「非单位 det」在一般环上
   何时出现（如 `ℤ`、`ZMod 4`、`ℝ[X]`）未分类。
5. 本模块不生产生成链，不涉及 `√3` 清偿；四格闸门只证 `det ≠ 0`，不复算 §209 的 `κ`。
-/

import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.ReadoutGrading

namespace MUFPF.IsUnitBridge

open Matrix

variable {α : Type*} [CommRing α] {n : Type*} [Fintype n] [DecidableEq n]

/-! ## 一、两种可逆口径等价 -/

set_option linter.style.haveILetI false in
/-- ★★★★ 实例存在 ⟺ 行列式是单位。 -/
theorem invertible_iff_isUnit_det (P : Matrix n n α) :
    Nonempty (Invertible P) ↔ IsUnit P.det := by
  constructor
  · rintro ⟨hP⟩
    letI := hP
    exact Matrix.isUnit_det_of_invertible P
  · rintro h
    exact ⟨Matrix.invertibleOfIsUnitDet P h⟩

/-- ★★★★★ 前提不可去：`det` 不是单位则不存在可逆实例。 -/
theorem isUnit_gate (P : Matrix n n α) (h : ¬ IsUnit P.det) : ¬ Nonempty (Invertible P) := by
  intro hInv
  exact h ((invertible_iff_isUnit_det P).mp hInv)

/-! ## 二、§208 读数不变性的 `IsUnit` 口径 -/

set_option linter.style.haveILetI false in
/-- ★★★★★ **§208 的强形式**：只需要 `IsUnit P.det`（命题），
    就存在 `Q` 使 `Q P = 1`、`P Q = 1` 且 `charpoly (Q M P) = charpoly M`。 -/
theorem charpoly_conj_of_isUnit [IsDomain α] [Infinite α] (M P : Matrix n n α)
    (h : IsUnit P.det) :
    ∃ Q : Matrix n n α, Q * P = 1 ∧ P * Q = 1 ∧ (Q * M * P).charpoly = M.charpoly := by
  letI i := Matrix.invertibleOfIsUnitDet P h
  exact ⟨⅟P, invOf_mul_self P, mul_invOf_self P, MUFPF.ReadoutGrading.charpoly_conj M P⟩

set_option linter.style.haveILetI false in
/-- ★★★★ 同一 `Q` 下的**点值版**：`det (t • 1 − Q M P) = det (t • 1 − M)`。 -/
theorem det_conj_of_isUnit (t : α) (M P : Matrix n n α) (h : IsUnit P.det) :
    ∃ Q : Matrix n n α, Q * P = 1 ∧ P * Q = 1 ∧
      (t • (1 : Matrix n n α) - Q * M * P).det = (t • (1 : Matrix n n α) - M).det := by
  letI i := Matrix.invertibleOfIsUnitDet P h
  exact ⟨⅟P, invOf_mul_self P, mul_invOf_self P, MUFPF.ReadoutGrading.det_conj t M P⟩

/-! ## 三、具体见证：`det` 非单位确实是真约束 -/

/-- ★★★ `ℤ` 上 `2` 不是单位。 -/
theorem not_isUnit_two_int : ¬ IsUnit (2 : ℤ) := by
  intro h
  have h2 := h
  rw [Int.isUnit_iff] at h2
  omega

/-- ★★★★ `!![2,0;0,1]` 在 `ℤ` 上 `det = 2`，非单位。 -/
theorem int_det_two_not_unit :
    ¬ IsUnit ((!![2, 0; 0, 1] : Matrix (Fin 2) (Fin 2) ℤ)).det := by
  rw [Matrix.det_fin_two]
  norm_num
  exact not_isUnit_two_int

/-- ★★★★★ **闸门真关**：该 `P` 在 `ℤ` 上连左逆都不存在。
    （若 `Q * P = 1`，则 `det Q * 2 = 1`，整数无解。） -/
theorem no_left_inverse_int_two :
    ¬ ∃ Q : Matrix (Fin 2) (Fin 2) ℤ, Q * !![2, 0; 0, 1] = 1 := by
  rintro ⟨Q, hQ⟩
  have h := congrArg Matrix.det hQ
  rw [Matrix.det_mul, Matrix.det_fin_two, Matrix.det_fin_two, Matrix.det_one] at h
  norm_num at h
  omega

/-- ★★★★ 对照：`P = !![1,1;0,1]`（`det = 1`）在 `ℤ` 上确实给出 `Q`。 -/
theorem int_conj_example (M : Matrix (Fin 2) (Fin 2) ℤ) :
    ∃ Q : Matrix (Fin 2) (Fin 2) ℤ, Q * !![1, 1; 0, 1] = 1 ∧
      !![1, 1; 0, 1] * Q = 1 ∧ (Q * M * !![1, 1; 0, 1]).charpoly = M.charpoly := by
  refine charpoly_conj_of_isUnit M !![1, 1; 0, 1] ?_
  rw [Matrix.det_fin_two]
  norm_num

/-! ## 四、框架域：ℝ 上「单位」退化为「非零」 -/

/-- ★★★★ 实数上单位 ⟺ 非零。 -/
theorem real_isUnit_iff_ne_zero (x : ℝ) : IsUnit x ↔ x ≠ 0 :=
  isUnit_iff_ne_zero

/-- ★★★★★ ℝ 上的读数不变性：只需 `det ≠ 0`，不需要任何实例。 -/
theorem charpoly_conj_of_det_ne_zero {k : Type*} [Fintype k] [DecidableEq k]
    (M P : Matrix k k ℝ) (h : P.det ≠ 0) :
    ∃ Q : Matrix k k ℝ, Q * P = 1 ∧ P * Q = 1 ∧ (Q * M * P).charpoly = M.charpoly :=
  charpoly_conj_of_isUnit M P ((real_isUnit_iff_ne_zero _).mpr h)

/-! ### 四格闸门（§207 的四个耦合块） -/

/-- ★★★★ 反对角网格：`det = −1/9`。 -/
theorem det_bo : (!![0, (1 : ℝ) / 3; 1 / 3, 0] : Matrix (Fin 2) (Fin 2) ℝ).det = -1 / 9 := by
  rw [Matrix.det_fin_two]
  norm_num

/-- ★★★★ 对角网格：`det = 2/15`。 -/
theorem det_bd : (!![(1 : ℝ) / 3, 0; 0, 2 / 5] : Matrix (Fin 2) (Fin 2) ℝ).det = 2 / 15 := by
  rw [Matrix.det_fin_two]
  norm_num

/-- ★★★★ 反对角耦合：`det = −4/25`。 -/
theorem det_co : (!![0, (2 : ℝ) / 5; 2 / 5, 0] : Matrix (Fin 2) (Fin 2) ℝ).det = -4 / 25 := by
  rw [Matrix.det_fin_two]
  norm_num

/-- ★★★★ 对角耦合：`det = 3/14`。 -/
theorem det_cd : (!![(1 : ℝ) / 2, 0; 0, 3 / 7] : Matrix (Fin 2) (Fin 2) ℝ).det = 3 / 14 := by
  rw [Matrix.det_fin_two]
  norm_num

/-- ★★★★★ **四格全部过闸**：§207 的四个耦合块行列式皆为单位，
    故 §208 的读数不变性对四格无需预置实例即可用。 -/
theorem four_cells_gate_pass :
    IsUnit (!![0, (1 : ℝ) / 3; 1 / 3, 0] : Matrix (Fin 2) (Fin 2) ℝ).det ∧
    IsUnit (!![(1 : ℝ) / 3, 0; 0, 2 / 5] : Matrix (Fin 2) (Fin 2) ℝ).det ∧
    IsUnit (!![0, (2 : ℝ) / 5; 2 / 5, 0] : Matrix (Fin 2) (Fin 2) ℝ).det ∧
    IsUnit (!![(1 : ℝ) / 2, 0; 0, 3 / 7] : Matrix (Fin 2) (Fin 2) ℝ).det := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [det_bo]; norm_num
  · rw [det_bd]; norm_num
  · rw [det_co]; norm_num
  · rw [det_cd]; norm_num

end MUFPF.IsUnitBridge
