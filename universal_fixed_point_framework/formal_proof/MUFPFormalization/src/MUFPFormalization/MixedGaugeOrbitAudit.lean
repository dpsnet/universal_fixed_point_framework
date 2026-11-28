/-
  §65 混型规范群的全称化：谱类 = 缩放轨道 ∪ 单侧符号（第 116 批）

## 问题

§63 只证了「缩放」与「同时翻号」保持混型特征式，并据此说「两重规范自由」；§63.7-1 留下的是
「除此之外没有别的」没有全称化。本批把两件事分开处理：

1. **§63 的「两重」是冗余**：同时翻号 `(b,c) ↦ (−b,−c)` 恰是缩放规范在 `λ = −1` 的实例，
   故它不是独立自由度。
2. **真正独立的规范是「单侧翻号」**：`(b,c) ↦ (−b,c)` 只翻转 `bc` 的符号，保持 `(bc)²`，
   因此它保持特征式却不保持 `bc` 本身。缩放轨道（`bc` 等值面）因此比谱类（`(bc)²` 等值面）小一倍。

本批给出全称化：在 `bc ≠ 0` 时，「缩放 + 单侧翻号」可把任意两对等平方的耦合互达，
即**谱等价 ⟺ 轨道等价**；在 `bc = 0` 时该全称化失效（`(0,1)` 与 `(1,0)` 同平方但不同轨道）。

## 结果（10 条定理，零 sorry）

1. `mixed_scale_at_minus_one`：`λ = −1` 的缩放实例（`mixedChar t ((−1)*b) (c/(−1)) = mixedChar t b c`）。
2. `mixed_flip_both_is_scale`：同时翻号等于该实例的像（`mixedChar t (−b) (−c) = mixedChar t ((−1)*b) (c/(−1))`）。
3. `mixed_sign_gauge_as_scale`：合起来即「§63 的符号规范 = 缩放 `λ = −1`」。
4. `mixed_flip_c_gauge`：单侧翻号 `c ↦ −c` 保持特征式。
5. `mixed_single_flip_not_in_scale_orbit`：`(b,c) = (1,1)` 的像 `(−1,1)` 不在缩放轨道上。
6. `mixed_orbit_sound`：任何规范移动都保持 `(bc)²`。
7. `mixed_zero_product_not_complete`：`bc = 0` 情形全称化失效的见证（`(0,1)` vs `(1,0)`）。
8. `mixed_orbit_lift`：`bc ≠ 0` 且平方相等 ⟹ 存在 `λ ≠ 0` 使 `b' = ±λb ∧ c' = c/λ`。
9. `mixed_orbit_complete`：`bc ≠ 0` ⟹ 上式当且仅当平方相等。
10. `mixed_gauge_orbit_verdict`：判决合取。

## 判决

1. §63.3 的「两重规范自由」表述须订正为「**一重**缩放 + **单侧**翻号」：同时翻号只是 `λ = −1`。
2. 谱层的信息量（`(bc)²`）与规范层的信息量（`bc`）严格不同：谱类 = 两个缩放轨道（`±bc`）的并。
   这就是 §56「朝向盲」在耦合参数空间的原像——朝向不是矩阵的偶然，而是耦合参数商层的一层折叠。
3. `bc ≠ 0` 时全称化成立；`bc = 0` 时失效，故 `B_耦合` 判据若要用这条，必须先排除零耦合，
   但又无法从谱判定是否零耦合（谱只给 `(bc)²`，`bc = 0 ⟺ (bc)² = 0`，这一条倒是可判）。

## 诚实边界

1. 只对混型闭式成立；纯标量/纯转动型的规范群不在本批。
2. 「缩放 + 单侧翻号」是否**穷尽**特征式的稳定子：本批给出的是「生成 + 完备（在 `bc ≠ 0` 时）」，
   即任何保持特征式的两点都在轨道内——这是完备性，不是「除此之外没有别的」的群论刻画。
3. `bc = 0` 的轨道结构只给反例，未做分类。
4. 在 `ℝ` 上陈述。
-/

import MUFPFormalization.MixedCouplingGaugeAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.MixedGaugeOrbitAudit

open MUFPF.MixedSymmetryAudit (mixedChar)
open MUFPF.MixedCouplingGaugeAudit (mixed_scale_gauge)

/-- `λ = −1` 的缩放实例：`mixedChar t ((−1)*b) (c/(−1)) = mixedChar t b c`。 -/
theorem mixed_scale_at_minus_one (t b c : ℝ) :
    mixedChar t ((-1 : ℝ) * b) (c / (-1)) = mixedChar t b c :=
  (mixed_scale_gauge t b c (-1) (by norm_num)).symm

/-- ★ **同时翻号 = 缩放 `λ = −1` 的像**：`mixedChar t (−b) (−c) = mixedChar t ((−1)*b) (c/(−1))`。 -/
theorem mixed_flip_both_is_scale (t b c : ℝ) :
    mixedChar t (-b) (-c) = mixedChar t ((-1 : ℝ) * b) (c / (-1)) := by
  have h1 : (-b) = (-1 : ℝ) * b := by ring
  have h2 : (-c) = c / (-1) := by ring
  rw [h1, h2]

