import MUFPFormalization.MixedTaylorAudit
import MUFPFormalization.MixedOuterBandAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

/-!
# §74 三临界点的有理窗口：`dv` 定号、`Q(c,c)` 定号与不变号具体化

§73 把重数层做成条件式（`Q(c,c) ≠ 0`、`Q(c,c) > 0`），但三个临界点只有数值
定位，库内没有区间界，故 `mixedChar_no_sign_change` 一直挂着假设。本模块用
纯有理数把三个临界点分别夹住，并把 `Q(c,c)` 的符号在窗口上机检：

- **窗口**：`c₁ ∈ (3/10, 31/100)`、`c₂ ∈ (1, 11/10)`、`c₃ ∈ (17/10, 173/100)`。
  六条端点符号（`dv` 在 `6` 个有理点上的符号）以 `h ∈ (3/25, 13/100)` 判定。
- **存在**：三段介值定理各给一个 `dv c = 0` 的窗口内点（`exists_critical_low/mid/high`）。
- **`Q` 定号**：`c₁`、`c₃` 窗口上 `Q(c,c) > 0`（谷），`c₂` 窗口上 `Q(c,c) < 0`（峰）。
  证明只用恒等 `Q(c,c) − Q(a,a) = (c − a)(6(c + a) − 3(4+h))` 与 `Q(1,1) = −1`，
  不依赖导数 API。
- **具体化**：谷窗口给出「存在切根，两侧同正」的无假设实例：对任意实数耦合
  `(b·d)² = −base c`，`mixedChar` 在 `c` 两侧邻域恒正。峰窗口给出两条负面结论：
  任何实数耦合都不以 `c₂` 为根；即便强行截断（取 `q = −base c₂`），`c₂` 两侧也
  必然取负——峰点不能作稳定切根。
-/

namespace MUFPF.MixedCriticalWindowAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedOuterBandAudit (dlmin_gt_three_twenty_fifths dlmin_lt_thirteen_hundredths)
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedDerivativeAudit (dv continuous_dv dv_one_pos dv_two_pos)
open MUFPF.MixedRootBandAudit (mixedBase_neg_between_zero_one mixedBase_pos_between_one
  mixedBase_neg_between_one_add_two)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self mixedQuot_linear mixedQuot_pos_near
  mixedChar_double_factor mixedChar_no_sign_change)

/-! ## §74-a 六个有理点的 `dv` 符号 -/

/-- `dv(3/10) = 7/250 − 47h/100 < 0`（因 `h > 3/25 > 7/117.5`）。 -/
theorem dv_three_tenths_neg : dv ((3 : ℝ) / 10) < 0 := by
  unfold dv
  nlinarith [dlmin_gt_three_twenty_fifths]

/-- `dv(31/100) = 0.065964 − 0.4283h > 0`（因 `h < 13/100`）。 -/
theorem dv_thirty_one_hundredths_pos : 0 < dv ((31 : ℝ) / 100) := by
  unfold dv
  nlinarith [dlmin_lt_thirteen_hundredths]

/-- `dv(11/10) = −0.196 + 0.97h < 0`（因 `h < 13/100`）。 -/
theorem dv_eleven_tenths_neg : dv ((11 : ℝ) / 10) < 0 := by
  unfold dv
  nlinarith [dlmin_lt_thirteen_hundredths]

/-- `dv(17/10) = −0.028 − 0.47h < 0`（因 `h > 0`）。 -/
theorem dv_seventeen_tenths_neg : dv ((17 : ℝ) / 10) < 0 := by
  unfold dv
  nlinarith [dlmin_pos]

/-- `dv(173/100) = 0.096068 − 0.5987h > 0`（因 `h < 13/100`）。 -/
theorem dv_one_seventy_three_hundredths_pos : 0 < dv ((173 : ℝ) / 100) := by
  unfold dv
  nlinarith [dlmin_lt_thirteen_hundredths]

