/-
  §63 混型耦合的规范群与完备不变量（第 114 批）

## 问题

§61 证明混型特征式 `t(t−1)(t−2)(t−(1+h)) + (bc)²` 的前三个初等对称函数与 `bc` 无关、`e₄ = (bc)²` 对符号盲。
但那只是「某些读数盲」。本批问的是更强的两件事：

1. `(b, c)` 的单因子分解本身有多少自由度？即：保持特征式不变的最小重标定群是什么？
2. `(bc)²` 是否**完备**——特征式相等是否**当且仅当** `(bc)²` 相等？

## 结果（6 条定理，零 sorry）

1. `mixed_prod_sq_invariant`：`λ ≠ 0` ⟹ `((λb)·(c/λ))² = (bc)²`。
2. `mixed_scale_gauge`：`λ ≠ 0` ⟹ `mixedChar t b c = mixedChar t (λb) (c/λ)`（缩放规范）。
3. `mixed_sign_gauge`：`mixedChar t b c = mixedChar t (−b) (−c)`（符号规范）。
4. `mixed_gauge_two_step`：缩放与符号可叠加，两次变换后特征式不变。
5. `mixed_complete_invariant`：`mixedChar t b c = mixedChar t b' c' ↔ (bc)² = (b'c')²`（完备性）。
6. `mixed_gauge_verdict`：2 ∧ 3 ∧ 5。

## 诚实边界

1. 「规范群 = ℝ^× × {±1}」只说这两个变换保持特征式；不主张除此之外没有别的（未做全称化）。
2. 完备性只对特征式（谱）成立；对矩阵本身不成立（§56 的 `revBlk` 已给出同谱不同矩阵）。
3. 不涉及 `bc ≠ 0` 时根的可解性（§54.7-2 等仍未攻）。
4. 在 `ℝ` 上陈述。
-/

import MUFPFormalization.MixedSymmetryAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.MixedCouplingGaugeAudit

open MUFPF.MixedSymmetryAudit (mixedChar)

/-- ★ **乘积平方的缩放不变**：`λ ≠ 0` ⟹ `((λb)·(c/λ))² = (bc)²`。 -/
theorem mixed_prod_sq_invariant (b c lam : ℝ) (h : lam ≠ 0) :
    ((lam * b) * (c / lam)) ^ 2 = (b * c) ^ 2 := by
  have h1 : (lam * b) * (c / lam) = b * c := by
    field_simp
  rw [h1]

/-- ★ **缩放规范**：`(b, c) ↦ (λb, c/λ)` 保持混型特征式。 -/
theorem mixed_scale_gauge (t b c lam : ℝ) (h : lam ≠ 0) :
    mixedChar t b c = mixedChar t (lam * b) (c / lam) := by
  unfold mixedChar
  rw [mixed_prod_sq_invariant b c lam h]

/-- ★ **符号规范**：`(b, c) ↦ (−b, −c)` 保持混型特征式。 -/
theorem mixed_sign_gauge (t b c : ℝ) :
    mixedChar t b c = mixedChar t (-b) (-c) := by
  unfold mixedChar
  ring

/-- ★ **两步规范可叠加**：先缩放再翻符号，特征式仍不变。 -/
theorem mixed_gauge_two_step (t b c lam : ℝ) (h : lam ≠ 0) :
    mixedChar t b c = mixedChar t (-(lam * b)) (-(c / lam)) := by
  rw [mixed_scale_gauge t b c lam h, mixed_sign_gauge]

/-- ★★ **完备不变量**：混型特征式相等 ⟺ `(bc)²` 相等。 -/
theorem mixed_complete_invariant (t b c b' c' : ℝ) :
    mixedChar t b c = mixedChar t b' c' ↔ (b * c) ^ 2 = (b' * c') ^ 2 := by
  constructor
  · intro heq
    have hsub := MUFPF.MixedSymmetryAudit.mixed_coupling_only_constant t b c b' c'
    rw [heq, sub_self] at hsub
    exact sub_eq_zero.mp hsub.symm
  · intro heq
    simp only [mixedChar]
    rw [heq]

/-- ★★ **混型耦合规范判决**：特征式对 `(b, c)` 的全部依赖就是 `(bc)²`；
    `(b, c)` 的单因子分解有缩放 × 符号两重规范自由。 -/
theorem mixed_gauge_verdict (t b c lam : ℝ) (h : lam ≠ 0) :
    (mixedChar t b c = mixedChar t (lam * b) (c / lam)) ∧
      (mixedChar t b c = mixedChar t (-b) (-c)) ∧
      (mixedChar t b c = mixedChar t (lam * b) (c / lam) ↔
        (b * c) ^ 2 = ((lam * b) * (c / lam)) ^ 2) := by
  refine ⟨mixed_scale_gauge t b c lam h, mixed_sign_gauge t b c, ?_⟩
  exact mixed_complete_invariant t b c (lam * b) (c / lam)

end MUFPF.MixedCouplingGaugeAudit
