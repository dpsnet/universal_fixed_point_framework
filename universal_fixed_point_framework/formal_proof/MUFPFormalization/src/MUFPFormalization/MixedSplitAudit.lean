/-
  MixedSplitAudit.lean — R-cc：一般 m+n 分块（1+3）与 2+2 的结构差异（§204）
  ==================================================================================

## 问题

§201 纯标量、§202 混型、§203 纯转动，三次都只在 **2+2 分裂载体**（`Fin 2 ⊕ Fin 2`）上做。
三处边界第一条（§201.6-1／§202.6-1／§203.6-1）都写着同一句：一般 `m+n`（`m ≠ n`）分块未推。
同一句话登记三次、三次未补，本节把它补上最小的一格：**1+3 分裂**。

选 1+3 不是随手挑。项目自己的维数记账是 `timeLayerDim = 1`（§57）、时空总量 = 4（§58），
故 1+3 是唯一与这两条裁决相容的分裂方式；2+2 反而与之不符。本节**不主张** 1+3 就是物理载体
（那是待裁决的事），只主张：**配对结构不是维数无关的**，换分裂会改掉谱的形状。

## 结果

1. **1+3 的一般闭式**（`A = a·1₁`、`B` 为 1×3 行、`C` 为 3×1 列、`D = diag3 r s u`）：

     `det (t•1₄ − blk13 (a•1) B C (diag3 r s u))`
     `= (t−a)(t−r)(t−s)(t−u) − [b₁c₁(t−s)(t−u) + b₂c₂(t−r)(t−u) + b₃c₃(t−r)(t−s)]`

2. **配对分割不存在**：1+3 的 Schur 修正 `B·⅟D·C` 是 **1×1**，只有一个槽（数值上等于
   `b₁c₁/r + b₂c₂/s + b₃c₃/u`），没有「按哪个配对相消」这回事。§203 的三种配对分割是
   **2+2 的产物**，不随载体推广。这是本批对 §203 的最重要限定——那张三分表不能当成普遍结构。

3. **耦合项次数的统一定位**：把 `char` 减去零耦合 `char` 得到耦合项，它在 `t` 上的次数是：
   1+3 二次、2+2 纯标量二次、2+2 纯转动二次、**2+2 混型零次**（混型把耦合平方进常数项，
   是唯一特例）。故 **`t⁴` 与 `t³` 系数对耦合全盲，在 2+2 与 1+3 上都成立**——这条可以抬为普遍结论。
   真正区分 2+2 与 1+3 的不变量不是次数，而是**修正矩阵的阶**：2×2（迹与行列式两个自由度，
   故能挑同序／换序／非对角三种相消配对）对 1×1（一个数，无配对可挑）。

4. **同一组四个层值，四种摆法，四个互不相同的读数**（框架 `t = 0`，幅度皆 1）：
   2+2 纯标量 `−(2+√3)/3`、2+2 混型 `1`、2+2 纯转动 `3`、**1+3 单通道 `−2(1+h) = −5/3 − √3/3`**。
   1+3 的读数与 §203 三种都不撞，且 `−(2+√3)/3` 与 §203 记述逐位一致（差 0，交叉校验通过）。

## 诚实边界

1. 只做 1+3 一种一般分裂。`m+n` 的其余组合（`2+1`、`1+2`、`m,n ≥ 3`）**未推**。
   「一般 `m+n` 已补」这句话不成立，只成立「1+3 已补」。
2. 只取 `D` 为对角、`B` 为行、`C` 为列的**最简形态**。`D` 非对角、`B`/`C` 非秩一的形态**未推**。
3. 本节的 1+3 载体**不是**对 `blk`（`Fin 2 ⊕ Fin 2`）的推广；它是一个新构造 `blk13`
   （`Fin 1 ⊕ Fin 3`）。两者只共享「分块」这一形式，索引类型不同，不能互相代入。
4. 不主张 1+3 是物理载体，不改 `c₁/c₂/c₃`，不新增常数、不新增公设，不含 σ_score 与 `σ = 1/15`。
5. `bᵢ, cᵢ` 只作幅度见证，不主张内生来源（耦合幅度仍是 §26–§27 悬案）。
-/

import MUFPFormalization.CarrierSwapRotationAudit
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.MixedSplitAudit

abbrev M1 := Matrix (Fin 1) (Fin 1) ℝ
abbrev M3 := Matrix (Fin 3) (Fin 3) ℝ
abbrev R13 := Matrix (Fin 1) (Fin 3) ℝ
abbrev C31 := Matrix (Fin 3) (Fin 1) ℝ
abbrev M13 := Matrix (Fin 1 ⊕ Fin 3) (Fin 1 ⊕ Fin 3) ℝ

