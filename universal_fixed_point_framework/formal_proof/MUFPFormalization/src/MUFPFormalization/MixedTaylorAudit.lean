import MUFPFormalization.MixedEdgeBandAudit
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Algebra.Polynomial.Div
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

/-!
# §73 多项式层重数：二阶 Taylor 显式余项、双根与局部不变号

§72 把「切根 ⟺ 驻点」做成了点态等价，但遗留三格：多项式层二重根
（`(X − C c)² ∣ mixedPoly`）、切根两侧同号的解析版、商式与谷深的关系。
本模块补齐：

- **显式二阶 Taylor**：对任意 `t`、`c`，
  `base t = base c + (t − c)·dv c + (t − c)²·Q(t,c)`，
  `Q(t,c) = t² + (2c − (4+h))t + (3c² − 2(4+h)c + (5+3h))` 是显式二次余项。
  这不是近似：四点闭式完全相同，余项对一切 `(t,c)` 精确成立。
- **双根**：`dv c = 0` 时 `base t − base c = (t − c)²·Q(t,c)`；代入 `q = −base c`
  得 `mixedChar t b d − mixedChar c b d = (t − c)²·Q(t,c)`（与 `b`、`d` 无关）。
- **多项式层**：`mixedPoly q := X⁴ − (4+h)X³ + (5+3h)X² − (2+2h)X + q`；
  `dv c = 0 ⟹ (X − C c)² ∣ mixedPoly (−base c)`，商式即 `Q` 的多项式化。
  再加 `Q(c,c) ≠ 0` 就把 `rootMultiplicity c (mixedPoly …)` 钉成 `2`（恰二重，非三重）。
- **局部不变号**：`dv c = 0`、`mixedChar c b d = 0`、`Q(c,c) > 0` 时，
  存在 `δ > 0` 使 `0 < |t − c| < δ` 内 `mixedChar t b d > 0`：切根两侧同号首获解析证明。

`Q(c,c) = 6c² − 3(4+h)c + (5+3h)` 是重数层的「谷深曲率」：`Q(c,c) > 0` 为谷、
`Q(c,c) < 0` 为峰（`c₂` 处为负，故峰点不能作实数切根）。
-/

namespace MUFPF.MixedTaylorAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (dlmin_lt_half)
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedDerivativeAudit (dv dv_zero dv_two)
open MUFPF.MixedRootBandAudit (mixedBase_zero mixedBase_half)
open Polynomial

/-! ## §73-a 显式二阶 Taylor（对一切 `(t,c)` 精确） -/

/-- 二次余项 `Q(t,c)`：`(base t − base c)` 去掉一阶项后除以 `(t−c)²` 的商。 -/
noncomputable def mixedQuot (t c : ℝ) : ℝ :=
  t ^ 2 + (2 * c - (4 + dlmin)) * t + (3 * c ^ 2 - 2 * (4 + dlmin) * c + (5 + 3 * dlmin))

/-- ★★ **显式二阶 Taylor 恒等式**（无任何假设）：
    `base t = base c + (t − c)·dv c + (t − c)²·Q(t,c)`。 -/
theorem mixedBase_taylor (t c : ℝ) :
    mixedBase t = mixedBase c + (t - c) * dv c + (t - c) ^ 2 * mixedQuot t c := by
  unfold mixedBase dv mixedQuot
  ring

/-- ★★ **驻点处只剩二次项**：`dv c = 0 ⟹ base t − base c = (t − c)²·Q(t,c)`。 -/
theorem mixedBase_double_factor (t c : ℝ) (hc : dv c = 0) :
    mixedBase t - mixedBase c = (t - c) ^ 2 * mixedQuot t c := by
  rw [mixedBase_taylor t c, hc]
  ring

/-- ★★ **特征式的双因子形式**：加性常数抵消，增量仍只由 `(t − c)²·Q` 决定。 -/
theorem mixedChar_double_factor (t c b d : ℝ) (hc : dv c = 0) :
    mixedChar t b d - mixedChar c b d = (t - c) ^ 2 * mixedQuot t c := by
  unfold mixedChar
  have h := mixedBase_double_factor t c hc
  linarith

