/-
  §91 谱层的可判边界：能判退化、不能判退化侧，非零类由单点读数完全参数化（第 142 批）

## 问题

§90 的判决把零类的「谱—载体」失配定成 `1 : 3`，并顺带提出一条边界：「读数归零时 `B = 0` 与
`C = 0` 同谱、同读数、同导数层，故『读数非零』是区分两退化侧的唯一手段」。这句话在 §90 里
只是判词，没有形式化。本批把它做成定理，并把「谱层能判什么、不能判什么」画成一条边界：

- **能判**：退化 / 非退化（`(bc)² ≠ 0`）—— 一个标量读数就够，且这个读数是整条谱的完备不变量。
- **不能判**：哪一侧为零（`B` 侧还是 `C` 侧），甚至不能判「是否落在原点」。
  不是「还没找到更好的读数」，而是**不存在**这样的读数函数（不可分离定理）。

## 做法

1. **把谱本身当对象**：`specMap b c : ℝ → ℝ := fun t => mixedChar t b c`，于是「只依赖谱」
   就是「只依赖 `specMap b c`」。
2. **谱相等 ⟺ 同平方**：`specMap b c = specMap b' c' ↔ (bc)² = (b'c')²`
   （一点处的相等 + §63 完备不变量 + 逐点同形，两头夹住）。
3. **单点读数**：`spectralProbe f := f 0 − mixedBase 0`，于是
   `spectralProbe (specMap b c) = (bc)²`；且 `probe` 相等 ⟺ 整条谱相等
   —— 一个数已经是全部信息（§90.5 的「单点即标号」升成等式）。
4. **读数的判定力**：`spectralProbe (specMap b c) ≠ 0 ↔ b ≠ 0 ∧ c ≠ 0`。
5. **不可分离**：三条否定定理 —— 不存在 `F : (ℝ → ℝ) → Prop` 使得对零类
   `F (specMap b c) ↔ (b = 0 ∧ c = 0)`（判原点）、`↔ c = 0`（判 `C` 侧）、`↔ b = 0`（判 `B` 侧）。
   反例一律是 `(0,0)` / `(0,1)` 与 `(1,0)`：谱完全相同（§90 `zero_class_char_single`），而
   命题真假相反。
6. **边界的正面对照**：`(b = 0 ∨ c = 0)` 这个**析取**在零类上恒真，因此可判
   （`F := fun _ => True` 即见证）；不可判的只是「哪一侧」。边界不是「零类盲」，而是
   「零类只能看见『至少一侧为零』」。

## 结果（18 条定理，2 定义，零 sorry）

1. `specMap`（定义）/ `spectralProbe`（定义）。
2. `specMap_apply`：`specMap b c t = mixedChar t b c`（定义展开）。
3. `specMap_eq_iff`：两谱相等 ⟺ 同 `(bc)²`。
4. `probe_eq_iff_specMap_eq`：单点读数相等 ⟺ 整条谱相等（读数是**完备**的）。
5. `specMap_of_zero_class`：`bc = 0 ⟹ specMap b c = mixedBase`（零类谱塌成基式）。
6. `specMap_scale_invariant` / `specMap_flip_invariant`：规范移动与单侧翻号都不改谱。
7. `gauge_moves_carrier_not_spectrum`：`(1,1) → (2,1/2)` 载体变、谱不变（规范轨道非平凡）。
8. `spectralProbe_specMap`：`probe (specMap b c) = (bc)²`。
9. `spectralProbe_eq_zero_iff` / `spectralProbe_ne_zero_iff`：读数归零 ⟺ `bc = 0`。
10. `spectralProbe_detects_degeneracy`：读数非零 ⟺ `b ≠ 0 ∧ c ≠ 0`。
11. `zero_class_probe_vanishes`：零类读数恒为 `0`。
12. `nonzero_orbit_iff_probe_eq`：`bc ≠ 0` 时可移动 ⟺ 读数相等（§65 完备性的读数版）。
13. `spectral_axis_disjunction_trivial`：`(b = 0 ∨ c = 0)` 谱可判（恒真）。
14. `no_spectral_origin_reader` / `no_spectral_c_side_reader` / `no_spectral_b_side_reader`：
    谱不可判原点、不可判 `C` 侧、不可判 `B` 侧（三条不可分离定理）。
15. `spectral_observability_verdict`：判决合取。

## 判决

