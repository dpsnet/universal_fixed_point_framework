import MUFPFormalization.FiniteOrbitCount
import MUFPFormalization.TagExactnessAudit
import MUFPFormalization.OrbitTagEquiv
import MUFPFormalization.SignLabelAbsFactorization
import Mathlib.Tactic

/-!
# §121 复侧计数实例：`±v` 标号给出轨道数，模长在同一网格上坍缩

§120 判复侧「模长型公式」是定理级不可能，但未给复侧**可用**的计数公式，§119 的计数定理也只在
实侧网格上实例化。本模块闭合这两条：

- `cval`／`cgrid`：`Fin 3 × Fin 3` 上的复网格（三轴取值 `0, 1, I`），即数值侧的 `{0,1,i}²`；
- `cGridSetoid`／`cgridTag`：`cmove` 的拉回等价关系与 `tagC` 的拉回标签（支撑 ⊕ `±bc`）；
- `cgridTag_complete`：该标签在网格上是完全不变量（§117 无条件判据的拉回形式）；
- ★★ `cgrid_card`：**复侧网格上 `轨道数 = 标签值域大小`**，与 §119 实侧 `grid_card` 并排；
- `not_cmove_one_one_one_I`：`(1,1)` 与 `(1,I)` 不同轨（`bc` 为 `1` 与 `I`）；
- ★★ `cprodNorm_not_complete`：同一网格上模长标签**不是**完全不变量（显式反例对）；
- `cprodNorm_witness`：该反例对的合成形式（同模长 ∧ 不同轨）；
- `complex_grid_count_verdict`：六合取。

判决：复侧的正确计数公式就是 `(suppC, ±bc)` 的像基数；模长不是「稍弱的公式」而是**错的公式**，
其错误在同一张网格上以显式点对被机检固定。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ComplexGridCounting

open MUFPF.CompleteInvariantUniqueness (IsComplete complete_iff)
open MUFPF.FiniteOrbitCount (quotient_card_eq_image rangeCoeEquivFn)
open MUFPF.TagExactnessAudit (tagC)
open MUFPF.OrbitTagEquiv (move_iff_tagC)
open MUFPF.ComplexOrbitLabelAudit (cmove cmove_refl cmove_symm cmove_trans)
open MUFPF.SignLabelQuotient (signSetoidC)

/-! ## 复网格 -/

/-- `Fin 3 → ℂ`：`0 ↦ 0`、`1 ↦ 1`、`2 ↦ I`。 -/
def cval (i : Fin 3) : ℂ := ![0, 1, Complex.I] i

@[simp] theorem cval_zero : cval 0 = 0 := rfl

@[simp] theorem cval_one : cval 1 = 1 := rfl

@[simp] theorem cval_two : cval 2 = Complex.I := rfl

/-- 网格点 → `ℂ × ℂ`。 -/
def cgrid (g : Fin 3 × Fin 3) : ℂ × ℂ := (cval g.1, cval g.2)

/-- 标签空间的可判定相等（经典，供 `Finset.image` 用）。 -/
noncomputable instance instDecEqTagC :
    DecidableEq (Finset (Fin 2) × Quotient signSetoidC) := Classical.decEq _

/-- `cmove` 在复网格上的拉回等价关系。 -/
def cGridSetoid : Setoid (Fin 3 × Fin 3) where
  r a b := cmove (cgrid a).1 (cgrid a).2 (cgrid b).1 (cgrid b).2
  iseqv :=
    ⟨fun a => cmove_refl (cgrid a).1 (cgrid a).2,
      fun {a b} (h : cmove (cgrid a).1 (cgrid a).2 (cgrid b).1 (cgrid b).2) =>
        cmove_symm h,
      fun {a b c} (h1 : cmove (cgrid a).1 (cgrid a).2 (cgrid b).1 (cgrid b).2)
          (h2 : cmove (cgrid b).1 (cgrid b).2 (cgrid c).1 (cgrid c).2) =>
        cmove_trans h1 h2⟩

/-- 复网格上的标签（§117 的 `tagC` 拉回）：支撑 ⊕ `±bc`。 -/
noncomputable def cgridTag (g : Fin 3 × Fin 3) : Finset (Fin 2) × Quotient signSetoidC :=
  tagC (cgrid g)

