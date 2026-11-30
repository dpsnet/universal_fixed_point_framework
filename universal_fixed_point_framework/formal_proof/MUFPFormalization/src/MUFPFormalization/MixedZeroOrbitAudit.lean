/-
  §90 零耦合的三个轨道：谱类塌成一点而复本征值/载体仍分三轨（第 141 批）

## 问题

§63 只给出「`bc = 0` 时轨道完备性失效」的一条反例（`(1,0)` 与 `(0,1)` 同平方不可互达），
§65.7-3 把「`bc = 0` 的轨道结构只给反例，未做分类」登记为开口。本批把这条做完，并顺手
把 §65 的「移动关系」升成一个真正的等价关系（自反、对称、传递），使「轨道」一词有定义可依。

## 做法

把 §65 的规范移动 `(b,c) ↦ (±λb, c/λ)`（`λ ≠ 0`）抽象成一个谓词 `mixedMove b c b' c'`，
然后在**零类** `bc = 0` 上把移动关系完全刻画：

1. **等价关系**：`mixedMove` 自反、对称、传递（§65 只有 sound/complete，没有这三条）。
2. **`bc ≠ 0` 时仍是谱等价**：`mixedMove b c b' c' ↔ (bc)² = (b'c')²`（照抄 §65 的完备性）。
3. **`bc = 0` 时恰三轨道**：`⟨0,0⟩`、`⟨b ≠ 0, c = 0⟩`、`⟨b = 0, c ≠ 0⟩`
   —— 三条各自对移动封闭、互不相达、穷尽，即零类被**恰三个**轨道填满，
   而不是 §65 反例所暗示的「无穷多碎片」。
4. **零类只给一个谱点**：`bc = 0` 时 `mixedChar t b c = mixedBase t`，与 `(b,c)` 的具体取值全无关
   —— 三条轨道在谱层完全不可分，三个载体塌成一个本征值多项式。
5. **单点读数即谱类标号**：`mixedChar 0 b c = (bc)²`，而 `(bc)²` 是 §63 的完备不变量
   ⟹ 一个标量读数已经把谱类定死。于是零类的「读数不足」不是读数不完整，
   而是**读数把一个三轨的载体空间压成一个点**。

## 结果（22 条定理，1 定义，零 sorry）

1. `mixedMove`（定义）：`∃ λ ≠ 0, (b' = λb ∧ c' = c/λ) ∨ (b' = −λb ∧ c' = c/λ)`。
2. `mixedMove_refl` / `mixedMove_symm` / `mixedMove_trans` / `mixedMove_equivalence`：移动关系是等价关系。
3. `mixedMove_sound` / `mixedMove_complete`：`bc ≠ 0` 时移动 ⟺ 同平方（§65 的完备性重述）。
4. `zero_class_char_eq_base` / `zero_class_char_single`：`bc = 0 ⟹ mixedChar t b c = mixedBase t`，
   且零类内任意两对给出**同一个**本征值多项式。
5. `mixedMove_preserves_zero`：移动保持零类（`bc = 0 ⟹ b'c' = 0`）。
6. `origin_orbit_closed` / `b_axis_orbit_class` / `c_axis_orbit_class`：三条轨道各自封闭
   （原点是可逆像的固定点；`b` 轴轨与 `c` 轴轨各自向内封闭）。
7. `b_axis_single_orbit` / `c_axis_single_orbit`：每条轴**只有一个**轨道（非零标注任意两点互达）。
8. `zero_trichotomy`：`bc = 0 ⟹ (0,0) ∨ (b≠0 ∧ c=0) ∨ (b=0 ∧ c≠0)`。
9. `zero_class_exactly_three_orbits`：零类内「可移动」**当且仅当**两点落在三条轨道中的同一条
   —— 这是 §65.7-3 开口的正解（不是反例，是分类）。
10. `zero_class_not_one_orbit`：`(1,0)` 与 `(0,1)` 不可互达（三轨是实的，不是一轨）。
11. `zero_class_reading_vanishes`：零类在四个框架点上的读数全为 `0`。
12. `reading_at_zero_is_class_label`：单点读数 `mixedChar 0 b c = (bc)²`，且该读数相等 ⟺ 谱类相等。
13. `mixedChar_swap`：`mixedChar t b c = mixedChar t c b`（两轴在参数置换下互为镜像，谱无法分辨）。
14. `nonzero_class_no_axis`：`bc ≠ 0 ⟹ b ≠ 0 ∧ c ≠ 0`（轴点只出现在零类）。
15. `zero_orbit_verdict`：判决合取。