/-! ## §73-b 余项的两个闭式：顶点值、精确线性化 -/

/-- ★ 余项在顶点处的值（「谷深曲率」）：`Q(c,c) = 6c² − 3(4+h)c + (5+3h)`。 -/
theorem mixedQuot_self (c : ℝ) :
    mixedQuot c c = 6 * c ^ 2 - 3 * (4 + dlmin) * c + (5 + 3 * dlmin) := by
  unfold mixedQuot
  ring

/-- ★ **余项的精确线性化**：`Q(t,c) = Q(c,c) + (t − c)(t + 3c − (4+h))`
    （定号只需 `|t − c|` 与 `|4c − (4+h)|` 两个量）。 -/
theorem mixedQuot_linear (t c : ℝ) :
    mixedQuot t c = mixedQuot c c + (t - c) * (t + 3 * c - (4 + dlmin)) := by
  unfold mixedQuot
  ring

/-! ## §73-c 多项式层：`mixedPoly`、双根与重数恰为 2 -/

/-- 特征式的多项式本体（`q` 即加性常数 `(b*d)^2`）：
    `X⁴ − (4+h)X³ + (5+3h)X² − (2+2h)X + q`。 -/
noncomputable def mixedPoly (q : ℝ) : ℝ[X] :=
  X ^ 4 - C (4 + dlmin) * X ^ 3 + C (5 + 3 * dlmin) * X ^ 2 - C (2 + 2 * dlmin) * X + C q

/-- 多项式化后的余项 `Q`：`X² + (2c − (4+h))X + (3c² − 2(4+h)c + (5+3h))`。 -/
noncomputable def mixedQuotPoly (c : ℝ) : ℝ[X] :=
  X ^ 2 + C (2 * c - (4 + dlmin)) * X +
    C (3 * c ^ 2 - 2 * (4 + dlmin) * c + (5 + 3 * dlmin))

/-- `mixedPoly` 在 `t` 处的取值就是 `base t + q`。 -/
theorem mixedPoly_eval (q t : ℝ) : (mixedPoly q).eval t = mixedBase t + q := by
  simp only [mixedPoly, Polynomial.eval_add, Polynomial.eval_sub, Polynomial.eval_mul,
    Polynomial.eval_pow, Polynomial.eval_X, Polynomial.eval_C]
  unfold mixedBase
  ring

/-- `mixedQuotPoly` 在 `t` 处的取值就是 `Q(t,c)`。 -/
theorem mixedQuotPoly_eval (c t : ℝ) : (mixedQuotPoly c).eval t = mixedQuot t c := by
  simp only [mixedQuotPoly, Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_pow,
    Polynomial.eval_X, Polynomial.eval_C]
  unfold mixedQuot
  ring

/-- ★ **`mixedPoly` 恒不为零多项式**（若为零则 `base` 在两个不同点同值，与 `base(1/2)≠base(0)` 矛盾）。 -/
theorem mixedPoly_ne_zero (q : ℝ) : mixedPoly q ≠ 0 := by
  intro h
  have h0 : mixedBase (0 : ℝ) + q = 0 := by
    rw [← mixedPoly_eval q 0, h]
    simp
  have hh : mixedBase (1 / 2) + q = 0 := by
    rw [← mixedPoly_eval q (1 / 2), h]
    simp
  have hbase : mixedBase (1 / 2) = mixedBase 0 := by linarith
  rw [mixedBase_zero, mixedBase_half] at hbase
  have hpos : (0 : ℝ) < 3 / 16 + 3 * dlmin / 8 := by linarith [dlmin_pos]
  linarith

/-- ★★ **多项式层的双因子分解**：`dv c = 0 ⟹ mixedPoly (−base c) = (X − C c)²·Q_c`。 -/
theorem mixedPoly_double_factor_poly (c : ℝ) (hc : dv c = 0) :
    mixedPoly (-mixedBase c) = (X - C c) ^ 2 * mixedQuotPoly c := by
  apply Polynomial.funext
  intro t
  simp only [mixedPoly_eval, mixedQuotPoly_eval, Polynomial.eval_mul, Polynomial.eval_pow,
    Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_C]
  exact mixedBase_double_factor t c hc

