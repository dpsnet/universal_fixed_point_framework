/-
  §98 零类轨道数的基数机检：代表集与「恰 3 + #P」计数（第 149 批）

  §96 把轨道数写成 `3 + #(P 模 ±)`，但只是判据的直接后果，没有用 `Finset.card` 形式化
  （§96.7-2 / §97.7-1 原样挂着）。本批把它做成计数定理：给每个零类一个**代表集**

    repSet P = {(0,0), (1,0), (0,1)} ∪ {(r,1) | r ∈ P}

  然后证三件事：

  1. `card_repSet`：`(repSet P).card = P.card + 3`（要 `0 ∉ P`，否则 `0` 归零值的代表会撞车）；
  2. `zero_class_has_rep`：零类内任一点都与某个代表同轨（三轴 + `P` 一支，穷尽）；
  3. `reps_distinct`：代表集内部两两不同轨（要 `P` 不含相反数对，即 §96 的 `hPsq`）。

  三条合起来就是「零类恰 `3 + #P` 条轨道」——不是族数口号，而是基数。
-/
import MUFPFormalization.ZeroOrbitCountFormulaAudit
import MUFPFormalization.MixedZeroOrbitAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.ZeroOrbitCardinalityAudit

open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_sound)

/-- 把 `r` 送到 `(r,1)` 的嵌入像（用 `Finset.map` 而非 `Finset.image`：嵌入是显式项，
`Finset.card_map` 与 `Finset.mem_map` 都能直接套，不会因 `DecidableEq` 实例在定义与引理
两侧各解析一次而匹配不上）。 -/
noncomputable def repImage (P : Finset ℝ) : Finset (ℝ × ℝ) :=
  P.map ⟨fun r : ℝ => ((r, 1) : ℝ × ℝ), fun _ _ h => congrArg Prod.fst h⟩

theorem mem_repImage (P : Finset ℝ) (p : ℝ × ℝ) :
    p ∈ repImage P ↔ ∃ r ∈ P, ((r, 1) : ℝ × ℝ) = p := by
  unfold repImage
  rw [Finset.mem_map]
  exact Iff.rfl

/-- 零类的代表集：原点、`x` 轴一点、`y` 轴一点，以及每个非零归零值 `r ∈ P` 配一个
`(r, 1)`（乘积恰为 `r`）。 -/
noncomputable def repSet (P : Finset ℝ) : Finset (ℝ × ℝ) :=
  insert (0, 0) (insert (1, 0) (insert (0, 1) (repImage P)))

/-- `P` 的代表 `(r,1)` 属于代表集。 -/
theorem P_rep_mem (P : Finset ℝ) (r : ℝ) (hr : r ∈ P) : (r, 1) ∈ repSet P := by
  simp only [repSet, Finset.mem_insert, mem_repImage]
  exact Or.inr (Or.inr (Or.inr ⟨r, hr, rfl⟩))

/-- 代表集的成员刻画。 -/
theorem mem_repSet (P : Finset ℝ) (p : ℝ × ℝ) :
    p ∈ repSet P ↔
      p = (0, 0) ∨ p = (1, 0) ∨ p = (0, 1) ∨ ∃ r ∈ P, p = (r, 1) := by
  constructor
  · intro h
    simp only [repSet, Finset.mem_insert, mem_repImage] at h
    rcases h with h | h | h | ⟨r, hr, hp⟩
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl h))
    · exact Or.inr (Or.inr (Or.inr ⟨r, hr, hp.symm⟩))
  · rintro (h | h | h | ⟨r, hr, h⟩)
    · rw [h]; simp [repSet]
    · rw [h]; simp [repSet]
    · rw [h]; simp [repSet]
    · rw [h]; exact P_rep_mem P r hr

