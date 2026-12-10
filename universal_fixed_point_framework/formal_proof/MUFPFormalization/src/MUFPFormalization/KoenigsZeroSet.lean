/-
  MUFPF · 第 335 批：负支零点集不重叠（`s₅`／`s₆` 在 `a < 0` 的零点被唯一钉死）

  第 334 批（`KoenigsNegBranch.lean`）给出五阶、六阶分子在 `ℝ` 上各恰有一个实根，
  但只证明「分子有唯一零点」，没证明「`s₅`／`s₆` 在该区间内恰好就取这个零点」——
  因为 `s₅ = 分子 / cDen a 5`，还需分母在同一区间内不为零（§282.8 第 2 条留的缺口）。

  本批补上这一段：两个负区间的 `a` 都不在 `{0, ±1}` 上，故由 §333 的
  `cDen_ne_zero_of_ne_pm_one` 直接得 `cDen a n ≠ 0`（任意阶）。于是

    `s₅ a b = 0 ↔ 7a³ + 2a + 3 = 0`、`s₆ a b = 0 ↔ 21a⁷ + 7a⁵ + 14a⁴ + 14a³ + 3a + 1 = 0`

  在各自区间上成立（一般档只需 `a ∉ {0, ±1}`、`b ≠ 0`）。与第 334 批的 `∃!` 合成，
  得 `s₅`／`s₆` 在负支**恰有一个零点且位置已知** —— 零点集从「空白」变为「单点」。

  同时给出控制性结论：`cDen 0 n = 0`（`n ≥ 2`，本批机检），与 §278 已机检的
  `cDen 1 n = 0`（`n ≥ 2`）、`cDen (−1) n = 0`（`n ≥ 3`）一起，说明「`a ∉ {0, ±1}`」
  这条前提不能去掉。`b ≠ 0` 同样是必要前提：`b = 0` 时分子整体为零、`s₅`／`s₆` 恒取零。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsFifth
import MUFPFormalization.KoenigsNegBranch

namespace MUFPF.KoenigsZeroSet

open Set
open MUFPF.KoenigsFifth
open MUFPF.KoenigsNegBranch
open MUFPF.KoenigsDenom

/-- 五阶区间不含 `0`。 -/
theorem five_interval_ne_zero {a : ℝ} (h : a ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ)) : a ≠ 0 := by
  rintro rfl
  have h2 : (0 : ℝ) ≤ -5 / 8 := h.2
  norm_num at h2

/-- 五阶区间不含 `1`。 -/
theorem five_interval_ne_one {a : ℝ} (h : a ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ)) : a ≠ 1 := by
  rintro rfl
  have h1 : (-11 / 16 : ℝ) ≤ 1 := h.1
  have h2 : (1 : ℝ) ≤ -5 / 8 := h.2
  norm_num at h2

/-- 五阶区间不含 `−1`。 -/
theorem five_interval_ne_neg_one {a : ℝ} (h : a ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ)) :
    a ≠ -1 := by
  rintro rfl
  have h1 : (-11 / 16 : ℝ) ≤ -1 := h.1
  norm_num at h1

/-- 六阶区间不含 `0`。 -/
theorem six_interval_ne_zero {a : ℝ} (h : a ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ)) : a ≠ 0 := by
  rintro rfl
  have h2 : (0 : ℝ) ≤ -1 / 4 := h.2
  norm_num at h2

/-- 六阶区间不含 `1`。 -/
theorem six_interval_ne_one {a : ℝ} (h : a ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ)) : a ≠ 1 := by
  rintro rfl
  have h2 : (1 : ℝ) ≤ -1 / 4 := h.2
  norm_num at h2

/-- 六阶区间不含 `−1`。 -/
theorem six_interval_ne_neg_one {a : ℝ} (h : a ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ)) :
    a ≠ -1 := by
  rintro rfl
  have h1 : (-9 / 32 : ℝ) ≤ -1 := h.1
  norm_num at h1

/-- 五阶区间上累积分母非零（任意阶）。 -/
theorem cDen_five_interval_ne_zero (a : ℝ) (n : ℕ)
    (h : a ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ)) : cDen a n ≠ 0 :=
  cDen_ne_zero_of_ne_pm_one a (five_interval_ne_zero h) (five_interval_ne_one h)
    (five_interval_ne_neg_one h) n

/-- 六阶区间上累积分母非零（任意阶）。 -/
theorem cDen_six_interval_ne_zero (a : ℝ) (n : ℕ)
    (h : a ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ)) : cDen a n ≠ 0 :=
  cDen_ne_zero_of_ne_pm_one a (six_interval_ne_zero h) (six_interval_ne_one h)
    (six_interval_ne_neg_one h) n