/-- ★★ **§72.7 第一格闭合**：`dv c = 0 ⟹ (X − C c)² ∣ mixedPoly (−base c)`。 -/
theorem mixedPoly_double_dvd (c : ℝ) (hc : dv c = 0) :
    (X - C c) ^ 2 ∣ mixedPoly (-mixedBase c) :=
  ⟨mixedQuotPoly c, mixedPoly_double_factor_poly c hc⟩

/-- 商式在顶点处非零（即「恰二重」的判据，与 `Q(c,c) ≠ 0` 同义）。 -/
theorem mixedQuotPoly_eval_ne (c : ℝ) (hQ : mixedQuot c c ≠ 0) :
    (mixedQuotPoly c).eval c ≠ 0 := by
  rw [mixedQuotPoly_eval]
  exact hQ

/-- ★★★ **根重数恰为 2**：`dv c = 0` 且 `Q(c,c) ≠ 0` 时
    `rootMultiplicity c (mixedPoly (−base c)) = 2`（二重而非三重）。 -/
theorem mixedPoly_rootMultiplicity_eq_two (c : ℝ) (hc : dv c = 0)
    (hQ : mixedQuot c c ≠ 0) :
    (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 := by
  have hp : mixedPoly (-mixedBase c) ≠ 0 := mixedPoly_ne_zero _
  refine le_antisymm ?_ ?_
  · rw [Polynomial.rootMultiplicity_le_iff hp c 2]
    intro hcube
    obtain ⟨R, hR⟩ := hcube
    have hQne : (mixedQuotPoly c).eval c ≠ 0 := mixedQuotPoly_eval_ne c hQ
    have heq : (X - C c) ^ 2 * mixedQuotPoly c = (X - C c) ^ 2 * ((X - C c) * R) := by
      rw [← mixedPoly_double_factor_poly c hc, hR]
      ring
    have hcx : mixedQuotPoly c = (X - C c) * R :=
      mul_left_cancel₀ (pow_ne_zero 2 (X_sub_C_ne_zero c)) heq
    apply hQne
    rw [hcx, Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_C]
    simp
  · rw [Polynomial.le_rootMultiplicity_iff hp]
    exact mixedPoly_double_dvd c hc

/-! ## §73-d 局部不变号：切根两侧同号的解析版 -/

/-- 定号用的尺度 `B(c) = |4c − (4+h)| + 2`（`≥ 2`，故必正）。 -/
noncomputable def nearBound (c : ℝ) : ℝ := |4 * c - (4 + dlmin)| + 2

/-- `nearBound` 恒正。 -/
theorem nearBound_pos (c : ℝ) : 0 < nearBound c := by
  unfold nearBound
  have := abs_nonneg (4 * c - (4 + dlmin))
  linarith

/-- ★ **余项在顶点邻域内保持符号**：`Q(c,c) > 0 ⟹ ∃δ>0, |t−c|<δ ⟹ 0 < Q(t,c)`。 -/
theorem mixedQuot_pos_near (c : ℝ) (hQ : 0 < mixedQuot c c) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, |t - c| < δ → 0 < mixedQuot t c := by
  have hBpos : 0 < nearBound c := nearBound_pos c
  have hqdiv : 0 < mixedQuot c c / (2 * nearBound c) :=
    div_pos hQ (by linarith [hBpos])
  have hδpos : 0 < min 1 (mixedQuot c c / (2 * nearBound c)) :=
    lt_min one_pos hqdiv
  refine ⟨min 1 (mixedQuot c c / (2 * nearBound c)), hδpos, ?_⟩
  intro t ht
  have h1 : |t - c| < 1 := lt_of_lt_of_le ht (min_le_left 1 _)
  have h2 : |t - c| < mixedQuot c c / (2 * nearBound c) :=
    lt_of_lt_of_le ht (min_le_right _ _)
  have hsplit : t + 3 * c - (4 + dlmin) = (t - c) + (4 * c - (4 + dlmin)) := by ring
  have h3 : |t + 3 * c - (4 + dlmin)| ≤ |t - c| + |4 * c - (4 + dlmin)| := by
    rw [hsplit]
    exact abs_add_le _ _
  have h4 : |t + 3 * c - (4 + dlmin)| < nearBound c := by
    have : |t - c| + |4 * c - (4 + dlmin)| < nearBound c := by
      unfold nearBound
      linarith
    exact lt_of_le_of_lt h3 this
  have hmul : |(t - c) * (t + 3 * c - (4 + dlmin))| =
      |t - c| * |t + 3 * c - (4 + dlmin)| := abs_mul _ _
  have h5 : |(t - c) * (t + 3 * c - (4 + dlmin))| ≤ mixedQuot c c / 2 := by
    rw [hmul]
    have h6 : |t - c| * |t + 3 * c - (4 + dlmin)| ≤
        (mixedQuot c c / (2 * nearBound c)) * nearBound c :=
      mul_le_mul (le_of_lt h2) (le_of_lt h4) (abs_nonneg _) (le_of_lt hqdiv)
    have h7 : (mixedQuot c c / (2 * nearBound c)) * nearBound c = mixedQuot c c / 2 := by
      field_simp
    linarith
  rw [mixedQuot_linear t c]
  have hx : -(mixedQuot c c / 2) ≤ (t - c) * (t + 3 * c - (4 + dlmin)) :=
    (abs_le.mp h5).1
  linarith

/-- ★★ **切根两侧同号（解析版）**：驻点切根处若 `Q(c,c) > 0`，则邻域内（除 `c` 外）特征式恒正，
    即不穿零、不换号。 -/
theorem mixedChar_no_sign_change (c b d : ℝ) (hc : dv c = 0)
    (hz : mixedChar c b d = 0) (hQ : 0 < mixedQuot c c) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, t ≠ c → |t - c| < δ → 0 < mixedChar t b d := by
  obtain ⟨δ, hδ, hpos⟩ := mixedQuot_pos_near c hQ
  refine ⟨δ, hδ, ?_⟩
  intro t ht htc
  have hfac := mixedChar_double_factor t c b d hc
  have hsq : 0 < (t - c) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr ht)
  have hprod : 0 < (t - c) ^ 2 * mixedQuot t c := mul_pos hsq (hpos t htc)
  linarith

