import Mathlib.Tactic

/-!
# Koenigs 逐阶唯一性与 `a = -1` 退化档（第 320 批，§268）

## 背景

`KoenigsRecursion`（§267）给出一般档前四阶的形式系数与可积档精确解，但两处只到具体阶数：
二阶／三阶／四阶都是逐条算术，`a = -1` 只在三阶分母处被排除而未刻画其后果。本批把这两处
补成一般命题。

## 本模块覆盖

1. **`a = -1` 退化档**（`minus_one_*`）：`a = -1` 时二阶方程给唯一解 `s₂ = -b/2`
   （`minus_one_s2`、`minus_one_s2_exists`）；三阶方程在该档退化为 `-2 s₂ b = 0`
   （`minus_one_s3`）。两式联立强制 `b = 0`（`minus_one_obstruction`）——即
   `a = -1 ∧ b ≠ 0` 时**任何**形式解都不存在（三阶方程是解的必要条件，故此项不受「截断」限制）。

2. **逐阶唯一性**（`coeff_unique`）：对任意 `m`，若 `a^m ≠ a`，则满足
   `c + sₘ a^m = a sₘ` 的 `sₘ` 唯一。证明只用 `(sₘ - sₘ')(a^m - a) = 0` 与 `mul_eq_zero`，
   故与 `c` 的具体形式无关——这就是「形式解逐阶唯一」的一般化，替代 §267 里 n ≤ 6 的算术。

3. **奇异档刻画**（`pow_sub_factor`、`singular_iff`、`coeff_denominator_ne`）：对 `m ≠ 0`，
   `a^m - a = a (a^(m-1) - 1)`；故 `a ≠ 0` 时 `a^m = a ⟺ a^(m-1) = 1`。实数内 `a^(m-1) = 1`
   的解集是 `{1}`（`m` 偶时加 `{-1}`），即分母为零的档恰是单位根族，而不是零散点。

## 诚实边界（三条）

1. **不越出二阶／三阶**：`a = -1` 档的四阶及更高阶相容性未机检；本模块只证「三阶已不可满足」。
2. **唯一性只给形式系数**：逐阶唯一不等于级数收敛，也不等于整体解唯一；后者仍是 Koenigs 定理
   （复动力系统基建）的事。
3. **`b` 无物理来源**：`b ≠ 0` 时 `a = -1` 无解是纯代数结论，「`b` 该取什么」不在本模块。
-/

namespace MUFPF.KoenigsUniform

/-- `a = -1` 档的二阶方程给唯一解 `s₂ = -b/2`。 -/
theorem minus_one_s2 (b s2 : ℝ) (h : b + s2 * (-1 : ℝ) ^ 2 = (-1) * s2) : s2 = -b / 2 := by
  norm_num at h
  linarith

/-- 该值确实满足二阶方程（存在性）。 -/
theorem minus_one_s2_exists (b : ℝ) :
    b + (-b / 2) * (-1 : ℝ) ^ 2 = (-1) * (-b / 2) := by
  norm_num
  ring

/-- `a = -1` 档的三阶方程退化为 `-2 s₂ b = 0`，即 `s₂ b = 0`。 -/
theorem minus_one_s3 (b s2 s3 : ℝ)
    (h : 2 * s2 * (-1) * b + s3 * (-1 : ℝ) ^ 3 = (-1) * s3) : s2 * b = 0 := by
  norm_num at h
  rcases h with h | h
  · rw [h]; ring
  · rw [h]; ring

/-- `a = -1` 档的阻塞：二阶与三阶同时成立 ⟹ `b = 0`（故 `b ≠ 0` 时无形式解）。 -/
theorem minus_one_obstruction (b s2 s3 : ℝ)
    (h2 : b + s2 * (-1 : ℝ) ^ 2 = (-1) * s2)
    (h3 : 2 * s2 * (-1) * b + s3 * (-1 : ℝ) ^ 3 = (-1) * s3) : b = 0 := by
  norm_num at h2 h3
  have hb : b = -2 * s2 := by linarith
  have hz : s2 * b = 0 := by
    rcases h3 with h | h
    · rw [h]; ring
    · rw [h]; ring
  rw [hb] at hz
  nlinarith [sq_nonneg s2]