1. **`B_耦合` 判据的合法形态被钉死**：判据可以依赖 `(bc)² ≠ 0`（谱可判，§66 的上界要求
   因此是一个**可观测**条件），不能依赖「哪个块为零」（谱不可判）。§90 的判词现在是一条定理。
2. **「读数不足」在混型上的精确形态**：读数不少（`probe` 是完备不变量，§63 已机检），
   而是**读数对零类的三轨完全失明**；失明不是因为函数不够好，而是因为不存在（不可分离）。
3. **非零类 1 : 1 的机制**：`probe` 直接等于 `(bc)²`，而 §65 的完备性说 `(bc)²` 就是轨道
   坐标 ⟹ 谱层与载体层在非零类上互为坐标，零类上塌成三点。整条边界是
   「非零类：读数 = 坐标；零类：读数 = 常数」。
4. **与 §66/§67 的接口**：`B = 15` 给出 `(bc)² = 225`，读数非零 ⟹ 非退化 ⟹ 落在非零类，
   于是 `1 : 1` 成立；但 §66 的实谱上界 `(bc)² ≤ 0.293556` 与 `225` 不相容，说明
   **若读数非零被升格为公设，`B = 15` 分支被排除**——这条裁决仍待用户拍板，本批只提供
   其形式化前提（可观测性），不代作裁决。

## 诚实边界

1. 谱仍是混型闭式 `mixedBase t + (bc)²`；纯标量 / 纯转动型的可判边界未碰。
2. 「不存在读数函数」是在 `ℝ → ℝ` 的谱函数空间上陈述的，未覆盖「带有限个采样点的读数」
   —— 但单点已完备（`probe_eq_iff_specMap_eq`），采样增多不增信息。
3. 未把 `specMap` 与矩阵层特征多项式对接（矩阵层的行列式含 `s(t−s) − bc`，与 `mixedChar`
   不同族，这一层间不匹配仍开）。
4. 不可分离定理只针对零类；非零类是否有别的不可判量（如 `bc` 的符号）由 §65 的符号规范
   处理，未另证。
-/

import MUFPFormalization.MixedZeroOrbitAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.MixedSpectralObservabilityAudit

open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedCouplingGaugeAudit (mixed_complete_invariant)
open MUFPF.MixedGaugeOrbitAudit (mixed_orbit_complete)
open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_complete zero_class_char_eq_base
  zero_class_char_single)

/-- 把谱当对象：`b, c` 决定整条本征值函数 `t ↦ mixedChar t b c`。 -/
noncomputable def specMap (b c : ℝ) : ℝ → ℝ := fun t => mixedChar t b c

/-- 单点读数：取 `t = 0` 处的谱值再减掉基式（`mixedBase 0 = 0`）。 -/
noncomputable def spectralProbe (f : ℝ → ℝ) : ℝ := f 0 - mixedBase 0

/-- 定义展开：`specMap b c t = mixedChar t b c`。 -/
theorem specMap_apply (b c t : ℝ) : specMap b c t = mixedChar t b c := rfl

/-- ★★★ 两谱相等 ⟺ 同 `(bc)²`：谱函数已把耦合的全部信息压成一个平方。 -/
theorem specMap_eq_iff (b c b' c' : ℝ) :
    specMap b c = specMap b' c' ↔ (b * c) ^ 2 = (b' * c') ^ 2 := by
  constructor
  · intro h
    have h0 : mixedChar 0 b c = mixedChar 0 b' c' := congrFun h 0
    exact (mixed_complete_invariant 0 b c b' c').1 h0
  · intro hsq
    funext t
    change mixedBase t + (b * c) ^ 2 = mixedBase t + (b' * c') ^ 2
    rw [hsq]

/-- ★★ 零类的谱就是基式：`bc = 0 ⟹ specMap b c = mixedBase`。 -/
theorem specMap_of_zero_class (b c : ℝ) (h : b * c = 0) :
    specMap b c = mixedBase := by
  funext t
  exact zero_class_char_eq_base t b c h

/-- ★★ 规范移动不改谱：`specMap (λb) (c/λ) = specMap b c`（`λ ≠ 0`）。 -/
theorem specMap_scale_invariant (b c lam : ℝ) (h : lam ≠ 0) :
    specMap (lam * b) (c / lam) = specMap b c := by
  funext t
  change mixedBase t + ((lam * b) * (c / lam)) ^ 2 = mixedBase t + (b * c) ^ 2
  have hmul : (lam * b) * (c / lam) = b * c := by field_simp
  rw [hmul]

