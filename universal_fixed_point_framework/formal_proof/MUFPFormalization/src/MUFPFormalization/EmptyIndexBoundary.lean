/-
MUFPF §214 —— 空指标边界：`[Nonempty m]` 是**命题**门槛

问题
----
§213.8 边界第 5 条登记：「`[Nonempty m]`（`coeff_card_sub_one` 的前提）未判」。
§213 已判 `[Nontrivial]` 只是**证明路线**门槛（零环上陈述仍真）。本模块判 `[Nonempty m]`：
它是**命题真假**门槛还是路线门槛？

判定载体：空指标 `Fin 0`。`Matrix (Fin 0) (Fin 0) α` 只有一个元素（空矩阵），
`trace = 0`（空和），`charpoly = 1`（空矩阵行列式 = 1），`card (Fin 0) = 0`，
而 `0 - 1 = 0`（`ℕ` 截断）——于是 `coeff (card − 1) = coeff 0 = 1` 而 `−trace = 0`。

结果
----
1. `matrix_fin_zero_eq_zero`／`trace_fin_zero`／`charpoly_fin_zero`／`coeff_zero_eq_one`：
   空指标上的三件基本事实。
2. ★★★★★ `coeff_card_sub_one_fails_fin_zero`：`coeff (card − 1) = −trace` 在 `Fin 0` 上**假**。
   故 `[Nonempty m]` 是**命题门槛**——去掉它命题本身出错，不只是证不出来。
3. ★★★★ `coeff_card_eq_one_holds_fin_zero`：首项口径（`coeff card = 1`）在空矩阵上**仍真**
   （`card = 0`，`coeff 0 = 1`）——所以 §206 的首项条不需要 `[Nonempty]`。
4. ★★★★★ `top_two_still_holds_fin_zero`：§206 主定理的**成对形式**在 `Fin 0` 上仍真
   （空指标只有一个矩阵，同迹前提自动满足）。
5. ★★★★★ `premise_taxonomy`：三类前提的机检对照——
   `[Nonempty m]` 命题门槛（本模块）／`[Nontrivial α]` 路线门槛（§213）／
   `[IsDomain][Infinite]` 命题门槛（§212 `fourth_cell_exists`）。

机制
----
失败不是「`ℕ` 截断」的技术假象，而是**两条口径在空指标上撞车**：
`card − 1` 想表达「次高次系数位置」，空矩阵上该位置与首项位置（`coeff 0`）重合；
而 `trace` 又是空和 `0`。于是同一条等式被迫同时说「首项系数 = 1」与「= 0」。
非空时 `card − 1 < card` 把两个位置分开，冲突消失——这就是 `[Nonempty m]` 的真实作用。

诚实边界
--------
1. 只做 `Fin 0`（唯一的空指标型，至多与它等势）；`n` 维情形无「空」可言。
2. 只在 `ℚ` 上判失败（需要 `1 ≠ 0`）；一般 `[Nontrivial α]` 上同型，未机检推广。
3. `top_two_still_holds_fin_zero` 的成立机制是「空指标只有一个矩阵」，
   与 §213 的「零环只有一个矩阵」是**同一个机制**（单点型），须分清：
   零环塌缩的是环，空指标塌缩的是指标集。
4. 本模块不涉及 `charpoly` 在空指标上的定义链复核，只取 `simp` 可得的形式。
5. `[Nonempty m]` 在**非空但退化**的指标上（如 `Fin 1`）是否需要，未判——`Fin 1` 上
   `card − 1 = 0`、`coeff 0 = det`、`trace = 单元素`，等式即 `det = −trace`，
   对 `1×1` 矩阵应为真，**未经机检**（登记开口）。
-/

import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.ZeroRingAudit
import MUFPFormalization.LiftBoundaryFourthCell

namespace MUFPF.EmptyIndexBoundary

open Matrix

variable {α : Type*} [CommRing α]

/-! ## 一、空指标上的三件基本事实 -/

/-- 空指标上只有一个矩阵。 -/
theorem matrix_fin_zero_eq_zero (M : Matrix (Fin 0) (Fin 0) α) : M = 0 := by
  ext i
  exact i.elim0

