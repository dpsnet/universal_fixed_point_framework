/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §154 核的基数与正规性；核即子群层交

## 内容

1. ★★★★ `kernel_eq_iInf`：`kernel K = ⨅ p, stab p`（子群层 `iInf`，§153 的集合层等式升格）。
2. ★★★★ `kernel_normal`：核在 `Kˣ × ℤˣ` 中正规（交换群下每个子群正规）。
3. ★★★★ `kernel_ncard_odd`／`kernel_ncard_char_two`：核基数 1（奇特征）／2（特征 2）。
4. ★★★★ `kernel_ncard`：`ncard (kernel K) = if (−1:K) = 1 then 2 else 1`。
5. ★★★★ `kernel_ncard_eq_one_iff`：核基数为 1 ⟺ 作用忠实。
6. `kernel_card_verdict`：判决合取。

## 判决

核的基数只有两个取值，且由 `(−1:K) = 1` 完全决定：奇特征 1（核平凡、作用忠实），
特征 2 为 2（核 = `{1,(1,−1)}`）。于是「作用是否忠实」等价于「核基数是否等于 1」，
是一条基数判据，不再是逐点检查。

## 诚实边界

1. 基数走 `Set.ncard`（集合层），未在 `Subgroup` 上装 `Fintype` 实例；`Set.ncard` 与 `Nat.card`
   在有限型上同值，但本条不声称 `Nat.card (kernel K) = …`。
2. `kernel_normal` 依赖 `Kˣ × ℤˣ` 交换；非交换情形的正规性未讨论。
3. 四类截面仍未拼成 `Fintype` 分解（§153 边界 3 继续挂账）。
-/

import MUFPFormalization.KernelInterStab
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.KernelCardNormal

universe u

open MUFPF.OrbitAction MUFPF.OrbitStabilizer MUFPF.KernelInterStab

variable {K : Type u} [Field K]

/-! ## 子群层的交等式 -/

/-- ★★★★ 核 = 全体稳定子在子群层的 `iInf`。 -/
theorem kernel_eq_iInf :
    kernel K = ⨅ p : K × K, MulAction.stabilizer (Kˣ × ℤˣ) p := by
  ext g
  show g ∈ kernel K ↔ g ∈ ⨅ p : K × K, MulAction.stabilizer (Kˣ × ℤˣ) p
  rw [Subgroup.mem_iInf, mem_kernel_iff]
  exact ⟨fun h p => MulAction.mem_stabilizer_iff.mpr (h p),
    fun h p => MulAction.mem_stabilizer_iff.mp (h p)⟩

/-- ★★★★ 核在 `Kˣ × ℤˣ` 中正规。 -/
theorem kernel_normal : (kernel K).Normal :=
  Subgroup.normal_of_isMulCommutative (kernel K)

/-! ## 核的基数 -/

/-- ★★★★ 奇特征下核的基数为 1（核平凡）。 -/
theorem kernel_ncard_odd (h : (-1 : K) ≠ 1) :
    (kernel K : Set (Kˣ × ℤˣ)).ncard = 1 := by
  have hbot : kernel K = ⊥ := kernel_eq_bot_iff.mpr h
  rw [hbot, Subgroup.coe_bot]
  exact Set.ncard_singleton 1

/-- ★★★★ 特征 2 下核的基数为 2（核 = `{1,(1,−1)}`）。 -/
theorem kernel_ncard_char_two (h : (-1 : K) = 1) :
    (kernel K : Set (Kˣ × ℤˣ)).ncard = 2 := by
  rw [kernel_set_char_two h]
  exact Set.ncard_pair (Ne.symm MUFPF.ActionKernel.one_neg_ne_one)

variable [DecidableEq K]

/-- ★★★★ 核的基数完全由 `(−1:K) = 1` 决定。 -/
theorem kernel_ncard :
    (kernel K : Set (Kˣ × ℤˣ)).ncard = if (-1 : K) = 1 then 2 else 1 := by
  split_ifs with h
  · exact kernel_ncard_char_two h
  · exact kernel_ncard_odd h

/-- ★★★★ 核基数为 1 ⟺ 作用忠实。 -/
theorem kernel_ncard_eq_one_iff :
    (kernel K : Set (Kˣ × ℤˣ)).ncard = 1 ↔ (-1 : K) ≠ 1 := by
  constructor
  · intro h1
    by_contra hc
    have h2 : (kernel K : Set (Kˣ × ℤˣ)).ncard = 2 := kernel_ncard_char_two hc
    rw [h1] at h2
    omega
  · intro hne
    exact kernel_ncard_odd hne

/-- 判决合取：子群层交 ∧ 正规 ∧ 基数公式 ∧ 基数 1 ⟺ 忠实。 -/
theorem kernel_card_verdict :
    (kernel K = ⨅ p : K × K, MulAction.stabilizer (Kˣ × ℤˣ) p) ∧
      (kernel K).Normal ∧
      ((kernel K : Set (Kˣ × ℤˣ)).ncard = if (-1 : K) = 1 then 2 else 1) ∧
      ((kernel K : Set (Kˣ × ℤˣ)).ncard = 1 ↔ (-1 : K) ≠ 1) :=
  ⟨kernel_eq_iInf, kernel_normal, kernel_ncard, kernel_ncard_eq_one_iff⟩

end MUFPF.KernelCardNormal
