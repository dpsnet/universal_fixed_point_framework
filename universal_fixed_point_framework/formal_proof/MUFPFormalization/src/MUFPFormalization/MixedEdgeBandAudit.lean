import MUFPFormalization.MixedRootBandAudit
import MUFPFormalization.MixedDerivativeAudit
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

/-!
# §72 边界档：`q = 0` 的四个命名根与临界点上的切根性

`q := (b*c)^2` 为 `mixedChar` 的加性常数（`mixedChar t b c = mixedBase t + q`）。
本模块补 §71.7 遗留的两个边界：

- **零档（`q = 0`）**：`mixedChar · b 0` 的根集恰为四个命名点 `0 / 1 / 1+h / 2`，
  且四点处导数全不为零（全为单根、无切根）；
- **临界点切根性**：任何驻点 `c`（`dv c = 0`）上，`mixedChar c b d = 0` 当且仅当
  `(b*d)^2 = −mixedBase c`（即加性常数恰等于该点谷深），此时该根必为切根
  （值零且导数零，双侧同号），这正是 §70/§71「每跳变掉两根」的机制本体。

全部结论与 `b`、`d` 无关或只经 `(b*d)^2` 进入：耦合仍只作加性开关。
-/

namespace MUFPF.MixedEdgeBandAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (dlmin_lt_half)
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedDerivativeAudit (dv dv_zero dv_one dv_one_add dv_two
  deriv_mixedChar_eq dv_zero_neg dv_one_pos dv_one_add_neg dv_two_pos)
open MUFPF.MixedRootBandAudit (mixedBase_zero mixedBase_one mixedBase_one_add mixedBase_two)

/-! ## §72-a 边界序（命名四点的相对位置） -/

/-- `h < 1`（由 `h < 1/2` 直接得到）。 -/
theorem dlmin_lt_one : dlmin < 1 := by
  linarith [dlmin_lt_half]

/-- ★ 四命名点的严格序：`0 < 1 < 1+h < 2`。 -/
theorem named_order : (0 : ℝ) < 1 ∧ (1 : ℝ) < 1 + dlmin ∧ 1 + dlmin < (2 : ℝ) := by
  refine ⟨by norm_num, by linarith [dlmin_pos], by linarith [dlmin_lt_half]⟩

/-! ## §72-b 零档归约：`q = 0` 时特征式退化为基式 -/

/-- ★ `mixedChar t b 0 = mixedBase t`（`(b*0)^2 = 0`，加性常数为零）。 -/
theorem mixedChar_zero_additive (t b : ℝ) : mixedChar t b 0 = mixedBase t := by
  unfold mixedChar
  ring

/-- 基式的四因子写法（与定义同形，供零点分解使用）。 -/
theorem mixedBase_eq_factors (t : ℝ) :
    mixedBase t = t * (t - 1) * (t - 2) * (t - (1 + dlmin)) := by
  unfold mixedBase
  rfl

/-- ★★ **基式的根集恰为四个命名点**（乘积为零的分解，不依赖任何数值界）。 -/
theorem mixedBase_zero_iff (t : ℝ) :
    mixedBase t = 0 ↔ t = 0 ∨ t = 1 ∨ t = 1 + dlmin ∨ t = 2 := by
  rw [mixedBase_eq_factors]
  constructor
  · intro h
    rcases mul_eq_zero.mp h with h | h
    · rcases mul_eq_zero.mp h with h | h
      · rcases mul_eq_zero.mp h with h | h
        · exact Or.inl h
        · exact Or.inr (Or.inl (sub_eq_zero.mp h))
      · exact Or.inr (Or.inr (Or.inr (sub_eq_zero.mp h)))
    · exact Or.inr (Or.inr (Or.inl (sub_eq_zero.mp h)))
  · rintro (rfl | rfl | rfl | rfl)
    · exact mixedBase_zero
    · exact mixedBase_one
    · exact mixedBase_one_add
    · exact mixedBase_two

