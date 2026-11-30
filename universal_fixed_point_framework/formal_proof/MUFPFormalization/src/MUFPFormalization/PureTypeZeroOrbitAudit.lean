/-
  §95 纯标量型与纯转动型的零类轨道账：三点 + 一点 = 四轨（第 146 批）

  本模块承接 §90（混型零类恰三轨道）与 §50（三型归零集已在矩阵层机检），
  补 §90.7-2 留的口子：另两型的**零类轨道**如何分。

  核心事实：`mixedMove` 是纯代数关系（`(x,y) ↦ (±λx, y/λ)`），与型无关；
  型只决定**读数**，因而决定**归零集**。于是：

  - 归零集里 `乘积 = 0` 的那一支，无论哪一型都是三轨（原点 / 第一轴 / 第二轴）；
  - 归零集里 `乘积 = ρ ≠ 0` 的那一支，因乘积被钉死，整支只有**一轨**。

  合起来：有非零归零点的型（纯标量、纯转动）零类恰**四轨**，混型（唯一归零点 `0`）恰**三轨**。
  并且同一乘积 `ρ = h` 在标量型归零、在混型不归零——「读数是否归零」是型依赖的。
-/
import MUFPFormalization.MixedZeroOrbitAudit
import Mathlib.Tactic

namespace MUFPF.PureTypeZeroOrbitAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedSymmetryAudit (mixedChar mixedBase)
open MUFPF.MixedQuarticRangeAudit (mixed_reading_at_base_roots)
open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_sound mixedMove_refl
  b_axis_single_orbit c_axis_single_orbit zero_trichotomy
  origin_orbit_closed b_axis_orbit_class c_axis_orbit_class
  zero_class_exactly_three_orbits zero_class_not_one_orbit)

/-- 纯标量型在 `t = 1` 的单点读数（`B = diag2 p p`、`C = diag2 q q`，§48 闭式的读数形态）。 -/
noncomputable def scalarReading (p q : ℝ) : ℝ := p * q * (p * q - dlmin)

/-- ★ 标量读数的归零集：`{pq = 0} ∪ {pq = h}`。 -/
theorem scalarReading_zero_iff (p q : ℝ) :
    scalarReading p q = 0 ↔ p * q = 0 ∨ p * q = dlmin := by
  unfold scalarReading
  constructor
  · intro hz
    rcases mul_eq_zero.mp hz with h0 | h0
    · exact Or.inl h0
    · exact Or.inr (sub_eq_zero.mp h0)
  · rintro (h0 | h0)
    · rw [h0]; ring
    · have hsub : p * q - dlmin = 0 := sub_eq_zero.mpr h0
      rw [hsub]; ring