/-- ★ 基数：`0 ∉ P` 时代表集恰有 `#P + 3` 个元素。 -/
theorem card_repSet (P : Finset ℝ) (h0 : (0 : ℝ) ∉ P) :
    (repSet P).card = P.card + 3 := by
  have himg : (repImage P).card = P.card := by
    unfold repImage
    rw [Finset.card_map]
  have h3 : ((0, 1) : ℝ × ℝ) ∉ repImage P := by
    intro h
    rcases (mem_repImage P _).mp h with ⟨r, hr, h1⟩
    have hr0 : r = 0 := (Prod.ext_iff.mp h1).1
    exact h0 (hr0 ▸ hr)
  have h2 : ((1, 0) : ℝ × ℝ) ∉ insert (0, 1) (repImage P) := by
    intro h
    rcases Finset.mem_insert.mp h with h' | h'
    · have h10 : (1 : ℝ) = 0 := by simpa using congrArg Prod.fst h'
      exact absurd h10 (by norm_num)
    · rcases (mem_repImage P _).mp h' with ⟨r, _, h1⟩
      have h01 : (0 : ℝ) = 1 := by simpa using congrArg Prod.snd h1
      exact absurd h01 (by norm_num)
  have h1 : ((0, 0) : ℝ × ℝ) ∉ insert (1, 0) (insert (0, 1) (repImage P)) := by
    intro h
    rcases Finset.mem_insert.mp h with h' | h'
    · have h10 : (0 : ℝ) = 1 := by simpa using congrArg Prod.fst h'
      exact absurd h10 (by norm_num)
    · rcases Finset.mem_insert.mp h' with h'' | h''
      · have h01 : (0 : ℝ) = 1 := by simpa using congrArg Prod.snd h''
        exact absurd h01 (by norm_num)
      · rcases (mem_repImage P _).mp h'' with ⟨r, hr, h1⟩
        have hr0 : r = 0 := (Prod.ext_iff.mp h1).1
        exact h0 (hr0 ▸ hr)
  rw [repSet, Finset.card_insert_of_notMem h1, Finset.card_insert_of_notMem h2,
    Finset.card_insert_of_notMem h3, himg]

/-- 原点出发只能到原点。 -/
theorem move_from_origin (a b : ℝ) (h : mixedMove 0 0 a b) : a = 0 ∧ b = 0 := by
  rcases h with ⟨lam, _, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
  · constructor
    · rw [h1]; ring
    · rw [h2]; simp
  · constructor
    · rw [h1]; ring
    · rw [h2]; simp

/-- `x` 轴（`x ≠ 0`）出发的像：第二坐标必为 0、第一坐标必非 0。 -/
theorem move_from_x_axis (x a b : ℝ) (hx : x ≠ 0) (h : mixedMove x 0 a b) :
    b = 0 ∧ a ≠ 0 := by
  rcases h with ⟨lam, hne, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
  · constructor
    · rw [h2]; simp
    · rw [h1]; exact mul_ne_zero hne hx
  · constructor
    · rw [h2]; simp
    · rw [h1]; exact mul_ne_zero (neg_ne_zero.mpr hne) hx

/-- `y` 轴（`y ≠ 0`）出发的像：第一坐标必为 0、第二坐标必非 0。 -/
theorem move_from_y_axis (y a b : ℝ) (hy : y ≠ 0) (h : mixedMove 0 y a b) :
    a = 0 ∧ b ≠ 0 := by
  rcases h with ⟨lam, hne, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
  · constructor
    · rw [h1]; ring
    · rw [h2]; exact div_ne_zero hy hne
  · constructor
    · rw [h1]; ring
    · rw [h2]; exact div_ne_zero hy hne

/-- `P` 代表 `(r,1)` 出发的像：乘积非零且平方不变（`(a·b)² = r²`）。 -/
theorem move_from_P_rep (P : Finset ℝ) (h0 : (0 : ℝ) ∉ P) (r : ℝ) (hr : r ∈ P)
    (a b : ℝ) (h : mixedMove r 1 a b) : a * b ≠ 0 ∧ (a * b) ^ 2 = r ^ 2 := by
  have hprod : (a * b) ^ 2 = r ^ 2 := by
    have h' := mixedMove_sound r 1 a b h
    simpa using h'.symm
  constructor
  · intro hzero
    have hr2 : r ^ 2 = 0 := by rw [← hprod, hzero]; ring
    have hr0 : r = 0 := by
      have hrr : r * r = 0 := by rw [pow_two] at hr2; exact hr2
      exact mul_self_eq_zero.mp hrr
    exact h0 (hr0 ▸ hr)
  · exact hprod

/-- ★★ **存在性**：零类内任一点都与某个代表同轨。 -/
theorem zero_class_has_rep (P : Finset ℝ) (_h0 : (0 : ℝ) ∉ P) (x y : ℝ)
    (hxy : x * y = 0 ∨ x * y ∈ P) :
    ∃ p ∈ repSet P, mixedMove x y p.1 p.2 := by
  by_cases hx : x = 0
  · by_cases hy : y = 0
    · subst hx; subst hy
      exact ⟨(0, 0), by simp [repSet], mixedMove_refl 0 0⟩
    · refine ⟨(0, 1), by simp [repSet], ⟨y, hy, Or.inl ⟨by rw [hx]; ring, ?_⟩⟩⟩
      rw [div_self]
      exact hy
  · by_cases hy : y = 0
    · refine ⟨(1, 0), by simp [repSet], ⟨1 / x, one_div_ne_zero hx, Or.inl ⟨?_, ?_⟩⟩⟩
      · rw [div_mul_cancel₀]
        exact hx
      · rw [hy]; simp
    · have hP : x * y ∈ P := by
        rcases hxy with h | h
        · exact absurd h (mul_ne_zero hx hy)
        · exact h
      refine ⟨(x * y, 1), P_rep_mem P (x * y) hP, ⟨y, hy, Or.inl ⟨?_, ?_⟩⟩⟩
      · ring
      · rw [div_self]
        exact hy

