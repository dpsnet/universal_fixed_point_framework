/-
  §96 零类轨道数的普适公式：3 + 「非零归零值的符号类」数（第 147 批）

  §95 把三型的轨道账算成「混型 3 / 标量 4 / 转动 4」，但只到实例层。本模块把它提成公式：

  一、**轨道结构本身与型无关**。`mixedMove` 只是 `(x,y) ↦ (±λx, y/λ)`，于是任意耦合对
      的四族分解 `原点 / 第一轴 / 第二轴 / 「乘积非零且平方相等」` 是纯代数定理；
  二、**型只经由归零集进入**。给定只依赖乘积的读数 `φ`，把零集写成 `{0} ∪ P`，
      则零类内的同轨判据变成 `三轴 ∨ (两点乘积都在 P 且相等)`；
  三、**数轨道**：三轴占 3 条；`P` 里每个「符号类」`{ρ, −ρ}` 占 1 条（翻号分支把乘积变相反数），
      所以轨道数 = 3 + #(P 模 ±)。

  三型落到公式上：混型 `P = ∅` → 3；标量 `P = {h}`（`t = 1`）或 `{h+h²}`（`t = 1+h`）→ 4；
  转动 `P = {h}` 或 `{h−h²}` → 4。三型的 `P` 都不含相反数对，故「值数」与「符号类数」相同。
-/
import MUFPFormalization.PureTypeZeroOrbitAudit
import Mathlib.Tactic

namespace MUFPF.ZeroOrbitCountFormulaAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_sound mixedMove_refl
  mixedMove_complete b_axis_single_orbit c_axis_single_orbit zero_trichotomy
  zero_class_exactly_three_orbits)
open MUFPF.PureTypeZeroOrbitAudit (scalarReading scalarReading_zero_iff)

/-- 混型读数（作为乘积的函数）：`ρ ↦ ρ²`。 -/
noncomputable def mixedProductReading (r : ℝ) : ℝ := r ^ 2

/-- 纯标量型读数（作为乘积的函数）：`ρ ↦ ρ(ρ − h)`。 -/
noncomputable def scalarProductReading (r : ℝ) : ℝ := r * (r - dlmin)

/-- **零类判据模板**：三轴各一支 + 「乘积同属 `P` 且相等」一支。
    `P` 取 `∅` 得三族，取 `{h}` 得四族。 -/
def ZeroCriterion (P : ℝ → Prop) (x y x' y' : ℝ) : Prop :=
  (x = 0 ∧ y = 0 ∧ x' = 0 ∧ y' = 0) ∨
    (x ≠ 0 ∧ y = 0 ∧ x' ≠ 0 ∧ y' = 0) ∨
    (x = 0 ∧ y ≠ 0 ∧ x' = 0 ∧ y' ≠ 0) ∨
    (P (x * y) ∧ P (x' * y') ∧ x * y = x' * y')

/-- 混型乘积读数的零集只有 `0`。 -/
theorem mixedProductReading_zero_iff (r : ℝ) :
    mixedProductReading r = 0 ↔ r = 0 := by
  unfold mixedProductReading
  constructor
  · intro h
    have h2 : r * r = 0 := by rw [pow_two] at h; exact h
    exact mul_self_eq_zero.mp h2
  · intro h
    rw [h]; ring

/-- 标量型乘积读数就是 `scalarReading`。 -/
theorem scalarReading_eq_product (p q : ℝ) :
    scalarReading p q = scalarProductReading (p * q) := by
  unfold scalarReading scalarProductReading
  ring

/-- 标量型乘积读数的零集是 `{0, h}`。 -/
theorem scalarProductReading_zero_iff (r : ℝ) :
    scalarProductReading r = 0 ↔ r = 0 ∨ r = dlmin := by
  unfold scalarProductReading
  constructor
  · intro hz
    rcases mul_eq_zero.mp hz with h0 | h0
    · exact Or.inl h0
    · exact Or.inr (sub_eq_zero.mp h0)
  · rintro (h0 | h0)
    · rw [h0]; ring
    · have hsub : r - dlmin = 0 := sub_eq_zero.mpr h0
      rw [hsub]; ring

/-! ## 一、轨道结构与型无关 -/

/-- ★★★ **四族分解（纯代数，与型无关）**：
    同轨 ⟺ 原点 / 第一轴 / 第二轴 / 「乘积非零且乘积平方相等」。 -/
