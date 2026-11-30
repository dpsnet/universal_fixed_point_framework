import MUFPFormalization.ZeroTypeCountingAudit
import MUFPFormalization.ComplexOrbitLabelAudit
import Mathlib.Tactic

/-!
# §107 支撑集是轨道不变量 + 三型与三支撑的显式等价

§106 把「三型」落到「非满支撑的个数 `2^d − 1`」，但留了两条：支撑对移动关系 `cmove` 是否不变
（§106.7-4）、以及 `kindToSupp` 只给了满射 + 等基数得到的 `Nonempty (≃)`（§106.7-1）。

本模块补这两条：

- `mem_suppC_zero` / `mem_suppC_one`：支撑的成员资格就是「该坐标非零」——支撑是坐标零性的**逐位编码**；
- `suppC_eq_iff`：两个点的支撑相等 ⟺ 它们的零性图样相同（这条对**非零点也成立**，比 §106 的零类三分强）；
- `suppC_move`：`cmove`（`b' = ±z·b ∧ c' = c/z`，`z ≠ 0`）保支撑——支撑是**轨道不变量**；
- `suppToKind`：支撑 → 型的显式逆映射；`suppToKind_kindToSupp` / `kindToSupp_suppToKind` 两条 round trip；
- `kindSuppEquiv : ZeroKind ≃ {S // S ≠ univ}`：显式等价（§106 只给了 `Nonempty`）。

注意支撑只记「哪几个坐标非零」，不记数值与符号：它足以判**型**，但判不出**同型内的不同轨道**
（§103／§104 已证符号位必须由 `±bc` 的类承担）。所以本模块的结论是「支撑是型层面的不变量」，
而不是「支撑是完整标号」。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.SupportOrbitInvariantAudit

open MUFPF.ZeroOrbitQuotient (ZeroKind)
open MUFPF.ZeroTypeCountingAudit (suppC suppC_both_zero suppC_left_zero suppC_right_zero
  suppC_both_ne suppC_eq_empty_iff suppC_eq_zero_iff suppC_eq_one_iff suppC_eq_univ_iff
  empty_ne_univ singleton_zero_ne_univ singleton_one_ne_univ supp_three_distinct
  kindToSupp nonfull_supp_cases)
open MUFPF.ComplexOrbitLabelAudit (cmove)

/-- 支撑含 `0` ⟺ `b ≠ 0`。 -/
@[simp] theorem mem_suppC_zero (p : ℂ × ℂ) : ((0 : Fin 2) ∈ suppC p) ↔ p.1 ≠ 0 := by
  unfold MUFPF.ZeroTypeCountingAudit.suppC
  by_cases hb : p.1 = 0 <;> by_cases hc : p.2 = 0 <;> simp [hb, hc]

/-- 支撑含 `1` ⟺ `c ≠ 0`。 -/
@[simp] theorem mem_suppC_one (p : ℂ × ℂ) : ((1 : Fin 2) ∈ suppC p) ↔ p.2 ≠ 0 := by
  unfold MUFPF.ZeroTypeCountingAudit.suppC
  by_cases hb : p.1 = 0 <;> by_cases hc : p.2 = 0 <;> simp [hb, hc]

/-- ★★ 支撑相等 ⟺ 零性图样相同（对非零点也成立）。 -/
theorem suppC_eq_iff (p q : ℂ × ℂ) :
    suppC p = suppC q ↔ (p.1 ≠ 0 ↔ q.1 ≠ 0) ∧ (p.2 ≠ 0 ↔ q.2 ≠ 0) := by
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

/-- ★★★ `cmove` 保支撑：支撑是轨道不变量。 -/
theorem suppC_move {p q : ℂ × ℂ} (h : MUFPF.ComplexOrbitLabelAudit.cmove p.1 p.2 q.1 q.2) :
    suppC p = suppC q := by
  refine (suppC_eq_iff p q).mpr ⟨?_, ?_⟩
  · obtain ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
    · constructor
      · intro hr hq
        exact (mul_ne_zero hz hr) (hb.symm.trans hq)
      · intro hq hp
        exact hq (hb.trans (by rw [hp, mul_zero]))
    · constructor
      · intro hr hq
        have hz0 : -(z * p.1) = 0 := hb.symm.trans hq
        exact hr ((mul_eq_zero.mp (neg_eq_zero.mp hz0)).resolve_left hz)
      · intro hq hp
        exact hq (hb.trans (by rw [hp, mul_zero, neg_zero]))
  · obtain ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
    · constructor
      · intro hr hq
        exact (div_ne_zero hr hz) (hc.symm.trans hq)
      · intro hq hp
        exact hq (hc.trans (by rw [hp, zero_div]))
    · constructor
      · intro hr hq
        exact (div_ne_zero hr hz) (hc.symm.trans hq)
      · intro hq hp
        exact hq (hc.trans (by rw [hp, zero_div]))