/-- ★★ **零档恰四根**：根集是四个命名点，且四点两两互异（`0 < 1 < 1+h < 2`）。 -/
theorem mixedChar_zero_roots_exactly_four (b : ℝ) :
    (∀ t : ℝ, mixedChar t b 0 = 0 ↔ t = 0 ∨ t = 1 ∨ t = 1 + dlmin ∨ t = 2) ∧
      ((0 : ℝ) < 1 ∧ (1 : ℝ) < 1 + dlmin ∧ 1 + dlmin < (2 : ℝ)) := by
  refine ⟨?_, ?_⟩
  · intro t
    rw [mixedChar_zero_additive]
    exact mixedBase_zero_iff t
  · exact named_order

/-! ## §72-c 零档单根性：四点斜率非零 -/

/-- 四命名点处 `dv` 的闭式值（`0` 号点到 `2` 号点）。 -/
theorem dv_four_named :
    dv 0 = -(2 + 2 * dlmin) ∧ dv 1 = dlmin ∧
      dv (1 + dlmin) = dlmin ^ 3 - dlmin ∧ dv 2 = 2 - 2 * dlmin :=
  ⟨dv_zero, dv_one, dv_one_add, dv_two⟩

/-- ★ 零档四根处导数非零（`dv(0)<0`、`dv(1)>0`、`dv(1+h)<0`、`dv(2)>0`）。 -/
theorem mixedChar_zero_simple_four :
    dv 0 ≠ 0 ∧ dv 1 ≠ 0 ∧ dv (1 + dlmin) ≠ 0 ∧ dv 2 ≠ 0 :=
  ⟨ne_of_lt dv_zero_neg, ne_of_gt dv_one_pos, ne_of_lt dv_one_add_neg, ne_of_gt dv_two_pos⟩

/-- ★ 同一事实的导数层写法：四个命名点处 `deriv (mixedChar · b 0)` 均非零。 -/
theorem mixedChar_zero_deriv_four (b : ℝ) :
    deriv (fun x : ℝ => mixedChar x b 0) 0 ≠ 0 ∧
      deriv (fun x : ℝ => mixedChar x b 0) 1 ≠ 0 ∧
      deriv (fun x : ℝ => mixedChar x b 0) (1 + dlmin) ≠ 0 ∧
      deriv (fun x : ℝ => mixedChar x b 0) 2 ≠ 0 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [deriv_mixedChar_eq 0 b 0]; exact mixedChar_zero_simple_four.1
  · rw [deriv_mixedChar_eq 1 b 0]; exact mixedChar_zero_simple_four.2.1
  · rw [deriv_mixedChar_eq (1 + dlmin) b 0]; exact mixedChar_zero_simple_four.2.2.1
  · rw [deriv_mixedChar_eq 2 b 0]; exact mixedChar_zero_simple_four.2.2.2

/-- ★★ **零档无切根**（全称形式）：`mixedChar t b 0` 的任何根都不是驻点。 -/
theorem mixed_zero_band_no_tangent (b : ℝ) :
    ∀ t : ℝ, mixedChar t b 0 = 0 → dv t ≠ 0 := by
  intro t h
  rw [mixedChar_zero_additive] at h
  rcases (mixedBase_zero_iff t).mp h with rfl | rfl | rfl | rfl
  · exact ne_of_lt dv_zero_neg
  · exact ne_of_gt dv_one_pos
  · exact ne_of_lt dv_one_add_neg
  · exact ne_of_gt dv_two_pos

/-! ## §72-d 临界点上的切根性（阈值语义） -/

/-- ★ 驻点上「根 ⟺ 加性常数等于谷深」：`mixedChar c b d = 0 ↔ (b*d)^2 = −mixedBase c`。 -/
theorem mixedChar_at_critical_zero_iff (c b d : ℝ) :
    mixedChar c b d = 0 ↔ (b * d) ^ 2 = -mixedBase c := by
  unfold mixedChar
  constructor
  · intro h; linarith
  · intro h; linarith