/-- ★★ **唯一性**：代表集内部两两不同轨（要 `P` 不含相反数对）。 -/
theorem reps_distinct (P : Finset ℝ) (h0 : (0 : ℝ) ∉ P)
    (hPsq : ∀ r ∈ P, ∀ s ∈ P, r ^ 2 = s ^ 2 → r = s)
    (p : ℝ × ℝ) (hp : p ∈ repSet P) (q : ℝ × ℝ) (hq : q ∈ repSet P)
    (hm : mixedMove p.1 p.2 q.1 q.2) : p = q := by
  rcases (mem_repSet P p).mp hp with hp0 | hp1 | hp2 | ⟨r, hr, hp3⟩
  · -- p = 原点
    subst hp0
    obtain ⟨h1, h2⟩ := move_from_origin q.1 q.2 hm
    exact Prod.ext h1.symm h2.symm
  · -- p = (1,0)
    subst hp1
    obtain ⟨hb, ha⟩ := move_from_x_axis 1 q.1 q.2 (by norm_num) hm
    rcases (mem_repSet P q).mp hq with hq0 | hq1 | hq2 | ⟨s, hs, hq3⟩
    · subst hq0; exfalso; exact ha rfl
    · subst hq1; rfl
    · subst hq2; exfalso; exact absurd hb (by norm_num)
    · subst hq3; exfalso; exact absurd hb (by norm_num)
  · -- p = (0,1)
    subst hp2
    obtain ⟨ha, hb⟩ := move_from_y_axis 1 q.1 q.2 (by norm_num) hm
    rcases (mem_repSet P q).mp hq with hq0 | hq1 | hq2 | ⟨s, hs, hq3⟩
    · subst hq0; exfalso; exact absurd rfl hb
    · subst hq1; exfalso; exact absurd rfl hb
    · subst hq2; rfl
    · subst hq3
      exfalso
      exact h0 (ha.symm ▸ hs)
  · -- p = (r,1)，r ∈ P
    subst hp3
    obtain ⟨hne, hsq⟩ := move_from_P_rep P h0 r hr q.1 q.2 hm
    rcases (mem_repSet P q).mp hq with hq0 | hq1 | hq2 | ⟨s, hs, hq3⟩
    · subst hq0; exfalso; exact hne (by norm_num)
    · subst hq1; exfalso; exact hne (by norm_num)
    · subst hq2; exfalso; exact hne (by norm_num)
    · subst hq3
      have hs2 : s ^ 2 = r ^ 2 := by simpa using hsq
      have hsr : s = r := hPsq s hs r hr hs2
      exact Prod.ext hsr.symm rfl

/-- ★★★★★ **计数判决**：`0 ∉ P` 且 `P` 不含相反数对时，零类恰有 `#P + 3` 条轨道——
代表集基数 = `#P + 3`、每点都有代表、代表两两不同轨。 -/
theorem zero_class_orbit_card (P : Finset ℝ) (h0 : (0 : ℝ) ∉ P)
    (hPsq : ∀ r ∈ P, ∀ s ∈ P, r ^ 2 = s ^ 2 → r = s) :
    (repSet P).card = P.card + 3 ∧
      (∀ x y : ℝ, x * y = 0 ∨ x * y ∈ P →
        ∃ p ∈ repSet P, mixedMove x y p.1 p.2) ∧
      (∀ p ∈ repSet P, ∀ q ∈ repSet P, mixedMove p.1 p.2 q.1 q.2 → p = q) :=
  ⟨card_repSet P h0, zero_class_has_rep P h0, reps_distinct P h0 hPsq⟩

