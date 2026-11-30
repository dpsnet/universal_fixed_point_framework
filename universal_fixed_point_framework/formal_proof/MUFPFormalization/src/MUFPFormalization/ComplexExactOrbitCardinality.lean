import MUFPFormalization.ComplexGridCounting
import MUFPFormalization.SignBranchClosure
import MUFPFormalization.SignLabelAbsFactorization
import MUFPFormalization.SupportOrbitInvariantAudit
import MUFPFormalization.FiniteOrbitCount
import Mathlib.Tactic

/-!
# §124 复侧精确轨道基数：`{0,1,i}²` 的 5 条轨道（第 175 批）

§123 把实侧 `{-1,0,1}²` 的轨道数 `4` 写成 Lean 常数（`exact_grid_card`），而 §121 的 `cgrid_card`
在复侧只给等式 `card = 像基数`，`5` 这个数字仍只活在数值脚本（`s128_num.py`）里。本模块把复侧同样钉死：

- `crepV`：5 个代表——原点、`b` 轴、`c` 轴、满支撑 `±bc = ±1`、满支撑 `±bc = ±I`；
- `supp_crep_zero`…`supp_crep_four`：五个代表的支撑（`∅`/`{1}`/`{0}`/`univ`/`univ`）；
- `not_cGridSetoid_three_four`：两个满支撑代表**不同轨**（`bc` 为 `1` 与 `I`），走 §113 的
  `cmove_iff_prod_supp` 加实部取反；
- `ccls`／`ccls_spec`：网格九点全部落进这五类的可计算类函数与逐点见证（`z ∈ {1, I, -I}`）；
- ★★★ `exact_cgrid_card`：`Fintype.card (Quotient cGridSetoid) = 5`；
- ★★ `cimage_card`：`(univ.image ccls).card = 5`（`decide` 直接判定）；
- `ccls_eq_of_move`／`complex_exact_count_verdict`：类函数是轨道不变量，六合取判词。

判决：复侧 `5 = 3 + 2`——零区三型（§106 的 `2^d − 1`，`d = 2`）加非零区**两类**（`±bc = ±1`
与 `±bc = ±I`）。与实侧 §123 的 `4 = 3 + 1` 只在零区相同，非零区多一类。这正是 §120 判
模长分解不可能的直接后果：模长把 `1` 与 `I` 并成一类，`±bc` 把它们分开。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ComplexExactOrbitCardinality

open MUFPF.ComplexGridCounting (cval cgrid cGridSetoid not_cmove_one_one_one_I)
open MUFPF.ComplexOrbitLabelAudit (cmove cmove_refl cmove_symm cmove_trans)
open MUFPF.ZeroTypeCountingAudit (suppC)
open MUFPF.SupportOrbitInvariantAudit (suppC_move)
open MUFPF.SignBranchClosure (cmove_iff_prod_supp)
open MUFPF.FiniteOrbitCount (instFintypeQuotient)

/-! ## 五个代表 -/

/-- 复网格上的五个轨道代表（按 `i.val` 取分支，保证定义可归约）。 -/
def crepV (i : Fin 5) : Fin 3 × Fin 3 :=
  match i.val with
  | 0 => (0, 0)
  | 1 => (0, 1)
  | 2 => (1, 0)
  | 3 => (1, 1)
  | _ => (1, 2)

/-- 原点：支撑空。 -/
theorem supp_crep_zero : suppC (cgrid (crepV 0)) = ∅ := by
  norm_num [crepV, cgrid, suppC]

/-- `b` 轴代表 `(0,1)`：支撑 `{1}`。 -/
theorem supp_crep_one : suppC (cgrid (crepV 1)) = ({(1 : Fin 2)} : Finset (Fin 2)) := by
  norm_num [crepV, cgrid, suppC]

/-- `c` 轴代表 `(1,0)`：支撑 `{0}`。 -/
theorem supp_crep_two : suppC (cgrid (crepV 2)) = ({(0 : Fin 2)} : Finset (Fin 2)) := by
  norm_num [crepV, cgrid, suppC]