/-- ★ 三个临界点所在的有理窗口端点异号（六条符号的汇总）。 -/
theorem dv_window_endpoint_signs :
    (dv ((3 : ℝ) / 10) < 0 ∧ 0 < dv ((31 : ℝ) / 100)) ∧
      (dv 1 > 0 ∧ dv ((11 : ℝ) / 10) < 0) ∧
      (dv ((17 : ℝ) / 10) < 0 ∧ 0 < dv ((173 : ℝ) / 100)) := by
  refine ⟨⟨dv_three_tenths_neg, dv_thirty_one_hundredths_pos⟩,
    ⟨dv_one_pos, dv_eleven_tenths_neg⟩,
    ⟨dv_seventeen_tenths_neg, dv_one_seventy_three_hundredths_pos⟩⟩

/-! ## §74-b 三个窗口内临界点的存在（介值定理） -/

/-- ★ 下窗口 `(3/10, 31/100)` 内存在 `dv = 0` 的点。 -/
theorem exists_critical_low :
    ∃ c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100), dv c = 0 := by
  have hcont : ContinuousOn dv (Set.Icc ((3 : ℝ) / 10) ((31 : ℝ) / 100)) :=
    continuous_dv.continuousOn
  have himg := intermediate_value_Ioo (show (3 : ℝ) / 10 ≤ (31 : ℝ) / 100 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv ((3 : ℝ) / 10)) (dv ((31 : ℝ) / 100)) :=
    ⟨dv_three_tenths_neg, dv_thirty_one_hundredths_pos⟩
  have h0 := himg hmem
  simpa only [Set.mem_image, Set.mem_Ioo] using h0

/-- ★ 中窗口 `(1, 11/10)` 内存在 `dv = 0` 的点。 -/
theorem exists_critical_mid :
    ∃ c ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10), dv c = 0 := by
  have hcont : ContinuousOn dv (Set.Icc (1 : ℝ) ((11 : ℝ) / 10)) :=
    continuous_dv.continuousOn
  have himg := intermediate_value_Ioo' (show (1 : ℝ) ≤ (11 : ℝ) / 10 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv ((11 : ℝ) / 10)) (dv 1) :=
    ⟨dv_eleven_tenths_neg, dv_one_pos⟩
  have h0 := himg hmem
  simpa only [Set.mem_image, Set.mem_Ioo] using h0

/-- ★ 上窗口 `(17/10, 173/100)` 内存在 `dv = 0` 的点。 -/
theorem exists_critical_high :
    ∃ c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100), dv c = 0 := by
  have hcont : ContinuousOn dv (Set.Icc ((17 : ℝ) / 10) ((173 : ℝ) / 100)) :=
    continuous_dv.continuousOn
  have himg := intermediate_value_Ioo (show (17 : ℝ) / 10 ≤ (173 : ℝ) / 100 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv ((17 : ℝ) / 10)) (dv ((173 : ℝ) / 100)) :=
    ⟨dv_seventeen_tenths_neg, dv_one_seventy_three_hundredths_pos⟩
  have h0 := himg hmem
  simpa only [Set.mem_image, Set.mem_Ioo] using h0

/-! ## §74-c `Q(c,c)` 在三窗口上的符号 -/

