/-
  MUFPF · 第 347 批：`cDen` 不是最小分母 —— 冗余只在 `a` 的幂上（`KoenigsDenomMinimal`）

  第 345 批的诚实标价里挂着一条「`cDen` 最小性仍未证」。本批把它做成**可机检的精确形式**，
  结论是：`cDen` 确实不是最小分母，但它多带的部分**全在 `a` 的幂**上；`∏_{k=1}^{n−1}(a^k − 1)`
  这一半在各阶闭式里一次也没被分子约掉。

  四层结论：
  ① **拆分**：`cDen a n = a^{n−1} · unitPart a n`，`unitPart a n := ∏_{k=1}^{n−1}(a^k − 1)`。
  ② **零点集完整化**：去掉第 327 批 `cDen_eq_zero_iff` 的 `a ≠ 0` 前提，
     `cDen a n = 0 ↔ (2 ≤ n ∧ a = 0) ∨ (2 ≤ n ∧ a = 1) ∨ (3 ≤ n ∧ a = −1)`。
     三档阈值 `2 / 2 / 3` 与 `window_one`（`n ≤ 1`）、`window_neg_one`（`n ≤ 2`）严格咬合。
  ③ **约简分母**：第 `n` 阶分子自带 `a^{p(n)}` 前置（`p(10) = 7`、`p(11) = p(12) = 8`），
     故 `cDen a n = a^{p(n)} · (约简分母)`，约简分母 = `a^{n−1−p(n)} · unitPart a n`：
     `n = 10 → a² Q₁₀`、`n = 11 → a² Q₁₁`、`n = 12 → a³ Q₁₂`。
     次数账（`a` 次数）：`cDen` 为 54 / 65 / 77，约简后为 47 / 57 / 69，差恰好是 `p(n)`。
  ④ **零点阶（多重度）**：`unitPart a n = (a−1)^{n−1} · ∏_{k=1}^{n−1}(Σ_{i<k} a^i)`（几何和分解），
     且 `∏(Σ_{i<k} 1^i) = ∏ k ≠ 0`，故 `a = 1` 处零点阶**恰为** `n−1`（每一阶因子各贡献一阶）；
     `unitPart 0 n = (−1)^{n−1} ≠ 0`，故 `a = 0` 处的阶也**恰为** `n−1`。

  诚实标价（三条，均为未机检化项）：
  · 「`∏(a^k − 1)` 与各阶分子互素」只有 **`n = 2..12` 的 sympy `gcd` 证书**（`ALL_COPRIME = True`），
    未在 Lean 里做成 `IsCoprime`——那需要 `ℚ[a,b]` 上的结果式/欧氏算法；
  · `deg_a cDen = (n−1)(n+2)/2` 数值 `n = 2..12` 全中（首项系数恒 1，即 `cDen` 关于 `a` 是首一多项式，
    这条与 ③ 的「只多带 `a` 幂」相互独立：前者是总次数，后者是冗余因子），但未做成 `natDegree` 定理；
  · `a = −1` 处的零点阶是 `⌊(n−1)/2⌋`（数值 `n ≤ 12`），未机检；复域整体未覆盖。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsPremiseMin

namespace MUFPF.KoenigsDenomMinimal

open MUFPF.KoenigsDenom MUFPF.KoenigsRealTrichotomy MUFPF.KoenigsTwelfth
open MUFPF.KoenigsTenth MUFPF.KoenigsEleventh MUFPF.KoenigsPremiseMin

/-- 分母里随阶数变的那一半：`∏_{k=1}^{n−1}(a^k − 1)`。 -/
noncomputable def unitPart (a : ℝ) (n : ℕ) : ℝ :=
  ∏ m ∈ Finset.range (n - 1), (a ^ (m + 1) - 1)

/-- 拆分定理：`cDen` 的 `a^{n−1}` 与 `unitPart` 两部分。 -/
theorem cDen_eq_pow_mul_unit (a : ℝ) (n : ℕ) : cDen a n = a ^ (n - 1) * unitPart a n := rfl

/-- `unitPart` 的递推：每上一阶多乘一个 `(a^n − 1)`。 -/
theorem unitPart_succ (a : ℝ) {n : ℕ} (hn : 1 ≤ n) :
    unitPart a (n + 1) = unitPart a n * (a ^ n - 1) := by
  unfold unitPart
  rw [show n + 1 - 1 = n from by omega]
  conv_lhs => rw [show n = n - 1 + 1 from by omega]
  rw [Finset.prod_range_succ, Nat.sub_add_cancel hn]