/-- 满支撑代表 `(1,1)`：支撑满。 -/
theorem supp_crep_three : suppC (cgrid (crepV 3)) = (Finset.univ : Finset (Fin 2)) := by
  norm_num [crepV, cgrid, suppC]

/-- 满支撑代表 `(1,I)`：支撑满。 -/
theorem supp_crep_four : suppC (cgrid (crepV 4)) = (Finset.univ : Finset (Fin 2)) := by
  norm_num [crepV, cgrid, suppC]

/-! ## 两个满支撑代表不同轨 -/

/-- ★★ `(1,1)` 与 `(1,I)` 在复网格上不同轨：`bc` 分别为 `1` 与 `I`。 -/
theorem not_cGridSetoid_three_four : ¬ cGridSetoid (crepV 3) (crepV 4) := by
  intro h
  have hs : suppC (cgrid (crepV 3)) = suppC (cgrid (crepV 4)) := suppC_move h
  have hp := (cmove_iff_prod_supp (b := (1 : ℂ)) (c := 1) (b' := 1) (c' := Complex.I) hs).mp h
  rcases hp with hp | hp
  · have hr := congrArg Complex.re hp
    norm_num at hr
  · have hr := congrArg Complex.re hp
    norm_num at hr

/-- 反方向的同一条分离（`cmove` 对称）。 -/
theorem not_cGridSetoid_four_three : ¬ cGridSetoid (crepV 4) (crepV 3) :=
  fun h => not_cGridSetoid_three_four (cGridSetoid.symm h)

/-! ## 可计算类函数 -/

/-- 网格九点 → 五个类：`b = 0` 分原点与 `b` 轴侧；`c = 0` 为 `c` 轴侧；满支撑按 `±bc` 类分两种。 -/
def ccls (g : Fin 3 × Fin 3) : Fin 5 :=
  if g.1.val = 0 then (if g.2.val = 0 then 0 else 1)
  else if g.2.val = 0 then 2
  else if g.1.val = g.2.val then 3 else 4

/-- 九点全部落进这五类：逐点给出 `cmove` 见证（`z ∈ {1, I, -I}`）。 -/
theorem ccls_spec : ∀ g : Fin 3 × Fin 3, cGridSetoid (crepV (ccls g)) g := by
  rintro ⟨a, b⟩
  fin_cases a <;> fin_cases b <;> dsimp only
  · show cmove (0 : ℂ) (0 : ℂ) (0 : ℂ) (0 : ℂ)
    exact cmove_refl 0 0
  · show cmove (0 : ℂ) (1 : ℂ) (0 : ℂ) (1 : ℂ)
    exact cmove_refl 0 1
  · show cmove (0 : ℂ) (1 : ℂ) (0 : ℂ) Complex.I
    refine ⟨-Complex.I, ?_, Or.inl ⟨?_, ?_⟩⟩
    · norm_num [Complex.ext_iff]
    · norm_num
    · norm_num [Complex.ext_iff, Complex.div_re, Complex.div_im]
  · show cmove (1 : ℂ) (0 : ℂ) (1 : ℂ) (0 : ℂ)
    exact cmove_refl 1 0
  · show cmove (1 : ℂ) (1 : ℂ) (1 : ℂ) (1 : ℂ)
    exact cmove_refl 1 1
  · show cmove (1 : ℂ) Complex.I (1 : ℂ) Complex.I
    exact cmove_refl 1 Complex.I
  · show cmove (1 : ℂ) (0 : ℂ) Complex.I (0 : ℂ)
    refine ⟨Complex.I, ?_, Or.inl ⟨?_, ?_⟩⟩
    · norm_num [Complex.ext_iff]
    · norm_num
    · norm_num
  · show cmove (1 : ℂ) Complex.I Complex.I (1 : ℂ)
    refine ⟨Complex.I, ?_, Or.inl ⟨?_, ?_⟩⟩
    · norm_num [Complex.ext_iff]
    · norm_num
    · norm_num [Complex.ext_iff, Complex.div_re, Complex.div_im]
  · show cmove (1 : ℂ) (1 : ℂ) Complex.I Complex.I
    refine ⟨-Complex.I, ?_, Or.inr ⟨?_, ?_⟩⟩
    · norm_num [Complex.ext_iff]
    · norm_num [Complex.ext_iff]
    · norm_num [Complex.ext_iff, Complex.div_re, Complex.div_im]

