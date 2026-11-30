/-
  §97 转动型的零类实例：把 §96 的公式落到第三条型上（第 148 批）

  §96 把「型」抽象成 `(P, φ)`，但只在 Lean 里实例化了标量型与混型两条；转动型只以
  「同一个公式的另一个 `P`」出现在数值表里。本批补上第三条型，并把实例一路接到**矩阵层**：

  - `rotDetOne b c` / `rotDetSm b c`：纯转动耦合在 `t = 1` 与 `t = 1+h` 处的 4×4 行列式；
  - 两条桥：`rotDetOne = ρ(ρ−h)`、`rotDetSm = ρ(ρ−(h−h²))`（`ρ = bc`），即 §50 的
    `rotation_reading_at_one` / `rotation_reading_at_sm_root` 的乘积层写法；
  - 于是「行列式归零 ⟹ 零类恰四族」在转动型上也是机检定理，`P` 分别取 `{h}` 与 `{h−h²}`。

  三型至此全部落到 §96 的公式上：混型 3 族、标量 4 族（两个 `t` 点）、转动 4 族（两个 `t` 点）。
-/
import MUFPFormalization.SmRootAudit
import MUFPFormalization.ZeroOrbitCountFormulaAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.RotationZeroClassAudit

open MUFPF.SmRootAudit (M4 rotation_reading_at_one rotation_reading_at_sm_root)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.IntertwinerExistenceAudit (diag2 dlmin_in_unit_interval)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.ZeroOrbitCountFormulaAudit
  (ZeroCriterion zero_orbit_class_of_zero_set scalar_zero_class_of_zero_set
  mixed_zero_class_of_zero_set zero_criterion_false_three)
open MUFPF.MixedZeroOrbitAudit (mixedMove)

/-- 纯转动型乘积读数（`t = 1`）：`ρ ↦ ρ(ρ − h)`。 -/
noncomputable def rotationProductReadingLo (r : ℝ) : ℝ := r * (r - dlmin)

/-- 纯转动型乘积读数（`t = 1 + h`）：`ρ ↦ ρ(ρ − (h − h²))`。 -/
noncomputable def rotationProductReadingHi (r : ℝ) : ℝ := r * (r - (dlmin - dlmin ^ 2))

/-- 纯转动耦合在 `t = 1` 的 4×4 行列式。 -/
noncomputable def rotDetOne (b c : ℝ) : ℝ :=
  Matrix.det ((1 : ℝ) • (1 : M4) -
    blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (!![(0 : ℝ), c; -c, 0])
      (diag2 (1 : ℝ) (1 + dlmin)))

/-- 纯转动耦合在 `t = 1 + h` 的 4×4 行列式。 -/
noncomputable def rotDetSm (b c : ℝ) : ℝ :=
  Matrix.det ((1 + dlmin) • (1 : M4) -
    blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (!![(0 : ℝ), c; -c, 0])
      (diag2 (1 : ℝ) (1 + dlmin)))

/-- `t = 1` 的转动乘积读数零集：`{0, h}`。 -/
theorem rotationProductReadingLo_zero_iff (r : ℝ) :
    rotationProductReadingLo r = 0 ↔ r = 0 ∨ r = dlmin := by
  unfold rotationProductReadingLo
  constructor
  · intro hz
    rcases mul_eq_zero.mp hz with h0 | h0
    · exact Or.inl h0
    · exact Or.inr (sub_eq_zero.mp h0)
  · rintro (h0 | h0)
    · rw [h0]; ring
    · have hsub : r - dlmin = 0 := sub_eq_zero.mpr h0
      rw [hsub]; ring

/-- `t = 1 + h` 的转动乘积读数零集：`{0, h − h²}`。 -/
theorem rotationProductReadingHi_zero_iff (r : ℝ) :
    rotationProductReadingHi r = 0 ↔ r = 0 ∨ r = dlmin - dlmin ^ 2 := by
  unfold rotationProductReadingHi
  constructor
  · intro hz
    rcases mul_eq_zero.mp hz with h0 | h0
    · exact Or.inl h0
    · exact Or.inr (sub_eq_zero.mp h0)
  · rintro (h0 | h0)
    · rw [h0]; ring
    · have hsub : r - (dlmin - dlmin ^ 2) = 0 := sub_eq_zero.mpr h0
      rw [hsub]; ring

/-- `h² < h`（故 `h − h² > 0`，`h − h²` 可作为非零归零值）。 -/
theorem dlmin_sq_lt_dlmin : dlmin ^ 2 < dlmin := by
  nlinarith [dlmin_pos, dlmin_in_unit_interval.2]

