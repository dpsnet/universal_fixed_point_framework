import Mathlib.Tactic

/-!
# Koenigs 递推系数的二阶／三阶截断（第 319 批，§267）

## 背景

第 318 批（`SchroederKoenigs`）只覆盖**单项共变**档：`φ(x) = a x`、`σ(x) = x^k`，
标度 `λ = a^k`。本批把 `SchroederKoenigs` 诚实边界第 1 条所指的**一般 Koenigs 档**
推进一格：`φ(x) = a x + b x²`（非线性、`φ'(0) = a ≠ 0`），解 `σ(x) = x + s₂x² + s₃x³ + …`
（`σ'(0) = 1`），对方程 `σ(φ(x)) = a σ(x)` 做**形式系数匹配**，机检一、二、三阶。

## 本模块覆盖

1. 一阶自动满足：`a = a`，故标度 `λ = a = φ'(0)`（Koenigs 定理的形式前提）。
2. 二阶方程 `b + s₂a² = a s₂` 与显式解 `s₂ = -b/(a² - a)` 是**等价式**（`koenigs_s2_iff`
   给乘法等价、`koenigs_s2_explicit` 给除法显式），分母非零由 `a ≠ 0 ∧ a ≠ 1` 机检
   （`koenigs_denominator_ne`）。
3. 三阶方程 `2s₂ab + s₃a³ = a s₃` 与显式解 `s₃ = -2s₂ab/(a³ - a)` 同上
   （`koenigs_s3_iff`、`koenigs_s3_explicit`、`koenigs_cubic_ne`）。
4. 联立闭式：`s₃ * (a³ - a) * (a² - a) = 2 b² a`（`koenigs_s3_closed`），即
   `s₃ = 2b²/((a² - a)(a² - 1))` 的乘法形式。
5. 截断残余非零：取 `a = 2`、`b = 1` 得 `s₂ = -1/2`、`s₃ = 1/3`，`x⁴` 系数为 `7/2`
   （`koenigs_truncation_residual`、`koenigs_truncation_not_exact`）——**截断不是精确解**。
6. 单位根崩塌：`a² = a`（即 `a ∈ {0, 1}`）时二阶方程退化为 `b = 0`
   （`koenigs_unitroot_collapse`），故非线性 `φ` 必须 `φ'(0)` 不在单位根集合上——
   Koenigs 前提 `φ'(0) ≠ 0` 的代数投影。
7. 打包（`koenigs_verdict`）。

## 诚实边界（四条，须与结论同时引用）

1. **只做二阶截断档**：`σ` 取到 `x³`、`φ` 取到 `x²`，故以上只是**形式系数**的匹配，
   不证明级数收敛，也不证明 `σ` 的整体存在唯一。真正的 Koenigs 定理（解析解存在唯一、
   `σ'(0) = 1`）依赖复动力系统基建，Mathlib 无此内容。
2. **截断只给形式唯一性**：残余 `x⁴` 项非零（`7/2`）恰说明截断解不是解；要升为精确解
   必须补 `s₄, s₅, …` 无穷多项，本模块不给。
3. **`b` 的物理来源未定**：`b` 是 `φ` 的二阶系数，本模块只把它当形式参数；
   `a`、`b` 由哪条链给出，属第二段（常数侧）的事，不在本模块。
4. **`a ∈ {0, 1}` 之外的退化未覆盖**：`a = -1` 只在三阶分母处被排除（`a³ - a ≠ 0`），
   更高阶的其它单位根排除未机检。
-/

namespace MUFPF.KoenigsRecursion

/-- `a² - a` 因式分解：`a (a - 1)`。 -/
theorem koenigs_denominator (a : ℝ) : a ^ 2 - a = a * (a - 1) := by ring

/-- 二阶分母非零：`a ≠ 0` 且 `a ≠ 1`。 -/
theorem koenigs_denominator_ne (a : ℝ) (h0 : a ≠ 0) (h1 : a ≠ 1) : a ^ 2 - a ≠ 0 := by
  rw [koenigs_denominator]
  exact mul_ne_zero h0 (sub_ne_zero.mpr h1)

/-- 三阶分母非零：`a ∉ {0, 1, -1}`。 -/
theorem koenigs_cubic_ne (a : ℝ) (ha0 : a ≠ 0) (ha1 : a ≠ 1) (ham1 : a ≠ -1) :
    a ^ 3 - a ≠ 0 := by
  have hf : a ^ 3 - a = a * (a - 1) * (a + 1) := by ring
  have hp : a + 1 ≠ 0 := by
    intro hc
    exact ham1 (add_eq_zero_iff_eq_neg.mp hc)
  rw [hf]
  exact mul_ne_zero (mul_ne_zero ha0 (sub_ne_zero.mpr ha1)) hp

/-- 二阶系数方程与乘法等价式：`b + s₂a² = a s₂ ⟺ s₂(a² - a) = -b`。 -/
theorem koenigs_s2_iff (a b s2 : ℝ) :
    (b + s2 * a ^ 2 = a * s2) ↔ s2 * (a ^ 2 - a) = -b := by
  constructor <;> (intro h; linear_combination h)