/-! ## 三个载体部件 -/

/-- 3×3 对角层块。 -/
def diag3 (r s u : ℝ) : M3 := !![r, 0, 0; 0, s, 0; 0, 0, u]

/-- 1×3 行耦合。 -/
def row3 (b1 b2 b3 : ℝ) : R13 := Matrix.of (fun _ j => ![b1, b2, b3] j)

/-- 3×1 列耦合。 -/
def col3 (c1 c2 c3 : ℝ) : C31 := Matrix.of (fun i _ => ![c1, c2, c3] i)

/-- 1+3 分块载体（`Fin 1 ⊕ Fin 3`），与 `blk`（`Fin 2 ⊕ Fin 2`）是**不同的**索引类型。 -/
def blk13 (A : M1) (B : R13) (C : C31) (D : M3) : M13 :=
  fun p q =>
    match p, q with
    | Sum.inl i, Sum.inl j => A i j
    | Sum.inl i, Sum.inr j => B i j
    | Sum.inr i, Sum.inl j => C i j
    | Sum.inr i, Sum.inr j => D i j

/-! ## 分块代数 -/

/-- `blk13` 就是 Mathlib 的 `fromBlocks`（逐块同一定义）。 -/
theorem blk13_eq_fromBlocks (A : M1) (B : R13) (C : C31) (D : M3) :
    blk13 A B C D = Matrix.fromBlocks A B C D := by
  ext p q
  rcases p with i | i <;> rcases q with j | j <;> rfl

/-- 单位阵按 1+3 分块（先把 `t•1` 换成 `diagonal`，避免 `simp` 用 `mul_eq_mul_left_iff` 拆成析取）。 -/
theorem blk13_smul_one (t : ℝ) :
    t • (1 : M13) = blk13 (t • (1 : M1)) 0 0 (t • (1 : M3)) := by
  rw [show t • (1 : M13) = Matrix.diagonal (fun _ => t) from Matrix.smul_one_eq_diagonal t,
    show t • (1 : M1) = Matrix.diagonal (fun _ => t) from Matrix.smul_one_eq_diagonal t,
    show t • (1 : M3) = Matrix.diagonal (fun _ => t) from Matrix.smul_one_eq_diagonal t]
  ext p q
  rcases p with i | i <;> rcases q with j | j <;>
    simp [blk13, Matrix.diagonal_apply]

/-- 分块减法逐块进行。 -/
theorem blk13_sub (A A' : M1) (B B' : R13) (C C' : C31) (D D' : M3) :
    blk13 A B C D - blk13 A' B' C' D' = blk13 (A - A') (B - B') (C - C') (D - D') := by
  ext p q
  rcases p with i | i <;> rcases q with j | j <;>
    simp [blk13, Matrix.sub_apply]

/-- 谱平移的 1+3 形式：`t•1₄ − blk13 A B C D = blk13 (t•1−A) (−B) (−C) (t•1−D)`。 -/
theorem shift_blk13 (t : ℝ) (A : M1) (B : R13) (C : C31) (D : M3) :
    t • (1 : M13) - blk13 A B C D =
      blk13 (t • (1 : M1) - A) (-B) (-C) (t • (1 : M3) - D) := by
  rw [blk13_smul_one, blk13_sub]
  simp

/-- 对角层块的平移：`t•1₃ − diag3 r s u = diag3 (t−r) (t−s) (t−u)`。 -/
theorem shift_diag3 (t r s u : ℝ) :
    t • (1 : M3) - diag3 r s u = diag3 (t - r) (t - s) (t - u) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diag3, Matrix.sub_apply, Matrix.smul_apply]

/-- 1×1 标量块：`(t•1₁ − a•1₁) = (t−a)•1₁`。 -/
theorem shift_one1 (t a : ℝ) : t • (1 : M1) - a • (1 : M1) = (t - a) • (1 : M1) := by
  rw [← sub_smul]

/-- 1×1 标量块的条目。 -/
theorem smul_one1_entry (x : ℝ) : (x • (1 : M1)) 0 0 = x := by
  simp [Matrix.smul_apply]

/-! ## 对角块的两个乘法与可逆性 -/

theorem diag3_mul_diag3 (a b c x y z : ℝ) :
    diag3 a b c * diag3 x y z = diag3 (a * x) (b * y) (c * z) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diag3, Matrix.mul_apply, Fin.sum_univ_three] <;> ring

theorem diag3_one_one : diag3 1 1 1 = (1 : M3) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [diag3]

theorem det_diag3 (r s u : ℝ) : Matrix.det (diag3 r s u) = r * s * u := by
  rw [Matrix.det_fin_three]
  simp [diag3]