/-- `a ∉ {1, −1}` 时 `unitPart` 不为零（`real_unitroot`：实单位根只有 `±1`）。 -/
theorem unitPart_ne_zero_of_ne_pm_one (a : ℝ) (h1 : a ≠ 1) (hm : a ≠ -1) (n : ℕ) :
    unitPart a n ≠ 0 := by
  unfold unitPart
  rw [Finset.prod_ne_zero_iff]
  intro m _ hzero
  have hpow : a ^ (m + 1) = 1 := sub_eq_zero.mp hzero
  have hj : 1 ≤ m + 1 := Nat.succ_le_succ (Nat.zero_le m)
  rcases real_unitroot a hj hpow with h | h
  · exact h1 h
  · exact hm h

/-- `a = 0` 处 `unitPart` 取值：每个因子都是 `−1`。 -/
theorem unitPart_zero (n : ℕ) : unitPart (0 : ℝ) n = (-1 : ℝ) ^ (n - 1) := by
  unfold unitPart
  have h : ∀ m ∈ Finset.range (n - 1), ((0 : ℝ) ^ (m + 1) - 1) = (-1 : ℝ) := by
    intro m _
    norm_num
  rw [Finset.prod_congr rfl h, Finset.prod_const, Finset.card_range]

/-- 故 `a = 0` 处 `unitPart` 不为零（`a = 0` 的零点阶全由 `a^{n−1}` 承担）。 -/
theorem unitPart_zero_ne_zero (n : ℕ) : unitPart (0 : ℝ) n ≠ 0 := by
  rw [unitPart_zero n]
  exact pow_ne_zero _ (by norm_num)

/-- **零点集完整化**：去掉 `a ≠ 0` 前提后的完整刻画。 -/
theorem cDen_zero_iff_full (a : ℝ) (n : ℕ) :
    cDen a n = 0 ↔ (2 ≤ n ∧ a = 0) ∨ (2 ≤ n ∧ a = 1) ∨ (3 ≤ n ∧ a = -1) := by
  constructor
  · intro hz
    by_cases ha : a = 0
    · left
      refine ⟨?_, ha⟩
      subst ha
      by_contra hlt
      have hn1 : n ≤ 1 := by omega
      interval_cases n <;> norm_num [cDen] at hz
    · by_cases h1 : a = 1
      · right; left
        refine ⟨?_, h1⟩
        subst h1
        by_contra hlt
        have hn1 : n ≤ 1 := by omega
        exact ((window_one n).mpr hn1) hz
      · by_cases hm : a = -1
        · right; right
          refine ⟨?_, hm⟩
          subst hm
          by_contra hlt
          have hn2 : n ≤ 2 := by omega
          exact ((window_neg_one n).mpr hn2) hz
        · exact absurd hz (cDen_ne_zero_of_ne_pm_one a ha h1 hm n)
  · rintro (⟨h2, h0⟩ | ⟨h2, h1⟩ | ⟨h3, hm⟩)
    · subst h0
      exact cDen_zero_at_zero n h2
    · subst h1
      exact cDen_one_root h2
    · subst hm
      exact cDen_neg_one h3

/-- **几何和分解**：`a^k − 1 = (Σ_{i<k} a^i) · (a − 1)`，逐因子代换后提出 `(a−1)^{n−1}`。 -/
theorem unitPart_geom (a : ℝ) (n : ℕ) :
    unitPart a n =
      (a - 1) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), (∑ i ∈ Finset.range (m + 1), a ^ i) := by
  unfold unitPart
  have hfac : ∀ m ∈ Finset.range (n - 1),
      (a ^ (m + 1) - 1) = (∑ i ∈ Finset.range (m + 1), a ^ i) * (a - 1) := by
    intro m _
    exact (geom_sum_mul a (m + 1)).symm
  rw [Finset.prod_congr rfl hfac, Finset.prod_mul_distrib, Finset.prod_const,
    Finset.card_range]
  ring

/-- `a = 1` 处几何和部分不为零：`Σ_{i<k} 1^i = k ≠ 0`。 -/
theorem geom_prod_at_one_ne_zero (n : ℕ) :
    (∏ m ∈ Finset.range (n - 1), (∑ i ∈ Finset.range (m + 1), (1 : ℝ) ^ i)) ≠ 0 := by
  rw [Finset.prod_ne_zero_iff]
  intro m _
  have hk : (∑ i ∈ Finset.range (m + 1), (1 : ℝ) ^ i) = ((m + 1 : ℕ) : ℝ) := by simp
  rw [hk]
  exact_mod_cast Nat.succ_ne_zero m

