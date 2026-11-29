/-
MUFPF · 逆向约束审计 §78：负支分类与阶梯闭合

第 129 批。承 §77（`MixedTierRefineAudit`）：三档（无根 / 前两窗一根 / 四窗各一根）已下沉到
`7e-7` 粒度，但它们只覆盖 `q ≥ 0`。本批把 `q < 0` 这一支补齐，于是「根数 vs 水平 `q`」
成为一条**完整阶梯**，并给出一条物理判决：`q = (bc)² ≥ 0` 把负支整段切掉。

## 结构

`base` 的四因子把实轴切成五段，符号由因子数直接读出：
`(−∞,0)` 正、`(0,1)` 负、`(1,1+h)` 正（驼峰）、`(1+h,2)` 负、`(2,∞)` 正。
`base + q = 0` 即 `base = −q`；`q < 0` 时右端为正，故根只可能落在那三个正段：

- §78-a 局部化：`q < 0` 且 `base t + q = 0` ⟹ `t < 0 ∨ 1 < t < 1+h ∨ 2 < t`；
- §78-b 两段外带：`(−∞,0)` 上严格递减（`0` 处取 `0`、`−∞` 处 `→ +∞`），`(2,∞)` 上严格递增，
  故各恰有一根（存在用 IVT + 乘积下界 `≥ N⁴`，唯一用 `StrictAntiOn` / `StrictMonoOn`）；
- §78-c 驼峰：`[c₁,c₃]` 上最大值在 `c₂`，故 `−q > base c₂` 时驼峰无根、`−q < base c₂` 时恰两根、
  `−q = base c₂` 时切根 `t = c₂`（唯一）；
- §78-d 判决：`q < 0` 的全分类（四根 / 两根 / 切根），并给 `(bc)² ≥ 0` 的不可达性。

零 sorry；数值边界先经 pyenv 3.11.8 复核（`h = 0.1220083`、`base c₂ = +0.0037077`）。
-/

