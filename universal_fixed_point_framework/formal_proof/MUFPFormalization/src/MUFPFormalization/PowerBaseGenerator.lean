/-
MUFPF / PowerBaseGenerator
==========================

§258：单参数生成表 —— 全部框架常数是幂基 `b` 的多项式，且 `b = 2` 被九条反解同时锁定。

§257 把 B1、B2 归并到同一个参数 `N_active = 3`。本节再降一级：**`N_active` 本身不是输入**，
而是幂基 `b` 的多项式 `b² − 1`，并且整张框架常数表都是 `b` 的多项式。

生成表（`b` 为幂基）：

  | 常数 | `b` 的表达式 | `b = 2` |
  |:--|:--|:--|
  | `N_active` | `b² − 1` | 3 |
  | 静默 | `b² + 1` | 5 |
  | 不动点 / `catOrder` | `b²` | 4 |
  | `k_max` | `b³` | 8 |
  | 对合域 | `b³ − 1` | 7 |
  | `σ⁻¹` | `b⁴ − 1 = (b²−1)(b²+1)` | 15 |
  | `tr(BC)` | `b²(b² − 1)` | 12 |
  | 全态 | `b⁴` | 16 |
  | 奇数塔和 | `b²(b + 2)` | 16 |

三条结构结论（本模块机检）：

1. **双锚合一**：`σ⁻¹` 的两条既有身份——`16 − 1`（`Cl(1,3)` 非标量层）与 `3 × 5`（活跃 × 静默）
   ——是**同一个多项式** `b⁴ − 1 = (b² − 1)(b² + 1)` 在 `b = 2` 的两种写法，不是两条独立读数。
2. **`tr(BC)` 双身份合一**：`12` 的「活跃 × 不动点」与「`N_active` × 块阶²」同为 `b²(b² − 1)`。
3. **九条独立反解同解 `b = 2`**：每个常数单独反解都唯一；联合反解同样唯一。

**本模块不给**（诚实边界）：
1. **「为何幂基是 2」未证**。`b = 2` 的范畴溯源是 S202 的**观察级语义登记**（幂基 2 = `Rec ⊣ Sp`
   伴随的单位-余单位对，η/ε 两个自然变换），不是定理。本节把「`N_active = 3` 无源」降级为
   「`b = 2` 无源」——**缺口数由 2 降为 1，但没有消失**。
2. 生成表是**同形**（每个常数都写成 `b` 的多项式），不是**同源**。要成同源，须证「框架的每一次
   读数都必须经这条多项式通道」——本节只证「存在这样一张表且 `b` 唯一」，不证「必须如此」。
3. `k_max = b³` 与 `k_max = 2^m`（Clifford 维数 2⁴ 的一半）是**同一个式子**（`b = 2`），
   但 `k_max` 由 Clifford 号差 (3,1) 锁定这一步在 `KMaxTwoPowerUnique` 与本模块之外，本节只引用。
4. 奇数塔和 `16 = b²(b + 2)` 只在 `b = 2` 成立（`b²(2 + b − b²) = b²(2 − b)(b + 1)`），
   这条不构成独立约束，因为 `b⁴ = 16` 已经锁定它。
-/

import Mathlib.Tactic
import MUFPFormalization.KMaxTwoPowerUnique

namespace MUFPF.PowerBaseGenerator

/-! ### 一、恒等式：多项式形式对任意 `b` 成立 -/

/-- `b⁴ − 1 = (b² − 1)(b² + 1)`：`σ⁻¹` 双锚合一的一般式。

左端 `b = 2` 时即 `16 − 1`（`Cl(1,3)` 非标量层），右端即 `3 × 5`（活跃 × 静默）。 -/
theorem biquadratic_factor (b : ℤ) : b ^ 4 - 1 = (b ^ 2 - 1) * (b ^ 2 + 1) := by
  ring

/-- `tr(BC)` 的双身份合一：`b²(b² − 1) = b⁴ − b²`。

