/-
MUFPF §205 —— 一般 `m+n` 分块的谱位移律与耦合通道定理

问题。§201.6-1／§202.6-1／§203.6-1 三次登记的同一句「一般 `m+n`（`m ≠ n`）分块未推」，
§204 只补了 1+3 一格。本模块不再逐格补，而是一次性给出**任意 `m`、`n`** 的谱位移律，
并据此把「耦合能做什么」定位成一个 `m × m` 矩阵的作用。

结果。
1. `det_shift_blocks`（★★★★★，任意 `m`、`n`）：
   `det (t • 1 - fromBlocks A B C D) = det (t • 1 - D) * det ((t • 1 - A) - B * ⅟(t • 1 - D) * C)`。
   任意分块的谱问题**全部**化归到「`m × m` 修正矩阵 `K = B * ⅟(t • 1 - D) * C` 加在对角块上」。
2. `det_shift_blocks_uncoupled`（★★★）：`B = C = 0` 时退化为 `det (t • 1 - D) * det (t • 1 - A)`，
   即耦合的贡献**只**在 `K ≠ 0` 这一项里。
3. `char_one_affine`（★★★★）：`m = 1` 时第二因子只剩一个条目，谱位移是**单标量加性**
   `det (t • 1 - D) * (t - a - κ)`，没有交叉项，故「配对」在此无对象（与 §204 `correction13_shape` 互证）。
4. `det_two_diag_cross`（★★★★）：`m = 2` 且第二因子非对角为零时出现**唯一**交叉项 `K 0 1 * K 1 0`。
   这就是 §203 三分表能成立、1+3 不能成立的机制差别。
5. `no_bijection_of_card_lt`（★★★）：槽数 `m` 少于层值数 `n` 时不存在层值到槽的单射分配——
   「一对一配对」在 `m < n` 上**结构性不存在**（1+3 正是此例，`n = 3 > m = 1`）。
6. `cross_entries_one`／`cross_entries_two`（★★★）：`m` 槽非对角（有向）条目数 `= m² - m`，
   `m = 1` 为 0，`m = 2` 为 2（即 1 个无序交叉对）。

数值复核（`s235_num.py`，42 项全过；**非机检**，不构成定理）。
1. 一般律在 1+1、1+2、1+3、2+1、2+2、2+3、3+1、3+3、2+4、4+2 十种分裂上符号残差精确 0。
2. 耦合项全次数上界 `m + n - 2`：九种分裂实测均满足；等价说法是 `t^(m+n)` 与 `t^(m+n-1)`
   两个系数对耦合全盲（后者恒 `= -tr M`）。
3. **曾被拟为「次数恰为 `m+n-2j`」的加强版，已被实测证伪**：`1+2` 实测次数 `[1, 0]`、
   `2+3` 实测 `[3, 2, 1, 0]`、`2+4`／`3+3` 实测 `[4, 3, 2, 1, 0]`——真实结论只是上界，
   非 `\{m+n-2, m+n-4, …\}` 的精确集合。原因：`K` 各条目带 `1/(t-d_k)` 分母，
   在低阶项里会与 `det (t • 1 - D)` 的因子对消，把次数压到上界以下。
4. 单通道谱（`B`、`C` 只连一对槽）闭式：1+3（`A = 0`、`D = diag 1 (1+h) 2`）得
   `(t-(1+h))(t-2)(t²-t-1)`——**被触及对给黄金比根 `(1±√5)/2`，未触及的两个层值原封不动留在谱里**；
   2+3 得 `(t-1)(t-2)(t-3)(t²-(1+h)t-1)`。故「层值是否成为特征根」不是耦合能改变的判据。
5. 四载体读数在 `t = 0` 复现 §203：`-(2+√3)/3 ≈ -1.2440`、`1`、`3`、`-2(1+h) = -5/3-√3/3 ≈ -2.2440`，
   两两互异。注意此表**依赖载体摆法**：把 2+2 的 `A`、`D` 换成另一种配对会得 `-1` 与 `3+√3/6` 一类别的值，
   故读数必须与确切摆法一起引用。

诚实边界。
1. 本模块**不实例化**任何具体 `D`（不重做 §204 的 `diag3`／`instDiag3Inv`），故没有给出 2+3、3+3
   的展开闭式；只给出它们必满足的定律。展开式只在 `s235_num.py` 里以符号计算核对。