/-- 逐阶唯一性：`a^m ≠ a` 时满足 `c + sₘ a^m = a sₘ` 的 `sₘ` 唯一。 -/
theorem coeff_unique (a c sn sn' : ℝ) (m : ℕ) (hm : a ^ m - a ≠ 0)
    (h1 : c + sn * a ^ m = a * sn) (h2 : c + sn' * a ^ m = a * sn') : sn = sn' := by
  have hd : (sn - sn') * (a ^ m - a) = 0 := by linear_combination h1 - h2
  rcases mul_eq_zero.mp hd with h | h
  · exact sub_eq_zero.mp h
  · exact absurd h hm

/-- 奇异档因式分解：`a^m - a = a (a^(m-1) - 1)`，`m ≠ 0`。 -/
theorem pow_sub_factor (a : ℝ) (m : ℕ) (hm : m ≠ 0) :
    a ^ m - a = a * (a ^ (m - 1) - 1) := by
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hm
  simp [pow_succ]
  ring

/-- 奇异档判据：`a ≠ 0` 时 `a^m = a ⟺ a^(m-1) = 1`。 -/
theorem singular_iff (a : ℝ) (m : ℕ) (hm : m ≠ 0) (ha : a ≠ 0) :
    (a ^ m = a) ↔ (a ^ (m - 1) = 1) := by
  have h := pow_sub_factor a m hm
  constructor
  · intro hh
    have hz : a * (a ^ (m - 1) - 1) = 0 := by
      rw [← h, sub_eq_zero.mpr hh]
    rcases mul_eq_zero.mp hz with h1 | h1
    · exact absurd h1 ha
    · exact sub_eq_zero.mp h1
  · intro hh
    have hz : a ^ m - a = 0 := by
      rw [h, hh]
      ring
    exact sub_eq_zero.mp hz

/-- 分母非零的判据：`a ≠ 0` 且 `a^(m-1) ≠ 1 ⟹ a^m - a ≠ 0`。 -/
theorem coeff_denominator_ne (a : ℝ) (m : ℕ) (hm : m ≠ 0) (ha0 : a ≠ 0)
    (h1 : a ^ (m - 1) ≠ 1) : a ^ m - a ≠ 0 := by
  rw [pow_sub_factor a m hm]
  exact mul_ne_zero ha0 (sub_ne_zero.mpr h1)

/-- 打包（`a = -1` 档）：唯一二阶解、三阶退化、强制 `b = 0`。 -/
theorem minus_one_verdict (b s2 s3 : ℝ)
    (h2 : b + s2 * (-1 : ℝ) ^ 2 = (-1) * s2)
    (h3 : 2 * s2 * (-1) * b + s3 * (-1 : ℝ) ^ 3 = (-1) * s3) :
    s2 = -b / 2 ∧ s2 * b = 0 ∧ b = 0 := by
  exact ⟨minus_one_s2 b s2 h2, minus_one_s3 b s2 s3 h3, minus_one_obstruction b s2 s3 h2 h3⟩

/-- 打包（一般阶）：唯一性、分母非零、`a^m ≠ a`。 -/
theorem uniform_verdict (a : ℝ) (m : ℕ) (hm : m ≠ 0) (ha : a ≠ 0)
    (h : a ^ (m - 1) ≠ 1) (c sn sn' : ℝ)
    (h1 : c + sn * a ^ m = a * sn) (h2 : c + sn' * a ^ m = a * sn') :
    sn = sn' ∧ a ^ m - a ≠ 0 ∧ a ^ m ≠ a := by
  have hd : a ^ m - a ≠ 0 := coeff_denominator_ne a m hm ha h
  refine ⟨coeff_unique a c sn sn' m hd h1 h2, hd, ?_⟩
  intro hc
  exact hd (sub_eq_zero.mpr hc)

end MUFPF.KoenigsUniform