/-- ★ **`diag3` 显式可逆**：逆为 `diag3 r⁻¹ s⁻¹ u⁻¹`（三槽皆非零）。 -/
noncomputable def instDiag3Inv (r s u : ℝ) (hr : r ≠ 0) (hs : s ≠ 0) (hu : u ≠ 0) :
    Invertible (diag3 r s u) where
  invOf := diag3 r⁻¹ s⁻¹ u⁻¹
  invOf_mul_self := by
    rw [diag3_mul_diag3, inv_mul_cancel₀ hr, inv_mul_cancel₀ hs, inv_mul_cancel₀ hu]
    exact diag3_one_one
  mul_invOf_self := by
    rw [diag3_mul_diag3, mul_inv_cancel₀ hr, mul_inv_cancel₀ hs, mul_inv_cancel₀ hu]
    exact diag3_one_one

/-- 三方夹心：`(−B)·X·(−C) = B·X·C`（1×3、3×3、3×1）。 -/
theorem neg_sandwich13 (B : R13) (X : M3) (C : C31) : (-B) * X * (-C) = B * X * C := by
  simp

/-! ## 修正矩阵：1×1 ⟹ 只有一个槽 -/

/-- ★★★★ **1+3 的 Schur 修正是标量**：`B·⅟D·C = (b₁c₁x + b₂c₂y + b₃c₃z) • 1₁`。
    只有一个槽，故不存在「按哪个配对相消」——§203 的配对分割在 1+3 上**不存在**。 -/
theorem correction13_shape (b1 b2 b3 c1 c2 c3 x y z : ℝ) :
    row3 b1 b2 b3 * diag3 x y z * col3 c1 c2 c3 =
      (b1 * c1 * x + b2 * c2 * y + b3 * c3 * z) • (1 : M1) := by
  ext i j
  fin_cases i
  fin_cases j
  simp [row3, col3, diag3, Matrix.mul_apply, Fin.sum_univ_three]
  ring

/-- 修正的条目式（供主定理改写用）。 -/
theorem correction13_entry (b1 b2 b3 c1 c2 c3 x y z : ℝ) :
    (row3 b1 b2 b3 * diag3 x y z * col3 c1 c2 c3) 0 0
      = b1 * c1 * x + b2 * c2 * y + b3 * c3 * z := by
  rw [correction13_shape]
  exact smul_one1_entry _

/-! ## 主定理：1+3 载体的一般读写 -/

/-- ★★★★★ **1+3 分裂载体的一般闭式**（`D = diag3 r s u` 可逆；`t ≠ r`、`t ≠ s`、`t ≠ u`）：

    `det (t•1₄ − blk13 (a•1) (row3 b) (col3 c) (diag3 r s u))`
    `= (t−a)(t−r)(t−s)(t−u) − [b₁c₁(t−s)(t−u) + b₂c₂(t−r)(t−u) + b₃c₃(t−r)(t−s)]`。

    这是 §201–§203 三次登记的「一般 `m+n` 未推」的**第一格**（1+3），不是全称。 -/
theorem char13_general (t a r s u b1 b2 b3 c1 c2 c3 : ℝ)
    (hr : t ≠ r) (hs : t ≠ s) (hu : t ≠ u) :
    Matrix.det (t • (1 : M13) - blk13 (a • (1 : M1)) (row3 b1 b2 b3)
        (col3 c1 c2 c3) (diag3 r s u)) =
      (t - a) * (t - r) * (t - s) * (t - u)
        - (b1 * c1 * (t - s) * (t - u) + b2 * c2 * (t - r) * (t - u)
            + b3 * c3 * (t - r) * (t - s)) := by
  have hr' : t - r ≠ 0 := sub_ne_zero.mpr hr
  have hs' : t - s ≠ 0 := sub_ne_zero.mpr hs
  have hu' : t - u ≠ 0 := sub_ne_zero.mpr hu
  rw [shift_blk13]
  rw [shift_one1, shift_diag3]
  rw [blk13_eq_fromBlocks]
  letI := instDiag3Inv (t - r) (t - s) (t - u) hr' hs' hu'
  rw [Matrix.det_fromBlocks₂₂]
  rw [show ⅟(diag3 (t - r) (t - s) (t - u)) =
      diag3 ((t - r)⁻¹) ((t - s)⁻¹) ((t - u)⁻¹) from rfl]
  rw [neg_sandwich13]
  rw [det_diag3]
  rw [show Matrix.det ((t - a) • (1 : M1) -
        row3 b1 b2 b3 * diag3 ((t - r)⁻¹) ((t - s)⁻¹) ((t - u)⁻¹) * col3 c1 c2 c3)
      = (t - a) - (b1 * c1 * (t - r)⁻¹ + b2 * c2 * (t - s)⁻¹ + b3 * c3 * (t - u)⁻¹) from by
    rw [Matrix.det_fin_one, Matrix.sub_apply, smul_one1_entry, correction13_entry]]
  field_simp <;> ring

