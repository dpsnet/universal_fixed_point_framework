import MUFPFormalization.ComplexFullQuotient
import Mathlib.Tactic

/-!
# §106 零类三型的来源：支撑集计数 `3 = 2^d − 1`

§100／§102／§105 反复登记同一条遗留：「`ZeroKind` 的三仍是手写枚举，『为什么恰是三型』未成结构定理」。
本模块把它改成计数：零类点的型由**支撑集**（非零坐标的编号集合）决定，而支撑集是 `Fin d` 的子集且
**不能是全集**（全集意味着两个坐标都非零，与 `bc = 0` 矛盾）。于是

- `suppC p : Finset (Fin 2)`：支撑集（`0` 记 `b`、`1` 记 `c`）；
- `suppC_eq_univ_iff`：支撑 = 全集 ⟺ 两坐标都非零；
- `suppC_zero_ne_univ`：零类点的支撑**永不满**；
- `suppC_zero_cases` / `nonfull_supp_cases`：三分且穷尽；
- `kindToSupp`：三型 → 三个非满支撑，`kindToSupp_surjective` 证穷尽；
- `kindOfC_eq_of_supp_eq`：零类点上支撑决定型（把 §105 的 `kindOfC_congr` 挂到支撑上）；
- `card_nonfull_supports (d)`：`2^d − 1`（`d = 2` 时 **3**）——「三」= `2^d − 1`，`d` = 块维数；
- `kind_supp_exists_equiv`：三型与非满支撑之间存在等价（由等基数得到）。

这是把「三」挂到**载体维数**上，而不是换一个常数：`d = 2`（2×2 混型块，§92／§94）给出 3；`d = 4`
（`blk A B C D` 四维分层载体）会给 `15 = 2^4 − 1`——但那是**算术巧合**（同时等于 `c² − 1`，`c = 4`），
不作 `B = 15` 的生成机制，只在 §106.5 里登记为巧合，与四道门无关。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ZeroTypeCountingAudit

open MUFPF.ZeroOrbitQuotient (ZeroKind card_kind)
open MUFPF.ComplexFullQuotient (kindOfC kindOfC_origin kindOfC_cAxis kindOfC_bAxis
  kindOfC_congr)

/-- 支撑集：非零坐标的编号集合（`0` 记 `b`、`1` 记 `c`）。 -/
noncomputable def suppC (p : ℂ × ℂ) : Finset (Fin 2) :=
  if p.1 = 0 then (if p.2 = 0 then ∅ else {(1 : Fin 2)})
  else (if p.2 = 0 then {(0 : Fin 2)} else Finset.univ)

/-- 两支都为零：支撑为空。 -/
theorem suppC_both_zero (p : ℂ × ℂ) (hb : p.1 = 0) (hc : p.2 = 0) : suppC p = ∅ := by
  unfold suppC
  rw [ite_eq_left (show p.1 = 0 from hb)]
  rw [ite_eq_left (show p.2 = 0 from hc)]

/-- `b = 0`、`c ≠ 0`：支撑为 `{1}`。 -/
theorem suppC_left_zero (p : ℂ × ℂ) (hb : p.1 = 0) (hc : p.2 ≠ 0) :
    suppC p = {(1 : Fin 2)} := by
  unfold suppC
  rw [ite_eq_left (show p.1 = 0 from hb)]
  rw [ite_eq_right (show ¬ p.2 = 0 from fun h => hc h)]

/-- `b ≠ 0`、`c = 0`：支撑为 `{0}`。 -/
theorem suppC_right_zero (p : ℂ × ℂ) (hb : p.1 ≠ 0) (hc : p.2 = 0) :
    suppC p = {(0 : Fin 2)} := by
  unfold suppC
  rw [ite_eq_right (show ¬ p.1 = 0 from fun h => hb h)]
  rw [ite_eq_left (show p.2 = 0 from hc)]

/-- 两支都非零：支撑为全集。 -/
theorem suppC_both_ne (p : ℂ × ℂ) (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) :
    suppC p = Finset.univ := by
  unfold suppC
  rw [ite_eq_right (show ¬ p.1 = 0 from fun h => hb h)]
  rw [ite_eq_right (show ¬ p.2 = 0 from fun h => hc h)]

/-- 空集不是全集。 -/
theorem empty_ne_univ : (∅ : Finset (Fin 2)) ≠ Finset.univ := by
  intro h
  have hmem : (0 : Fin 2) ∈ (∅ : Finset (Fin 2)) := by
    rw [h]
    exact Finset.mem_univ 0
  exact absurd hmem (by simp)