theorem zero_orbit_four_families_general (x y x' y' : ℝ) :
    mixedMove x y x' y' ↔
      ((x = 0 ∧ y = 0 ∧ x' = 0 ∧ y' = 0) ∨
        (x ≠ 0 ∧ y = 0 ∧ x' ≠ 0 ∧ y' = 0) ∨
        (x = 0 ∧ y ≠ 0 ∧ x' = 0 ∧ y' ≠ 0) ∨
        (x * y ≠ 0 ∧ (x * y) ^ 2 = (x' * y') ^ 2)) := by
  constructor
  · intro hm
    by_cases hz : x * y = 0
    · have hz' : x' * y' = 0 := by
        have hsq := mixedMove_sound x y x' y' hm
        rw [hz] at hsq
        have hsq' : (x' * y') ^ 2 = 0 := by rw [← hsq]; norm_num
        have h2 : (x' * y') * (x' * y') = 0 := by
          rw [pow_two] at hsq'
          exact hsq'
        exact mul_self_eq_zero.mp h2
      have htri := (zero_class_exactly_three_orbits x y x' y' hz hz').mp hm
      rcases htri with h1 | h1 | h1
      · exact Or.inl h1
      · exact Or.inr (Or.inl h1)
      · exact Or.inr (Or.inr (Or.inl h1))
    · have hsq := mixedMove_sound x y x' y' hm
      have hne : x' * y' ≠ 0 := by
        intro h0
        rw [h0] at hsq
        have h00 : (x * y) ^ 2 = 0 := by rw [hsq]; ring
        exact pow_ne_zero 2 hz h00
      exact Or.inr (Or.inr (Or.inr ⟨hz, hsq⟩))
  · rintro (⟨hxb, hyb, hxb', hyb'⟩ | ⟨hx, hy, hx', hy'⟩ | ⟨hx, hy, hx', hy'⟩ |
      ⟨hne, hsq⟩)
    · rw [hxb, hyb, hxb', hyb']
      exact mixedMove_refl 0 0
    · exact b_axis_single_orbit x y x' y' hx hy hx' hy'
    · exact c_axis_single_orbit x y x' y' hx hy hx' hy'
    · exact (mixedMove_complete x y x' y' hne).mpr hsq

/-- ★★ **相反乘积同轨**：`x'y' = −(xy) ≠ 0` 时两者同轨（翻号分支）。 -/
theorem opposite_products_same_orbit (x y x' y' : ℝ) (h : x * y ≠ 0)
    (hp : x' * y' = -(x * y)) : mixedMove x y x' y' := by
  refine (mixedMove_complete x y x' y' h).mpr ?_
  rw [hp]
  ring

/-! ## 二、型只经由归零集进入 -/

/-- ★★★★ **零集的轨道判据（普适）**：读数 `φ` 只依赖乘积，零集为 `{0} ∪ P`，
    `P` 不含 `0`、不含相反数对；则零类内同轨 ⟺ `ZeroCriterion P`。 -/
theorem zero_orbit_class_of_zero_set (P : ℝ → Prop) (φ : ℝ → ℝ)
    (hPnz : ∀ r, P r → r ≠ 0)
    (hPsq : ∀ r s, P r → P s → r ^ 2 = s ^ 2 → r = s)
    (hφ : ∀ x y, φ (x * y) = 0 → x * y = 0 ∨ P (x * y))
    (x y x' y' : ℝ) (hx : φ (x * y) = 0) (hx' : φ (x' * y') = 0) :
    mixedMove x y x' y' ↔ ZeroCriterion P x y x' y' := by
  unfold ZeroCriterion
  rw [zero_orbit_four_families_general x y x' y']
  constructor
  · rintro (h1 | h1 | h1 | ⟨hne, hsq⟩)
    · exact Or.inl h1
    · exact Or.inr (Or.inl h1)
    · exact Or.inr (Or.inr (Or.inl h1))
    · rcases hφ x y hx with hz | hP
      · exact absurd hz hne
      rcases hφ x' y' hx' with hz' | hP'
      · have hzero : (x * y) ^ 2 = 0 := by rw [hsq, hz']; ring
        exact absurd hzero (pow_ne_zero 2 hne)
      exact Or.inr (Or.inr (Or.inr ⟨hP, hP', hPsq (x * y) (x' * y') hP hP' hsq⟩))
  · rintro (h1 | h1 | h1 | ⟨hP, hP', hprod⟩)
    · exact Or.inl h1
    · exact Or.inr (Or.inl h1)
    · exact Or.inr (Or.inr (Or.inl h1))
    · have hne : x * y ≠ 0 := hPnz (x * y) hP
      have hsq : (x * y) ^ 2 = (x' * y') ^ 2 := by rw [hprod]
      exact Or.inr (Or.inr (Or.inr ⟨hne, hsq⟩))

/-! ## 三、三型落到公式 -/

/-- ★★★ **标量型（`t = 1`）零类恰四族**：`P = {h}`。 -/
theorem scalar_zero_class_of_zero_set (p q p' q' : ℝ)
    (hp : scalarReading p q = 0) (hp' : scalarReading p' q' = 0) :
    mixedMove p q p' q' ↔ ZeroCriterion (fun r => r = dlmin) p q p' q' := by
  refine zero_orbit_class_of_zero_set (fun r => r = dlmin) scalarProductReading ?_ ?_ ?_
    p q p' q' ?_ ?_
  · intro r hr; rw [hr]; exact ne_of_gt dlmin_pos
  · intro r s hr hs _; rw [hr, hs]
  · intro p q hpq; exact (scalarProductReading_zero_iff (p * q)).mp hpq
  · exact (scalarReading_eq_product p q).symm ▸ hp
  · exact (scalarReading_eq_product p' q').symm ▸ hp'

/-- ★★★ **混型零类**：`P = ∅`（读数 `ρ ↦ ρ²`）。 -/
theorem mixed_zero_class_of_zero_set (b c b' c' : ℝ)
    (hb : mixedProductReading (b * c) = 0) (hb' : mixedProductReading (b' * c') = 0) :
    mixedMove b c b' c' ↔ ZeroCriterion (fun _ => False) b c b' c' := by
  refine zero_orbit_class_of_zero_set (fun _ => False) mixedProductReading ?_ ?_ ?_
    b c b' c' hb hb'
  · intro r hr; exact hr.elim
  · intro r s hr _ _; exact hr.elim
  · intro x y hxy; exact Or.inl ((mixedProductReading_zero_iff (x * y)).mp hxy)

/-- ★★★ **`P = ∅` 时判据退成三族**（混型「恰三轨」的显式形态）。 -/
theorem zero_criterion_false_three (b c b' c' : ℝ) :
    ZeroCriterion (fun _ => False) b c b' c' ↔
      ((b = 0 ∧ c = 0 ∧ b' = 0 ∧ c' = 0) ∨
        (b ≠ 0 ∧ c = 0 ∧ b' ≠ 0 ∧ c' = 0) ∨
        (b = 0 ∧ c ≠ 0 ∧ b' = 0 ∧ c' ≠ 0)) := by
  unfold ZeroCriterion
  constructor
  · rintro (h1 | h1 | h1 | h1)
    · exact Or.inl h1
    · exact Or.inr (Or.inl h1)
    · exact Or.inr (Or.inr h1)
    · exact h1.1.elim
  · rintro (h1 | h1 | h1)
    · exact Or.inl h1
    · exact Or.inr (Or.inl h1)
    · exact Or.inr (Or.inr (Or.inl h1))

/-! ## 判决 -/

/-- ★★★★★ **零类轨道数公式判决**：
    ① 轨道结构与型无关（四族分解）；
    ② `ρ` 与 `−ρ` 同轨 ⟹ 数轨道时按「符号类」而不是「值」数；
    ③ 型只经由归零集进入：零集为 `{0} ∪ P` 时，轨道数 = 3 + #(P 模 ±)。 -/
theorem zero_orbit_count_formula_verdict :
    (∀ x y x' y' : ℝ, mixedMove x y x' y' ↔
      ((x = 0 ∧ y = 0 ∧ x' = 0 ∧ y' = 0) ∨
        (x ≠ 0 ∧ y = 0 ∧ x' ≠ 0 ∧ y' = 0) ∨
        (x = 0 ∧ y ≠ 0 ∧ x' = 0 ∧ y' ≠ 0) ∨
        (x * y ≠ 0 ∧ (x * y) ^ 2 = (x' * y') ^ 2))) ∧
      (∀ x y x' y', x * y ≠ 0 → x' * y' = -(x * y) → mixedMove x y x' y') ∧
      (∀ (P : ℝ → Prop) (φ : ℝ → ℝ),
        (∀ r, P r → r ≠ 0) →
        (∀ r s, P r → P s → r ^ 2 = s ^ 2 → r = s) →
        (∀ x y, φ (x * y) = 0 → x * y = 0 ∨ P (x * y)) →
        ∀ x y x' y', φ (x * y) = 0 → φ (x' * y') = 0 →
          (mixedMove x y x' y' ↔ ZeroCriterion P x y x' y')) := by
  refine ⟨zero_orbit_four_families_general, opposite_products_same_orbit, ?_⟩
  intro P φ h1 h2 h3 x y x' y' hx hx'
  exact zero_orbit_class_of_zero_set P φ h1 h2 h3 x y x' y' hx hx'

end MUFPF.ZeroOrbitCountFormulaAudit