import MUFPFormalization.MixedTierRefineAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.MixedNegativeBranchAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (dlmin_lt_half)
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedRootBandAudit (mixedBase_zero mixedBase_one mixedBase_one_add mixedBase_two
  mixedBase_pos_between_one mixedBase_neg_between_zero_one mixedBase_neg_between_one_add_two
  exists_root_of_ends exists_root_of_ends' continuous_mixedBase)
open MUFPF.MixedOuterBandAudit (mixedBase_strictAntiOn_Iio_zero mixedBase_strictMonoOn_Ioi_two
  mixedBase_strictMonoOn_c1_c2_Icc mixedBase_strictAntiOn_c2_c3_Icc)

/-! ## §78-a 局部化：`q < 0` 的根只在三个正段 -/

/-- `[0,1]` 上基式非正（端点为 `0`，内部为负）。 -/
theorem mixedBase_nonpos_of_mem_low {t : ℝ} (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    mixedBase t ≤ 0 := by
  rcases lt_or_eq_of_le h0 with hpos | hzero
  · rcases lt_or_eq_of_le h1 with hlt | hone
    · exact le_of_lt (mixedBase_neg_between_zero_one hpos hlt)
    · rw [hone]; exact le_of_eq mixedBase_one
  · have ht : t = 0 := hzero.symm
    rw [ht]; exact le_of_eq mixedBase_zero

/-- `[1+h,2]` 上基式非正（端点为 `0`，内部为负）。 -/
theorem mixedBase_nonpos_of_mem_high {t : ℝ} (h0 : 1 + dlmin ≤ t) (h1 : t ≤ 2) :
    mixedBase t ≤ 0 := by
  rcases lt_or_eq_of_le h0 with hgt | heq
  · rcases lt_or_eq_of_le h1 with hlt | htwo
    · exact le_of_lt (mixedBase_neg_between_one_add_two hgt hlt)
    · rw [htwo]; exact le_of_eq mixedBase_two
  · have ht : t = 1 + dlmin := heq.symm
    rw [ht]; exact le_of_eq mixedBase_one_add

/-- ★ **负支局部化**：`q < 0` 且 `base t + q = 0` ⟹ `t` 落在三个正段之一。 -/
theorem neg_q_root_mem_positive_region {q t : ℝ} (hq : q < 0)
    (hz : mixedBase t + q = 0) :
    t < 0 ∨ (1 < t ∧ t < 1 + dlmin) ∨ 2 < t := by
  have hpos : 0 < mixedBase t := by linarith
  by_cases h1 : t < 0
  · exact Or.inl h1
  · have ht0 : 0 ≤ t := not_lt.mp h1
    by_cases hmid : 1 < t ∧ t < 1 + dlmin
    · exact Or.inr (Or.inl hmid)
    · by_cases h2 : t ≤ 1
      · have hnp := mixedBase_nonpos_of_mem_low ht0 h2
        linarith
      · have ht1 : 1 < t := not_le.mp h2
        by_cases h3 : t < 1 + dlmin
        · exact absurd ⟨ht1, h3⟩ hmid
        · have hth : 1 + dlmin ≤ t := not_lt.mp h3
          by_cases h4 : t ≤ 2
          · have hnp := mixedBase_nonpos_of_mem_high hth h4
            linarith
          · exact Or.inr (Or.inr (not_le.mp h4))

/-! ## §78-b 两段外带各恰一根 -/

/-- 负轴上存在零点：取 `N = max 1 (−q+1)`，`base (−N) ≥ N⁴ > −q > base 0 + q`。 -/
theorem exists_neg_axis_root {q : ℝ} (hq : q < 0) :
    ∃ t < 0, mixedBase t + q = 0 := by
  let N : ℝ := max 1 (-q + 1)
  have hN1 : (1 : ℝ) ≤ N := le_max_left _ _
  have hNpos : 0 < N := by linarith
  have hqN : -q < N := by
    have h : -q < -q + 1 := by linarith
    exact lt_of_lt_of_le h (le_max_right _ _)
  have hval : mixedBase (-N) = N * (N + 1) * (N + 2) * (N + 1 + dlmin) := by
    unfold mixedBase
    ring
  have hsq1 : N * N ≤ N * (N + 1) := by nlinarith [hN1, hNpos]
  have hsq2 : N * N ≤ (N + 2) * (N + 1 + dlmin) := by nlinarith [hN1, hNpos, dlmin_pos]
  have hprod : N * N * (N * N) ≤ (N * (N + 1)) * ((N + 2) * (N + 1 + dlmin)) :=
    mul_le_mul hsq1 hsq2 (by nlinarith [hNpos]) (by nlinarith [hNpos])
  have hleft : N * N * (N * N) = N ^ 4 := by ring
  have hright : (N * (N + 1)) * ((N + 2) * (N + 1 + dlmin))
      = N * (N + 1) * (N + 2) * (N + 1 + dlmin) := by ring
  have hbig : -q < mixedBase (-N) := by
    have hNsq1 : (1 : ℝ) ≤ N * N := by nlinarith [hN1]
    have hNsq2 : N * N ≤ (N * N) * (N * N) := by
      have hnonneg : (0 : ℝ) ≤ N * N := by nlinarith [hNpos]
      have hle' := mul_le_mul_of_nonneg_left hNsq1 hnonneg
      simpa using hle'
    have hN4 : (N * N) * (N * N) = N ^ 4 := by ring
    have hpow : N ≤ N ^ 4 := by
      have hN2 : N ≤ N * N := by
        have hle' := mul_le_mul_of_nonneg_left hN1 (le_of_lt hNpos)
        simpa using hle'
      linarith [hN2, hNsq2, hN4]
    linarith [hprod, hleft, hright, hval, hqN, hpow]
  have hneg : -N < 0 := by linarith
  have hcont : ContinuousOn (fun x : ℝ => mixedBase x + q) (Set.Icc (-N) 0) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have ha : 0 < mixedBase (-N) + q := by linarith
  have hb : mixedBase 0 + q < 0 := by
    rw [mixedBase_zero]
    linarith
  obtain ⟨x, hx, hzx⟩ := exists_root_of_ends' (a := -N) (b := 0) (q := q) hneg hcont ha hb
  exact ⟨x, hx.2, hzx⟩

/-- 负轴上的零点唯一（`(−∞,0)` 上基式严格递减）。 -/
theorem existsUnique_neg_axis_root {q : ℝ} (hq : q < 0) :
    ∃! t, t < 0 ∧ mixedBase t + q = 0 := by
  obtain ⟨x, hx0, hzx⟩ := exists_neg_axis_root hq
  refine ⟨x, ⟨hx0, hzx⟩, ?_⟩
  intro y ⟨hy0, hzy⟩
  have hanti := mixedBase_strictAntiOn_Iio_zero
  by_cases hxy : y < x
  · have hlt : mixedBase x < mixedBase y := hanti hy0 hx0 hxy
    linarith
  · by_cases hyx : x < y
    · have hlt : mixedBase y < mixedBase x := hanti hx0 hy0 hyx
      linarith
    · exact (le_antisymm (not_lt.mp hxy) (not_lt.mp hyx)).symm

/-- 正轴上存在零点：取 `M = max 1 (−q+1)`，`base (2+M) ≥ M⁴ > −q > base 2 + q`。 -/
theorem exists_pos_axis_root {q : ℝ} (hq : q < 0) :
    ∃ t > 2, mixedBase t + q = 0 := by
  let M : ℝ := max 1 (-q + 1)
  have hM1 : (1 : ℝ) ≤ M := le_max_left _ _
  have hMpos : 0 < M := by linarith
  have hqM : -q < M := by
    have h : -q < -q + 1 := by linarith
    exact lt_of_lt_of_le h (le_max_right _ _)
  have hval : mixedBase (2 + M) = (2 + M) * (1 + M) * M * (1 + M - dlmin) := by
    unfold mixedBase
    ring
  have hsq1 : M * M ≤ (2 + M) * (1 + M) := by nlinarith [hM1, hMpos]
  have hsq2 : M * M ≤ M * (1 + M - dlmin) := by nlinarith [hM1, hMpos, dlmin_lt_half]
  have hprod : M * M * (M * M) ≤ ((2 + M) * (1 + M)) * (M * (1 + M - dlmin)) :=
    mul_le_mul hsq1 hsq2 (by nlinarith [hMpos]) (by nlinarith [hMpos])
  have hleft : M * M * (M * M) = M ^ 4 := by ring
  have hright : ((2 + M) * (1 + M)) * (M * (1 + M - dlmin))
      = (2 + M) * (1 + M) * M * (1 + M - dlmin) := by ring
  have hbig : -q < mixedBase (2 + M) := by
    have hMsq1 : (1 : ℝ) ≤ M * M := by nlinarith [hM1]
    have hMsq2 : M * M ≤ (M * M) * (M * M) := by
      have hnonneg : (0 : ℝ) ≤ M * M := by nlinarith [hMpos]
      have hle' := mul_le_mul_of_nonneg_left hMsq1 hnonneg
      simpa using hle'
    have hM4 : (M * M) * (M * M) = M ^ 4 := by ring
    have hpow : M ≤ M ^ 4 := by
      have hM2 : M ≤ M * M := by
        have hle' := mul_le_mul_of_nonneg_left hM1 (le_of_lt hMpos)
        simpa using hle'
      linarith [hM2, hMsq2, hM4]
    linarith [hprod, hleft, hright, hval, hqM, hpow]
  have htwo : (2 : ℝ) < 2 + M := by linarith
  have hcont : ContinuousOn (fun x : ℝ => mixedBase x + q) (Set.Icc 2 (2 + M)) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have ha : mixedBase 2 + q < 0 := by
    rw [mixedBase_two]
    linarith
  have hb : 0 < mixedBase (2 + M) + q := by linarith
  obtain ⟨x, hx, hzx⟩ := exists_root_of_ends (a := 2) (b := 2 + M) (q := q) htwo hcont ha hb
  exact ⟨x, hx.1, hzx⟩

/-- 正轴上的零点唯一（`(2,∞)` 上基式严格递增）。 -/
theorem existsUnique_pos_axis_root {q : ℝ} (hq : q < 0) :
    ∃! t, 2 < t ∧ mixedBase t + q = 0 := by
  obtain ⟨x, hx2, hzx⟩ := exists_pos_axis_root hq
  refine ⟨x, ⟨hx2, hzx⟩, ?_⟩
  intro y ⟨hy2, hzy⟩
  have hmono := mixedBase_strictMonoOn_Ioi_two
  by_cases hxy : y < x
  · have hlt : mixedBase y < mixedBase x := hmono hy2 hx2 hxy
    linarith
  · by_cases hyx : x < y
    · have hlt : mixedBase x < mixedBase y := hmono hx2 hy2 hyx
      linarith
    · exact (le_antisymm (not_lt.mp hxy) (not_lt.mp hyx)).symm

/-! ## §78-c 驼峰：`[c₁,c₃]` 上的最大值在 `c₂` -/

/-- `[c₁,c₃]` 上基式的最大值在 `c₂`（左升右降）。 -/
theorem hump_max_le {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ t ∈ Set.Icc c1 c3, mixedBase t ≤ mixedBase c2 := by
  intro t ht
  have h12 : c1 ≤ c2 := by linarith [h1.2, h2.1]
  by_cases hle : t ≤ c2
  · have hmem : t ∈ Set.Icc c1 c2 := ⟨ht.1, hle⟩
    have hc2mem : c2 ∈ Set.Icc c1 c2 := ⟨h12, le_rfl⟩
    exact (mixedBase_strictMonoOn_c1_c2_Icc h1 h2 h3 z1 z2 z3).monotoneOn hmem hc2mem hle
  · have hc2t : c2 ≤ t := le_of_lt (not_le.mp hle)
    have hmem : t ∈ Set.Icc c2 c3 := ⟨hc2t, ht.2⟩
    have hc2mem : c2 ∈ Set.Icc c2 c3 := ⟨le_rfl, by linarith [h3.1, h2.2, dlmin_lt_half]⟩
    exact (mixedBase_strictAntiOn_c2_c3_Icc h1 h2 h3 z1 z2 z3).antitoneOn hc2mem hmem hc2t

/-- `−q < base c₂` 时驼峰上恰有两根：`(1,c₂)` 与 `(c₂,1+h)` 各一。 -/
theorem hump_two_roots {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0)
    {q : ℝ} (hq : q < 0) (hpk : 0 < mixedBase c2 + q) :
    (∃ x ∈ Set.Ioo (1 : ℝ) c2, mixedBase x + q = 0) ∧
      (∃ y ∈ Set.Ioo c2 (1 + dlmin), mixedBase y + q = 0) := by
  have h12 : (1 : ℝ) < c2 := h2.1
  have h23 : c2 < 1 + dlmin := h2.2
  have ha : mixedBase 1 + q < 0 := by
    rw [mixedBase_one]
    linarith
  have hcont1 : ContinuousOn (fun x : ℝ => mixedBase x + q) (Set.Icc 1 c2) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hcont2 : ContinuousOn (fun x : ℝ => mixedBase x + q) (Set.Icc c2 (1 + dlmin)) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hb : mixedBase (1 + dlmin) + q < 0 := by
    rw [mixedBase_one_add]
    linarith
  exact ⟨exists_root_of_ends (a := 1) (b := c2) (q := q) h12 hcont1 ha hpk,
    exists_root_of_ends' (a := c2) (b := 1 + dlmin) (q := q) h23 hcont2 hpk hb⟩

/-- `−q > base c₂` 时驼峰上无根（最大值界直接排除）。 -/
theorem hump_no_root {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0)
    {q : ℝ} (hneg : mixedBase c2 + q < 0) :
    ∀ t ∈ Set.Ioo (1 : ℝ) (1 + dlmin), mixedBase t + q ≠ 0 := by
  have hmax := hump_max_le h1 h2 h3 z1 z2 z3
  have hc1le : c1 ≤ 1 := by linarith [h1.2]
  have hle_c3 : 1 + dlmin ≤ c3 := by linarith [h3.1, dlmin_lt_half]
  intro t ht
  have hmem : t ∈ Set.Icc c1 c3 := ⟨by linarith [ht.1], by linarith [ht.2]⟩
  have := hmax t hmem
  intro hzero
  linarith

/-- `−q = base c₂` 时驼峰的唯一切根就是 `c₂`（两侧严格单调排除其余点）。 -/
theorem hump_tangent_root {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0)
    {t : ℝ} (ht : t ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (hz : mixedBase t + (-mixedBase c2) = 0) :
    t = c2 := by
  have hpeak : mixedBase t = mixedBase c2 := by linarith
  have hc1le : c1 ≤ t := by linarith [h1.2, ht.1]
  have htle_c3 : t ≤ c3 := by linarith [h3.1, dlmin_lt_half, ht.2]
  by_cases hlt : t < c2
  · have hmem : t ∈ Set.Icc c1 c2 := ⟨hc1le, le_of_lt hlt⟩
    have hc2mem : c2 ∈ Set.Icc c1 c2 := ⟨by linarith [h1.2, h2.1], le_rfl⟩
    have hstrict := (mixedBase_strictMonoOn_c1_c2_Icc h1 h2 h3 z1 z2 z3) hmem hc2mem hlt
    linarith
  · by_cases hgt : c2 < t
    · have hmem : t ∈ Set.Icc c2 c3 := ⟨le_of_lt hgt, htle_c3⟩
      have hc2mem : c2 ∈ Set.Icc c2 c3 := ⟨le_rfl, by linarith [h3.1, h2.2, dlmin_lt_half]⟩
      have hstrict := (mixedBase_strictAntiOn_c2_c3_Icc h1 h2 h3 z1 z2 z3) hc2mem hmem hgt
      linarith
    · exact (le_antisymm (not_lt.mp hlt) (not_lt.mp hgt)).symm

/-! ## §78-d 判决：`q < 0` 的完整分类与物理不可达 -/

/-- ★★★ **负支判决**：`q < 0` 时两段外带各恰一根；驼峰按 `−q ⋚ base c₂` 取两根 / 无根 / 切根。 -/
theorem negative_branch_verdict {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ q : ℝ, q < 0 →
      (∃! t, t < 0 ∧ mixedBase t + q = 0) ∧
        (∃! t, 2 < t ∧ mixedBase t + q = 0) ∧
          (0 < mixedBase c2 + q →
            (∃ x ∈ Set.Ioo (1 : ℝ) c2, mixedBase x + q = 0) ∧
              (∃ y ∈ Set.Ioo c2 (1 + dlmin), mixedBase y + q = 0)) ∧
            (mixedBase c2 + q < 0 →
              ∀ t ∈ Set.Ioo (1 : ℝ) (1 + dlmin), mixedBase t + q ≠ 0) ∧
              (∀ t ∈ Set.Ioo (1 : ℝ) (1 + dlmin),
                mixedBase t + q = 0 → mixedBase c2 + q = 0 → t = c2) ∧
                (∀ t : ℝ, mixedBase t + q = 0 →
                  t < 0 ∨ (1 < t ∧ t < 1 + dlmin) ∨ 2 < t) := by
  intro q hq
  exact ⟨existsUnique_neg_axis_root hq, existsUnique_pos_axis_root hq,
    fun hpk => hump_two_roots h1 h2 h3 z1 z2 z3 hq hpk,
    fun hneg => hump_no_root h1 h2 h3 z1 z2 z3 hneg,
    fun t ht hz hpk2 => hump_tangent_root h1 h2 h3 z1 z2 z3 ht (by linarith),
    fun t ht => neg_q_root_mem_positive_region hq ht⟩

/-- ★★ **切根水平**：`q = −base c₂` 时恰三个互异根（负轴、`c₂`、正轴），驼峰不再多给根。
它正是负支从「四根」掉到「两根」的那一级。 -/
theorem tangent_level_orbit {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    (∃! t, t < 0 ∧ mixedBase t + (-mixedBase c2) = 0) ∧
      (∃! t, 2 < t ∧ mixedBase t + (-mixedBase c2) = 0) ∧
        mixedBase c2 + (-mixedBase c2) = 0 ∧
          (∀ t ∈ Set.Ioo (1 : ℝ) (1 + dlmin),
            mixedBase t + (-mixedBase c2) = 0 → t = c2) := by
  have hpk : 0 < mixedBase c2 := mixedBase_pos_between_one h2.1 h2.2
  have hq : -mixedBase c2 < 0 := by linarith
  exact ⟨existsUnique_neg_axis_root hq, existsUnique_pos_axis_root hq, by ring,
    fun t ht hz => hump_tangent_root h1 h2 h3 z1 z2 z3 ht hz⟩

/-- 物理判决：读数平方 `(bc)² ≥ 0`，负支不可达。 -/
theorem negative_branch_not_physical (b c : ℝ) : ¬ (b * c) ^ 2 < 0 :=
  not_lt_of_ge (sq_nonneg (b * c))

end MUFPF.MixedNegativeBranchAudit
