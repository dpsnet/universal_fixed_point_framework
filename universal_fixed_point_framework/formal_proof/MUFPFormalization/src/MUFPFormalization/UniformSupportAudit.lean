import MUFPFormalization.RealSupportOrbitAudit
import MUFPFormalization.SupportOrbitInvariantAudit
import Mathlib.Tactic

/-!
# §109 支撑集的域无关抽象：`suppK` 与两侧一致性

§108 判定「支撑的组合结构与标量域无关」，但两侧 `suppC`（`ℂ × ℂ`）与 `suppR`（`ℝ × ℝ`）
是两份逐字同形的代码——域无关在**定义层**仍是两份副本，`suppK` 未抽象（§108.7-1）。

本模块把支撑抽象成只依赖 `[Zero K] [DecidableEq K]` 的通用定义 `suppK`，再证两侧与它**定义相等**：

- `suppK {K} [Zero K] [DecidableEq K] (p : K × K) : Finset (Fin 2)`：四支定义；
- `mem_suppK_zero` / `mem_suppK_one`（`@[simp]`）：成员资格 = 该坐标非零（域无关的证明）；
- `suppK_eq_iff`：支撑相等 ⟺ 零性图样相同（域无关，含非零点）；
- `suppK_complex` / `suppK_real`：`suppK` 在 `ℂ × ℂ` 与 `ℝ × ℝ` 上分别**定义相等**于 `suppC` / `suppR`（`rfl`）；
- `nonfull_support_value_set`：非满支撑恰三值（`card_nonfull_supports_two` 的等价说法，与域无关）；
- `uniform_support_verdict`：五合取。

结论：`§106`／`§107`／`§108` 的三型计数与轨道不变性，对任意满足 `[Zero] [DecidableEq]` 的标量域
是同一条定理族，`ℝ` 与 `ℂ` 只是两个实例。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.UniformSupportAudit

open MUFPF.ZeroTypeCountingAudit (suppC card_nonfull_supports_two nonfull_supp_cases)
open MUFPF.SupportOrbitInvariantAudit (mem_suppC_zero mem_suppC_one suppC_eq_iff)
open MUFPF.RealSupportOrbitAudit (suppR mem_suppR_zero mem_suppR_one)

variable {K : Type*} [Zero K] [DecidableEq K]

/-- ★ 域无关的支撑集：只看两个坐标是否为零。 -/
def suppK (p : K × K) : Finset (Fin 2) :=
  if p.1 = 0 then (if p.2 = 0 then ∅ else {(1 : Fin 2)})
  else (if p.2 = 0 then {(0 : Fin 2)} else Finset.univ)

/-- 支撑含 `0` ⟺ `b ≠ 0`（域无关）。 -/
@[simp] theorem mem_suppK_zero (p : K × K) : ((0 : Fin 2) ∈ suppK p) ↔ p.1 ≠ 0 := by
  unfold suppK
  by_cases hb : p.1 = 0 <;> by_cases hc : p.2 = 0 <;> simp [hb, hc]

/-- 支撑含 `1` ⟺ `c ≠ 0`（域无关）。 -/
@[simp] theorem mem_suppK_one (p : K × K) : ((1 : Fin 2) ∈ suppK p) ↔ p.2 ≠ 0 := by
  unfold suppK
  by_cases hb : p.1 = 0 <;> by_cases hc : p.2 = 0 <;> simp [hb, hc]

/-- ★★ 支撑相等 ⟺ 零性图样相同（域无关，对非零点也成立）。 -/
theorem suppK_eq_iff (p q : K × K) :
    suppK p = suppK q ↔ (p.1 ≠ 0 ↔ q.1 ≠ 0) ∧ (p.2 ≠ 0 ↔ q.2 ≠ 0) := by
  constructor
  · intro h
    have hz := Finset.ext_iff.mp h (0 : Fin 2)
    have ho := Finset.ext_iff.mp h (1 : Fin 2)
    exact ⟨by simpa using hz, by simpa using ho⟩
  · rintro ⟨h1, h2⟩
    refine Finset.ext fun x => ?_
    fin_cases x
    · simpa using h1
    · simpa using h2

/-- ★★★ 复载体实例：`suppK` 在 `ℂ × ℂ` 上就是 `suppC`（定义相等）。 -/
theorem suppK_complex (p : ℂ × ℂ) : suppK p = suppC p := rfl

/-- ★★★ 实载体实例：`suppK` 在 `ℝ × ℝ` 上就是 `suppR`（定义相等）。 -/
theorem suppK_real (p : ℝ × ℝ) : suppK p = suppR p := rfl

/-- 非满支撑恰三值（与标量域无关，只依赖 `Finset (Fin 2)`）。 -/
theorem nonfull_support_value_set (S : Finset (Fin 2)) (hS : S ≠ Finset.univ) :
    S = ∅ ∨ S = {(0 : Fin 2)} ∨ S = {(1 : Fin 2)} :=
  nonfull_supp_cases S hS

/-- 五合取：两侧定义相等、成员资格域无关、支撑相等判据域无关、非满值集与域无关、零类支撑种数 = 3。 -/
theorem uniform_support_verdict :
    (∀ p : ℂ × ℂ, suppK p = suppC p)
    ∧ (∀ p : ℝ × ℝ, suppK p = suppR p)
    ∧ (∀ {K : Type*} [Zero K] [DecidableEq K] (p : K × K),
        (((0 : Fin 2) ∈ suppK p) ↔ p.1 ≠ 0) ∧ (((1 : Fin 2) ∈ suppK p) ↔ p.2 ≠ 0))
    ∧ (∀ {K : Type*} [Zero K] [DecidableEq K] (p q : K × K),
        suppK p = suppK q ↔ (p.1 ≠ 0 ↔ q.1 ≠ 0) ∧ (p.2 ≠ 0 ↔ q.2 ≠ 0))
    ∧ (Fintype.card {S : Finset (Fin 2) // S ≠ Finset.univ} = 3) :=
  ⟨suppK_complex, suppK_real,
    fun p => ⟨mem_suppK_zero p, mem_suppK_one p⟩,
    fun p q => suppK_eq_iff p q,
    by simpa using card_nonfull_supports_two⟩

end MUFPF.UniformSupportAudit
