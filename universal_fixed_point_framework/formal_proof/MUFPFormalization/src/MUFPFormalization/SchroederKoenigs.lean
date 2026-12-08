import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic
import MUFPFormalization.SpectralBridgeDimension

/-!
# Schröder 方程的可机检特例与 Moran 维数（第 318 批，§266）

## 背景

MUFPF 的原始定义（`分形谱去递归理论框架.md` L103–107、L125–135）把「不动点」定为
Schröder 方程 `σ ∘ φ = λ σ` 的解：`σ` 是 `φ` 的共变特征函数，`λ` 是标度因子，
其指数即 Hausdorff 维数。第 317 批（§265）把连续维数到整数维的取整算子落地，
本批把该方程的**可机检特例**落地，使「分形谱 → 维数」这一段不再只有算术。

## 本模块覆盖

1. 单项解：`φ(x) = a x`（相似压缩）、`σ(x) = x^k`，标度 `λ = a^k`（`schroeder_monomial_iff`）。
   该式是等价而非蕴含，故反向可判：只要 `λ ≠ a^k`，任何单项都不解。
2. 解空间的封闭性：同标度的解对加法封闭（`schroeder_add`）；任意两解对乘法封闭、
   且标度相乘（`schroeder_mul`）——这就是「特征指数可加」的代数内容。
3. 均匀相似 IFS 的 Moran 方程：`n * c^d = 1 ↔ d = -log n / log c`（`moran_uniform_iff`）。
4. 落地：`c = e^{-1}`、`n = 15` 给 `15 * (e^{-1})^{ln 15} = 1`（`moran_ln15`），
   与 `SpectralBridgeDimension.dimOfLog15` 合成 `⌈ln 15⌉ = 3`（`moran_dimension_three`）。

## 诚实边界（四条，须与结论同时引用）

1. **一般 Koenigs 定理未覆盖**：`φ` 非线性（`φ(x) = a x + b x² + …`、`φ'(0) ≠ 0`）时
   `σ` 是形式幂级数解，其收敛性依赖复动力系统基建，Mathlib 无此内容。本模块只给相似映射这一档。
2. **`c = e^{-1}` 与 `n = 15` 是输入**：压缩率与映射个数不由本模块生成；第 41 批已标注
   `r = e^{-1}` 为假设（`notes/sp_consistency_order_preresearch.md` L5722）。
3. **维数 3 不鉴别 `n`**：`⌈ln n⌉ = 3` 对 `n ∈ [8, 20]` 全部成立（`ln 8 = 2.079…`、
   `ln 20 = 2.996…`，跨度 0.916）。故「`n = 15` 给维数 3」不是唯一性命题；
   `n = 15` 必须由 `σ⁻¹ = 3 × 5` 独立给定（账本 B1／B2）。
4. **不给维数的范畴来源**：本模块是两段式第一段（分形谱侧）的机检，不承担第二段（常数侧）
   与范畴判否的任何主张。
-/

namespace MUFPF.SchroederKoenigs

/-! ## §1 单项解：`φ(x) = a x` 与 `σ(x) = x^k` -/

/-- 相似映射的单项共变：`σ(x) = x^k` 是 `φ(x) = a x` 的 Schröder 解，标度 `a^k`。 -/
theorem schroeder_monomial_solution (a : ℝ) (k : ℕ) :
    ∀ x : ℝ, (a * x) ^ k = a ^ k * x ^ k := by
  intro x
  rw [mul_pow]

/-- 反向：若单项解的标度为 `lam`，则 `lam = a^k`（取 `x = 1`）。 -/
theorem schroeder_monomial_lambda (a lam : ℝ) (k : ℕ)
    (h : ∀ x : ℝ, (a * x) ^ k = lam * x ^ k) : lam = a ^ k := by
  have h1 : (a * 1) ^ k = lam * 1 ^ k := h 1
  simpa using h1.symm

/-- 单项解的标度判定：是解当且仅当 `lam = a^k`。 -/
theorem schroeder_monomial_iff (a lam : ℝ) (k : ℕ) :
    (∀ x : ℝ, (a * x) ^ k = lam * x ^ k) ↔ lam = a ^ k :=
  ⟨schroeder_monomial_lambda a lam k, fun h x => by rw [h, mul_pow]⟩

/-! ## §2 解空间的封闭性 -/

/-- 同标度的解对加法封闭：解空间在固定 `λ` 下是线性的。 -/
theorem schroeder_add (f g : ℝ → ℝ) (φ : ℝ → ℝ) (lam : ℝ)
    (hf : ∀ x, f (φ x) = lam * f x) (hg : ∀ x, g (φ x) = lam * g x) :
    ∀ x, f (φ x) + g (φ x) = lam * (f x + g x) := by
  intro x
  rw [hf x, hg x]
  ring