/-- `{0}` 不是全集。 -/
theorem singleton_zero_ne_univ : ({(0 : Fin 2)} : Finset (Fin 2)) ≠ Finset.univ := by
  intro h
  have hmem : (1 : Fin 2) ∈ ({(0 : Fin 2)} : Finset (Fin 2)) := by
    rw [h]
    exact Finset.mem_univ 1
  have h01 : (1 : Fin 2) = (0 : Fin 2) := Finset.mem_singleton.mp hmem
  exact absurd h01 (by decide)

/-- `{1}` 不是全集。 -/
theorem singleton_one_ne_univ : ({(1 : Fin 2)} : Finset (Fin 2)) ≠ Finset.univ := by
  intro h
  have hmem : (0 : Fin 2) ∈ ({(1 : Fin 2)} : Finset (Fin 2)) := by
    rw [h]
    exact Finset.mem_univ 0
  have h01 : (0 : Fin 2) = (1 : Fin 2) := Finset.mem_singleton.mp hmem
  exact absurd h01 (by decide)

/-- 三个非满支撑两两不同。 -/
theorem supp_three_distinct :
    (∅ : Finset (Fin 2)) ≠ {(0 : Fin 2)} ∧ (∅ : Finset (Fin 2)) ≠ {(1 : Fin 2)}
      ∧ ({(0 : Fin 2)} : Finset (Fin 2)) ≠ {(1 : Fin 2)} := by
  refine ⟨?_, ?_, ?_⟩
  · intro h
    have hmem : (0 : Fin 2) ∈ (∅ : Finset (Fin 2)) := by
      rw [h]
      exact Finset.mem_singleton.mpr rfl
    exact absurd hmem (by simp)
  · intro h
    have hmem : (1 : Fin 2) ∈ (∅ : Finset (Fin 2)) := by
      rw [h]
      exact Finset.mem_singleton.mpr rfl
    exact absurd hmem (by simp)
  · intro h
    have hmem : (1 : Fin 2) ∈ ({(0 : Fin 2)} : Finset (Fin 2)) := by
      rw [h]
      exact Finset.mem_singleton.mpr rfl
    have h01 : (1 : Fin 2) = (0 : Fin 2) := Finset.mem_singleton.mp hmem
    exact absurd h01 (by decide)

/-- 支撑为全集 ⟺ 两坐标都非零。 -/
theorem suppC_eq_univ_iff (p : ℂ × ℂ) :
    suppC p = Finset.univ ↔ p.1 ≠ 0 ∧ p.2 ≠ 0 := by
  constructor
  · intro h
    by_cases hb : p.1 = 0
    · by_cases hc : p.2 = 0
      · exact absurd ((suppC_both_zero p hb hc).symm.trans h) empty_ne_univ
      · exact absurd ((suppC_left_zero p hb hc).symm.trans h) singleton_one_ne_univ
    · refine ⟨hb, ?_⟩
      intro hc
      exact absurd ((suppC_right_zero p hb hc).symm.trans h) singleton_zero_ne_univ
  · rintro ⟨hb, hc⟩
    exact suppC_both_ne p hb hc

/-- 支撑为空 ⟺ 两支都为零。 -/
theorem suppC_eq_empty_iff (p : ℂ × ℂ) : suppC p = ∅ ↔ p.1 = 0 ∧ p.2 = 0 := by
  constructor
  · intro h
    by_cases hb : p.1 = 0
    · refine ⟨hb, ?_⟩
      by_cases hc : p.2 = 0
      · exact hc
      · exact absurd (h.symm.trans (suppC_left_zero p hb hc)) supp_three_distinct.2.1
    · by_cases hc : p.2 = 0
      · exact absurd (h.symm.trans (suppC_right_zero p hb hc)) supp_three_distinct.1
      · exact absurd (h.symm.trans (suppC_both_ne p hb hc)) empty_ne_univ
  · rintro ⟨hb, hc⟩
    exact suppC_both_zero p hb hc

/-- 支撑为 `{0}` ⟺ `b ≠ 0` 且 `c = 0`。 -/
theorem suppC_eq_zero_iff (p : ℂ × ℂ) :
    suppC p = {(0 : Fin 2)} ↔ p.1 ≠ 0 ∧ p.2 = 0 := by
  constructor
  · intro h
    by_cases hb : p.1 = 0
    · by_cases hc : p.2 = 0
      · exact absurd ((suppC_both_zero p hb hc).symm.trans h) supp_three_distinct.1
      · exact absurd (h.symm.trans (suppC_left_zero p hb hc)) supp_three_distinct.2.2
    · refine ⟨hb, ?_⟩
      by_cases hc : p.2 = 0
      · exact hc
      · exact absurd (h.symm.trans (suppC_both_ne p hb hc)) singleton_zero_ne_univ
  · rintro ⟨hb, hc⟩
    exact suppC_right_zero p hb hc