/-- 空矩阵的迹是空和 `0`。 -/
theorem trace_fin_zero (M : Matrix (Fin 0) (Fin 0) α) : M.trace = 0 := by
  simp [Matrix.trace]

/-- 空矩阵的特征多项式是 `1`（空行列式）。 -/
theorem charpoly_fin_zero (M : Matrix (Fin 0) (Fin 0) α) : M.charpoly = 1 := by
  rw [matrix_fin_zero_eq_zero M]
  simp

/-- 空矩阵 `charpoly.coeff 0 = 1`。 -/
theorem coeff_zero_eq_one (M : Matrix (Fin 0) (Fin 0) α) : M.charpoly.coeff 0 = 1 := by
  rw [charpoly_fin_zero M]
  simp

/-- `card (Fin 0) − 1 = 0`（`ℕ` 截断）。 -/
theorem card_sub_one_fin_zero : Fintype.card (Fin 0) - 1 = 0 := by
  simp

/-! ## 二、`[Nonempty m]` 是命题门槛 -/

/-- ★★★★★ `coeff (card − 1) = −trace` 在空指标上**假**：
    `coeff 0 = 1` 而 `−trace = 0`。故 `[Nonempty m]` 是命题真假的门槛。 -/
theorem coeff_card_sub_one_fails_fin_zero :
    ¬ (∀ M : Matrix (Fin 0) (Fin 0) ℚ,
        M.charpoly.coeff (Fintype.card (Fin 0) - 1) = -M.trace) := by
  intro h
  have h0 := h 0
  rw [card_sub_one_fin_zero, coeff_zero_eq_one, trace_fin_zero] at h0
  norm_num at h0

/-- ★★★★ 首项口径 `coeff card = 1` 在空矩阵上仍真（`card = 0`）。 -/
theorem coeff_card_eq_one_holds_fin_zero :
    ∀ M : Matrix (Fin 0) (Fin 0) ℚ, M.charpoly.coeff (Fintype.card (Fin 0)) = 1 := by
  intro M
  rw [show Fintype.card (Fin 0) = 0 from rfl]
  exact coeff_zero_eq_one M

/-- ★★★★★ §206 主定理的**成对形式**在空指标上仍真：
    空指标只有一个矩阵，同迹前提自动满足。 -/
theorem top_two_still_holds_fin_zero (M M' : Matrix (Fin 0) (Fin 0) ℚ)
    (_h : M.trace = M'.trace) :
    M.charpoly.coeff (Fintype.card (Fin 0)) = M'.charpoly.coeff (Fintype.card (Fin 0)) ∧
      M.charpoly.coeff (Fintype.card (Fin 0) - 1) =
        M'.charpoly.coeff (Fintype.card (Fin 0) - 1) := by
  rw [matrix_fin_zero_eq_zero M, matrix_fin_zero_eq_zero M']
  exact ⟨rfl, rfl⟩

/-! ## 三、前提分类的机检汇总 -/

/-- ★★★★★ **三类前提不同级**（机检）：
    ① `[Nonempty m]` 是**命题门槛**（空指标上 `coeff_card_sub_one` 假）；
    ② `[Nontrivial α]` 是**路线门槛**（零环上陈述真，§213）；
    ③ `[IsDomain] [Infinite]` 是**命题门槛**（§212 给出无限非整环反例）。 -/
theorem premise_taxonomy :
    (¬ (∀ M : Matrix (Fin 0) (Fin 0) ℚ,
        M.charpoly.coeff (Fintype.card (Fin 0) - 1) = -M.trace))
      ∧ (∀ M : Matrix (Fin 2) (Fin 2) (ZMod 1), M.charpoly.coeff 2 = 1)
      ∧ (∃ (K : Type) (_ : CommRing K) (_ : Infinite K), ¬ IsDomain K ∧
          ¬ (∀ P : Polynomial K,
              (∀ t : K, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0)) :=
  ⟨coeff_card_sub_one_fails_fin_zero,
    MUFPF.ZeroRingAudit.coeff_card_eq_one_zero_ring,
    MUFPF.LiftBoundaryFourthCell.fourth_cell_exists⟩

end MUFPF.EmptyIndexBoundary