/-- 三个互斥的支撑不相等（拆自 §106 的合取）。 -/
theorem empty_ne_singleton_zero : (∅ : Finset (Fin 2)) ≠ {(0 : Fin 2)} :=
  supp_three_distinct.1

theorem empty_ne_singleton_one : (∅ : Finset (Fin 2)) ≠ {(1 : Fin 2)} :=
  supp_three_distinct.2.1

theorem singleton_zero_ne_singleton_one :
    ({(0 : Fin 2)} : Finset (Fin 2)) ≠ {(1 : Fin 2)} :=
  supp_three_distinct.2.2

@[simp] theorem kindToSupp_origin_val : (kindToSupp ZeroKind.origin).1 = ∅ := rfl
@[simp] theorem kindToSupp_bAxis_val : (kindToSupp ZeroKind.bAxis).1 = {(0 : Fin 2)} := rfl
@[simp] theorem kindToSupp_cAxis_val : (kindToSupp ZeroKind.cAxis).1 = {(1 : Fin 2)} := rfl

/-- 支撑 → 型（显式逆映射）。 -/
noncomputable def suppToKind (S : {S : Finset (Fin 2) // S ≠ Finset.univ}) : ZeroKind :=
  if S.1 = (∅ : Finset (Fin 2)) then ZeroKind.origin
  else if S.1 = {(0 : Fin 2)} then ZeroKind.bAxis
  else ZeroKind.cAxis

/-- ★★★ `suppToKind ∘ kindToSupp = id`。 -/
theorem suppToKind_kindToSupp (k : ZeroKind) : suppToKind (kindToSupp k) = k := by
  cases k <;>
    simp [suppToKind, kindToSupp, empty_ne_singleton_zero, empty_ne_singleton_one,
      singleton_zero_ne_singleton_one]

/-- ★★★ `kindToSupp ∘ suppToKind = id`。 -/
theorem kindToSupp_suppToKind (S : {S : Finset (Fin 2) // S ≠ Finset.univ}) :
    kindToSupp (suppToKind S) = S := by
  rcases nonfull_supp_cases S.1 S.2 with h | h | h
  · rw [show S = ⟨∅, empty_ne_univ⟩ from Subtype.ext h]
    simp [suppToKind, kindToSupp]
  · rw [show S = ⟨{(0 : Fin 2)}, singleton_zero_ne_univ⟩ from Subtype.ext h]
    have hne : ({(0 : Fin 2)} : Finset (Fin 2)) ≠ (∅ : Finset (Fin 2)) :=
      fun he => empty_ne_singleton_zero he.symm
    simp [suppToKind, kindToSupp, hne]
  · rw [show S = ⟨{(1 : Fin 2)}, singleton_one_ne_univ⟩ from Subtype.ext h]
    have hne₁ : ({(1 : Fin 2)} : Finset (Fin 2)) ≠ (∅ : Finset (Fin 2)) :=
      fun he => empty_ne_singleton_one he.symm
    have hne₂ : ({(1 : Fin 2)} : Finset (Fin 2)) ≠ ({(0 : Fin 2)} : Finset (Fin 2)) :=
      fun he => singleton_zero_ne_singleton_one he.symm
    simp [suppToKind, kindToSupp, hne₁, hne₂]

/-- ★★★ 三型与非满支撑的显式等价（§106 只给了 `Nonempty`）。 -/
noncomputable def kindSuppEquiv :
    ZeroKind ≃ {S : Finset (Fin 2) // S ≠ Finset.univ} where
  toFun := kindToSupp
  invFun := suppToKind
  left_inv := suppToKind_kindToSupp
  right_inv := kindToSupp_suppToKind

/-- 判决：支撑是型层面的轨道不变量，且三型与三支撑显式等价。 -/
theorem support_orbit_verdict :
    (∀ p : ℂ × ℂ, ((0 : Fin 2) ∈ suppC p) ↔ p.1 ≠ 0)
    ∧ (∀ p : ℂ × ℂ, ((1 : Fin 2) ∈ suppC p) ↔ p.2 ≠ 0)
    ∧ (∀ p q : ℂ × ℂ, suppC p = suppC q ↔
        (p.1 ≠ 0 ↔ q.1 ≠ 0) ∧ (p.2 ≠ 0 ↔ q.2 ≠ 0))
    ∧ (∀ p q : ℂ × ℂ, cmove p.1 p.2 q.1 q.2 → suppC p = suppC q)
    ∧ (∀ k : ZeroKind, suppToKind (kindToSupp k) = k)
    ∧ (∀ S : {S : Finset (Fin 2) // S ≠ Finset.univ}, kindToSupp (suppToKind S) = S)
    ∧ Nonempty (ZeroKind ≃ {S : Finset (Fin 2) // S ≠ Finset.univ}) :=
  ⟨mem_suppC_zero, mem_suppC_one, suppC_eq_iff, fun _ _ h => suppC_move h,
    suppToKind_kindToSupp, kindToSupp_suppToKind, ⟨kindSuppEquiv⟩⟩

end MUFPF.SupportOrbitInvariantAudit
