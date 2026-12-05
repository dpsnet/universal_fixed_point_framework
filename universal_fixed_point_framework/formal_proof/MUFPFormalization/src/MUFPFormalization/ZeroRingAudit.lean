/-
MUFPF §213 —— 零环边界：`[Nontrivial]` 到底用在哪儿

问题
----
§206 边界第 2 条登记：「`top_two_coeff_trace_determined` 需要 `[Nontrivial α]`
（首一性用 `charpoly_natDegree_eq_dim`）；零环上 `natDegree` 退化，未经检查」。
本模块把这条判掉：零环（`ZMod 1`）上，**陈述**哪些还成立、**证明路线**断在哪一步。

结果
----
1. ★★★★ `charpoly_eq_zero`：零环上任何矩阵的特征多项式都是 `0`——
   一切系数、迹、行列式同时塌缩。
2. ★★★★ `natDegree_charpoly_eq_zero`：其 `natDegree = 0`，而 `card (Fin 2) = 2`。
3. ★★★★★ `natDegree_dim_eq_fails_zero_ring`：`charpoly.natDegree = card` 在零环上**假**。
   即 `[Nontrivial]` 对 §206 的**证明路线**（首一 ⟹ `natDegree = card` ⟹ 首项系数 `1`）
   是必要的：`coeff_card_eq_one` 不能零环化。
4. ★★★★ `monic_charpoly_eq_zero`：零环上 `Monic 0` 成立（`leadingCoeff 0 = 0 = 1`），
   `Monic` 这个谓词本身在零环上塌缩，故「首一」不能单独用来排除退化。
5. ★★★★ `coeff_card_eq_one_zero_ring`：`charpoly.coeff 2 = 1` 仍**真**——但只因 `1 = 0`；
   这条等式在零环上不表达「首项系数为 1」。
6. ★★★★★ `top_two_coeff_trace_determined_zero_ring`：§206 主定理的**陈述**在零环上仍真
   （同迹 ⟹ 前两阶系数相等），且证明不需要 `[Nontrivial]`——**陈述比路线稳**。
7. ★★★★★ `nontrivial_needed_only_for_route`：三者并列——陈述全真、`natDegree` 断层成立。
   结论：`[Nontrivial]` 与 §211／§212 的两条前提不同，它**不是**命题真假的门槛，
   而是「用 `natDegree` 说话」这条技术路线的门槛。

诚实边界
--------
1. 本模块只审 `ZMod 1` 这一个零环模型（零环在同构意义下唯一），不枚举其他退化环
   （如 `ZMod 4`、`ℤ/6`：非零环但含零因子）。
2. 只做 `Fin 2`（两个结论都在 2×2 上）；`n` 维零环结论显然同型，但未机检推广。
3. `charpoly_eq_zero` 用 `Subsingleton (Polynomial (ZMod 1))` 直接得到，
   **不**复核 `charpoly` 的定义链（`det (X • 1 − M)` 在零环上的展开）。
4. 本模块不涉及 §205–§212 的其他边界，也不涉及 `√3` 清偿。
5. 「陈述比路线稳」只对 §206 这三条成立；不主张 §207 及以后诸定理都有同样现象。
-/

import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic

namespace MUFPF.ZeroRingAudit

open Matrix

/-! ## 一、零环上的塌缩 -/

/-- 零环里 `1 = 0`。 -/
theorem one_eq_zero : (1 : ZMod 1) = 0 := Subsingleton.elim _ _

/-- ★★★★ 零环上任何 `2×2` 矩阵的特征多项式都是零：`Polynomial (ZMod 1)` 是单点集。 -/
theorem charpoly_eq_zero (M : Matrix (Fin 2) (Fin 2) (ZMod 1)) : M.charpoly = 0 :=
  Subsingleton.elim _ _

/-- ★★★★ 零环上 `charpoly` 的 `natDegree` 退化为 `0`。 -/
theorem natDegree_charpoly_eq_zero (M : Matrix (Fin 2) (Fin 2) (ZMod 1)) :
    M.charpoly.natDegree = 0 := by
  rw [charpoly_eq_zero M]
  simp

