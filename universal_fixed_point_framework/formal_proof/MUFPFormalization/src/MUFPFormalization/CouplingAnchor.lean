/-
MUFPF / CouplingAnchor
======================

§257：B1 与 B2 归并 —— 两条本体缺口收敛到同一个参数 `N_active = 3`。

背景（扫理论所得，全部为既有资产，非本模块新造）：

1. `√3 = √(k_max − 静默) = √N_active`（`notes/generative_chain_map.md` L2016，登记号 104az-143，
   已判「已关闭」）。故 B1（`√3` 的内生来源）真正未闭合的不是 `√3` 本身，而是 `N_active = 3`
   的范畴层推导（同文件 L2024 明写「未形式化」）。
2. `12` 的身份候选 A = 不动点 × 活跃 = `4 × 3`（`notes/04_lorentz_gravity/递归模同构_立项_时间模流生成链.md`
   L8879，四候选并列，与主项 30 同构含活跃）。但该候选从未与 §209／§210 的 `tr(BC) = 12` 通路接上。
3. `4 = 1 + 3 = 时间维 + 空间维 = 不动点 = catOrder`（`closure_sum_13`，已机检）。
4. `8 = 3 + 5`、`15 = 3 × 5`（`notes/00_foundations/S3简并度语义_立项.md` L34 的韦达方程 `x²−8x+15=0`）。

合流后得到两条**单参数**读数（`n := N_active`）：

  `σ⁻¹ = n · (k_max − n)`，`k_max = 8`，`n = 3` ⟹ `15`；
  `tr(BC) = n · (1 + n)`，`n = 3` ⟹ `12`。

本模块只机检这条归并的**算术骨架**，分三层：

* `coupling_unique`：`n (1+n) = 12 → n = 3`（自然数上**唯一解**，不需外加约束）；
* `sigma_pair`：`n (8−n) = 15 → n = 3 ∨ n = 5`（和积对称，故方向须另定——这正是
  「谁是活跃、谁是静默」不能由韦达方程本身给出，与 §255 的韦达链同一性质）；
* 矩阵侧：2×2 全 1 阵 `tr(J²) = 4 = n²`（`n = 2`），故 `tr(3J · J) = 3 · 4 = 12`
  ＝ `N_active × 块阶²`，而块阶² 在 2+2 分块上恰等于 `4 = 1 + 3`，形成**双身份重合**
  （纯代数 `n²` 与已机检时空维 `1+3` 在 `n = 2` 处同值）。

**本模块不给**（诚实边界）：
1. `N_active = 3` 的范畴层推导——那是 B1／B2 的**共同**剩余缺口，本模块只把它显式化；
2. 「为什么耦合块用 `1+n` 而 σ 用 `k_max−n`」——两者是两个不同的单因子选择，
   本模块只证它们读同一个 `n`，不证选择本身；
3. 12 与 15 的**同一性**（`σ⁻¹` 的 15 与分支计数的 15 是否同一结构数）仍按「双锚」口径挂账。

故 B1、B2 均**不结清**，但口径由「两条互不相干的本体缺口」改为「同一条 `N_active = 3` 缺口
的两个读数」。这是归并，不是清偿。
-/

import Mathlib.Data.Matrix.Basic
import Mathlib.Tactic

namespace MUFPF.CouplingAnchor

/-! ### 一、单参数读数（具体值） -/

/-- `σ⁻¹ = 15 = N_active · (k_max − N_active)`，`N_active = 3`、`k_max = 8`。 -/
theorem sigma_reads_active : (3 : ℕ) * (8 - 3) = 15 := by norm_num

/-- `tr(BC) = 12 = N_active · (1 + N_active)`，`N_active = 3`。 -/
theorem coupling_reads_active : (3 : ℕ) * (1 + 3) = 12 := by norm_num

/-- 不动点：`4 = 1 + N_active`。 -/
theorem catOrder_reads_active : (1 : ℕ) + 3 = 4 := by norm_num