2. `⅟(t • 1 - D)` 只作 `[Invertible …]` 假设、不构造；`t` 落在 `t • 1 - D` 奇异处时定律不适用。
3. `char_one_affine`／`det_two_diag_cross` 是关于**第二因子**的条目结构定理，不是关于 `blk` 的谱定理；
   把它们与具体分块拼接需另做实例化（本模块未做）。
4. 不主张 `m`、`n` 的任何物理对应；1+3 与 `timeLayerDim = 1` 只是相容（§204.6-4 已登记）。
5. 耦合幅度 `B`、`C` 仍无内生来源；本模块新增 0 个常数、0 条公设，不含 σ_score 与 `σ = 1/15`。
6. 上述「耦合次数上界」「系数盲」「单通道闭式」**全部只是数值核对**，本模块内没有对应定理；
   不得在正文或状态文件里当作已机检结论引用。
-/
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.Tactic

set_option linter.unusedSectionVars false

namespace MUFPF.GeneralSplitAudit

variable {α : Type*} [Field α]

section Blocks

variable {m n : Type*} [Fintype m] [DecidableEq m] [Fintype n] [DecidableEq n]

/-- `t • 1` 在 `m ⊕ n` 索引上的分块形态：两个对角块、两个零块。 -/
theorem smul_one_blocks (t : α) :
    t • (1 : Matrix (m ⊕ n) (m ⊕ n) α)
      = Matrix.fromBlocks (t • (1 : Matrix m m α)) (0 : Matrix m n α)
          (0 : Matrix n m α) (t • (1 : Matrix n n α)) := by
  rw [← Matrix.fromBlocks_one (l := m) (m := n), Matrix.fromBlocks_smul]
  simp

/-- 分块相减 = 逐块相减。 -/
theorem fromBlocks_sub (A₁ : Matrix m m α) (B₁ : Matrix m n α) (C₁ : Matrix n m α)
    (D₁ : Matrix n n α) (A₂ : Matrix m m α) (B₂ : Matrix m n α) (C₂ : Matrix n m α)
    (D₂ : Matrix n n α) :
    Matrix.fromBlocks A₁ B₁ C₁ D₁ - Matrix.fromBlocks A₂ B₂ C₂ D₂
      = Matrix.fromBlocks (A₁ - A₂) (B₁ - B₂) (C₁ - C₂) (D₁ - D₂) := by
  ext i j
  rcases i with i | i <;> rcases j with j | j <;>
    simp [Matrix.fromBlocks_apply₁₁, Matrix.fromBlocks_apply₁₂, Matrix.fromBlocks_apply₂₁,
      Matrix.fromBlocks_apply₂₂, Matrix.sub_apply]

/-- `t • 1 - 分块矩阵` 的分块形态（非对角块带负号）。 -/
theorem shift_blocks (t : α) (A : Matrix m m α) (B : Matrix m n α) (C : Matrix n m α)
    (D : Matrix n n α) :
    t • (1 : Matrix (m ⊕ n) (m ⊕ n) α) - Matrix.fromBlocks A B C D
      = Matrix.fromBlocks (t • (1 : Matrix m m α) - A) (-B) (-C)
          (t • (1 : Matrix n n α) - D) := by
  rw [smul_one_blocks, fromBlocks_sub]
  simp

/-- 负号夹在中间：`(-B) * X * (-C) = B * X * C`。 -/
theorem neg_mul_mid_neg (X : Matrix n n α) (B : Matrix m n α) (C : Matrix n m α) :
    (-B) * X * (-C) = B * X * C := by
  simp [Matrix.neg_mul, Matrix.mul_neg]

/-- ★★★★★ 一般 `m+n` 分块的谱位移律：分块的谱问题全部化归到一个 `m × m` 修正矩阵。 -/
theorem det_shift_blocks (t : α) (A : Matrix m m α) (B : Matrix m n α) (C : Matrix n m α)
    (D : Matrix n n α) [Invertible (t • (1 : Matrix n n α) - D)] :
    (t • (1 : Matrix (m ⊕ n) (m ⊕ n) α) - Matrix.fromBlocks A B C D).det
      = (t • (1 : Matrix n n α) - D).det *
          ((t • (1 : Matrix m m α) - A) - B * ⅟(t • (1 : Matrix n n α) - D) * C).det := by
  rw [shift_blocks, Matrix.det_fromBlocks₂₂]
  congr 1
  rw [neg_mul_mid_neg]