/-- ★★ **§63 的符号规范是缩放规范的特例**：`mixedChar t (−b) (−c) = mixedChar t b c` 由 `λ = −1` 给出。 -/
theorem mixed_sign_gauge_as_scale (t b c : ℝ) :
    mixedChar t (-b) (-c) = mixedChar t b c := by
  rw [mixed_flip_both_is_scale, mixed_scale_at_minus_one]

/-- ★ **单侧翻号**：`c ↦ −c` 保持特征式（`bc` 变号而平方不变）。 -/
theorem mixed_flip_c_gauge (t b c : ℝ) : mixedChar t b (-c) = mixedChar t b c := by
  unfold mixedChar
  ring

/-- ★★ **单侧翻号不在缩放轨道上**：`(b,c) = (1,1)` 的像 `(−1,1)` 无 `λ ≠ 0` 可达。 -/
theorem mixed_single_flip_not_in_scale_orbit :
    ¬ ∃ lam : ℝ, lam ≠ 0 ∧ (-1 : ℝ) = lam * 1 ∧ (1 : ℝ) = 1 / lam := by
  rintro ⟨lam, hne, h1, h2⟩
  have hlam : lam = -1 := by linarith
  rw [hlam] at h2
  norm_num at h2

/-- ★★ **规范移动保 `(bc)²`**：`b' = ±λb`、`c' = c/λ`（`λ ≠ 0`）⟹ `(bc)² = (b'c')²`。 -/
theorem mixed_orbit_sound (b b' c c' : ℝ)
    (h : ∃ lam : ℝ, lam ≠ 0 ∧
      ((b' = lam * b ∧ c' = c / lam) ∨ (b' = -lam * b ∧ c' = c / lam))) :
    (b * c) ^ 2 = (b' * c') ^ 2 := by
  rcases h with ⟨lam, hne, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · have hprod : b' * c' = b * c := by
      rw [hb, hc]
      field_simp
    rw [hprod]
  · have hprod : b' * c' = -(b * c) := by
      rw [hb, hc]
      field_simp
    rw [hprod, neg_sq]

/-- ★★ **`bc = 0` 时全称化失效**：`(0,1)` 与 `(1,0)` 同平方（皆为 0）但不同轨道。 -/
theorem mixed_zero_product_not_complete :
    ¬ ∃ lam : ℝ, lam ≠ 0 ∧
      (((1 : ℝ) = lam * 0 ∧ (0 : ℝ) = 1 / lam) ∨
        ((1 : ℝ) = -lam * 0 ∧ (0 : ℝ) = 1 / lam)) := by
  rintro ⟨lam, hne, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
  · linarith [h1]
  · linarith [h1]

/-- ★★★ **轨道提升**：`bc ≠ 0` 且平方相等 ⟹ 存在 `λ ≠ 0` 把一对耦合送到另一对（含单侧翻号）。 -/
theorem mixed_orbit_lift (b b' c c' : ℝ) (hbc : b * c ≠ 0)
    (hsq : (b * c) ^ 2 = (b' * c') ^ 2) :
    ∃ lam : ℝ, lam ≠ 0 ∧
      ((b' = lam * b ∧ c' = c / lam) ∨ (b' = -lam * b ∧ c' = c / lam)) := by
  have hb : b ≠ 0 := fun h => hbc (by rw [h, zero_mul])
  have h := eq_or_eq_neg_of_sq_eq_sq (b * c) (b' * c') hsq
  rcases h with hq | hq
  · have hb' : b' ≠ 0 := fun h0 => hbc (by rw [hq, h0, zero_mul])
    refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨?_, ?_⟩⟩
    · field_simp
    · field_simp
      linarith [hq]
  · have hb' : b' ≠ 0 := fun h0 => hbc (by rw [hq, h0, zero_mul, neg_zero])
    refine ⟨-(b' / b), neg_ne_zero.mpr (div_ne_zero hb' hb), Or.inr ⟨?_, ?_⟩⟩
    · field_simp
    · field_simp
      linarith [hq]

/-- ★★★ **轨道完备**：`bc ≠ 0` 时，「存在规范移动」当且仅当「平方相等」。 -/
theorem mixed_orbit_complete (b b' c c' : ℝ) (hbc : b * c ≠ 0) :
    (∃ lam : ℝ, lam ≠ 0 ∧
      ((b' = lam * b ∧ c' = c / lam) ∨ (b' = -lam * b ∧ c' = c / lam))) ↔
      (b * c) ^ 2 = (b' * c') ^ 2 := by
  constructor
  · exact mixed_orbit_sound b b' c c'
  · exact mixed_orbit_lift b b' c c' hbc

/-- ★★★ **规范群全称化判决**：单侧翻号是真规范、同时翻号不是、且 `bc ≠ 0` 时轨道 = 谱类。 -/
theorem mixed_gauge_orbit_verdict (t b c b' c' : ℝ) (hbc : b * c ≠ 0) :
    (mixedChar t b (-c) = mixedChar t b c) ∧
      (mixedChar t (-b) (-c) = mixedChar t b c) ∧
      ((∃ lam : ℝ, lam ≠ 0 ∧
        ((b' = lam * b ∧ c' = c / lam) ∨ (b' = -lam * b ∧ c' = c / lam))) ↔
        (b * c) ^ 2 = (b' * c') ^ 2) := by
  exact ⟨mixed_flip_c_gauge t b c, mixed_sign_gauge_as_scale t b c,
    mixed_orbit_complete b b' c c' hbc⟩

end MUFPF.MixedGaugeOrbitAudit