/-- ★ 驻点处的导数恒为零（与 `b`、`d` 无关）：`deriv (mixedChar · b d) c = 0`。 -/
theorem mixedChar_deriv_at_critical (c b d : ℝ) (hc : dv c = 0) :
    deriv (fun x : ℝ => mixedChar x b d) c = 0 := by
  rw [deriv_mixedChar_eq c b d]
  exact hc

/-- ★ 驻点上的根必为切根（值零且导数零）。 -/
theorem mixedChar_tangent_at_critical (c b d : ℝ) (hc : dv c = 0)
    (hz : mixedChar c b d = 0) :
    mixedChar c b d = 0 ∧ deriv (fun x : ℝ => mixedChar x b d) c = 0 :=
  ⟨hz, mixedChar_deriv_at_critical c b d hc⟩

/-- ★★ **切根性 ⟺ 驻点性**（对任意根成立，与 `b`、`d` 全无关）。 -/
theorem mixedChar_root_is_tangent_iff_critical (c b d : ℝ)
    (hz : mixedChar c b d = 0) :
    deriv (fun x : ℝ => mixedChar x b d) c = 0 ↔ dv c = 0 := by
  rw [deriv_mixedChar_eq c b d]

/-- ★ 非驻点处的根必为单根（导数非零，穿越型）。 -/
theorem mixedChar_root_simple_of_not_critical (c b d : ℝ)
    (hz : mixedChar c b d = 0) (h : dv c ≠ 0) :
    deriv (fun x : ℝ => mixedChar x b d) c ≠ 0 := by
  rw [deriv_mixedChar_eq c b d]
  exact h

/-- 谷深为正：`mixedBase c < 0 ⟹ 0 < −mixedBase c`（阈值必为正的加性常数）。 -/
theorem threshold_positive (c : ℝ) (hm : mixedBase c < 0) : 0 < -mixedBase c := by
  linarith

/-- ★★ **阈值上的根必为切根**（驻点 + 负谷深 ⟹ 值零与导数零同时成立）。 -/
theorem mixedChar_critical_tangent_root_iff (c b d : ℝ) (hc : dv c = 0)
    (hm : mixedBase c < 0) :
    mixedChar c b d = 0 ↔
      ((b * d) ^ 2 = -mixedBase c ∧ deriv (fun x : ℝ => mixedChar x b d) c = 0) := by
  constructor
  · intro h
    exact ⟨(mixedChar_at_critical_zero_iff c b d).mp h,
      mixedChar_deriv_at_critical c b d hc⟩
  · intro h
    exact (mixedChar_at_critical_zero_iff c b d).mpr h.1

/-! ## §72-e 边界档判决 -/

/-- ★★★ **§72 判决**：零档根集 = 四命名点且全为单根；任意根处的切根性
    ⟺ 该点是驻点；驻点上「根 ⟺ 加性常数 = 谷深」。 -/
theorem mixed_edge_band_verdict (b : ℝ) :
    (∀ t : ℝ, mixedChar t b 0 = 0 ↔ t = 0 ∨ t = 1 ∨ t = 1 + dlmin ∨ t = 2) ∧
      (∀ t : ℝ, mixedChar t b 0 = 0 → dv t ≠ 0) ∧
        (∀ c d : ℝ, mixedChar c b d = 0 →
          (deriv (fun x : ℝ => mixedChar x b d) c = 0 ↔ dv c = 0)) ∧
          (∀ c d : ℝ, dv c = 0 → (mixedChar c b d = 0 ↔ (b * d) ^ 2 = -mixedBase c)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro t
    exact (mixedChar_zero_roots_exactly_four b).1 t
  · exact mixed_zero_band_no_tangent b
  · intro c d hz
    exact mixedChar_root_is_tangent_iff_critical c b d hz
  · intro c d hc
    exact mixedChar_at_critical_zero_iff c b d

end MUFPF.MixedEdgeBandAudit