/-- ★★★ 零耦合基线：`B = C = 0` 时 char 是两对角块 char 之积。 -/
theorem det_shift_blocks_uncoupled (t : α) (A : Matrix m m α) (D : Matrix n n α)
    [Invertible (t • (1 : Matrix n n α) - D)] :
    (t • (1 : Matrix (m ⊕ n) (m ⊕ n) α)
        - Matrix.fromBlocks A (0 : Matrix m n α) (0 : Matrix n m α) D).det
      = (t • (1 : Matrix n n α) - D).det * (t • (1 : Matrix m m α) - A).det := by
  rw [det_shift_blocks]
  simp

end Blocks

section OneSlot

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- `1 × 1` 的 `t • 1` 条目就是 `t`。 -/
theorem smul_one_fin_one_entry (t : α) : (t • (1 : Matrix (Fin 1) (Fin 1) α)) 0 0 = t := by
  rw [Matrix.smul_one_eq_diagonal]
  simp [Matrix.diagonal]

/-- `1 × 1` 差矩阵的行列式 = 唯一条目之差。 -/
theorem det_one_scalar (S K : Matrix (Fin 1) (Fin 1) α) :
    (S - K).det = S 0 0 - K 0 0 := by
  rw [Matrix.det_fin_one, Matrix.sub_apply]

/-- ★★★★ `m = 1`：谱位移是**单标量加性** `t - a - κ`，无交叉项。「配对」在此无对象。 -/
theorem char_one_affine (t a : α) (B : Matrix (Fin 1) n α) (C : Matrix n (Fin 1) α)
    (D : Matrix n n α) [Invertible (t • (1 : Matrix n n α) - D)] :
    (t • (1 : Matrix (Fin 1 ⊕ n) (Fin 1 ⊕ n) α)
        - Matrix.fromBlocks (a • (1 : Matrix (Fin 1) (Fin 1) α)) B C D).det
      = (t • (1 : Matrix n n α) - D).det *
          (t - a - (B * ⅟(t • (1 : Matrix n n α) - D) * C) 0 0) := by
  rw [det_shift_blocks]
  congr 1
  rw [det_one_scalar, Matrix.sub_apply, smul_one_fin_one_entry, smul_one_fin_one_entry]

end OneSlot

section TwoSlot

/-- ★★★★ `m = 2` 且第二因子非对角为零：出现**唯一**交叉项 `K 0 1 * K 1 0`。 -/
theorem det_two_diag_cross (S K : Matrix (Fin 2) (Fin 2) α) (h01 : S 0 1 = 0)
    (h10 : S 1 0 = 0) :
    (S - K).det = (S 0 0 - K 0 0) * (S 1 1 - K 1 1) - K 0 1 * K 1 0 := by
  rw [Matrix.det_fin_two]
  simp [Matrix.sub_apply, h01, h10]

end TwoSlot

section Counts

variable {m n : Type*} [Fintype m] [Fintype n]

/-- ★★★ 槽数少于层值数时，层值到槽的一对一分配不存在（1+3 即此例）。 -/
theorem no_bijection_of_card_lt (h : Fintype.card m < Fintype.card n) :
    ¬ ∃ f : n → m, Function.Injective f := by
  rintro ⟨f, hf⟩
  exact absurd (Fintype.card_le_of_injective f hf) (not_le.mpr h)

/-- ★★★ `m = 1` 槽：非对角（有向）条目数 0。 -/
theorem cross_entries_one : Fintype.card (Fin 1 × Fin 1) - Fintype.card (Fin 1) = 0 := by
  decide

/-- ★★★ `m = 2` 槽：非对角（有向）条目数 2，即 1 个无序交叉对。 -/
theorem cross_entries_two : Fintype.card (Fin 2 × Fin 2) - Fintype.card (Fin 2) = 2 := by
  decide

end Counts

end MUFPF.GeneralSplitAudit