## 判决

1. **零类是「谱—载体」差的最大点**：谱层（一个本征值多项式）与载体层（三条轨道）在 `bc = 0`
   处的比值是 `1 : 3`；`bc ≠ 0` 处是 `1 : 1`（§65 的完备性）。所以 §28–§57 的「标量读数不足」
   在混型上有精确形态：**不足发生在零测集上，但一旦发生就是三倍**。
2. **`B_耦合` 判据的负面边界再加一条**：若读数（`(bc)²`）为 `0`，则无法判断耦合是 `B = 0`
   还是 `C = 0`——两种退化给出同一谱、同一读数、同一导数层（§61 的耦合盲）。
   这使「读数非零」升格为公设的候选（§66 的 `(bc)² ≤ 0.293556`）有了一个下界形态：
   读数非零不仅是上界，还是**区分两个退化侧的唯一手段**。
3. 单点读数已完备，因此「多读几个点取更多信息」在本载体上**不成立**：四个框架点读的是同一个
   数（§57），零类读的是 `0`。要区分三轨，只能看载体结构（哪个块为零），不能看谱。

## 诚实边界

1. 只在混型闭式 `mixedBase t + (bc)²` 上做；纯标量/纯转动型的零类轨道未碰。
2. 「恰三轨道」是把 `mixedMove` 当轨道关系的形式化（封闭 + 互斥 + 穷尽），
   不是群论意义上的轨道计数（没有构造商空间）。
3. 未把 `mixedMove` 与矩阵层面的相似变换对接（`(b,c)` 的规范移动在矩阵上的实现仍是 §65 的口径）。
4. 在 `ℝ` 上陈述；`bc = 0` 的「三轨」在复系数下同形，未另证。
-/

import MUFPFormalization.MixedGaugeOrbitAudit
import MUFPFormalization.MixedQuarticRangeAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.MixedZeroOrbitAudit

open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedCouplingGaugeAudit (mixed_complete_invariant)
open MUFPF.MixedGaugeOrbitAudit (mixed_orbit_sound mixed_orbit_complete)
open MUFPF.MixedQuarticRangeAudit (mixed_reading_at_base_roots)
open MUFPF.GNBridgeAudit (dlmin)

/-- 混型耦合空间上的规范移动：`(b,c) ↦ (±λb, c/λ)`，`λ ≠ 0`。 -/
def mixedMove (b c b' c' : ℝ) : Prop :=
  ∃ lam : ℝ, lam ≠ 0 ∧
    ((b' = lam * b ∧ c' = c / lam) ∨ (b' = -lam * b ∧ c' = c / lam))

/-- 移动关系自反（`λ = 1`）。 -/
theorem mixedMove_refl (b c : ℝ) : mixedMove b c b c := by
  refine ⟨1, one_ne_zero, Or.inl ⟨?_, ?_⟩⟩
  · ring
  · simp

/-- ★ 移动关系对称（`λ ↦ 1/λ`，符号分支保留）。 -/
theorem mixedMove_symm (b c b' c' : ℝ) (h : mixedMove b c b' c') :
    mixedMove b' c' b c := by
  rcases h with ⟨lam, hne, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · refine ⟨1 / lam, one_div_ne_zero hne, Or.inl ⟨?_, ?_⟩⟩
    · rw [hb]
      field_simp
    · rw [hc]
      field_simp
  · refine ⟨1 / lam, one_div_ne_zero hne, Or.inr ⟨?_, ?_⟩⟩
    · rw [hb]
      field_simp
    · rw [hc]
      field_simp

/-- ★ 移动关系传递（两个 `λ` 相乘，符号累加）。 -/
theorem mixedMove_trans (b c b' c' b'' c'' : ℝ)
    (h1 : mixedMove b c b' c') (h2 : mixedMove b' c' b'' c'') :
    mixedMove b c b'' c'' := by
  rcases h1 with ⟨l1, h1ne, ⟨h1b, h1c⟩ | ⟨h1b, h1c⟩⟩ <;>
    rcases h2 with ⟨l2, h2ne, ⟨h2b, h2c⟩ | ⟨h2b, h2c⟩⟩
  · refine ⟨l1 * l2, mul_ne_zero h1ne h2ne, Or.inl ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨l1 * l2, mul_ne_zero h1ne h2ne, Or.inr ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨l1 * l2, mul_ne_zero h1ne h2ne, Or.inr ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨l1 * l2, mul_ne_zero h1ne h2ne, Or.inl ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp

/-- ★★ 移动关系是等价关系（自反 + 对称 + 传递）。 -/
theorem mixedMove_equivalence (b c : ℝ) :
    mixedMove b c b c ∧
      (∀ b' c', mixedMove b c b' c' → mixedMove b' c' b c) ∧
      (∀ b' c' b'' c'', mixedMove b c b' c' → mixedMove b' c' b'' c'' →
        mixedMove b c b'' c'') :=
  ⟨mixedMove_refl b c, fun b' c' h => mixedMove_symm b c b' c' h,
    fun b' c' b'' c'' h1 h2 => mixedMove_trans b c b' c' b'' c'' h1 h2⟩

/-- 移动保 `(bc)²`（§65 `mixed_orbit_sound` 的定义化重述）。 -/
theorem mixedMove_sound (b c b' c' : ℝ) (h : mixedMove b c b' c') :
    (b * c) ^ 2 = (b' * c') ^ 2 :=
  mixed_orbit_sound b b' c c' h

/-- ★★ `bc ≠ 0` 时移动 ⟺ 同平方（§65 完备性的定义化重述）。 -/
theorem mixedMove_complete (b c b' c' : ℝ) (hbc : b * c ≠ 0) :
    mixedMove b c b' c' ↔ (b * c) ^ 2 = (b' * c') ^ 2 :=
  mixed_orbit_complete b b' c c' hbc

/-- ★★ 零类的本征值多项式就是基式：`bc = 0 ⟹ mixedChar t b c = mixedBase t`。 -/
theorem zero_class_char_eq_base (t b c : ℝ) (h : b * c = 0) :
    mixedChar t b c = mixedBase t := by
  unfold mixedChar
  rw [h]
  ring