/-- 复网格上 `cgridTag` 是完全不变量。 -/
theorem cgridTag_complete : IsComplete cGridSetoid cgridTag := fun _ _ => move_iff_tagC

/-- ★★ 复网格实例的计数等式：轨道数 = `(suppC, ±bc)` 像的大小。 -/
theorem cgrid_card :
    Fintype.card (Quotient cGridSetoid) = (Finset.univ.image cgridTag).card := by
  obtain ⟨hres, hinj⟩ := (complete_iff cGridSetoid cgridTag).mp cgridTag_complete
  exact quotient_card_eq_image cGridSetoid cgridTag hres hinj

/-! ## 同网格上的模长标签 -/

/-- 模长标签：`|bc|²`。 -/
def cprodNorm (g : Fin 3 × Fin 3) : ℝ := Complex.normSq ((cgrid g).1 * (cgrid g).2)

theorem cprodNorm_one_one : cprodNorm ((1, 1) : Fin 3 × Fin 3) = 1 := by
  simp [cprodNorm, cgrid, Complex.normSq]

theorem cprodNorm_one_two : cprodNorm ((1, 2) : Fin 3 × Fin 3) = 1 := by
  simp [cprodNorm, cgrid, Complex.normSq]

/-- `(1,1)` 与 `(1,I)` 不同轨：`bc` 分别是 `1` 与 `I`。 -/
theorem not_cmove_one_one_one_I : ¬ cmove (1 : ℂ) 1 1 Complex.I := by
  rintro ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · have hz1 : z = 1 := by simpa using hb.symm
    rw [hz1] at hc
    simp at hc
    have hr : Complex.I.re = (1 : ℂ).re := congrArg Complex.re hc
    simp at hr
  · have hz1 : z = -1 := by
      have h4 := congrArg Neg.neg hb.symm
      simp only [mul_one, neg_neg] at h4
      exact h4
    rw [hz1] at hc
    simp at hc
    have hr : Complex.I.re = (-1 : ℂ).re := congrArg Complex.re hc
    simp at hr

/-- 反例对的合成形式：同模长，但不同轨。 -/
theorem cprodNorm_witness :
    cprodNorm ((1, 1) : Fin 3 × Fin 3) = cprodNorm ((1, 2) : Fin 3 × Fin 3)
      ∧ ¬ cGridSetoid ((1, 1) : Fin 3 × Fin 3) ((1, 2) : Fin 3 × Fin 3) := by
  refine ⟨by rw [cprodNorm_one_one, cprodNorm_one_two], ?_⟩
  intro h
  exact not_cmove_one_one_one_I h

/-- ★★ 模长标签在同一张复网格上不是完全不变量。 -/
theorem cprodNorm_not_complete : ¬ IsComplete cGridSetoid cprodNorm := by
  intro h
  have hiff : cGridSetoid ((1, 1) : Fin 3 × Fin 3) ((1, 2) : Fin 3 × Fin 3)
      ↔ cprodNorm ((1, 1) : Fin 3 × Fin 3) = cprodNorm ((1, 2) : Fin 3 × Fin 3) := h _ _
  obtain ⟨hnorm, hnot⟩ := cprodNorm_witness
  exact hnot (hiff.mpr hnorm)

/-- 六合取判词。 -/
theorem complex_grid_count_verdict :
    IsComplete cGridSetoid cgridTag
    ∧ (Fintype.card (Quotient cGridSetoid) = (Finset.univ.image cgridTag).card)
    ∧ (∀ a b : Fin 3 × Fin 3, cGridSetoid a b ↔ cgridTag a = cgridTag b)
    ∧ (¬ cmove (1 : ℂ) 1 1 Complex.I)
    ∧ cprodNorm ((1, 1) : Fin 3 × Fin 3) = cprodNorm ((1, 2) : Fin 3 × Fin 3)
    ∧ (¬ IsComplete cGridSetoid cprodNorm) :=
  ⟨cgridTag_complete, cgrid_card, fun _ _ => move_iff_tagC,
    not_cmove_one_one_one_I, cprodNorm_witness.1, cprodNorm_not_complete⟩

end MUFPF.ComplexGridCounting