/-- ★★ **同积即同轨**：两个乘积相等、且都无零分量的耦合，必在同一轨道（`λ = p'/p`）。 -/
theorem move_of_eq_product (p q p' q' : ℝ) (hp : p ≠ 0) (hp' : p' ≠ 0)
    (hpq : p' * q' = p * q) : mixedMove p q p' q' := by
  refine ⟨p' / p, div_ne_zero hp' hp, Or.inl ⟨?_, ?_⟩⟩
  · rw [div_mul_cancel₀]
    exact hp
  · have h1 : q' * p' = q * p := by
      rw [mul_comm q' p', hpq, mul_comm p q]
    have h3 : q * p / p' = q / (p' / p) := by
      field_simp
    have hq' : q' = q * p / p' := by
      rw [eq_div_iff hp']
      exact h1
    rw [hq', h3]

/-- ★★★ **非零归零值整支一轨**：`pq = ρ ≠ 0` 的所有点互达。 -/
theorem nonzero_value_single_orbit (rho p q p' q' : ℝ) (hrho : rho ≠ 0)
    (h : p * q = rho) (h' : p' * q' = rho) : mixedMove p q p' q' := by
  have hp : p ≠ 0 := by
    rintro rfl
    rw [zero_mul] at h
    exact hrho h.symm
  have hp' : p' ≠ 0 := by
    rintro rfl
    rw [zero_mul] at h'
    exact hrho h'.symm
  exact move_of_eq_product p q p' q' hp hp' (by rw [h', h])

/-- ★ 乘积平方不等 ⟹ 不可同轨（由 §65 的 `(bc)²` 不变量）。 -/
theorem not_move_of_product_sq_ne (p q p' q' : ℝ)
    (hne : (p * q) ^ 2 ≠ (p' * q') ^ 2) : ¬ mixedMove p q p' q' :=
  fun hm => hne (mixedMove_sound p q p' q' hm)

/-- ★★ **非零归零值不在零侧**：`pq = ρ ≠ 0` 的点不能移动到 `p'q' = 0` 的轴上。 -/
theorem nonzero_value_off_zero_sides (rho p q p' q' : ℝ) (hrho : rho ≠ 0)
    (h : p * q = rho) (hz : p' * q' = 0) : ¬ mixedMove p q p' q' := by
  refine not_move_of_product_sq_ne p q p' q' ?_
  rw [h, hz]
  have hzero : (0 : ℝ) ^ 2 = 0 := by norm_num
  rw [hzero]
  exact pow_ne_zero 2 hrho

/-- ★★★★ **零类恰四轨道**（有非零归零值的型）：
    `乘积 = 0` 的侧分出三轨（原点 / 第一轴 / 第二轴），`乘积 = ρ` 整支自成一轨。 -/
theorem zero_class_four_orbits (rho x y x' y' : ℝ) (hrho : rho ≠ 0)
    (h : x * y = 0 ∨ x * y = rho) (h' : x' * y' = 0 ∨ x' * y' = rho) :
    mixedMove x y x' y' ↔
      ((x = 0 ∧ y = 0 ∧ x' = 0 ∧ y' = 0) ∨
        (x ≠ 0 ∧ y = 0 ∧ x' ≠ 0 ∧ y' = 0) ∨
        (x = 0 ∧ y ≠ 0 ∧ x' = 0 ∧ y' ≠ 0) ∨
        (x * y = rho ∧ x' * y' = rho)) := by
  constructor
  · intro hm
    rcases h with hz | hr
    · -- 乘积为 0：像也必为 0，退回 §90 的三轨
      have hz' : x' * y' = 0 := by
        have hsq := mixedMove_sound x y x' y' hm
        rw [hz] at hsq
        have hsq' : (x' * y') ^ 2 = 0 := by rw [← hsq]; norm_num
        have h2 : (x' * y') * (x' * y') = 0 := by
          rw [pow_two] at hsq'
          exact hsq'
        exact mul_self_eq_zero.mp h2
      exact (zero_class_exactly_three_orbits x y x' y' hz hz').mp hm |> fun hh =>
        (hh.elim (fun a => Or.inl a)
          (fun a => a.elim (fun b => Or.inr (Or.inl b)) (fun c => Or.inr (Or.inr (Or.inl c)))))
    · -- 乘积非零：像的乘积不能为 0，故 `h'` 走非零那支
      have hne : x' * y' ≠ 0 := by
        intro hzero
        have hsq := mixedMove_sound x y x' y' hm
        rw [hr, hzero] at hsq
        have : rho ^ 2 = 0 := by rw [hsq]; norm_num
        exact pow_ne_zero 2 hrho this
      rcases h' with hzero | hr'
      · exact absurd hzero hne
      · exact Or.inr (Or.inr (Or.inr ⟨hr, hr'⟩))
  · rintro (⟨hx, hy, hx', hy'⟩ | ⟨hx, hy, hx', hy'⟩ | ⟨hx, hy, hx', hy'⟩ | ⟨hr, hr'⟩)
    · rw [hx, hy, hx', hy']
      exact mixedMove_refl 0 0
    · exact b_axis_single_orbit x y x' y' hx hy hx' hy'
    · exact c_axis_single_orbit x y x' y' hx hy hx' hy'
    · exact nonzero_value_single_orbit rho x y x' y' hrho hr hr'

/-- ★★ 四轨是实的：`(1, h)` 与 `(1, 0)` 不可互达——非零归零点不在轴上。 -/
theorem zero_class_four_not_three : ¬ mixedMove (1 : ℝ) dlmin 1 0 :=
  nonzero_value_off_zero_sides dlmin 1 dlmin 1 0 (ne_of_gt dlmin_pos)
    (by ring) (by ring)

/-- ★★★ **「读数是否归零」是型依赖的**：同一乘积 `h`，标量型在 `t = 1` 归零，混型不归零（读数 `h² ≠ 0`）。 -/
theorem reading_zero_is_type_dependent :
    scalarReading 1 dlmin = 0 ∧ mixedChar 0 1 dlmin ≠ 0 := by
  constructor
  · rw [scalarReading_zero_iff]
    exact Or.inr (by ring)
  · have hr := (mixed_reading_at_base_roots 1 dlmin).1
    rw [hr]
    have hsq : (1 * dlmin) ^ 2 = dlmin ^ 2 := by ring
    rw [hsq]
    exact pow_ne_zero 2 (ne_of_gt dlmin_pos)

/-- ★★★★★ **纯型零类轨道判决**：
    ① 有非零归零值的型，零类恰四轨（三 + 一），互不混淆；
    ② 混型零类仍恰三轨（§90 转引），差的那一轨正是非零归零点；
    ③ 同一乘积 `h` 在标量型归零、在混型不归零 ⟹ 判据必须按型陈述。 -/
theorem pure_type_zero_orbit_verdict :
    (∀ rho x y x' y', rho ≠ 0 → (x * y = 0 ∨ x * y = rho) →
        (x' * y' = 0 ∨ x' * y' = rho) →
        (mixedMove x y x' y' ↔
          ((x = 0 ∧ y = 0 ∧ x' = 0 ∧ y' = 0) ∨
            (x ≠ 0 ∧ y = 0 ∧ x' ≠ 0 ∧ y' = 0) ∨
            (x = 0 ∧ y ≠ 0 ∧ x' = 0 ∧ y' ≠ 0) ∨
            (x * y = rho ∧ x' * y' = rho)))) ∧
      (∀ b c b' c', b * c = 0 → b' * c' = 0 →
        (mixedMove b c b' c' ↔
          ((b = 0 ∧ c = 0 ∧ b' = 0 ∧ c' = 0) ∨
            (b ≠ 0 ∧ c = 0 ∧ b' ≠ 0 ∧ c' = 0) ∨
            (b = 0 ∧ c ≠ 0 ∧ b' = 0 ∧ c' ≠ 0)))) ∧
      (¬ mixedMove (1 : ℝ) dlmin 1 0) ∧
      (¬ mixedMove (1 : ℝ) 0 0 1) ∧
      (scalarReading 1 dlmin = 0 ∧ mixedChar 0 1 dlmin ≠ 0) :=
  ⟨fun rho x y x' y' hrho h h' => zero_class_four_orbits rho x y x' y' hrho h h',
    fun b c b' c' h h' => zero_class_exactly_three_orbits b c b' c' h h',
    zero_class_four_not_three, zero_class_not_one_orbit,
    reading_zero_is_type_dependent⟩

end MUFPF.PureTypeZeroOrbitAudit