/-! ## 五个代表两两不同轨 -/

/-- ★★★ 五个代表给出五条不同轨道。 -/
theorem rep_class_injective :
    Function.Injective (fun i : Fin 5 => (Quotient.mk cGridSetoid (crepV i))) := by
  intro i j h
  have hc : cGridSetoid (crepV i) (crepV j) := Quotient.exact h
  fin_cases i <;> fin_cases j <;> dsimp only at hc <;>
    first
      | rfl
      | (exfalso
         exact not_cGridSetoid_three_four hc)
      | (exfalso
         exact not_cGridSetoid_four_three hc)
      | (exfalso
         have hs := suppC_move hc
         norm_num [crepV, cgrid, suppC] at hs
         try exact absurd hs (by decide))

/-- 类函数给出满射：每个轨道都含一个代表。 -/
theorem rep_class_surjective :
    Function.Surjective (fun i : Fin 5 => (Quotient.mk cGridSetoid (crepV i))) := by
  intro q
  induction q using Quotient.inductionOn with
  | h g => exact ⟨ccls g, Quotient.sound (ccls_spec g)⟩

/-- ★★★ 复侧 `{0,1,i}²` 的精确轨道基数：`5`。 -/
theorem exact_cgrid_card : Fintype.card (Quotient cGridSetoid) = 5 := by
  have h1 : Fintype.card (Fin 5) ≤ Fintype.card (Quotient cGridSetoid) :=
    Fintype.card_le_of_injective _ rep_class_injective
  have h2 : Fintype.card (Quotient cGridSetoid) ≤ Fintype.card (Fin 5) :=
    Fintype.card_le_of_surjective _ rep_class_surjective
  have h3 : Fintype.card (Fin 5) = 5 := Fintype.card_fin 5
  omega

/-- ★★ 类函数的像基数也是 `5`（可判定计算）。 -/
theorem cimage_card : (Finset.univ.image ccls).card = 5 := by decide

/-- 类函数是轨道不变量。 -/
theorem ccls_eq_of_move {a b : Fin 3 × Fin 3} (h : cGridSetoid a b) : ccls a = ccls b := by
  have ha : Quotient.mk cGridSetoid (crepV (ccls a)) = Quotient.mk cGridSetoid a :=
    Quotient.sound (ccls_spec a)
  have hb : Quotient.mk cGridSetoid (crepV (ccls b)) = Quotient.mk cGridSetoid b :=
    Quotient.sound (ccls_spec b)
  have hab : Quotient.mk cGridSetoid a = Quotient.mk cGridSetoid b := Quotient.sound h
  refine rep_class_injective ?_
  show Quotient.mk cGridSetoid (crepV (ccls a)) = Quotient.mk cGridSetoid (crepV (ccls b))
  rw [ha, hab, ← hb]

/-- 六合取判词。 -/
theorem complex_exact_count_verdict :
    Fintype.card (Quotient cGridSetoid) = 5
    ∧ (Finset.univ.image ccls).card = 5
    ∧ Function.Injective (fun i : Fin 5 => (Quotient.mk cGridSetoid (crepV i)))
    ∧ Function.Surjective (fun i : Fin 5 => (Quotient.mk cGridSetoid (crepV i)))
    ∧ (∀ a b : Fin 3 × Fin 3, cGridSetoid a b → ccls a = ccls b)
    ∧ suppC (cgrid (crepV 0)) = ∅ :=
  ⟨exact_cgrid_card, cimage_card, rep_class_injective, rep_class_surjective,
    fun _ _ h => ccls_eq_of_move h, supp_crep_zero⟩

end MUFPF.ComplexExactOrbitCardinality