/-- 特例：`P = {h}` 与 `P = {g}`（`h ≠ 0`、`g ≠ 0`）都给出 4 个代表（3 + 1）。 -/
theorem repSet_card_single (h g : ℝ) (hpos : h ≠ 0) (gpos : g ≠ 0) :
    (repSet {h}).card = 4 ∧ (repSet {g}).card = 4 := by
  have h0h : (0 : ℝ) ∉ ({h} : Finset ℝ) := by
    simpa using hpos.symm
  have h0g : (0 : ℝ) ∉ ({g} : Finset ℝ) := by
    simpa using gpos.symm
  constructor
  · rw [card_repSet _ h0h]; simp
  · rw [card_repSet _ h0g]; simp

/-- 零类总含 `0`（乘积 `bc = 0` 就在零类里），而 `(0,1)` 这个代表会与 `P` 里的 `0` 撞车：
把 `0` 塞进 `P` 不改变代表集。这正是「型零集 `{0} ∪ …` 的基数 = `3 + #(P \ {0})`」的机检依据。 -/
theorem repSet_insert_zero (P : Finset ℝ) : repSet (insert 0 P) = repSet P := by
  ext p
  rw [mem_repSet, mem_repSet]
  constructor
  · rintro (h | h | h | ⟨r, hr, hp⟩)
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl h))
    · rcases Finset.mem_insert.mp hr with hr0 | hr
      · rw [hr0] at hp
        exact Or.inr (Or.inr (Or.inl hp))
      · exact Or.inr (Or.inr (Or.inr ⟨r, hr, hp⟩))
  · rintro (h | h | h | ⟨r, hr, hp⟩)
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl h))
    · exact Or.inr (Or.inr (Or.inr ⟨r, Finset.mem_insert_of_mem hr, hp⟩))

theorem card_repSet_insert_zero (P : Finset ℝ) (h0 : (0 : ℝ) ∉ P) :
    (repSet (insert 0 P)).card = P.card + 3 := by
  rw [repSet_insert_zero, card_repSet P h0]

/-- 型零集 `{0, g}`（`g ≠ 0`）的代表集恰 4 个——§97 的 4 条轨道在基数层的对应物。 -/
theorem repSet_card_zero_single (g : ℝ) (hg : g ≠ 0) :
    (repSet (insert 0 ({g} : Finset ℝ))).card = 4 := by
  have h0 : (0 : ℝ) ∉ ({g} : Finset ℝ) := by simpa using hg.symm
  rw [card_repSet_insert_zero _ h0]
  simp
/-- 空集：代表集就是三轴代表，`3`。 -/
theorem repSet_empty_card : (repSet (∅ : Finset ℝ)).card = 3 := by
  have h3 : ((0, 1) : ℝ × ℝ) ∉ repImage (∅ : Finset ℝ) := by
    rw [mem_repImage]
    rintro ⟨r, hr, _⟩
    exact absurd hr (by simp)
  have h2 : ((1, 0) : ℝ × ℝ) ∉ insert (0, 1) (repImage (∅ : Finset ℝ)) := by
    intro h
    rcases Finset.mem_insert.mp h with h' | h'
    · have h10 : (1 : ℝ) = 0 := by simpa using congrArg Prod.fst h'
      exact absurd h10 (by norm_num)
    · rw [mem_repImage] at h'
      rcases h' with ⟨r, hr, _⟩
      exact absurd hr (by simp)
  have h1 : ((0, 0) : ℝ × ℝ) ∉ insert (1, 0) (insert (0, 1) (repImage (∅ : Finset ℝ))) := by
    intro h
    rcases Finset.mem_insert.mp h with h' | h'
    · have h10 : (0 : ℝ) = 1 := by simpa using congrArg Prod.fst h'
      exact absurd h10 (by norm_num)
    · rcases Finset.mem_insert.mp h' with h'' | h''
      · have h01 : (0 : ℝ) = 1 := by simpa using congrArg Prod.snd h''
        exact absurd h01 (by norm_num)
      · rw [mem_repImage] at h''
        rcases h'' with ⟨r, hr, _⟩
        exact absurd hr (by simp)
  rw [repSet, Finset.card_insert_of_notMem h1, Finset.card_insert_of_notMem h2,
    Finset.card_insert_of_notMem h3]
  rw [repImage, Finset.map_empty, Finset.card_empty]

/-- 混型零集 `P = {0}`：代表集恰 3 个——§97 的 3 轨在基数层的对应物。 -/
theorem repSet_card_pure_zero : (repSet ({0} : Finset ℝ)).card = 3 := by
  have hz : ({0} : Finset ℝ) = insert 0 (∅ : Finset ℝ) := rfl
  rw [hz, repSet_insert_zero, repSet_empty_card]
end MUFPF.ZeroOrbitCardinalityAudit