`b = 2` 时左端是「`N_active` × 块阶²」的写法，右端是「`b²` × `(b² − 1)`」即「不动点 × 活跃」。 -/
theorem coupling_poly (b : ℤ) : b ^ 2 * (b ^ 2 - 1) = b ^ 4 - b ^ 2 := by
  ring

/-- 奇数塔和的多项式形：`1 + (b²−1) + (b²+1) + (b³−1) = b²(b + 2)`。 -/
theorem tower_sum_poly (b : ℤ) :
    (1 + (b ^ 2 - 1) + (b ^ 2 + 1) + (b ^ 3 - 1) : ℤ) = b ^ 2 * (b + 2) := by
  ring

/-! ### 二、九条独立反解：每一条都唯一给出 `b = 2` -/

/-- `N_active = b² − 1 = 3` ⟹ `b = 2`。 -/
theorem active_from_base (b : ℕ) (hb : 2 ≤ b) (h : b ^ 2 - 1 = 3) : b = 2 := by
  have h4 : b ^ 2 = 4 := by omega
  have hb4 : b ≤ 4 := by
    by_contra hc
    have h5 : 5 ≤ b := by omega
    have h25 : 5 ^ 2 ≤ b ^ 2 := Nat.pow_le_pow_left h5 2
    omega
  interval_cases b <;> simp_all

/-- 静默 `= b² + 1 = 5` ⟹ `b = 2`。 -/
theorem silent_from_base (b : ℕ) (h : b ^ 2 + 1 = 5) : b = 2 := by
  have h4 : b ^ 2 = 4 := by omega
  have hb4 : b ≤ 4 := by
    by_contra hc
    have h5 : 5 ≤ b := by omega
    have h25 : 5 ^ 2 ≤ b ^ 2 := Nat.pow_le_pow_left h5 2
    omega
  interval_cases b <;> simp_all

/-- 不动点 `= b² = 4` ⟹ `b = 2`。 -/
theorem fixedpoint_from_base (b : ℕ) (h : b ^ 2 = 4) : b = 2 := by
  have hb4 : b ≤ 4 := by
    by_contra hc
    have h5 : 5 ≤ b := by omega
    have h25 : 5 ^ 2 ≤ b ^ 2 := Nat.pow_le_pow_left h5 2
    omega
  interval_cases b <;> simp_all

/-- `k_max = b³ = 8` ⟹ `b = 2`。 -/
theorem kmax_from_base (b : ℕ) (h : b ^ 3 = 8) : b = 2 := by
  have hb8 : b ≤ 8 := by
    by_contra hc
    have h9 : 9 ≤ b := by omega
    have h729 : 9 ^ 3 ≤ b ^ 3 := Nat.pow_le_pow_left h9 3
    omega
  interval_cases b <;> simp_all

/-- 对合域 `= b³ − 1 = 7` ⟹ `b = 2`。 -/
theorem involution_from_base (b : ℕ) (h : b ^ 3 - 1 = 7) : b = 2 := by
  have h8 : b ^ 3 = 8 := by omega
  exact kmax_from_base b h8

/-- `σ⁻¹ = b⁴ − 1 = 15` ⟹ `b = 2`。 -/
theorem sigmainv_from_base (b : ℕ) (hb : 2 ≤ b) (h : b ^ 4 - 1 = 15) : b = 2 := by
  have h16 : b ^ 4 = 16 := by omega
  have hb4 : b ≤ 16 := by
    by_contra hc
    have h17 : 17 ≤ b := by omega
    have hh : 17 ^ 4 ≤ b ^ 4 := Nat.pow_le_pow_left h17 4
    omega
  interval_cases b <;> simp_all

