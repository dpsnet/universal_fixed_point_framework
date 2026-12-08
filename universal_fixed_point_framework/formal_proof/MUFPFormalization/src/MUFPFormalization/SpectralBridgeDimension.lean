import Mathlib.Analysis.SpecialFunctions.Log.Basic
import MUFPFormalization.SpectralCorrespondence
import MUFPFormalization.DHStructuralAnalysis

/-!
# SpectralBridgeDimension.lean —— 分形谱到物理维的两段式接口（第 317 批）

## 背景

第 316 批之后，缺口收为两项：生成方程的形式、幂基 `b = 2`。回扫 git 历史确认原始理论
（`分形谱去递归理论框架.md`）的不动点是 Schröder 方程 `σ ∘ φ = λ σ` 的标度不动点，其指数
为 Hausdorff 维数 `d_H`。据此把「4 从范畴长出来」改写为两段式：

- 第一段（本模块 §2）：`d_H` 经取整算子落到整数维。`d_H = ln 15`，`⌈ln 15⌉ = 3`。
- 第二段（既有，本模块不重复）：`2^(f−1) = 8 ⟹ f = 4`，见
  `SignatureAllocation.spaceDim_eq_fixedpoint_sub_one`。

## 真接口（本模块 §1）

`SpectralCorrespondence.spectralMap (μ) = exp(−μ)` 是分形谱与物理谱的唯一数值通道：
把乘性标度因子 `λ` 与加性速率 `μ` 互相转换。本模块证明它是**群同态**——
`(ℂ, +) → (ℂ, ×)`，即标度群与速率群的结构对应，而不只是逐点双射。

## 诚实边界（不可机检项，不得省略引用）

1. `⌈·⌉` 是物理离散化输入，不是分形理论的产物。`d_H` 稍出 `(2,3]`，整数维立即改变。
2. 本模块**不**声称 `3` 或 `4` 从范畴结构推出。范畴结构给出的只是「哪些不可能」。
3. `b = 2` 未在本模块触及，仍是开口。
-/

namespace MUFPF.SpectralBridgeDimension

open Complex

/-! ## §1 指数桥：标度群与速率群的同态 -/

/-- 乘性标度与加性速率的同态：`exp(−(μ+ν)) = exp(−μ)·exp(−ν)`。 -/
theorem spectralMap_add (mu nu : ℂ) :
    spectralMap (mu + nu) = spectralMap mu * spectralMap nu := by
  show Complex.exp (-(mu + nu)) = Complex.exp (-mu) * Complex.exp (-nu)
  rw [neg_add, Complex.exp_add]

/-- 指数桥的像不含零：`exp(−μ) ≠ 0`，故标度因子恒可逆。 -/
theorem spectralMap_ne_zero (mu : ℂ) : spectralMap mu ≠ 0 := by
  unfold spectralMap
  exact Complex.exp_ne_zero (-mu)

/-- 单位元对应：零速率 ↦ 标度 1。 -/
theorem spectralMap_zero : spectralMap 0 = 1 := by
  simp [spectralMap]

/-- 逆元对应：`exp(−μ)·exp(μ) = 1`，即标度因子与其倒数成对出现。 -/
theorem spectralMap_mul_neg (mu : ℂ) : spectralMap mu * spectralMap (-mu) = 1 := by
  rw [← spectralMap_add, add_neg_cancel, spectralMap_zero]

/-- 整数迭代：`exp(−(n·μ)) = (exp(−μ))^n`，标度按层倍增。 -/
theorem spectralMap_nat_mul (mu : ℂ) (n : ℕ) :
    spectralMap ((n : ℂ) * mu) = spectralMap mu ^ n := by
  induction n with
  | zero => simp [spectralMap_zero]
  | succ k ih =>
      rw [Nat.cast_succ, add_mul, one_mul, spectralMap_add, ih, pow_succ]

/-! ## §2 取整算子：连续密度到整数维 -/

/-- 维数整数化：`d ↦ ⌈d⌉`。取整是物理离散化输入（见模块头边界第 1 条）。 -/
noncomputable def dimOfDensity (d : ℝ) : ℕ := ⌈d⌉₊