/-! ## §73-e 判决 -/

/-- ★★★ **§73 判决**：显式二阶 Taylor 对一切 `(t,c)` 成立；驻点处增量为 `(t−c)²Q`；
    多项式层 `(X−C c)² ∣ mixedPoly(−base c)`；`Q(c,c) ≠ 0` 时重数恰为 2；
    `Q(c,c) > 0` 的切根两侧不换号。 -/
theorem mixed_taylor_verdict :
    (∀ t c : ℝ, mixedBase t = mixedBase c + (t - c) * dv c + (t - c) ^ 2 * mixedQuot t c) ∧
      (∀ t c : ℝ, dv c = 0 → mixedBase t - mixedBase c = (t - c) ^ 2 * mixedQuot t c) ∧
        (∀ c : ℝ, dv c = 0 → (X - C c) ^ 2 ∣ mixedPoly (-mixedBase c)) ∧
          (∀ c : ℝ, dv c = 0 → mixedQuot c c ≠ 0 →
            (mixedPoly (-mixedBase c)).rootMultiplicity c = 2) ∧
            (∀ c b d : ℝ, dv c = 0 → mixedChar c b d = 0 → 0 < mixedQuot c c →
              ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, t ≠ c → |t - c| < δ → 0 < mixedChar t b d) := by
  refine ⟨mixedBase_taylor, ?_, ?_, ?_, ?_⟩
  · intro t c hc
    exact mixedBase_double_factor t c hc
  · intro c hc
    exact mixedPoly_double_dvd c hc
  · intro c hc hQ
    exact mixedPoly_rootMultiplicity_eq_two c hc hQ
  · intro c b d hc hz hQ
    exact mixedChar_no_sign_change c b d hc hz hQ

end MUFPF.MixedTaylorAudit