/-- `card (Fin 2) = 2`。 -/
theorem card_fin_two : Fintype.card (Fin 2) = 2 := by
  simp

/-- ★★★★★ **证明路线断裂**：`charpoly.natDegree = card` 在零环上为假。
    `coeff_card_eq_one` 的证明（`charpoly_natDegree_eq_dim` ＋ `charpoly_monic`）
    无法零环化，`[Nontrivial]` 对该路线是必要的。 -/
theorem natDegree_dim_eq_fails_zero_ring :
    ¬ (∀ M : Matrix (Fin 2) (Fin 2) (ZMod 1), M.charpoly.natDegree = Fintype.card (Fin 2)) := by
  intro h
  have h0 := h 0
  rw [natDegree_charpoly_eq_zero 0, card_fin_two] at h0
  exact absurd h0 (by norm_num)

/-- ★★★★ 零环上 `Monic 0` 成立：`leadingCoeff 0 = 0` 而 `0 = 1`。
    「首一」这个谓词本身在零环上塌缩，不能单独用来排除退化。 -/
theorem monic_charpoly_eq_zero : Polynomial.Monic (0 : Polynomial (ZMod 1)) := by
  show (0 : Polynomial (ZMod 1)).leadingCoeff = 1
  rw [Polynomial.leadingCoeff_zero]
  exact Subsingleton.elim _ _

/-- ★★★★ 零环上迹恒为零。 -/
theorem trace_eq_zero (M : Matrix (Fin 2) (Fin 2) (ZMod 1)) : M.trace = 0 :=
  Subsingleton.elim _ _

/-! ## 二、§206 三条在零环上的命运 -/

/-- ★★★★ `coeff 2 = 1` 仍**真**——但只因 `1 = 0`；它不表达「首项系数为 1」。 -/
theorem coeff_card_eq_one_zero_ring (M : Matrix (Fin 2) (Fin 2) (ZMod 1)) :
    M.charpoly.coeff 2 = 1 := by
  rw [charpoly_eq_zero M]
  exact Subsingleton.elim _ _

/-- ★★★★★ §206 主定理的**陈述**在零环上仍真，且证明不需要 `[Nontrivial]`。 -/
theorem top_two_coeff_trace_determined_zero_ring (M M' : Matrix (Fin 2) (Fin 2) (ZMod 1))
    (_h : M.trace = M'.trace) :
    M.charpoly.coeff 2 = M'.charpoly.coeff 2 ∧
      M.charpoly.coeff 1 = M'.charpoly.coeff 1 := by
  rw [charpoly_eq_zero M, charpoly_eq_zero M']
  exact ⟨rfl, rfl⟩

/-- ★★★★★ **`[Nontrivial]` 只是路线的门槛，不是陈述的门槛**：
    前两阶系数相等与首项系数 `= 1` 在零环上全真，而 `natDegree = card` 为假。 -/
theorem nontrivial_needed_only_for_route :
    (∀ M : Matrix (Fin 2) (Fin 2) (ZMod 1), M.charpoly.coeff 2 = 1)
      ∧ (∀ M M' : Matrix (Fin 2) (Fin 2) (ZMod 1), M.trace = M'.trace →
            M.charpoly.coeff 2 = M'.charpoly.coeff 2 ∧
              M.charpoly.coeff 1 = M'.charpoly.coeff 1)
      ∧ ¬ (∀ M : Matrix (Fin 2) (Fin 2) (ZMod 1),
            M.charpoly.natDegree = Fintype.card (Fin 2)) :=
  ⟨coeff_card_eq_one_zero_ring, fun M M' h => top_two_coeff_trace_determined_zero_ring M M' h,
    natDegree_dim_eq_fails_zero_ring⟩

/-- ★★★★ 对照：非零环（`ℚ`）上 `natDegree = card` 成立——断层确实由退化引起，
    不是 `Fin 2` 或 `card` 的技术假象。 -/
theorem natDegree_dim_eq_rat (M : Matrix (Fin 2) (Fin 2) ℚ) :
    M.charpoly.natDegree = Fintype.card (Fin 2) := by
  rw [Matrix.charpoly_natDegree_eq_dim]

end MUFPF.ZeroRingAudit
