/-
  §92 矩阵层读数集与混型谱不相容：零迹对接方程的窗口只有 `bc ∈ [−1,0]`（第 143 批）

## 问题

§90 遗留第 1 条、§91.7-1 都指向同一件事：`mixedMove` 只是参数空间口径，没和矩阵层相似变换对接。
进一步看，2×2 混型块

  `M = [[s, b], [c, t − s]]`，`trace = t`，`det = s(t−s) − b*c`

的特征多项式是 `λ² − tλ + det`——**λ 的二次**；而混型谱 `mixedChar t b c = mixedBase t + (bc)²`
是 **t 的四次**（四个命名根 `c₁ < c₂ < c₃ < s₀`）。两者不是在同一个变量上的同一族对象。
本批不再谈「对接」，改为把**读数集**摆在一起算：矩阵层读完是 `(t, det)`，混型谱读完是
`{(bc)²}`（§91：单点读数已完备）。于是「实现」的方程只能写在 `t = 0` 这一行上：

  `det = −s² − bc` 要等于谱读数 `(bc)²`  ⟺  `s² = −bc − (bc)² = −bc(1 + bc)`。

## 做法

1. **矩阵读数**：`mixDet t s b c := s(t−s) − b*c`，`mixCharPoly t s b c λ := λ² − tλ + mixDet`。
2. **两个规范**：`mixDet_sym`（`s ↦ t−s` 是同一矩阵换基，det 不变）、`mixDet_scale_invariant`
   （`(λb, c/λ)` 不改 det，与 §90 的 `mixedMove` 相容）。
3. **符号那一比特**：`mixDet_flip_gap`：`det(−b, c) = det(b, c) + 2bc`；`mixDet_flip_eq_iff`：
   flip 不改 det ⟺ `bc = 0`。对照 §91 的 `specMap_flip_invariant`（谱对 flip 全盲）——
   矩阵层恰好能分辨 §90/§91 里丢掉的那一比特。
4. **零迹对接窗口**：`matrix_zero_trace_iff`：`∃ s, det(0,s) = (bc)² ⟺ bc ≤ 0 ∧ −1 ≤ bc`。
   于是 `bc = 15` 与 `bc = −15` 都不可解（`matrix_zero_trace_at_fifteen`），
   正耦合一侧整段不可解（`matrix_zero_trace_no_pos`）。
5. **二次侧的两条结构式**（与 §81 的配方式同形）：`4(λ² − tλ + d) = (2λ − t)² − (t² − 4d)`，
   以及根的另一半：若 `λ` 是根，则 `(t − λ)λ = d`。

## 结果（12 条定理，2 定义，零 sorry）

1. `mixDet` / `mixCharPoly`（定义）。
2. `mixDet_zero`：`det(0,s,b,c) = −s² − bc`。
3. `mixDet_sym`：`det(t−s) = det(s)`（换基规范）。
4. `mixDet_scale_invariant`：`(λb, c/λ)` 不改 det。
5. `mixDet_flip_gap` / `mixDet_flip_eq_iff`：flip 差 `2bc`，相等 ⟺ 退化。
6. `matrix_zero_trace_iff`：零迹对接有解 ⟺ `bc ∈ [−1,0]`。
7. `matrix_zero_trace_no_pos`：正耦合不可解。
8. `matrix_zero_trace_at_fifteen`：`bc = ±15` 均不可解。
9. `mixCharPoly_sq_complete` / `mixCharPoly_other_root`：二次侧配方式与互补根。
10. `matrix_layer_sees_sign`：矩阵层判符号（`≠ ⟺ bc ≠ 0`）而谱层不判（`specMap (−b) c = specMap b c`）。
11. `matrix_reading_verdict`：判决合取。

## 判决

1. **「对接」不成立的原因是读数集不相容，不是缺参数**：矩阵层读 `(t, det)`，混型谱读一族 `(bc)²`；
   要在 `t = 0` 对齐，只剩 `bc ∈ [−1,0]` 一条缝，正耦合与 `|bc| > 1` 全在窗外。
   故 §90 的三轨载体 `(b,c)` 不是 2×2 矩阵的耦合参数，而是四次谱族的耦合参数——层不同，不是参数没找对。