/-! ## 三条结构事实 -/

/-- ★★★★ **耦合项是 `t` 的二次式**：1+3 载体上 `t⁴` 与 `t³` 系数对耦合全盲。 -/
theorem char13_coupling_term_quadratic (r s u b1 b2 b3 c1 c2 c3 t : ℝ) :
    -(b1 * c1 * (t - s) * (t - u) + b2 * c2 * (t - r) * (t - u)
        + b3 * c3 * (t - r) * (t - s)) =
      -((b1 * c1 + b2 * c2 + b3 * c3) * t ^ 2)
        + (b1 * c1 * (s + u) + b2 * c2 * (r + u) + b3 * c3 * (r + s)) * t
        - (b1 * c1 * s * u + b2 * c2 * r * u + b3 * c3 * r * s) := by
  ring

/-- ★★★ **零耦合时谱退化为四个层值**（1+3 的交叉校验点）。 -/
theorem char13_zero_coupling (t a r s u : ℝ) :
    (t - a) * (t - r) * (t - s) * (t - u)
        - (0 * 0 * (t - s) * (t - u) + 0 * 0 * (t - r) * (t - u)
            + 0 * 0 * (t - r) * (t - s))
      = (t - a) * (t - r) * (t - s) * (t - u) := by
  ring

/-- ★★★ **整体平移只平移谱**（1+3 形式：层值同加 `d` 等价于 `t` 减 `d`）。 -/
theorem char13_translation (t a r s u b1 b2 b3 c1 c2 c3 d : ℝ) :
    (t - a - d) * (t - r - d) * (t - s - d) * (t - u - d)
        - (b1 * c1 * (t - s - d) * (t - u - d)
            + b2 * c2 * (t - r - d) * (t - u - d)
            + b3 * c3 * (t - r - d) * (t - s - d))
      = ((t - d) - a) * ((t - d) - r) * ((t - d) - s) * ((t - d) - u)
        - (b1 * c1 * ((t - d) - s) * ((t - d) - u)
            + b2 * c2 * ((t - d) - r) * ((t - d) - u)
            + b3 * c3 * ((t - d) - r) * ((t - d) - s)) := by
  ring

/-! ## 框架实例：同一组四个层值的 1+3 摆法 -/

/-- ★★★ **框架 1+3 摆法**（`a = 0`、`D = diag3 1 (1+e) 2`，即时间层 `0` + 空间层 `1, 1+e, 2`）：
    `= t(t−1)(t−(1+e))(t−2) − [b₁c₁(t−(1+e))(t−2) + b₂c₂(t−1)(t−2) + b₃c₃(t−1)(t−(1+e))]`。

    与 §202 的 2+2 摆法用的是**同一组四个层值**，只是分块方式不同。 -/
theorem framework13_char (t b1 b2 b3 c1 c2 c3 e : ℝ)
    (h1 : t ≠ 1) (h2 : t ≠ 1 + e) (h3 : t ≠ 2) :
    Matrix.det (t • (1 : M13) -
        blk13 ((0 : ℝ) • (1 : M1)) (row3 b1 b2 b3) (col3 c1 c2 c3)
          (diag3 1 (1 + e) 2)) =
      t * (t - 1) * (t - (1 + e)) * (t - 2)
        - (b1 * c1 * (t - (1 + e)) * (t - 2) + b2 * c2 * (t - 1) * (t - 2)
            + b3 * c3 * (t - 1) * (t - (1 + e))) := by
  rw [char13_general t 0 1 (1 + e) 2 b1 b2 b3 c1 c2 c3 h1 h2 h3]
  ring

/-- ★★★ **框架 `t = 0` 处的 1+3 单通道读数**（`b₁c₁ = 1`，其余通道关断）：`= −2(1+e)`。 -/
theorem framework13_reading (e : ℝ) (h1 : (0 : ℝ) ≠ 1) (h2 : (0 : ℝ) ≠ 1 + e)
    (h3 : (0 : ℝ) ≠ 2) :
    Matrix.det ((0 : ℝ) • (1 : M13) -
        blk13 ((0 : ℝ) • (1 : M1)) (row3 1 0 0) (col3 1 0 0)
          (diag3 1 (1 + e) 2)) = -(2 * (1 + e)) := by
  rw [char13_general 0 0 1 (1 + e) 2 1 0 0 1 0 0 h1 h2 h3]
  ring

end MUFPF.MixedSplitAudit