/-- 支撑为 `{1}` ⟺ `b = 0` 且 `c ≠ 0`。 -/
theorem suppC_eq_one_iff (p : ℂ × ℂ) :
    suppC p = {(1 : Fin 2)} ↔ p.1 = 0 ∧ p.2 ≠ 0 := by
  constructor
  · intro h
    by_cases hb : p.1 = 0
    · refine ⟨hb, ?_⟩
      intro hc
      exact absurd ((suppC_both_zero p hb hc).symm.trans h) supp_three_distinct.2.1
    · by_cases hc : p.2 = 0
      · exact absurd ((h.symm.trans (suppC_right_zero p hb hc)).symm) supp_three_distinct.2.2
      · exact absurd (h.symm.trans (suppC_both_ne p hb hc)) singleton_one_ne_univ
  · rintro ⟨hb, hc⟩
    exact suppC_left_zero p hb hc

/-- 零类点的支撑**永不满**。 -/
theorem suppC_zero_ne_univ (p : ℂ × ℂ) (h0 : p.1 * p.2 = 0) : suppC p ≠ Finset.univ := by
  intro h
  have hne : p.1 ≠ 0 ∧ p.2 ≠ 0 := (suppC_eq_univ_iff p).mp h
  exact (mul_ne_zero hne.1 hne.2) h0

/-- 零类点的支撑三分。 -/
theorem suppC_zero_cases (p : ℂ × ℂ) (h0 : p.1 * p.2 = 0) :
    suppC p = ∅ ∨ suppC p = {(0 : Fin 2)} ∨ suppC p = {(1 : Fin 2)} := by
  by_cases hb : p.1 = 0
  · by_cases hc : p.2 = 0
    · exact Or.inl (suppC_both_zero p hb hc)
    · exact Or.inr (Or.inr (suppC_left_zero p hb hc))
  · have hc : p.2 = 0 := (mul_eq_zero.mp h0).resolve_left hb
    exact Or.inr (Or.inl (suppC_right_zero p hb hc))

/-- ★★ 零类点上支撑决定型（把 §105 的 `kindOfC_congr` 挂到支撑上）。 -/
theorem kindOfC_eq_of_supp_eq {p q : ℂ × ℂ} (h0p : p.1 * p.2 = 0) (h0q : q.1 * q.2 = 0)
    (hs : suppC p = suppC q) : kindOfC p.1 p.2 = kindOfC q.1 q.2 := by
  rcases suppC_zero_cases p h0p with hp | hp | hp
  · have hp' := (suppC_eq_empty_iff p).mp hp
    have hq : suppC q = ∅ := (hp.symm.trans hs).symm
    have hq' := (suppC_eq_empty_iff q).mp hq
    rw [kindOfC_origin p.1 p.2 hp'.1 hp'.2, kindOfC_origin q.1 q.2 hq'.1 hq'.2]
  · have hp' := (suppC_eq_zero_iff p).mp hp
    have hq : suppC q = {(0 : Fin 2)} := (hp.symm.trans hs).symm
    have hq' := (suppC_eq_zero_iff q).mp hq
    rw [kindOfC_bAxis p.1 p.2 hp'.1, kindOfC_bAxis q.1 q.2 hq'.1]
  · have hp' := (suppC_eq_one_iff p).mp hp
    have hq : suppC q = {(1 : Fin 2)} := (hp.symm.trans hs).symm
    have hq' := (suppC_eq_one_iff q).mp hq
    rw [kindOfC_cAxis p.1 p.2 hp'.1 hp'.2, kindOfC_cAxis q.1 q.2 hq'.1 hq'.2]