2. **矩阵层多出的那一比特正是谱层丢的**：`det` 在 flip 下差 `2bc`（§91 谱层对此为零差），
   所以「`bc` 的符号」在矩阵层可判、在谱层不可判。§90/§91 的「谱—载体 1:3」是谱层的账；
   换到矩阵层，符号这一比特能补回来，代价是要多一个 `s`（或等价地多一条 `trace` 之外的读数）。
3. **`B = 15` 的处境更硬了**：`q = 225` 在零迹行上无实矩阵实现（`bc = ±15` 都不可解），
   所以「用 2×2 块实现 `B = 15`」这条路先被次数/窗口两道门挡住；§66 的上界冲突是第三道门。
4. **与 §91 的接口**：§91 说谱层只能判「退化/非退化」；本批补上「哪一层能判哪一比特」——
   退化性谱可判、符号只有矩阵层可判、而 `s` 谁都不判（它就是换基）。

## 诚实边界

1. 只在 2×2 混型块上算；`n×n` 与纯标量/纯转动型未碰。
2. 零迹窗口 `bc ∈ [−1,0]` 只保证 `t = 0` 这一行能对齐，**不保证**整条 `t` 轴对齐；
   全轴对齐还要求 `mixedBase t` 与 `−t²/4 − bc` 之类同形，本批未做（次数已先挡住）。
3. 复系数下 `s` 可取虚数，窗口会放宽（`s²` 允许负），未另证。
4. `s` 与矩阵基的对应只做了代数陈述（`s ↦ t−s`），没有把相似变换矩阵显式写出来。
-/

import MUFPFormalization.MixedSpectralObservabilityAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.MixedMatrixReadingAudit

open MUFPF.MixedSpectralObservabilityAudit (specMap specMap_flip_invariant)

/-- 2×2 混型块 `[[s, b], [c, t − s]]` 的行列式读数。 -/
def mixDet (t s b c : ℝ) : ℝ := s * (t - s) - b * c

/-- 2×2 混型块的特征多项式（`λ` 的二次，系数是 `t` 与 `det`）。 -/
def mixCharPoly (t s b c lam : ℝ) : ℝ := lam ^ 2 - t * lam + mixDet t s b c

/-- 零迹行的行列式：`det(0,s) = −s² − bc`。 -/
theorem mixDet_zero (s b c : ℝ) : mixDet 0 s b c = -(s ^ 2) - b * c := by
  unfold mixDet
  ring

/-- ★★ 换基规范：`s ↦ t − s` 不改行列式（同一矩阵交换两个基向量）。 -/
theorem mixDet_sym (t s b c : ℝ) : mixDet t (t - s) b c = mixDet t s b c := by
  unfold mixDet
  ring

/-- ★★ 规范移动 `(λb, c/λ)` 不改 det（与 §90 `mixedMove` 相容）。 -/
theorem mixDet_scale_invariant (t s b c lam : ℝ) (h : lam ≠ 0) :
    mixDet t s (lam * b) (c / lam) = mixDet t s b c := by
  unfold mixDet
  have hm : (lam * b) * (c / lam) = b * c := by field_simp
  rw [hm]

/-- ★★★ 单侧翻号使 det 变动 `2bc`——矩阵层能看见符号。 -/
theorem mixDet_flip_gap (t s b c : ℝ) :
    mixDet t s (-b) c = mixDet t s b c + 2 * (b * c) := by
  unfold mixDet
  ring

/-- ★★★ flip 不改 det ⟺ `bc = 0`（退化才看不见）。 -/
theorem mixDet_flip_eq_iff (t s b c : ℝ) :
    mixDet t s (-b) c = mixDet t s b c ↔ b * c = 0 := by
  rw [mixDet_flip_gap]
  constructor
  · intro h
    nlinarith [h]
  · intro h
    rw [h]
    ring