/-- ★★ 单侧翻号不改谱：`specMap (−b) c = specMap b c`。 -/
theorem specMap_flip_invariant (b c : ℝ) : specMap (-b) c = specMap b c := by
  funext t
  change mixedBase t + ((-b) * c) ^ 2 = mixedBase t + (b * c) ^ 2
  have hmul : (-b) * c = -(b * c) := by ring
  rw [hmul]
  ring

/-- ★★★ 规范轨道非平凡：`(1,1) → (2,1/2)` 载体变、谱不变。 -/
theorem gauge_moves_carrier_not_spectrum :
    mixedMove 1 1 2 (1 / 2) ∧ specMap 1 1 = specMap 2 (1 / 2) ∧
      ¬ ((1 : ℝ), (1 : ℝ)) = (2, (1 / 2 : ℝ)) := by
  refine ⟨⟨2, by norm_num, Or.inl ⟨by norm_num, by norm_num⟩⟩, ?_, ?_⟩
  · simpa using (specMap_scale_invariant 1 1 2 (by norm_num)).symm
  · intro hpair
    have h1 : (1 : ℝ) = 2 := congrArg Prod.fst hpair
    norm_num at h1

/-- ★★★ 读数就是平方：`probe (specMap b c) = (bc)²`。 -/
theorem spectralProbe_specMap (b c : ℝ) :
    spectralProbe (specMap b c) = (b * c) ^ 2 := by
  unfold spectralProbe specMap mixedChar
  ring

/-- ★★★ 单点读数相等 ⟺ 整条谱相等：一个数已是全部信息。 -/
theorem probe_eq_iff_specMap_eq (b c b' c' : ℝ) :
    spectralProbe (specMap b c) = spectralProbe (specMap b' c') ↔
      specMap b c = specMap b' c' := by
  rw [spectralProbe_specMap b c, spectralProbe_specMap b' c', specMap_eq_iff]

/-- ★★ 读数归零 ⟺ `bc = 0`。 -/
theorem spectralProbe_eq_zero_iff (b c : ℝ) :
    spectralProbe (specMap b c) = 0 ↔ b * c = 0 := by
  rw [spectralProbe_specMap]
  constructor
  · intro h
    have h2 : (b * c) * (b * c) = 0 := by
      rw [← pow_two]
      exact h
    exact mul_self_eq_zero.mp h2
  · intro h
    rw [h]
    norm_num

/-- ★★ 读数非零 ⟺ `bc ≠ 0`。 -/
theorem spectralProbe_ne_zero_iff (b c : ℝ) :
    spectralProbe (specMap b c) ≠ 0 ↔ b * c ≠ 0 := by
  constructor
  · intro h hbc
    exact h ((spectralProbe_eq_zero_iff b c).2 hbc)
  · intro h hz
    exact h ((spectralProbe_eq_zero_iff b c).1 hz)

/-- ★★★★ **读数判退化**：读数非零 ⟺ 两个耦合块都非零（退化是可观测的）。 -/
theorem spectralProbe_detects_degeneracy (b c : ℝ) :
    spectralProbe (specMap b c) ≠ 0 ↔ (b ≠ 0 ∧ c ≠ 0) := by
  rw [spectralProbe_ne_zero_iff]
  exact ⟨fun h => ⟨fun hb => h (by rw [hb, zero_mul]),
      fun hc => h (by rw [hc, mul_zero])⟩,
    fun h => mul_ne_zero h.1 h.2⟩

/-- ★★ 零类读数恒为零。 -/
theorem zero_class_probe_vanishes (b c : ℝ) (h : b * c = 0) :
    spectralProbe (specMap b c) = 0 :=
  (spectralProbe_eq_zero_iff b c).2 h

/-- ★★★★ **非零类的可移动 ⟺ 读数相等**：谱层与载体层在非零类上互为坐标。 -/
theorem nonzero_orbit_iff_probe_eq (b c b' c' : ℝ) (hbc : b * c ≠ 0) :
    mixedMove b c b' c' ↔
      spectralProbe (specMap b c) = spectralProbe (specMap b' c') := by
  rw [spectralProbe_specMap b c, spectralProbe_specMap b' c']
  exact mixedMove_complete b c b' c' hbc

/-- ★★★ 边界的正面对照：`(b = 0 ∨ c = 0)` 在零类上恒真，因此谱可判这一**析取**。 -/
theorem spectral_axis_disjunction_trivial :
    ∃ F : (ℝ → ℝ) → Prop, ∀ b c : ℝ, b * c = 0 → (F (specMap b c) ↔ (b = 0 ∨ c = 0)) := by
  refine ⟨fun _ => True, ?_⟩
  intro b c h
  constructor
  · intro _
    exact eq_zero_or_eq_zero_of_mul_eq_zero h
  · intro _
    trivial