/-- **`a = 1` 处零点阶恰为 `n−1`**：`cDen = a^{n−1} · (a−1)^{n−1} · G` 且 `G(1) ≠ 0`。 -/
theorem cDen_factor_at_one (a : ℝ) (n : ℕ) :
    cDen a n = a ^ (n - 1) * ((a - 1) ^ (n - 1) *
        ∏ m ∈ Finset.range (n - 1), (∑ i ∈ Finset.range (m + 1), a ^ i)) ∧
      (∏ m ∈ Finset.range (n - 1), (∑ i ∈ Finset.range (m + 1), (1 : ℝ) ^ i)) ≠ 0 := by
  refine ⟨?_, geom_prod_at_one_ne_zero n⟩
  rw [cDen_eq_pow_mul_unit, unitPart_geom a n]

/-- 第 12 阶的冗余因子：`cDen a 12 = a^8 · (a^3 Q₁₂)`（分子前置幂次 `p(12) = 8`）。 -/
theorem cDen_twelve_slack (a : ℝ) : cDen a 12 = a ^ 8 * (a ^ 3 * unitPart a 12) := by
  rw [cDen_eq_pow_mul_unit]
  ring

/-- 第 11 阶的冗余因子：`cDen a 11 = a^8 · (a^2 Q₁₁)`（`p(11) = 8`）。 -/
theorem cDen_eleven_slack (a : ℝ) : cDen a 11 = a ^ 8 * (a ^ 2 * unitPart a 11) := by
  rw [cDen_eq_pow_mul_unit]
  ring

/-- 第 10 阶的冗余因子：`cDen a 10 = a^7 · (a^2 Q₁₀)`（`p(10) = 7`）。 -/
theorem cDen_ten_slack (a : ℝ) : cDen a 10 = a ^ 7 * (a ^ 2 * unitPart a 10) := by
  rw [cDen_eq_pow_mul_unit]
  ring