/-- 三阶系数方程与乘法等价式：`2s₂ab + s₃a³ = a s₃ ⟺ s₃(a³ - a) = -2s₂ab`。 -/
theorem koenigs_s3_iff (a b s2 s3 : ℝ) :
    (2 * s2 * a * b + s3 * a ^ 3 = a * s3) ↔ s3 * (a ^ 3 - a) = - (2 * s2 * a * b) := by
  constructor <;> (intro h; linear_combination h)

/-- 二阶显式解：`s₂ = -b / (a² - a)`。 -/
theorem koenigs_s2_explicit (a b s2 : ℝ) (ha0 : a ≠ 0) (ha1 : a ≠ 1)
    (h : s2 * (a ^ 2 - a) = -b) : s2 = -b / (a ^ 2 - a) := by
  have hd : a ^ 2 - a ≠ 0 := koenigs_denominator_ne a ha0 ha1
  rw [eq_div_iff hd]
  linear_combination h

/-- 三阶显式解：`s₃ = -2s₂ab / (a³ - a)`。 -/
theorem koenigs_s3_explicit (a b s2 s3 : ℝ) (ha0 : a ≠ 0) (ha1 : a ≠ 1) (ham1 : a ≠ -1)
    (h : s3 * (a ^ 3 - a) = - (2 * s2 * a * b)) :
    s3 = (- (2 * s2 * a * b)) / (a ^ 3 - a) := by
  have hd : a ^ 3 - a ≠ 0 := koenigs_cubic_ne a ha0 ha1 ham1
  rw [eq_div_iff hd]
  linear_combination h

/-- 两式联立的闭式：`s₃(a³ - a)(a² - a) = 2 b² a`，即 `s₃ = 2b²/((a² - a)(a² - 1))` 的乘法形式。 -/
theorem koenigs_s3_closed (a b s2 s3 : ℝ)
    (h2 : s2 * (a ^ 2 - a) = -b) (h3 : s3 * (a ^ 3 - a) = - (2 * s2 * a * b)) :
    s3 * (a ^ 3 - a) * (a ^ 2 - a) = 2 * b ^ 2 * a := by
  linear_combination (a ^ 2 - a) * h3 - (2 * a * b) * h2

/-- 截断残余归零：若二阶、三阶方程同时成立，则对应残余系数为零。 -/
theorem koenigs_residual_zero (a b s2 s3 : ℝ)
    (h2 : b + s2 * a ^ 2 = a * s2) (h3 : 2 * s2 * a * b + s3 * a ^ 3 = a * s3) :
    (b + s2 * a ^ 2 - a * s2 = 0) ∧ (2 * s2 * a * b + s3 * a ^ 3 - a * s3 = 0) := by
  constructor <;> linarith

/-- 截断残余的见证：`a = 2`、`b = 1` 时 `s₂ = -1/2`、`s₃ = 1/3`，`x⁴` 系数 `= 7/2`。 -/
theorem koenigs_truncation_residual :
    ((-1 / 2 : ℝ) * 1 ^ 2 + 3 * (1 / 3 : ℝ) * 2 ^ 2 * 1) = 7 / 2 := by norm_num

/-- 同一见证下残余非零：截断解不是精确解。 -/
theorem koenigs_truncation_not_exact :
    ((-1 / 2 : ℝ) * 1 ^ 2 + 3 * (1 / 3 : ℝ) * 2 ^ 2 * 1) ≠ 0 := by norm_num

/-- 单位根崩塌：`a² = a` 时非线性 φ 必须 `b = 0`。 -/
theorem koenigs_unitroot_collapse (a b s2 : ℝ) (ha : a ^ 2 - a = 0)
    (h : b + s2 * a ^ 2 = a * s2) : b = 0 := by
  have hsq : a ^ 2 = a := sub_eq_zero.mp ha
  rw [hsq] at h
  linarith

/-- 打包：二阶、三阶方程同时给乘法式与联立闭式。 -/
theorem koenigs_verdict (a b s2 s3 : ℝ) (ha0 : a ≠ 0) (ha1 : a ≠ 1) (ham1 : a ≠ -1)
    (h2 : b + s2 * a ^ 2 = a * s2) (h3 : 2 * s2 * a * b + s3 * a ^ 3 = a * s3) :
    s2 * (a ^ 2 - a) = -b ∧ s3 * (a ^ 3 - a) = - (2 * s2 * a * b) ∧
      s3 * (a ^ 3 - a) * (a ^ 2 - a) = 2 * b ^ 2 * a := by
  have hd2 : a ^ 2 - a ≠ 0 := koenigs_denominator_ne a ha0 ha1
  have hd3 : a ^ 3 - a ≠ 0 := koenigs_cubic_ne a ha0 ha1 ham1
  refine ⟨?_, ?_, ?_⟩
  · linear_combination h2
  · linear_combination h3
  · linear_combination (a ^ 2 - a) * h3 - (2 * a * b) * h2

end MUFPF.KoenigsRecursion