/-- 型到支撑（显式的三 → 三）。 -/
def kindToSupp (k : ZeroKind) : {S : Finset (Fin 2) // S ≠ Finset.univ} :=
  match k with
  | ZeroKind.origin => ⟨∅, empty_ne_univ⟩
  | ZeroKind.bAxis => ⟨{(0 : Fin 2)}, singleton_zero_ne_univ⟩
  | ZeroKind.cAxis => ⟨{(1 : Fin 2)}, singleton_one_ne_univ⟩

/-- ★★★ 非满支撑的三分（`d = 2` 的穷尽性）。 -/
theorem nonfull_supp_cases (S : Finset (Fin 2)) (hS : S ≠ Finset.univ) :
    S = ∅ ∨ S = {(0 : Fin 2)} ∨ S = {(1 : Fin 2)} := by
  have hsub : S ⊆ Finset.univ := Finset.subset_univ S
  have h2 : S.card ≤ 2 := by
    have hc := Finset.card_le_card hsub
    rwa [Finset.card_univ, Fintype.card_fin] at hc
  have hne : S.card ≠ 2 := by
    intro hcard
    exact hS (Finset.eq_univ_of_card S (by rw [hcard, Fintype.card_fin]))
  by_cases h0 : S.card = 0
  · exact Or.inl (Finset.card_eq_zero.mp h0)
  · have hc1 : S.card = 1 := by omega
    obtain ⟨a, ha⟩ := Finset.card_eq_one.mp hc1
    fin_cases a
    · exact Or.inr (Or.inl ha)
    · exact Or.inr (Or.inr ha)

/-- ★★★ 每个非满支撑都被某型取到（`kindToSupp` 满射）。 -/
theorem kindToSupp_surjective :
    ∀ S : {S : Finset (Fin 2) // S ≠ Finset.univ}, ∃ k : ZeroKind, kindToSupp k = S := by
  intro S
  rcases nonfull_supp_cases S.1 S.2 with h | h | h
  · refine ⟨ZeroKind.origin, ?_⟩
    exact Subtype.ext (by rw [h]; rfl)
  · refine ⟨ZeroKind.bAxis, ?_⟩
    exact Subtype.ext (by rw [h]; rfl)
  · refine ⟨ZeroKind.cAxis, ?_⟩
    exact Subtype.ext (by rw [h]; rfl)

/-- ★★★ 非满支撑的计数（一般 `d`）：`2^d − 1`。 -/
theorem card_nonfull_supports (d : ℕ) :
    Fintype.card {S : Finset (Fin d) // S ≠ Finset.univ} = 2 ^ d - 1 := by
  classical
  rw [Fintype.card_subtype_compl (fun S : Finset (Fin d) => S = Finset.univ)]
  rw [Fintype.card_finset, Fintype.card_fin]
  rw [Fintype.card_subtype]
  have h1 : ({x : Finset (Fin d) | x = Finset.univ} : Finset (Finset (Fin d))) =
      {Finset.univ} := by
    ext x
    simp
  rw [h1, Finset.card_singleton]

/-- `d = 2` 的特例：**3**。 -/
theorem card_nonfull_supports_two :
    Fintype.card {S : Finset (Fin 2) // S ≠ Finset.univ} = 3 := by
  rw [card_nonfull_supports 2]
  norm_num

/-- ★★★ 零类型数由计数给出：`3 = 2^2 − 1`。 -/
theorem card_zero_types_counting : Fintype.card ZeroKind = 2 ^ 2 - 1 := by
  rw [card_kind]
  norm_num

/-- ★★★ 三型与非满支撑等基数 ⟹ 存在等价（`Fintype.card_eq`）。 -/
theorem kind_supp_exists_equiv :
    Nonempty (ZeroKind ≃ {S : Finset (Fin 2) // S ≠ Finset.univ}) := by
  classical
  refine Fintype.card_eq.mp ?_
  rw [card_kind, card_nonfull_supports_two]

/-- 判决：三型的来源是支撑集计数。 -/
theorem zero_type_counting_verdict :
    (∀ p : ℂ × ℂ, suppC p = Finset.univ ↔ p.1 ≠ 0 ∧ p.2 ≠ 0)
    ∧ (∀ p : ℂ × ℂ, p.1 * p.2 = 0 → suppC p ≠ Finset.univ)
    ∧ (∀ p : ℂ × ℂ, p.1 * p.2 = 0 →
        suppC p = ∅ ∨ suppC p = {(0 : Fin 2)} ∨ suppC p = {(1 : Fin 2)})
    ∧ (∀ p q : ℂ × ℂ, p.1 * p.2 = 0 → q.1 * q.2 = 0 → suppC p = suppC q →
        kindOfC p.1 p.2 = kindOfC q.1 q.2)
    ∧ (∀ S : {S : Finset (Fin 2) // S ≠ Finset.univ}, ∃ k : ZeroKind, kindToSupp k = S)
    ∧ (Fintype.card {S : Finset (Fin 2) // S ≠ Finset.univ} = 2 ^ 2 - 1)
    ∧ (Fintype.card ZeroKind = 2 ^ 2 - 1)
    ∧ Nonempty (ZeroKind ≃ {S : Finset (Fin 2) // S ≠ Finset.univ}) :=
  ⟨suppC_eq_univ_iff, suppC_zero_ne_univ, suppC_zero_cases,
    fun p q h0p h0q hs => kindOfC_eq_of_supp_eq h0p h0q hs,
    kindToSupp_surjective, card_nonfull_supports_two, card_zero_types_counting,
    kind_supp_exists_equiv⟩

end MUFPF.ZeroTypeCountingAudit