/-- ★ 下窗口上 `Q(c,c) > 0`：`Q` 在此单调降，`Q(31/100) = 1.8566 + 2.07h > 0`。 -/
theorem mixedQuot_pos_low {c : ℝ} (h1 : (3 : ℝ) / 10 < c) (h2 : c < (31 : ℝ) / 100) :
    0 < mixedQuot c c := by
  have hQ31 : (0 : ℝ) < mixedQuot ((31 : ℝ) / 100) ((31 : ℝ) / 100) := by
    rw [mixedQuot_self]
    nlinarith [dlmin_pos]
  have hfac : mixedQuot c c - mixedQuot ((31 : ℝ) / 100) ((31 : ℝ) / 100)
      = (c - (31 : ℝ) / 100) * (6 * (c + (31 : ℝ) / 100) - 3 * (4 + dlmin)) := by
    rw [mixedQuot_self, mixedQuot_self]
    ring
  have ha : c - (31 : ℝ) / 100 ≤ 0 := by linarith
  have hb : 6 * (c + (31 : ℝ) / 100) - 3 * (4 + dlmin) ≤ 0 := by
    have hsum : 6 * (c + (31 : ℝ) / 100) < 6 * ((31 : ℝ) / 100 + (31 : ℝ) / 100) := by
      linarith
    have hk : 6 * ((31 : ℝ) / 100 + (31 : ℝ) / 100) < 3 * (4 + dlmin) := by
      nlinarith [dlmin_gt_three_twenty_fifths]
    linarith
  have hprod : (0 : ℝ) ≤ (c - (31 : ℝ) / 100) *
      (6 * (c + (31 : ℝ) / 100) - 3 * (4 + dlmin)) :=
    mul_nonneg_of_nonpos_of_nonpos ha hb
  linarith

/-- ★ 上窗口上 `Q(c,c) > 0`：`Q` 在此单调升，`Q(17/10) = 1.94 − 2.1h > 0`。 -/
theorem mixedQuot_pos_high {c : ℝ} (h1 : (17 : ℝ) / 10 < c) (h2 : c < (173 : ℝ) / 100) :
    0 < mixedQuot c c := by
  have hQ17 : (0 : ℝ) < mixedQuot ((17 : ℝ) / 10) ((17 : ℝ) / 10) := by
    rw [mixedQuot_self]
    nlinarith [dlmin_lt_thirteen_hundredths]
  have hfac : mixedQuot c c - mixedQuot ((17 : ℝ) / 10) ((17 : ℝ) / 10)
      = (c - (17 : ℝ) / 10) * (6 * (c + (17 : ℝ) / 10) - 3 * (4 + dlmin)) := by
    rw [mixedQuot_self, mixedQuot_self]
    ring
  have ha : 0 < c - (17 : ℝ) / 10 := by linarith
  have hb : 0 < 6 * (c + (17 : ℝ) / 10) - 3 * (4 + dlmin) := by
    have hsum : 6 * ((17 : ℝ) / 10 + (17 : ℝ) / 10) < 6 * (c + (17 : ℝ) / 10) := by
      linarith
    have hk : 3 * (4 + dlmin) < 6 * ((17 : ℝ) / 10 + (17 : ℝ) / 10) := by
      nlinarith [dlmin_lt_thirteen_hundredths]
    linarith
  have hprod : 0 < (c - (17 : ℝ) / 10) *
      (6 * (c + (17 : ℝ) / 10) - 3 * (4 + dlmin)) :=
    mul_pos ha hb
  linarith