/-- 不同标度的解对乘法封闭，标度相乘：特征指数可加。 -/
theorem schroeder_mul (f g : ℝ → ℝ) (φ : ℝ → ℝ) (lam mu : ℝ)
    (hf : ∀ x, f (φ x) = lam * f x) (hg : ∀ x, g (φ x) = mu * g x) :
    ∀ x, f (φ x) * g (φ x) = (lam * mu) * (f x * g x) := by
  intro x
  rw [hf x, hg x]
  ring

/-! ## §3 均匀相似 IFS 的 Moran 方程 -/

/-- Moran 方程的正向：`n * c^d = 1` 给维数 `d = -log n / log c`。 -/
theorem moran_uniform_forward (n c d : ℝ) (hn : 0 < n) (hc : 0 < c)
    (hclog : Real.log c ≠ 0) (h : n * c ^ d = 1) :
    d = - Real.log n / Real.log c := by
  have hpos : 0 < c ^ d := Real.rpow_pos_of_pos hc d
  have hlog : Real.log (n * c ^ d) = Real.log 1 := by rw [h]
  rw [Real.log_mul hn.ne' hpos.ne', Real.log_rpow hc d, Real.log_one] at hlog
  have hz : Real.log n + d * Real.log c = 0 := by linarith
  rw [eq_div_iff hclog]
  linarith

/-- Moran 方程的反向：取 `d = -log n / log c` 即满足 `n * c^d = 1`。 -/
theorem moran_uniform_backward (n c d : ℝ) (hn : 0 < n) (hc : 0 < c)
    (hclog : Real.log c ≠ 0) (hd : d = - Real.log n / Real.log c) :
    n * c ^ d = 1 := by
  subst hd
  have hexp : c ^ (- Real.log n / Real.log c) = n⁻¹ := by
    rw [Real.rpow_def_of_pos hc]
    have hcalc : Real.log c * (- Real.log n / Real.log c) = - Real.log n := by
      field_simp
    rw [hcalc, Real.exp_neg, Real.exp_log hn]
  rw [hexp, mul_inv_cancel₀ hn.ne']

/-- 均匀相似 IFS 的维数判定（`c ≠ 1` 不可省）。 -/
theorem moran_uniform_iff (n c d : ℝ) (hn : 0 < n) (hc : 0 < c)
    (hclog : Real.log c ≠ 0) :
    n * c ^ d = 1 ↔ d = - Real.log n / Real.log c :=
  ⟨moran_uniform_forward n c d hn hc hclog, moran_uniform_backward n c d hn hc hclog⟩

/-- 压缩率为 `e^{-1}` 时，`(e^{-1})^{ln n} = 1/n`。 -/
theorem exp_neg_one_rpow_log (n : ℝ) (hn : 0 < n) :
    (Real.exp (-1)) ^ (Real.log n) = n⁻¹ := by
  rw [← Real.exp_mul]
  rw [show (-1 : ℝ) * Real.log n = - Real.log n by ring]
  rw [Real.exp_neg, Real.exp_log hn]

/-- 框架取值：`c = e^{-1}`、`n = 15` 时 Moran 方程成立，维数即 `ln 15`。 -/
theorem moran_ln15 : (15 : ℝ) * (Real.exp (-1)) ^ (Real.log 15) = 1 := by
  rw [exp_neg_one_rpow_log 15 (by norm_num)]
  norm_num

/-! ## §4 与整数维的接缝 -/

/-- 第一段与第二段的接缝：`d_H = ln 15` 的整数维为 3（引第 317 批 `dimOfLog15`）。 -/
theorem moran_dimension_three :
    MUFPF.SpectralBridgeDimension.dimOfDensity (Real.log 15) = 3 :=
  MUFPF.SpectralBridgeDimension.dimOfLog15

/-- 打包陈述：单项解存在 ∧ Moran 方程在 `(c, n) = (e^{-1}, 15)` 成立 ∧ 整数维为 3。 -/
theorem koenigs_verdict :
    (∀ x : ℝ, ((-2 : ℝ) * x) ^ 2 = ((-2 : ℝ) ^ 2) * x ^ 2) ∧
    ((15 : ℝ) * (Real.exp (-1)) ^ (Real.log 15) = 1) ∧
    (MUFPF.SpectralBridgeDimension.dimOfDensity (Real.log 15) = 3) :=
  ⟨schroeder_monomial_solution (-2) 2, moran_ln15, moran_dimension_three⟩

end MUFPF.SchroederKoenigs