/-- ★★★★ **不可判原点**：不存在只依赖谱的谓词能判定 `(b,c) = (0,0)`。 -/
theorem no_spectral_origin_reader :
    ¬ ∃ F : (ℝ → ℝ) → Prop,
      ∀ b c : ℝ, b * c = 0 → (F (specMap b c) ↔ (b = 0 ∧ c = 0)) := by
  rintro ⟨F, hF⟩
  have hspec : specMap (0 : ℝ) 0 = specMap 1 0 := by
    funext t
    exact zero_class_char_single t 0 0 1 0 (by norm_num) (by norm_num)
  have hT : F (specMap (0 : ℝ) 0) := (hF 0 0 (by norm_num)).2 ⟨rfl, rfl⟩
  have hN : ¬ F (specMap (1 : ℝ) 0) := by
    intro hc
    have h2 : (1 : ℝ) = 0 ∧ (0 : ℝ) = 0 := (hF 1 0 (by norm_num)).1 hc
    have h10 : (1 : ℝ) = 0 := h2.1
    norm_num at h10
  rw [hspec] at hT
  exact hN hT

/-- ★★★★ **不可判 `C` 侧**：不存在只依赖谱的谓词能判定 `c = 0`。 -/
theorem no_spectral_c_side_reader :
    ¬ ∃ F : (ℝ → ℝ) → Prop, ∀ b c : ℝ, b * c = 0 → (F (specMap b c) ↔ c = 0) := by
  rintro ⟨F, hF⟩
  have hspec : specMap (0 : ℝ) 1 = specMap 1 0 := by
    funext t
    exact zero_class_char_single t 0 1 1 0 (by norm_num) (by norm_num)
  have hN : ¬ F (specMap (0 : ℝ) 1) := by
    intro hc
    have h10 : (1 : ℝ) = 0 := (hF 0 1 (by norm_num)).1 hc
    norm_num at h10
  have hT : F (specMap (1 : ℝ) 0) := (hF 1 0 (by norm_num)).2 rfl
  rw [hspec] at hN
  exact hN hT

/-- ★★★★ **不可判 `B` 侧**：不存在只依赖谱的谓词能判定 `b = 0`。 -/
theorem no_spectral_b_side_reader :
    ¬ ∃ F : (ℝ → ℝ) → Prop, ∀ b c : ℝ, b * c = 0 → (F (specMap b c) ↔ b = 0) := by
  rintro ⟨F, hF⟩
  have hspec : specMap (0 : ℝ) 1 = specMap 1 0 := by
    funext t
    exact zero_class_char_single t 0 1 1 0 (by norm_num) (by norm_num)
  have hT : F (specMap (0 : ℝ) 1) := (hF 0 1 (by norm_num)).2 rfl
  have hN : ¬ F (specMap (1 : ℝ) 0) := by
    intro hc
    have h10 : (1 : ℝ) = 0 := (hF 1 0 (by norm_num)).1 hc
    norm_num at h10
  rw [hspec] at hT
  exact hN hT

/-- ★★★★ **谱层可判边界判决**：读数完备、判退化、不可判三侧。 -/
theorem spectral_observability_verdict (b c : ℝ) :
    (spectralProbe (specMap b c) = (b * c) ^ 2) ∧
      (spectralProbe (specMap b c) ≠ 0 ↔ (b ≠ 0 ∧ c ≠ 0)) ∧
      (¬ ∃ F : (ℝ → ℝ) → Prop,
        ∀ b c : ℝ, b * c = 0 → (F (specMap b c) ↔ (b = 0 ∧ c = 0))) ∧
      (¬ ∃ F : (ℝ → ℝ) → Prop, ∀ b c : ℝ, b * c = 0 → (F (specMap b c) ↔ c = 0)) ∧
      (¬ ∃ F : (ℝ → ℝ) → Prop, ∀ b c : ℝ, b * c = 0 → (F (specMap b c) ↔ b = 0)) :=
  ⟨spectralProbe_specMap b c, spectralProbe_detects_degeneracy b c,
    no_spectral_origin_reader, no_spectral_c_side_reader, no_spectral_b_side_reader⟩

end MUFPF.MixedSpectralObservabilityAudit