/-- ★ 中窗口上 `Q(c,c) < 0`：`Q(1,1) = −1` 精确，且窗口内增量不超过 `0.024`。 -/
theorem mixedQuot_neg_mid {c : ℝ} (h1 : 1 < c) (h2 : c < (11 : ℝ) / 10) :
    mixedQuot c c < 0 := by
  have hfac : mixedQuot c c = -1 + (c - 1) * (6 * (c + 1) - 3 * (4 + dlmin)) := by
    rw [mixedQuot_self]
    ring
  have ha : 0 < c - 1 := by linarith
  have ha' : c - 1 < 1 / 10 := by linarith
  have hb : 6 * (c + 1) - 3 * (4 + dlmin) < 0.24 := by
    have hsum : 6 * (c + 1) < 6 * ((11 : ℝ) / 10 + 1) := by linarith
    have hk : (12.36 : ℝ) < 3 * (4 + dlmin) := by
      nlinarith [dlmin_gt_three_twenty_fifths]
    linarith
  have hprod : (c - 1) * (6 * (c + 1) - 3 * (4 + dlmin)) < 0.024 := by
    have hs1 : (c - 1) * (6 * (c + 1) - 3 * (4 + dlmin)) ≤ (c - 1) * 0.24 :=
      mul_le_mul_of_nonneg_left (le_of_lt hb) (le_of_lt ha)
    have hs2 : (c - 1) * 0.24 ≤ (1 / 10) * 0.24 :=
      mul_le_mul_of_nonneg_right (le_of_lt ha') (by norm_num)
    linarith
  linarith

/-- ★ 三窗口 `Q(c,c)` 符号汇总（下正、中负、上正）。 -/
theorem mixedQuot_sign_on_windows :
    (∀ c : ℝ, (3 : ℝ) / 10 < c → c < (31 : ℝ) / 100 → 0 < mixedQuot c c) ∧
      (∀ c : ℝ, 1 < c → c < (11 : ℝ) / 10 → mixedQuot c c < 0) ∧
      (∀ c : ℝ, (17 : ℝ) / 10 < c → c < (173 : ℝ) / 100 → 0 < mixedQuot c c) :=
  ⟨fun _ h1 h2 => mixedQuot_pos_low h1 h2,
   fun _ h1 h2 => mixedQuot_neg_mid h1 h2,
   fun _ h1 h2 => mixedQuot_pos_high h1 h2⟩

/-! ## §74-d 谷窗口：切根与不变号的无假设实例 -/

/-- ★★ **下谷窗口的切根实例**：存在 `c ∈ (3/10, 31/100)`，`dv c = 0`、`base c < 0`
    且对任意实数耦合 `(b·d)² = −base c`，`mixedChar` 在 `c` 两侧邻域恒正。 -/
theorem low_window_tangent_no_sign_change :
    ∃ c : ℝ, (3 : ℝ) / 10 < c ∧ c < (31 : ℝ) / 100 ∧ dv c = 0 ∧ mixedBase c < 0 ∧
      0 < mixedQuot c c ∧
      ∀ b d : ℝ, (b * d) ^ 2 = -mixedBase c →
        ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, t ≠ c → |t - c| < δ → 0 < mixedChar t b d := by
  obtain ⟨c, hc, hz⟩ := exists_critical_low
  have hbase : mixedBase c < 0 :=
    mixedBase_neg_between_zero_one (by linarith [hc.1]) (by linarith [hc.2])
  have hQ : 0 < mixedQuot c c := mixedQuot_pos_low hc.1 hc.2
  refine ⟨c, hc.1, hc.2, hz, hbase, hQ, ?_⟩
  intro b d hq
  have hzero : mixedChar c b d = 0 := by
    unfold mixedChar
    rw [hq]
    ring
  exact mixedChar_no_sign_change c b d hz hzero hQ

/-- ★★ **上谷窗口的切根实例**：与下窗口同型，`c ∈ (17/10, 173/100)`。 -/
theorem high_window_tangent_no_sign_change :
    ∃ c : ℝ, (17 : ℝ) / 10 < c ∧ c < (173 : ℝ) / 100 ∧ dv c = 0 ∧ mixedBase c < 0 ∧
      0 < mixedQuot c c ∧
      ∀ b d : ℝ, (b * d) ^ 2 = -mixedBase c →
        ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, t ≠ c → |t - c| < δ → 0 < mixedChar t b d := by
  obtain ⟨c, hc, hz⟩ := exists_critical_high
  have hlt : 1 + dlmin < c := by linarith [dlmin_lt_thirteen_hundredths, hc.1]
  have hbase : mixedBase c < 0 := mixedBase_neg_between_one_add_two hlt (by linarith [hc.2])
  have hQ : 0 < mixedQuot c c := mixedQuot_pos_high hc.1 hc.2
  refine ⟨c, hc.1, hc.2, hz, hbase, hQ, ?_⟩
  intro b d hq
  have hzero : mixedChar c b d = 0 := by
    unfold mixedChar
    rw [hq]
    ring
  exact mixedChar_no_sign_change c b d hz hzero hQ

/-! ## §74-e 峰窗口：实数耦合不可达，强行截断必变号 -/

/-- ★ **峰点与任何实数耦合都不成根**：`c₂` 处 `base > 0`，故 `q = −base < 0`，
    而 `(b·d)² ≥ 0`。 -/
theorem mid_window_not_root {c : ℝ} (h1 : 1 < c) (h2 : c < (11 : ℝ) / 10)
    (hz : dv c = 0) (b d : ℝ) : mixedChar c b d ≠ 0 := by
  have hlt : c < 1 + dlmin := by linarith [dlmin_gt_three_twenty_fifths, h2]
  have hbase : 0 < mixedBase c := mixedBase_pos_between_one h1 hlt
  intro hzero
  unfold mixedChar at hzero
  have hsq : (b * d) ^ 2 = -mixedBase c := by linarith
  have hnonneg : (0 : ℝ) ≤ (b * d) ^ 2 := sq_nonneg _
  linarith

/-- ★ `Q(c,c) < 0` 时有邻域使 `Q(t,c) < 0`（`Q` 的精确线性化 + 两个绝对值界）。 -/
theorem mixedQuot_neg_near {c : ℝ} (hQ : mixedQuot c c < 0) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, |t - c| < δ → mixedQuot t c < 0 := by
  have hQpos : 0 < |mixedQuot c c| := abs_pos.mpr (ne_of_lt hQ)
  have hden : 0 < 2 * (|4 * c - (4 + dlmin)| + 1) := by
    have h := abs_nonneg (4 * c - (4 + dlmin))
    nlinarith
  refine ⟨min 1 (|mixedQuot c c| / (2 * (|4 * c - (4 + dlmin)| + 1))),
    lt_min one_pos (div_pos hQpos hden), ?_⟩
  intro t ht
  have h1 : |t - c| < 1 := lt_of_lt_of_le ht (min_le_left _ _)
  have h2 : |t - c| < |mixedQuot c c| / (2 * (|4 * c - (4 + dlmin)| + 1)) :=
    lt_of_lt_of_le ht (min_le_right _ _)
  have h3 : |t + 3 * c - (4 + dlmin)| ≤ |t - c| + |4 * c - (4 + dlmin)| := by
    have heq : t + 3 * c - (4 + dlmin) = (t - c) + (4 * c - (4 + dlmin)) := by ring
    rw [heq]
    exact abs_add_le _ _
  have h4 : |t + 3 * c - (4 + dlmin)| ≤ 1 + |4 * c - (4 + dlmin)| := by linarith
  have hB : 0 < 1 + |4 * c - (4 + dlmin)| := by
    have h := abs_nonneg (4 * c - (4 + dlmin))
    linarith
  have h5 : |(t - c) * (t + 3 * c - (4 + dlmin))| ≤
      |t - c| * (1 + |4 * c - (4 + dlmin)|) := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left h4 (abs_nonneg _)
  have h6 : |t - c| * (1 + |4 * c - (4 + dlmin)|) < |mixedQuot c c| / 2 := by
    have hmul := mul_lt_mul_of_pos_right h2 hB
    have heq : |mixedQuot c c| / (2 * (|4 * c - (4 + dlmin)| + 1)) *
        (1 + |4 * c - (4 + dlmin)|) = |mixedQuot c c| / 2 := by
      field_simp
      ring
    linarith [hmul, heq.le, heq.ge]
  have h7 : (t - c) * (t + 3 * c - (4 + dlmin)) ≤ |mixedQuot c c| / 2 :=
    le_trans (le_abs_self _) (le_trans h5 (le_of_lt h6))
  have hlin := mixedQuot_linear t c
  have habs : |mixedQuot c c| = -mixedQuot c c := abs_of_neg hQ
  linarith

/-- ★★ **峰点强行截断必变号**：取 `q = −base c₂` 时 `c` 本身就是根，但任意
    小邻域内都有使 `mixedChar` 取负的点——峰点不能作稳定切根。 -/
theorem mid_peak_flips_negative {c : ℝ} (h1 : 1 < c) (h2 : c < (11 : ℝ) / 10)
    (hz : dv c = 0) (b d : ℝ) (hq : (b * d) ^ 2 = -mixedBase c) :
    ∀ δ : ℝ, 0 < δ → ∃ t : ℝ, t ≠ c ∧ |t - c| < δ ∧ mixedChar t b d < 0 := by
  have hQ : mixedQuot c c < 0 := mixedQuot_neg_mid h1 h2
  obtain ⟨ε, hε, hεneg⟩ := mixedQuot_neg_near hQ
  intro δ hδ
  have hmin : 0 < min δ ε := lt_min hδ hε
  set r : ℝ := min δ ε / 2 with hr
  have hrpos : 0 < r := by rw [hr]; linarith
  have hrδ : r < δ := by rw [hr]; linarith [min_le_left δ ε]
  have hrε : r < ε := by rw [hr]; linarith [min_le_right δ ε]
  have hczero : mixedChar c b d = 0 := by
    unfold mixedChar
    rw [hq]
    ring
  have hfac := mixedChar_double_factor (c + r) c b d hz
  have hval : mixedQuot (c + r) c < 0 := by
    apply hεneg
    rw [add_sub_cancel_left, abs_of_pos hrpos]
    exact hrε
  have hr2 : 0 < ((c + r) - c) ^ 2 := by
    rw [add_sub_cancel_left]
    exact sq_pos_of_pos hrpos
  have hprod : ((c + r) - c) ^ 2 * mixedQuot (c + r) c < 0 :=
    mul_neg_of_pos_of_neg hr2 hval
  refine ⟨c + r, ?_, ?_, ?_⟩
  · intro hc
    linarith
  · rw [add_sub_cancel_left, abs_of_pos hrpos]
    exact hrδ
  · linarith

/-! ## §74-f 判决 -/

/-- ★★★ **§74 判决**：三个临界点被三段有理窗口夹住，且
    (1) 下窗口存在谷点切根且两侧恒正；
    (2) 上窗口存在谷点切根且两侧恒正；
    (3) 中窗口是峰：实数耦合不成根，强行截断必变号。 -/
theorem mixed_critical_window_verdict :
    (∃ c : ℝ, (3 : ℝ) / 10 < c ∧ c < (31 : ℝ) / 100 ∧ dv c = 0 ∧ mixedBase c < 0 ∧
        0 < mixedQuot c c ∧
        ∀ b d : ℝ, (b * d) ^ 2 = -mixedBase c →
          ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, t ≠ c → |t - c| < δ → 0 < mixedChar t b d) ∧
      (∃ c : ℝ, (17 : ℝ) / 10 < c ∧ c < (173 : ℝ) / 100 ∧ dv c = 0 ∧ mixedBase c < 0 ∧
        0 < mixedQuot c c ∧
        ∀ b d : ℝ, (b * d) ^ 2 = -mixedBase c →
          ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, t ≠ c → |t - c| < δ → 0 < mixedChar t b d) ∧
      (∀ c : ℝ, 1 < c → c < (11 : ℝ) / 10 → dv c = 0 →
        (∀ b d : ℝ, mixedChar c b d ≠ 0) ∧ mixedQuot c c < 0) := by
  refine ⟨low_window_tangent_no_sign_change, high_window_tangent_no_sign_change, ?_⟩
  intro c h1 h2 hz
  exact ⟨fun b d => mid_window_not_root h1 h2 hz b d, mixedQuot_neg_mid h1 h2⟩

end MUFPF.MixedCriticalWindowAudit