/-- `h − h² ≠ 0`。 -/
theorem dlmin_sub_sq_ne_zero : dlmin - dlmin ^ 2 ≠ 0 := by
  have hpos : (0 : ℝ) < dlmin - dlmin ^ 2 := by linarith [dlmin_sq_lt_dlmin]
  exact ne_of_gt hpos

/-- ★★ **桥（`t = 1`）**：`rotDetOne = ρ(ρ − h)`。 -/
theorem rotDetOne_eq_reading (b c : ℝ) :
    rotDetOne b c = rotationProductReadingLo (b * c) := by
  unfold rotDetOne rotationProductReadingLo
  rw [rotation_reading_at_one]

/-- ★★ **桥（`t = 1 + h`）**：`rotDetSm = ρ(ρ − (h − h²))`。 -/
theorem rotDetSm_eq_reading (b c : ℝ) :
    rotDetSm b c = rotationProductReadingHi (b * c) := by
  unfold rotDetSm rotationProductReadingHi
  rw [rotation_reading_at_sm_root]
  ring

/-- ★★★ **转动型零类（`t = 1`）**：行列式都归零 ⟹ 同轨 ⟺ 四族（`P = {h}`）。 -/
theorem rotation_zero_class_at_one (b c b' c' : ℝ)
    (hb : rotDetOne b c = 0) (hb' : rotDetOne b' c' = 0) :
    mixedMove b c b' c' ↔ ZeroCriterion (fun r => r = dlmin) b c b' c' := by
  refine zero_orbit_class_of_zero_set (fun r => r = dlmin) rotationProductReadingLo
    ?_ ?_ ?_ b c b' c' ?_ ?_
  · intro r hr; rw [hr]; exact ne_of_gt dlmin_pos
  · intro r s hr hs _; rw [hr, hs]
  · intro x y hxy; exact (rotationProductReadingLo_zero_iff (x * y)).mp hxy
  · rw [rotDetOne_eq_reading] at hb; exact hb
  · rw [rotDetOne_eq_reading] at hb'; exact hb'

/-- ★★★ **转动型零类（`t = 1 + h`）**：同轨 ⟺ 四族（`P = {h − h²}`）。 -/
theorem rotation_zero_class_at_sm_root (b c b' c' : ℝ)
    (hb : rotDetSm b c = 0) (hb' : rotDetSm b' c' = 0) :
    mixedMove b c b' c' ↔ ZeroCriterion (fun r => r = dlmin - dlmin ^ 2) b c b' c' := by
  refine zero_orbit_class_of_zero_set (fun r => r = dlmin - dlmin ^ 2)
    rotationProductReadingHi ?_ ?_ ?_ b c b' c' ?_ ?_
  · intro r hr; rw [hr]; exact dlmin_sub_sq_ne_zero
  · intro r s hr hs _; rw [hr, hs]
  · intro x y hxy; exact (rotationProductReadingHi_zero_iff (x * y)).mp hxy
  · rw [rotDetSm_eq_reading] at hb; exact hb
  · rw [rotDetSm_eq_reading] at hb'; exact hb'

/-- ★★★★★ **三型归一判决**：§96 的公式在三型、两个 `t` 点上全部实例化。
    标量（`P = {h}`，`{h+h²}`）、转动（`P = {h}`，`{h−h²}`）各 4 族；混型（`P = ∅`）3 族。 -/
theorem three_type_zero_class_verdict :
    (∀ b c b' c' : ℝ, rotDetOne b c = 0 → rotDetOne b' c' = 0 →
      (mixedMove b c b' c' ↔ ZeroCriterion (fun r => r = dlmin) b c b' c')) ∧
      (∀ b c b' c' : ℝ, rotDetSm b c = 0 → rotDetSm b' c' = 0 →
        (mixedMove b c b' c' ↔ ZeroCriterion (fun r => r = dlmin - dlmin ^ 2) b c b' c')) ∧
      (∀ p q p' q' : ℝ, p * q * (p * q - dlmin) = 0 → p' * q' * (p' * q' - dlmin) = 0 →
        (mixedMove p q p' q' ↔ ZeroCriterion (fun r => r = dlmin) p q p' q')) ∧
      (∀ b c b' c' : ℝ, (b * c) ^ 2 = 0 → (b' * c') ^ 2 = 0 →
        (mixedMove b c b' c' ↔ ZeroCriterion (fun _ => False) b c b' c')) := by
  refine ⟨rotation_zero_class_at_one, rotation_zero_class_at_sm_root, ?_, ?_⟩
  · intro p q p' q' hp hp'
    exact scalar_zero_class_of_zero_set p q p' q' hp hp'
  · intro b c b' c' hb hb'
    exact mixed_zero_class_of_zero_set b c b' c' hb hb'

end MUFPF.RotationZeroClassAudit