/-- 全态：`8 = N_active + 静默`。 -/
theorem kmax_reads_active : (3 : ℕ) + 5 = 8 := by norm_num

/-! ### 二、唯一性：`12` 的分解只在 `n = 3` 成立（硬约束） -/

/-- **B2 的唯一性**：`n (1 + n) = 12` 在自然数上只有 `n = 3`。

这条是归并的支点：`σ⁻¹` 那条（`n(8−n) = 15`）有对称解 `n = 3` 与 `n = 5`，
必须外加「哪一个是活跃」的约定；而 `tr(BC)` 那条**没有**这种歧义。 -/
theorem coupling_unique (n : ℕ) (h : n * (1 + n) = 12) : n = 3 := by
  have hle : n ≤ 12 := by
    have h1 : n * 1 ≤ n * (1 + n) := Nat.mul_le_mul_left n (Nat.le_add_right 1 n)
    rw [h] at h1
    omega
  interval_cases n <;> simp_all

/-- `σ⁻¹` 那条的对称解集：`n (8 − n) = 15` 且 `n ≤ 8` ⟹ `n = 3 ∨ n = 5`。 -/
theorem sigma_pair (n : ℕ) (h : n * (8 - n) = 15) (hn : n ≤ 8) : n = 3 ∨ n = 5 := by
  interval_cases n <;> simp_all

/-! ### 三、矩阵侧：`tr(J²) = 块阶²`，故 `tr(3J·J) = N_active × 块阶²` -/

/-- 2×2 全 1 阵的平方迹为 `4 = 2²`（纯代数）。 -/
theorem J2_sq_trace :
    (!![1, 1; 1, 1] * !![1, 1; 1, 1] : Matrix (Fin 2) (Fin 2) ℕ).trace = 4 := by
  simp [Matrix.trace, Fin.sum_univ_two]

/-- `3J · J` 的迹为 `12 = 3 × 2²`：即 `N_active × 块阶²`。 -/
theorem threeJ_trace :
    (!![3, 3; 3, 3] * !![1, 1; 1, 1] : Matrix (Fin 2) (Fin 2) ℕ).trace = 12 := by
  simp [Matrix.trace, Fin.sum_univ_two]

/-- 一阶：`tr(J₁²) = 1`。 -/
theorem J1_sq_trace : (!![1] * !![1] : Matrix (Fin 1) (Fin 1) ℕ).trace = 1 := by
  simp [Matrix.trace]

/-- 三阶：`tr(J₃²) = 9`。 -/
theorem J3_sq_trace :
    (!![1, 1, 1; 1, 1, 1; 1, 1, 1] * !![1, 1, 1; 1, 1, 1; 1, 1, 1] :
      Matrix (Fin 3) (Fin 3) ℕ).trace = 9 := by
  simp [Matrix.trace, Fin.sum_univ_three]

/-- **双身份重合**：2×2 分块上，块阶平方 `2²` 与已机检的时空维 `1 + 3` 同值。 -/
theorem block_sq_eq_spacetime : (2 : ℕ) ^ 2 = 1 + 3 := by norm_num

/-! ### 四、归并陈述（一条定理压住四个读数） -/

/-- **B1／B2 归并**：`√3`、`σ⁻¹`、`tr(BC)`、`catOrder` 四条都在 `N_active = 3` 处取值。

只陈述算术骨架，不含生成链本体（见模块头的诚实边界第 1 条）。 -/
theorem four_readouts_share_active :
    (3 : ℕ) * (8 - 3) = 15 ∧ (3 : ℕ) * (1 + 3) = 12 ∧ (1 : ℕ) + 3 = 4 ∧ (3 : ℕ) + 5 = 8 :=
  ⟨sigma_reads_active, coupling_reads_active, catOrder_reads_active, kmax_reads_active⟩

end MUFPF.CouplingAnchor