/-- ★★★★ **零迹对接窗口**：`∃ s, det(0,s) = (bc)² ⟺ −1 ≤ bc ≤ 0`。 -/
theorem matrix_zero_trace_iff (b c : ℝ) :
    (∃ s : ℝ, mixDet 0 s b c = (b * c) ^ 2) ↔ (b * c ≤ 0 ∧ -1 ≤ b * c) := by
  set q := b * c with hq
  constructor
  · rintro ⟨s, hs⟩
    rw [mixDet_zero] at hs
    have hsq : (q + 1 / 2) ^ 2 ≤ 1 / 4 := by nlinarith [hs, hq, sq_nonneg s]
    constructor <;> nlinarith [hsq]
  · rintro ⟨hq0, hq1⟩
    have hnn : 0 ≤ -q - q ^ 2 := by nlinarith
    refine ⟨Real.sqrt (-q - q ^ 2), ?_⟩
    rw [mixDet_zero, Real.sq_sqrt hnn, ← hq]
    ring

/-- ★★★ 正耦合在零迹行上无实矩阵实现。 -/
theorem matrix_zero_trace_no_pos (b c : ℝ) (h : 0 < b * c) :
    ¬ ∃ s : ℝ, mixDet 0 s b c = (b * c) ^ 2 := by
  intro hex
  have hwin := (matrix_zero_trace_iff b c).1 hex
  linarith [hwin.1, h]

/-- ★★★ `bc = ±15` 在零迹行上都不可解（`B = 15` 分支的两端）。 -/
theorem matrix_zero_trace_at_fifteen :
    (¬ ∃ s : ℝ, mixDet 0 s (15 : ℝ) 1 = ((15 : ℝ) * 1) ^ 2) ∧
      (¬ ∃ s : ℝ, mixDet 0 s (15 : ℝ) (-1) = ((15 : ℝ) * (-1)) ^ 2) := by
  constructor
  · intro h
    have hwin := (matrix_zero_trace_iff 15 1).1 h
    norm_num at hwin
  · intro h
    have hwin := (matrix_zero_trace_iff 15 (-1)).1 h
    norm_num at hwin

/-- ★★ 二次侧配方式：`4(λ² − tλ + d) = (2λ − t)² − (t² − 4d)`（与 §81 同形）。 -/
theorem mixCharPoly_sq_complete (t s b c lam : ℝ) :
    4 * mixCharPoly t s b c lam =
      (2 * lam - t) ^ 2 - (t ^ 2 - 4 * mixDet t s b c) := by
  unfold mixCharPoly
  ring

/-- ★★ 互补根：`λ` 是根 ⟹ 另一根是 `t − λ`，两根之积 = det。 -/
theorem mixCharPoly_other_root (t s b c lam : ℝ)
    (h : mixCharPoly t s b c lam = 0) :
    (t - lam) * lam = mixDet t s b c := by
  unfold mixCharPoly at h
  nlinarith [h]

/-- ★★★★ **矩阵层判符号、谱层不判**：同一对载体，`det` 分得开 flip，谱分不开。 -/
theorem matrix_layer_sees_sign (t s b c : ℝ) :
    (mixDet t s (-b) c ≠ mixDet t s b c ↔ b * c ≠ 0) ∧
      specMap (-b) c = specMap b c := by
  refine ⟨?_, specMap_flip_invariant b c⟩
  constructor
  · intro h hbc
    exact h ((mixDet_flip_eq_iff t s b c).2 hbc)
  · intro h hz
    exact h ((mixDet_flip_eq_iff t s b c).1 hz)

/-- ★★★★ **矩阵读数判决**：窗口、换基、flip 差、零迹值。 -/
theorem matrix_reading_verdict (t s b c : ℝ) :
    ((∃ s' : ℝ, mixDet 0 s' b c = (b * c) ^ 2) ↔ (b * c ≤ 0 ∧ -1 ≤ b * c)) ∧
      (mixDet t (t - s) b c = mixDet t s b c) ∧
      (mixDet t s (-b) c = mixDet t s b c + 2 * (b * c)) ∧
      (mixDet 0 0 b c = -(b * c)) := by
  refine ⟨matrix_zero_trace_iff b c, mixDet_sym t s b c, mixDet_flip_gap t s b c, ?_⟩
  rw [mixDet_zero]
  ring

end MUFPF.MixedMatrixReadingAudit
