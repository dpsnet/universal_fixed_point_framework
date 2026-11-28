/-
  §61 混型对称函数审计：耦合只入常数项（第 112 批）

## 问题

§47/§48 给出混型特征式 `t(t−1)(t−2)(t−(1+h)) + (bc)²`（`h = Δλ_min`），§56 证明谱对 `(bc)` 的符号盲。
但「`bc` 以何种形态进入谱」尚未在系数层机检：除常数项外，`t^k` 的系数是否真的与 `bc` 无关？
若是，则混型的全部初等对称函数只能读到 `(bc)²`，任何由 `trace`、`e₂`、`e₃` 构成的判据对 `bc` 结构性盲。

## 结果（5 条定理，零 sorry）

1. `mixed_expansion`：`t(t−1)(t−2)(t−1−h) + (bc)² = t⁴ − (4+h)t³ + (5+3h)t² − (2+2h)t + (bc)²`。
2. `mixed_coupling_only_constant`：两套耦合值的差恒等于 `(bc)² − (b'c')²`（与 `t` 无关）。
3. `mixed_coupling_free_part`：去掉耦合后的基式 `t(t−1)(t−2)(t−1−h)` 不含 `bc`。
4. `mixed_sign_blind`：`b ↦ −b` 不改谱（`(−b)c` 与 `bc` 同平方）。
5. `mixed_symmetry_verdict`：判决合取。

## 诚实边界

1. 只对混型闭式成立；纯标量/纯转动型早已在 §46/§47 给出各自闭式，不重复。
2. `e₄ = (bc)²` 依赖 §47 的 `mixed_det_h_free`；本批不重证 `det`，只证系数结构。
3. 不主张「混型四根可用初等对称函数反解」——恰恰相反：`e₄` 只给 `(bc)²`，`bc` 的符号与单因子不可读。
4. 在 `ℝ` 上陈述。
-/

import MUFPFormalization.GNBridgeAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.MixedSymmetryAudit

open MUFPF.GNBridgeAudit (dlmin)

/-- 混型基式（耦合项置零）：`t(t−1)(t−2)(t−(1+h))`。 -/
noncomputable def mixedBase (t : ℝ) : ℝ := t * (t - 1) * (t - 2) * (t - (1 + dlmin))

/-- 混型特征式：`mixedBase t + (bc)²`。 -/
noncomputable def mixedChar (t b c : ℝ) : ℝ := mixedBase t + (b * c) ^ 2

/-- ★ **混型四次展开**：`t⁴ − (4+h)t³ + (5+3h)t² − (2+2h)t + (bc)²`（`h = Δλ_min`）。 -/
theorem mixed_expansion (t b c : ℝ) :
    mixedChar t b c =
      t ^ 4 - (4 + dlmin) * t ^ 3 + (5 + 3 * dlmin) * t ^ 2
        - (2 + 2 * dlmin) * t + (b * c) ^ 2 := by
  unfold mixedChar mixedBase
  ring

/-- ★ **耦合只入常数项**：两套耦合值的差与 `t` 无关，恒为 `(bc)² − (b'c')²`。 -/
theorem mixed_coupling_only_constant (t b c b' c' : ℝ) :
    mixedChar t b c - mixedChar t b' c' = (b * c) ^ 2 - (b' * c') ^ 2 := by
  unfold mixedChar
  ring

/-- 基式不含 `bc`：去掉耦合后 `t³`、`t²`、`t¹` 的系数固定。 -/
theorem mixed_coupling_free_part (t : ℝ) :
    mixedBase t =
      t ^ 4 - (4 + dlmin) * t ^ 3 + (5 + 3 * dlmin) * t ^ 2 - (2 + 2 * dlmin) * t := by
  unfold mixedBase
  ring

/-- ★ **符号盲**：`b ↦ −b` 不改特征式（耦合只以 `(bc)²` 出现）。 -/
theorem mixed_sign_blind (t b c : ℝ) :
    mixedChar t b c = mixedChar t (-b) c := by
  unfold mixedChar
  ring

/-- ★★ **混型对称函数判决**：只有常数项携带耦合，且只到平方 ⟹
    `trace = e₁ = 4+h`、`e₂ = 5+3h`、`e₃ = 2+2h` 与 `bc` 无关；`e₄ = (bc)²` 对符号盲。 -/
theorem mixed_symmetry_verdict (t b c b' c' : ℝ) :
    (mixedChar t b c =
        t ^ 4 - (4 + dlmin) * t ^ 3 + (5 + 3 * dlmin) * t ^ 2
          - (2 + 2 * dlmin) * t + (b * c) ^ 2) ∧
      (mixedChar t b c - mixedChar t b' c' = (b * c) ^ 2 - (b' * c') ^ 2) ∧
      (mixedChar t b c = mixedChar t (-b) c) := by
  exact ⟨mixed_expansion t b c, mixed_coupling_only_constant t b c b' c',
    mixed_sign_blind t b c⟩

end MUFPF.MixedSymmetryAudit
