/-
# §234 `ThreeTriple`：`e₃` 单项的三元组形态（M1 清偿）

账本 M1 的标的物是「`e₃` 的每一个单项都能写成指标三元组形式」，它是 §224.7
手算第四式（`e₃(M) = e₃(A) + d·e₂(A) − X + Y`）的 Lean 化入口，也是 M2
（支撑集插入递推）与 M3（`incE3` 组合式）的共同前提。

## 1. 为什么需要抬指标

`Matrix.det_fin_three` 只处理 `Fin 3 × Fin 3`。`e₃` 在一般 `n` 上是「所有三元子集
上的 3×3 主子式之和」，每个主子式都是 `M.submatrix f f`（`f : Fin 3 → ι`）。
故本批给出一条**指标自由**的六项式：`det_submatrix_three`，把 `det_fin_three`
从 `Fin 3` 抬到任意指标三元组，且**不需要** `Injective f`（`det` 只看 `Fin 3` 内部索引）。

## 2. 三条口径

- `tripleOf`：`Fin 3 × Fin 3` 上的六项式，与 `det_fin_three` 逐项同序（`+,−,−,+,+,−`）。
- `tripleOfAt`：同上式，指标换成 `f 0`、`f 1`、`f 2`，用于任意载体。
- `triple_perm_classes`：把六项按置换类型重排为「恒等 1 ＋ 偶 2 − 奇 3」，
  这条是 §224.7 把 `X`、`Y` 分项的直接依据（偶项给 `Y` 侧、奇项给 `X` 侧）。

## 3. 与 `N = 4` 的接线

`esymm3FinFour_triple`：`esymm3FinFour M` 的四个主子式各自等于一个 `tripleOf`。
这是账本 M1 证伪条件（「在 `n = 4` 上与 `esymm3FinFour` 逐项不等」）的正面回答：
逐项相等，无需展开 `Fin.succAbove` 的 `if`（`rw [← tripleOf_eq_det]` 四次即可）。

## 4. 边界自陈（四条）

1. 本模块只做 `k = 3`。`k = 4` 的三元组形态无意义（`e₄` 单项是四元组）。
2. `tripleOfAt` 不假设 `f` 单射；`f` 非单射时式子在形式上仍成立，但此时它对应的
   主子式是带重复指标的行列式（`det` 自动为 0），语义上不进 `e₃` 的求和。
3. `badTriple_not_det` 是符号层面的证伪：把两项偶项写成奇项后与 `det` 不等，
   用于锁定「偶奇分组不能任意翻转」。
4. 全模块无除法、无 `sorry`、无 `: True` 式登记收尾。
-/
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.NewtonFour

open Matrix

namespace MUFPF.ThreeTriple

variable {R : Type*} [CommRing R]

/-- `Fin 3` 上的六项式，项序与 `Matrix.det_fin_three` 一致。 -/
def tripleOf (A : Matrix (Fin 3) (Fin 3) R) : R :=
  A 0 0 * A 1 1 * A 2 2 - A 0 0 * A 1 2 * A 2 1 - A 0 1 * A 1 0 * A 2 2
    + A 0 1 * A 1 2 * A 2 0 + A 0 2 * A 1 0 * A 2 1 - A 0 2 * A 1 1 * A 2 0

/-- 六项式的指标自由形态：`f : Fin 3 → ι` 选取三个指标。 -/
def tripleOfAt {i : Type*} (M : Matrix i i R) (f : Fin 3 → i) : R :=
  M (f 0) (f 0) * M (f 1) (f 1) * M (f 2) (f 2)
    - M (f 0) (f 0) * M (f 1) (f 2) * M (f 2) (f 1)
    - M (f 0) (f 1) * M (f 1) (f 0) * M (f 2) (f 2)
    + M (f 0) (f 1) * M (f 1) (f 2) * M (f 2) (f 0)
    + M (f 0) (f 2) * M (f 1) (f 0) * M (f 2) (f 1)
    - M (f 0) (f 2) * M (f 1) (f 1) * M (f 2) (f 0)

/-- 符号被翻坏的对照式：两个偶项写成奇项。 -/
def badTriple (A : Matrix (Fin 3) (Fin 3) R) : R :=
  A 0 0 * A 1 1 * A 2 2 - A 0 0 * A 1 2 * A 2 1 - A 0 1 * A 1 0 * A 2 2
    - A 0 1 * A 1 2 * A 2 0 - A 0 2 * A 1 0 * A 2 1 - A 0 2 * A 1 1 * A 2 0

/-- 六项式等于行列式（`Fin 3`）。 -/
theorem tripleOf_eq_det (A : Matrix (Fin 3) (Fin 3) R) : tripleOf A = A.det := by
  rw [Matrix.det_fin_three, tripleOf]

/-- 六项式与指标自由形态在恒等指标下一致。 -/
theorem tripleOf_eq_at_id (A : Matrix (Fin 3) (Fin 3) R) :
    tripleOf A = tripleOfAt A id := by
  rfl

/-- 主子式的六项式：`det_fin_three` 抬到任意指标三元组，不需要 `Injective f`。 -/
theorem det_submatrix_three {i : Type*} (M : Matrix i i R) (f : Fin 3 → i) :
    (M.submatrix f f).det = tripleOfAt M f := by
  rw [Matrix.det_fin_three]
  simp only [Matrix.submatrix_apply, tripleOfAt]

/-- `N = 4` 的 `e₃` 逐项等于四个三元组式（按 `succAbove` 顺序 3、2、1、0）。 -/
theorem esymm3FinFour_triple (M : Matrix (Fin 4) (Fin 4) R) :
    MUFPF.NewtonFour.esymm3FinFour M
      = tripleOf (M.submatrix (Fin.succAbove (3 : Fin 4)) (Fin.succAbove (3 : Fin 4)))
        + tripleOf (M.submatrix (Fin.succAbove (2 : Fin 4)) (Fin.succAbove (2 : Fin 4)))
        + tripleOf (M.submatrix (Fin.succAbove (1 : Fin 4)) (Fin.succAbove (1 : Fin 4)))
        + tripleOf (M.submatrix (Fin.succAbove (0 : Fin 4)) (Fin.succAbove (0 : Fin 4))) := by
  simp only [MUFPF.NewtonFour.esymm3FinFour]
  rw [← tripleOf_eq_det, ← tripleOf_eq_det, ← tripleOf_eq_det, ← tripleOf_eq_det]

/-- 按置换类型重排：恒等 1 项 ＋ 偶 2 项 − 奇 3 项。 -/
theorem triple_perm_classes (A : Matrix (Fin 3) (Fin 3) R) :
    tripleOf A
      = A 0 0 * A 1 1 * A 2 2
        + (A 0 1 * A 1 2 * A 2 0 + A 0 2 * A 1 0 * A 2 1)
        - (A 0 0 * A 1 2 * A 2 1 + A 0 1 * A 1 0 * A 2 2 + A 0 2 * A 1 1 * A 2 0) := by
  rw [tripleOf]
  ring

/-- 偶奇分组不可翻转：3-循环置换矩阵直接反驳。 -/
theorem badTriple_not_det : ∃ A : Matrix (Fin 3) (Fin 3) ℚ, badTriple A ≠ A.det := by
  refine ⟨!![0, 1, 0; 0, 0, 1; 1, 0, 0], ?_⟩
  rw [Matrix.det_fin_three]
  simp [badTriple]
  norm_num

end MUFPF.ThreeTriple