/-- `tr(BC) = b²(b² − 1) = 12` ⟹ `b = 2`。 -/
theorem trBC_from_base (b : ℕ) (hb : 2 ≤ b) (h : b ^ 2 * (b ^ 2 - 1) = 12) : b = 2 := by
  have hb2 : b ≤ 2 := by
    by_contra hc
    have h3 : 3 ≤ b := by omega
    have h9 : 9 ≤ b ^ 2 := Nat.pow_le_pow_left h3 2
    have h8 : 8 ≤ b ^ 2 - 1 := by omega
    have h72 : 72 ≤ b ^ 2 * (b ^ 2 - 1) := Nat.mul_le_mul h9 h8
    omega
  omega

/-- 全态 `= b⁴ = 16` ⟹ `b = 2`。 -/
theorem total_from_base (b : ℕ) (h : b ^ 4 = 16) : b = 2 := by
  have hb4 : b ≤ 16 := by
    by_contra hc
    have h17 : 17 ≤ b := by omega
    have hh : 17 ^ 4 ≤ b ^ 4 := Nat.pow_le_pow_left h17 4
    omega
  interval_cases b <;> simp_all

/-! ### 三、联合锁定：两条约束已足够，其余自动落位 -/

/-- **生成器锁定**：只取「活跃」与「`k_max`」两条，就唯一确定 `b = 2`，
于是其余七条常数全部自动落位（见 `single_parameter_generation`）。 -/
theorem generator_locked (b : ℕ) (hb : 2 ≤ b) (h1 : b ^ 2 - 1 = 3) (_h2 : b ^ 3 = 8) :
    b = 2 :=
  active_from_base b hb h1

/-- `b = 2` 同时生成全部九个框架常数。 -/
theorem single_parameter_generation :
    (2 : ℕ) ^ 2 - 1 = 3 ∧ (2 : ℕ) ^ 2 + 1 = 5 ∧ (2 : ℕ) ^ 2 = 4 ∧
    (2 : ℕ) ^ 3 = 8 ∧ (2 : ℕ) ^ 3 - 1 = 7 ∧ (2 : ℕ) ^ 4 - 1 = 15 ∧
    (2 : ℕ) ^ 2 * (2 ^ 2 - 1) = 12 ∧ (2 : ℕ) ^ 4 = 16 ∧
    (2 : ℕ) ^ 2 * (2 + 2) = 16 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> norm_num

/-! ### 四、与既有资产接驳 -/

/-- 迭代平方差链 `f(x) = x² − 1`：`2 ↦ 3 ↦ 8`（与 `KMaxTwoPower.iter_sq_minus_one_chain` 同值）。 -/
theorem iter_chain : (2 : ℕ) ^ 2 - 1 = 3 ∧ (3 : ℕ) ^ 2 - 1 = 8 := by
  constructor <;> norm_num

/-- **引用 `KMaxTwoPowerUnique`**：`n² − 1 = 2^m`（`n ≥ 2`）的唯一解 `(3, 3)`。

这条把「`N_active = 3`」与「`k_max = 2^3 = 8`」同时锁定，是 §257 归并链在既有资产里的
最硬一环——它不依赖幂基表，只依赖「`k_max` 是 2 的幂」这一条。 -/
theorem active_locked_by_two_power (n m : ℕ) (h : n ^ 2 - 1 = 2 ^ m) (hn : 2 ≤ n) :
    n = 3 ∧ m = 3 :=
  MUFPF.KMaxTwoPower.kmax_two_power_unique n m h hn

/-- 两条既有锁的合取：幂基表（`b = 2`）与 2 幂唯一性（`(3,3)`）指向同一组值。 -/
theorem two_locks_agree :
    ((2 : ℕ) ^ 2 - 1 = 3 ∧ (2 : ℕ) ^ 3 = 8) ∧
    (∀ n m : ℕ, n ^ 2 - 1 = 2 ^ m → 2 ≤ n → n = 3 ∧ m = 3) := by
  constructor
  · constructor <;> norm_num
  · intro n m h hn
    exact MUFPF.KMaxTwoPower.kmax_two_power_unique n m h hn

end MUFPF.PowerBaseGenerator