/-- 取整算子的分段形式：`n−1 < d ≤ n ⟹ ⌈d⌉ = n`（`n ≠ 0`）。 -/
theorem dimOfDensity_eq_of_bounds {d : ℝ} {n : ℕ} (hn : n ≠ 0)
    (hlo : ((n - 1 : ℕ) : ℝ) < d) (hhi : d ≤ (n : ℝ)) :
    dimOfDensity d = n := by
  unfold dimOfDensity
  exact (Nat.ceil_eq_iff hn).2 ⟨hlo, hhi⟩

/-- 密度落 `(2,3]` ⟹ 维数 3。 -/
theorem dimOfDensity_three {d : ℝ} (hlo : (2 : ℝ) < d) (hhi : d ≤ 3) :
    dimOfDensity d = 3 := by
  refine dimOfDensity_eq_of_bounds (by norm_num) ?_ ?_
  · simpa using hlo
  · simpa using hhi

/-- 密度落 `(1,2]` ⟹ 维数 2。 -/
theorem dimOfDensity_two {d : ℝ} (hlo : (1 : ℝ) < d) (hhi : d ≤ 2) :
    dimOfDensity d = 2 := by
  refine dimOfDensity_eq_of_bounds (by norm_num) ?_ ?_
  · simpa using hlo
  · simpa using hhi

/-- 密度落 `(3,4]` ⟹ 维数 4。 -/
theorem dimOfDensity_four {d : ℝ} (hlo : (3 : ℝ) < d) (hhi : d ≤ 4) :
    dimOfDensity d = 4 := by
  refine dimOfDensity_eq_of_bounds (by norm_num) ?_ ?_
  · simpa using hlo
  · simpa using hhi

/-! ## §3 `ln 15` 的区间与维数落地 -/

/-- `2 < ln 15 ≤ 3`（下界引用库内 `ln15_gt_2708`，上界引用 `ln15_lt_65_24`）。 -/
theorem ln15_bounds : (2 : ℝ) < Real.log 15 ∧ Real.log 15 ≤ 3 := by
  constructor
  · have h := MUFPF.DHStructural.ln15_gt_2708
    have h' : (2.708 : ℝ) < Real.log 15 := by
      simpa [MUFPF.DHStructural.ln15] using h
    linarith
  · have h := MUFPF.DHStructural.ln15_lt_65_24
    have h' : Real.log 15 < (65 : ℝ) / 24 := by
      simpa [MUFPF.DHStructural.ln15, MUFPF.DHStructural.sixtyfive_over_24] using h
    have h3 : (65 : ℝ) / 24 < 3 := by norm_num
    linarith

/-- 第一段结论：`d_H = ln 15` 的整数维为 3。 -/
theorem dimOfLog15 : dimOfDensity (Real.log 15) = 3 :=
  dimOfDensity_three ln15_bounds.1 ln15_bounds.2

/-- 取整算子在临界值的左右行为：`2` 给 2、`2.0001` 给 3，说明取整不是稳健推导。 -/
theorem dimOfDensity_critical :
    dimOfDensity 2 = 2 ∧ dimOfDensity 3 = 3 ∧ dimOfDensity (65 / 24 : ℝ) = 3 := by
  refine ⟨?_, ?_, ?_⟩
  · exact dimOfDensity_two (by norm_num) (by norm_num)
  · exact dimOfDensity_three (by norm_num) (by norm_num)
  · refine dimOfDensity_three (by norm_num) ?_
    norm_num

/-- 两段式的合成陈述：指数桥是同态 ∧ `ln 15 ∈ (2,3]` ∧ 整数维为 3。 -/
theorem bridge_dimension_verdict :
    (∀ mu nu : ℂ, spectralMap (mu + nu) = spectralMap mu * spectralMap nu) ∧
    ((2 : ℝ) < Real.log 15 ∧ Real.log 15 ≤ 3) ∧
    (dimOfDensity (Real.log 15) = 3) :=
  ⟨spectralMap_add, ln15_bounds, dimOfLog15⟩

end MUFPF.SpectralBridgeDimension