/-- **一般档零点等价**：`a ∉ {0, ±1}`、`b ≠ 0` 时 `s₅` 的零点恰是五阶分子的零点。 -/
theorem s5Closed_zero_iff_of_ne_pm_one (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1)
    (hb : b ≠ 0) : s5Closed a b = 0 ↔ fivePoly a = 0 := by
  have hc : cDen a 5 ≠ 0 := cDen_ne_zero_of_ne_pm_one a ha h1 hm 5
  have hleft : 2 * a ^ 3 * b ^ 4 ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 3 ha)) (pow_ne_zero 4 hb)
  have hpoly : 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) = 0 ↔
      7 * a ^ 3 + 2 * a + 3 = 0 := by
    constructor
    · intro h
      rcases mul_eq_zero.mp h with h' | h'
      · exact absurd h' hleft
      · exact h'
    · intro h
      rw [h, mul_zero]
  constructor
  · intro hz
    rcases (s5Closed_eq_zero_iff a b).mp hz with h | h
    · exact hpoly.mp h
    · exact absurd h hc
  · intro hp
    exact (s5Closed_eq_zero_iff a b).mpr (Or.inl (hpoly.mpr hp))

/-- **一般档零点等价**：`s₆` 的零点恰是六阶分子的零点。 -/
theorem s6Closed_zero_iff_of_ne_pm_one (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1)
    (hb : b ≠ 0) : s6Closed a b = 0 ↔ sixPoly a = 0 := by
  have hc : cDen a 6 ≠ 0 := cDen_ne_zero_of_ne_pm_one a ha h1 hm 6
  have hleft : -2 * a ^ 3 * b ^ 5 ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero 3 ha)) (pow_ne_zero 5 hb)
  have hpoly : -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) = 0 ↔
      21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1 = 0 := by
    constructor
    · intro h
      rcases mul_eq_zero.mp h with h' | h'
      · exact absurd h' hleft
      · exact h'
    · intro h
      rw [h, mul_zero]
  constructor
  · intro hz
    rcases (s6Closed_eq_zero_iff a b).mp hz with h | h
    · exact hpoly.mp h
    · exact absurd h hc
  · intro hp
    exact (s6Closed_eq_zero_iff a b).mpr (Or.inl (hpoly.mpr hp))

/-- 五阶区间上的零点等价（去掉「`a ∉ {0, ±1}`」的显式假设，由区间自动给出）。 -/
theorem s5Closed_zero_iff_on_five_interval (a b : ℝ)
    (h : a ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ)) (hb : b ≠ 0) :
    s5Closed a b = 0 ↔ fivePoly a = 0 :=
  s5Closed_zero_iff_of_ne_pm_one a b (five_interval_ne_zero h) (five_interval_ne_one h)
    (five_interval_ne_neg_one h) hb

/-- 六阶区间上的零点等价。 -/
theorem s6Closed_zero_iff_on_six_interval (a b : ℝ)
    (h : a ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ)) (hb : b ≠ 0) :
    s6Closed a b = 0 ↔ sixPoly a = 0 :=
  s6Closed_zero_iff_of_ne_pm_one a b (six_interval_ne_zero h) (six_interval_ne_one h)
    (six_interval_ne_neg_one h) hb

/-- **`s₅` 在负支恰有一个零点**（位置即五阶分子的唯一实根）。 -/
theorem s5Closed_unique_zero_on_interval (b : ℝ) (hb : b ≠ 0) :
    ∃! x : ℝ, x ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ) ∧ s5Closed x b = 0 := by
  obtain ⟨x, ⟨hxmem, hx0⟩, huniq⟩ := fivePoly_root_bracket
  refine ⟨x, ⟨hxmem, ?_⟩, ?_⟩
  · exact (s5Closed_zero_iff_on_five_interval x b hxmem hb).mpr hx0
  · rintro y ⟨hymem, hy0⟩
    exact huniq y ⟨hymem, (s5Closed_zero_iff_on_five_interval y b hymem hb).mp hy0⟩

/-- **`s₆` 在负支恰有一个零点**。 -/
theorem s6Closed_unique_zero_on_interval (b : ℝ) (hb : b ≠ 0) :
    ∃! x : ℝ, x ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ) ∧ s6Closed x b = 0 := by
  obtain ⟨x, ⟨hxmem, hx0⟩, huniq⟩ := sixPoly_root_bracket
  refine ⟨x, ⟨hxmem, ?_⟩, ?_⟩
  · exact (s6Closed_zero_iff_on_six_interval x b hxmem hb).mpr hx0
  · rintro y ⟨hymem, hy0⟩
    exact huniq y ⟨hymem, (s6Closed_zero_iff_on_six_interval y b hymem hb).mp hy0⟩

/-- 控制：`a = 0` 且 `n ≥ 2` 时累积分母为零（故前提 `a ≠ 0` 不能去掉；`n = 1` 时 `cDen 0 1 = 1`）。 -/
theorem cDen_zero_at_zero (n : ℕ) (hn : 2 ≤ n) : cDen (0 : ℝ) n = 0 := by
  induction n, hn using Nat.le_induction with
  | base => simpa using cDen_two (0 : ℝ)
  | succ k _hk ih =>
      rw [cDen_succ (0 : ℝ) (n := k) (by omega : 1 ≤ k)]
      have hz : (0 : ℝ) ^ (k + 1) = 0 := zero_pow (by omega : k + 1 ≠ 0)
      simp [hz]

end MUFPF.KoenigsZeroSet