/-- **第 12 阶约简分母（清分母形式）**：`s₁₂ · (a³ Q₁₂) = −2 b¹¹ P₁₂`。 -/
theorem s12_reduced_cleared (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s12Closed a b * (a ^ 3 * unitPart a 12) = -2 * b ^ 11 * p12Poly a := by
  have hQ : unitPart a 12 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 12
  have hc : cDen a 12 ≠ 0 := by
    rw [cDen_eq_pow_mul_unit]
    exact mul_ne_zero (pow_ne_zero _ ha) hQ
  have hden := s12_denom a b hc
  have hA : s12Closed a b * (a ^ 8 * (a ^ 3 * unitPart a 12)) =
      -2 * a ^ 8 * b ^ 11 * p12Poly a := by
    rw [← cDen_twelve_slack]
    exact hden
  have hB : a ^ 8 * (s12Closed a b * (a ^ 3 * unitPart a 12)) =
      a ^ 8 * (-2 * b ^ 11 * p12Poly a) := by
    calc a ^ 8 * (s12Closed a b * (a ^ 3 * unitPart a 12))
        = s12Closed a b * (a ^ 8 * (a ^ 3 * unitPart a 12)) := by ring
      _ = -2 * a ^ 8 * b ^ 11 * p12Poly a := hA
      _ = a ^ 8 * (-2 * b ^ 11 * p12Poly a) := by ring
  exact mul_left_cancel₀ (pow_ne_zero 8 ha) hB

/-- **第 12 阶约简分母（除法形式）**：`s₁₂ = (−2 b¹¹ P₁₂) / (a³ Q₁₂)`。 -/
theorem s12_reduced (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s12Closed a b = (-2 * b ^ 11 * p12Poly a) / (a ^ 3 * unitPart a 12) := by
  have hQ : unitPart a 12 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 12
  have hden : a ^ 3 * unitPart a 12 ≠ 0 := mul_ne_zero (pow_ne_zero 3 ha) hQ
  rw [eq_div_iff hden]
  exact s12_reduced_cleared a b ha h1 hm

/-- **第 11 阶约简分母（清分母形式）**：`s₁₁ · (a² Q₁₁) = 4 b¹⁰ P₁₁`。 -/
theorem s11_reduced_cleared (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s11Closed a b * (a ^ 2 * unitPart a 11) = 4 * b ^ 10 * p11Poly a := by
  have hQ : unitPart a 11 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 11
  have hc : cDen a 11 ≠ 0 := by
    rw [cDen_eq_pow_mul_unit]
    exact mul_ne_zero (pow_ne_zero _ ha) hQ
  have hden : s11Closed a b * cDen a 11 = 4 * a ^ 8 * b ^ 10 * p11Poly a := by
    unfold s11Closed
    field_simp
  have hA : s11Closed a b * (a ^ 8 * (a ^ 2 * unitPart a 11)) =
      4 * a ^ 8 * b ^ 10 * p11Poly a := by
    rw [← cDen_eleven_slack]
    exact hden
  have hB : a ^ 8 * (s11Closed a b * (a ^ 2 * unitPart a 11)) =
      a ^ 8 * (4 * b ^ 10 * p11Poly a) := by
    calc a ^ 8 * (s11Closed a b * (a ^ 2 * unitPart a 11))
        = s11Closed a b * (a ^ 8 * (a ^ 2 * unitPart a 11)) := by ring
      _ = 4 * a ^ 8 * b ^ 10 * p11Poly a := hA
      _ = a ^ 8 * (4 * b ^ 10 * p11Poly a) := by ring
  exact mul_left_cancel₀ (pow_ne_zero 8 ha) hB

/-- **第 10 阶约简分母（清分母形式）**：`s₁₀ · (a² Q₁₀) = −2 b⁹ P₁₀`。 -/
theorem s10_reduced_cleared (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s10Closed a b * (a ^ 2 * unitPart a 10) = -2 * b ^ 9 * p10Poly a := by
  have hQ : unitPart a 10 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 10
  have hc : cDen a 10 ≠ 0 := by
    rw [cDen_eq_pow_mul_unit]
    exact mul_ne_zero (pow_ne_zero _ ha) hQ
  have hden : s10Closed a b * cDen a 10 = -2 * a ^ 7 * b ^ 9 * p10Poly a := by
    unfold s10Closed
    field_simp
  have hA : s10Closed a b * (a ^ 7 * (a ^ 2 * unitPart a 10)) =
      -2 * a ^ 7 * b ^ 9 * p10Poly a := by
    rw [← cDen_ten_slack]
    exact hden
  have hB : a ^ 7 * (s10Closed a b * (a ^ 2 * unitPart a 10)) =
      a ^ 7 * (-2 * b ^ 9 * p10Poly a) := by
    calc a ^ 7 * (s10Closed a b * (a ^ 2 * unitPart a 10))
        = s10Closed a b * (a ^ 7 * (a ^ 2 * unitPart a 10)) := by ring
      _ = -2 * a ^ 7 * b ^ 9 * p10Poly a := hA
      _ = a ^ 7 * (-2 * b ^ 9 * p10Poly a) := by ring
  exact mul_left_cancel₀ (pow_ne_zero 7 ha) hB

/-- 判决打包：拆分 ＋ 零点集完整化 ＋ 三阶约简分母 ＋ `a = 1`/`a = 0` 的零点阶。 -/
theorem denom_min_verdict :
    (∀ a : ℝ, ∀ n : ℕ, cDen a n = a ^ (n - 1) * unitPart a n)
      ∧ (cDen (0 : ℝ) 12 = 0 ∧ cDen (0 : ℝ) 1 ≠ 0)
      ∧ (cDen (-1 : ℝ) 12 = 0 ∧ cDen (-1 : ℝ) 2 ≠ 0)
      ∧ (cDen (2 : ℝ) 12 = 2048 * unitPart (2 : ℝ) 12)
      ∧ (s12Closed 2 1 = (-2 * p12Poly (2 : ℝ)) / (2 ^ 3 * unitPart (2 : ℝ) 12))
      ∧ (unitPart (0 : ℝ) 12 = -1) := by
  refine ⟨fun a n => cDen_eq_pow_mul_unit a n, ⟨cDen_twelve_at_zero, ?_⟩,
    ⟨cDen_twelve_at_neg_one, ?_⟩, ?_, ?_, ?_⟩
  · rw [cDen_eq_pow_mul_unit]
    norm_num [unitPart]
  · rw [cDen_eq_pow_mul_unit]
    norm_num [unitPart]
  · rw [cDen_eq_pow_mul_unit]
    norm_num
  · have ha : (2 : ℝ) ≠ 0 := by norm_num
    have h1 : (2 : ℝ) ≠ 1 := by norm_num
    have hm : (2 : ℝ) ≠ -1 := by norm_num
    have := s12_reduced (2 : ℝ) 1 ha h1 hm
    simpa using this
  · rw [unitPart_zero]
    norm_num

end MUFPF.KoenigsDenomMinimal