/-- ★★★ 零类内任意两对耦合给出**同一个**本征值多项式。 -/
theorem zero_class_char_single (t b c b' c' : ℝ)
    (h : b * c = 0) (h' : b' * c' = 0) :
    mixedChar t b c = mixedChar t b' c' := by
  rw [zero_class_char_eq_base t b c h, zero_class_char_eq_base t b' c' h']

/-- ★ 移动保持零类。 -/
theorem mixedMove_preserves_zero (b c b' c' : ℝ) (h : mixedMove b c b' c')
    (hz : b * c = 0) : b' * c' = 0 := by
  have hsq := mixedMove_sound b c b' c' h
  have h2 : (b' * c') ^ 2 = 0 := by
    rw [← hsq, hz]
    ring
  have h3 : (b' * c') * (b' * c') = 0 := by
    rw [← h2]
    ring
  exact mul_self_eq_zero.mp h3

/-- ★★ 原点轨道封闭：`(b,c) = (0,0)` 当且仅当像也是 `(0,0)`。 -/
theorem origin_orbit_closed (b c b' c' : ℝ) (hm : mixedMove b c b' c') :
    (b = 0 ∧ c = 0) ↔ (b' = 0 ∧ c' = 0) := by
  have key : ∀ (x y x' y' : ℝ), mixedMove x y x' y' → x = 0 → y = 0 →
      x' = 0 ∧ y' = 0 := by
    intro x y x' y' hm' hx hy
    rcases hm' with ⟨lam, hne, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
    · exact ⟨by rw [hb, hx]; ring, by rw [hc, hy]; exact zero_div lam⟩
    · exact ⟨by rw [hb, hx]; ring, by rw [hc, hy]; exact zero_div lam⟩
  exact ⟨fun ⟨hb, hc⟩ => key b c b' c' hm hb hc,
    fun ⟨hb', hc'⟩ => key b' c' b c (mixedMove_symm b c b' c' hm) hb' hc'⟩

/-- ★★ `b` 轴轨道封闭：`b ≠ 0 ∧ c = 0` 当且仅当像落回 `b` 轴（原点除外）。 -/
theorem b_axis_orbit_class (b c b' c' : ℝ) (hm : mixedMove b c b' c') :
    (b ≠ 0 ∧ c = 0) ↔ (b' ≠ 0 ∧ c' = 0) := by
  have key : ∀ (x y x' y' : ℝ), mixedMove x y x' y' → x ≠ 0 → y = 0 →
      x' ≠ 0 ∧ y' = 0 := by
    intro x y x' y' hm' hx hy
    rcases hm' with ⟨lam, hne, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
    · exact ⟨by rw [hb]; exact mul_ne_zero hne hx, by rw [hc, hy]; exact zero_div lam⟩
    · exact ⟨by rw [hb, neg_mul]; exact neg_ne_zero.mpr (mul_ne_zero hne hx),
        by rw [hc, hy]; exact zero_div lam⟩
  exact ⟨fun ⟨hb, hc⟩ => key b c b' c' hm hb hc,
    fun ⟨hb', hc'⟩ => key b' c' b c (mixedMove_symm b c b' c' hm) hb' hc'⟩

/-- ★★ `c` 轴轨道封闭：`b = 0 ∧ c ≠ 0` 当且仅当像落回 `c` 轴（原点除外）。 -/
theorem c_axis_orbit_class (b c b' c' : ℝ) (hm : mixedMove b c b' c') :
    (b = 0 ∧ c ≠ 0) ↔ (b' = 0 ∧ c' ≠ 0) := by
  have key : ∀ (x y x' y' : ℝ), mixedMove x y x' y' → x = 0 → y ≠ 0 →
      x' = 0 ∧ y' ≠ 0 := by
    intro x y x' y' hm' hx hy
    rcases hm' with ⟨lam, hne, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
    · exact ⟨by rw [hb, hx]; ring, by rw [hc]; exact div_ne_zero hy hne⟩
    · exact ⟨by rw [hb, hx]; ring, by rw [hc]; exact div_ne_zero hy hne⟩
  exact ⟨fun ⟨hb, hc⟩ => key b c b' c' hm hb hc,
    fun ⟨hb', hc'⟩ => key b' c' b c (mixedMove_symm b c b' c' hm) hb' hc'⟩

/-- ★★★ `b` 轴只有一个轨道：轴上任意两个非零点互达（`λ = b'/b`）。 -/
theorem b_axis_single_orbit (b c b' c' : ℝ) (hb : b ≠ 0) (hc : c = 0)
    (hb' : b' ≠ 0) (hc' : c' = 0) : mixedMove b c b' c' := by
  refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨?_, ?_⟩⟩
  · field_simp
  · rw [hc, hc']
    simp

/-- ★★★ `c` 轴只有一个轨道：轴上任意两个非零点互达（`λ = c/c'`）。 -/
theorem c_axis_single_orbit (b c b' c' : ℝ) (hb : b = 0) (hc : c ≠ 0)
    (hb' : b' = 0) (hc' : c' ≠ 0) : mixedMove b c b' c' := by
  refine ⟨c / c', div_ne_zero hc hc', Or.inl ⟨?_, ?_⟩⟩
  · rw [hb, hb']
    ring
  · field_simp

/-- ★★ 零类三分：`bc = 0 ⟹ 原点 ∨ b 轴 ∨ c 轴`。 -/
theorem zero_trichotomy (b c : ℝ) (h : b * c = 0) :
    (b = 0 ∧ c = 0) ∨ (b ≠ 0 ∧ c = 0) ∨ (b = 0 ∧ c ≠ 0) := by
  rcases eq_zero_or_eq_zero_of_mul_eq_zero h with hb | hc
  · by_cases hc0 : c = 0
    · exact Or.inl ⟨hb, hc0⟩
    · exact Or.inr (Or.inr ⟨hb, hc0⟩)
  · by_cases hb0 : b = 0
    · exact Or.inl ⟨hb0, hc⟩
    · exact Or.inr (Or.inl ⟨hb0, hc⟩)

/-- ★★★★ **零类恰三轨道**：零类内可移动 ⟺ 两点落在同一条轨道（原点 / `b` 轴 / `c` 轴）。 -/
theorem zero_class_exactly_three_orbits (b c b' c' : ℝ)
    (h : b * c = 0) (h' : b' * c' = 0) :
    mixedMove b c b' c' ↔
      ((b = 0 ∧ c = 0 ∧ b' = 0 ∧ c' = 0) ∨
        (b ≠ 0 ∧ c = 0 ∧ b' ≠ 0 ∧ c' = 0) ∨
        (b = 0 ∧ c ≠ 0 ∧ b' = 0 ∧ c' ≠ 0)) := by
  constructor
  · intro hm
    rcases zero_trichotomy b c h with ⟨hb, hc⟩ | ⟨hb, hc⟩ | ⟨hb, hc⟩
    · have hcl := (origin_orbit_closed b c b' c' hm).1 ⟨hb, hc⟩
      exact Or.inl ⟨hb, hc, hcl⟩
    · have hcl := (b_axis_orbit_class b c b' c' hm).1 ⟨hb, hc⟩
      exact Or.inr (Or.inl ⟨hb, hc, hcl⟩)
    · have hcl := (c_axis_orbit_class b c b' c' hm).1 ⟨hb, hc⟩
      exact Or.inr (Or.inr ⟨hb, hc, hcl⟩)
  · intro htri
    rcases htri with ⟨hb, hc, hb', hc'⟩ | ⟨hb, hc, hb', hc'⟩ | ⟨hb, hc, hb', hc'⟩
    · rw [hb, hc, hb', hc']
      exact mixedMove_refl 0 0
    · exact b_axis_single_orbit b c b' c' hb hc hb' hc'
    · exact c_axis_single_orbit b c b' c' hb hc hb' hc'

/-- ★★ 三轨是实的：`(1,0)` 与 `(0,1)` 不可互达。 -/
theorem zero_class_not_one_orbit : ¬ mixedMove (1 : ℝ) 0 0 1 := by
  rintro ⟨lam, hne, ⟨-, h1⟩ | ⟨-, h1⟩⟩
  · have h : (1 : ℝ) = 0 := by rw [h1]; exact zero_div lam
    norm_num at h
  · have h : (1 : ℝ) = 0 := by rw [h1]; exact zero_div lam
    norm_num at h

/-- ★★ 零类在四个框架点上的读数全为 `0`。 -/
theorem zero_class_reading_vanishes (b c : ℝ) (hz : b * c = 0) :
    mixedChar 0 b c = 0 ∧ mixedChar 1 b c = 0 ∧
      mixedChar 2 b c = 0 ∧ mixedChar (1 + dlmin) b c = 0 := by
  obtain ⟨h0, h1, h2, h3⟩ := mixed_reading_at_base_roots b c
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [h0, hz]; norm_num
  · rw [h1, hz]; norm_num
  · rw [h2, hz]; norm_num
  · rw [h3, hz]; norm_num

/-- ★★★ **单点读数即谱类标号**：`mixedChar 0 b c = (bc)²`，且读数相等 ⟺ 谱类相等。 -/
theorem reading_at_zero_is_class_label (b c b' c' : ℝ) :
    (mixedChar 0 b c = (b * c) ^ 2) ∧
      (mixedChar 0 b c = mixedChar 0 b' c' ↔ (b * c) ^ 2 = (b' * c') ^ 2) :=
  ⟨(mixed_reading_at_base_roots b c).1, mixed_complete_invariant 0 b c b' c'⟩

/-- ★ 两轴在参数置换下互为镜像：`mixedChar t b c = mixedChar t c b`。 -/
theorem mixedChar_swap (t b c : ℝ) : mixedChar t b c = mixedChar t c b := by
  unfold mixedChar
  ring

/-- ★ 轴点只出现在零类：`bc ≠ 0 ⟹ b ≠ 0 ∧ c ≠ 0`。 -/
theorem nonzero_class_no_axis (b c : ℝ) (h : b * c ≠ 0) : b ≠ 0 ∧ c ≠ 0 :=
  ⟨fun h0 => h (by rw [h0, zero_mul]), fun h0 => h (by rw [h0, mul_zero])⟩

/-- ★★★ **零耦合轨道判决**：三轨封闭、谱塌一点、读数归零、单点即标号。 -/
theorem zero_orbit_verdict (b c : ℝ) (h : b * c = 0) :
    (mixedMove b c b c) ∧
      (∀ t : ℝ, mixedChar t b c = mixedBase t) ∧
      (mixedChar 0 b c = 0 ∧ mixedChar (1 + dlmin) b c = 0) ∧
      (¬ mixedMove (1 : ℝ) 0 0 1) ∧
      ((b = 0 ∧ c = 0) ∨ (b ≠ 0 ∧ c = 0) ∨ (b = 0 ∧ c ≠ 0)) := by
  refine ⟨mixedMove_refl b c, ?_, ?_, zero_class_not_one_orbit, zero_trichotomy b c h⟩
  · intro t
    exact zero_class_char_eq_base t b c h
  · exact ⟨(zero_class_reading_vanishes b c h).1,
      (zero_class_reading_vanishes b c h).2.2.2⟩

end MUFPF.MixedZeroOrbitAudit
