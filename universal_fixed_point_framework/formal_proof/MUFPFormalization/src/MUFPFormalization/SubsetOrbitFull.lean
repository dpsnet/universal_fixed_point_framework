/-
  §136 等号刻画与标签形状：像口径何时取满全域（第 187 批）

## 问题

§135 给出 ★★★★ `orbit_card_le_full`：`[Fintype K]` 时 `#轨道 ≤ 3 + #(K*/±)`。
`≤` 这一侧已经是定理，但「什么时候取等」没有回答——而那正是 §135.7-1 登记的遗留，
也是「像口径 vs 全域口径」这一对概念的分界线：取等 ⟺ 两片都覆盖满。

同时 §132.7-1 登记的「标签集的形状」也没有定理：任意 `S` 的标签集长什么样？

## 做法

1. **通用取满判据**：`finset_card_eq_univ_iff`：`[Fintype α] [Nonempty α]` 时
   `s.card = Fintype.card α ↔ s = univ`。做法是反证：若 `x ∉ s`，则
   `s ⊆ univ.erase x`，故 `s.card ≤ #(univ.erase x) = #univ − 1`，与 `s.card = #univ`
   及 `#univ ≥ 1` 矛盾（`Finset.eq_univ_iff_forall` + `card_erase_of_mem` + `omega`）。
2. **非空性**：`Quotient (neSetoid K)` 的非空性由显式元素
   `nzToNe ⟨sqClass 1, ·⟩` 提供（`sqClass 1 ≠ sq0` 靠 `sqClass_zero_eq_iff` 与 `one_ne_zero`）。
3. **两侧取满**：`degSet_card_eq_three_iff`（`= 3 ↔ = univ`，`α = Fin 3`）、
   `nzClassSet_card_eq_full_iff`（`= #(K*/±) ↔ = univ`）。
4. **形状**：`tag_shape`：任一命中标签要么退化（`t.2 = sq0`），要么第一坐标恒为 `1`；
   `degPart_subset_tags`：退化片含于 `{tag0, tag1, tag2}`。

## 结果

1. ★★★ `finset_card_eq_univ_iff`：基数取满 ⟺ 等于全集（通用）。
2. ★★★ `degSet_card_eq_three_iff`、★★★ `nzClassSet_card_eq_full_iff`。
3. ★★★★ `orbit_card_eq_full_iff`：
   `#轨道 = 3 + #(K*/±) ↔ degSet = univ ∧ nzClassSet = univ`。
4. ★★★ `tag_shape`：标签 = 退化 或 第一坐标 `1`（后者即 §135 `nzPart_fst_one` 的全局形式）。
5. ★★ `degPart_subset_tags`：`degPart ⊆ {tag0, tag1, tag2}`。
6. `subset_orbit_full_verdict`：判决合取。

## 判决

1. **「像口径 = 全域口径」等价于「两片都取满」**，且这是**充要**的：不是「`S` 够大就行」，
   而必须同时命中三条退化标签与全部非零 `±` 类。`S = univ`、含原点与非零元的 `V × V` 是充分条件，
   不是必要条件——本批的充要式更细。
2. **标签形状是二分的**：退化侧只有三个可能值 `(0,[0])`、`(1,[0])`、`(2,[0])`；
   非零侧第一坐标恒为 `1`、第二坐标跑遍 `±` 类。故「标签集」作为集合只有
   「三点的子集 × 非零 `±` 类子集」这种形状，没有第三种可能。
3. 于是 §128 的「轨道数 = 3 + 非零伪模类数」与 §135 的「像口径 ≤ 全域口径」之间的缝隙
   被完全定位：缝隙 = 未命中的退化点数 + 未命中的非零 `±` 类数。

## 诚实边界

1. 类型级「可读分解」`Quotient (msSub K S) ≃ ↥(degSet) ⊕ ↥(nzClassSet)`
   （把 §135 的两片换成 `Fin 3`／`±` 类的子类型本身）本批**未做**，留 §137；
   本批只做基数级与形状级。
2. `[Fintype K]` 是取等刻画的必要前提（`Finset.card_le_univ` 需要）。
3. `MulAction` / 轨道-稳定子仍未做。
-/

import MUFPFormalization.SubsetOrbitSplit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.SubsetOrbitFull

open MUFPF.FieldOrbitComplete
open MUFPF.GridTagCount
open MUFPF.GridOrbitCount
open MUFPF.NonzeroParamSpace
open MUFPF.OrbitImageDecomposition
open MUFPF.SubsetOrbitSplit

universe u

/-! ## 通用：基数取满 ⟺ 等于全集 -/

/-- ★★★ 有限类型上，`s.card = Fintype.card α` ⟺ `s = univ`。 -/
theorem finset_card_eq_univ_iff {α : Type u} [Fintype α] [DecidableEq α] [Nonempty α]
    (s : Finset α) : s.card = Fintype.card α ↔ s = Finset.univ := by
  classical
  constructor
  · intro h
    refine Finset.eq_univ_iff_forall.mpr (fun x => ?_)
    by_contra hx
    have hsub : s ⊆ Finset.univ.erase x := by
      intro y hy
      exact Finset.mem_erase.mpr ⟨fun hyx => hx (hyx ▸ hy), Finset.mem_univ y⟩
    have hle := Finset.card_le_card hsub
    rw [Finset.card_erase_of_mem (Finset.mem_univ x), Finset.card_univ] at hle
    have hpos : 0 < Fintype.card α := Fintype.card_pos_iff.mpr ‹Nonempty α›
    omega
  · intro h
    rw [h]
    simp

/-- `Quotient (neSetoid K)` 非空（显式元素 `nzToNe ⟨sqClass 1, ·⟩`）。 -/
instance neClassNonempty (K : Type u) [Field K] [DecidableEq K] :
    Nonempty (Quotient (neSetoid K)) :=
  ⟨nzToNe K ⟨sqClass K 1, fun h => by
    have h1 : (1 : K) = 0 := (sqClass_zero_eq_iff (K := K) 1).mp h
    exact one_ne_zero h1⟩⟩

/-! ## 两侧取满 -/

/-- ★★★ 退化侧取满 ⟺ 基数 `3`。 -/
theorem degSet_card_eq_three_iff (K : Type u) [Field K] [DecidableEq K]
    (S : Finset (K × K)) :
    (degSet K S).card = 3 ↔ degSet K S = Finset.univ := by
  simpa using finset_card_eq_univ_iff (α := Fin 3) (degSet K S)

/-- ★★★ 非零侧取满 ⟺ 基数等于全部 `±` 类数。 -/
theorem nzClassSet_card_eq_full_iff (K : Type u) [Field K] [DecidableEq K] [Fintype K]
    (S : Finset (K × K)) :
    (nzClassSet K S).card = Fintype.card (Quotient (neSetoid K))
      ↔ nzClassSet K S = Finset.univ := by
  classical
  exact finset_card_eq_univ_iff (nzClassSet K S)

/-! ## 标签形状 -/

/-- ★★ 退化片含于三条退化标签。 -/
theorem degPart_subset_tags (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    degPart K S ⊆ ({tag0 K, tag1 K, tag2 K} : Finset (Fin 3 × Quotient (sqSetoid K))) := by
  classical
  intro t ht
  obtain ⟨j, q⟩ := t
  have hq : q = sq0 K := (Finset.mem_filter.mp ht).2
  subst hq
  fin_cases j <;> simp [tag0, tag1, tag2]

/-- ★★★ 标签二分：任一命中标签要么退化，要么第一坐标恒为 `1`。 -/
theorem tag_shape (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K))
    {t : Fin 3 × Quotient (sqSetoid K)} (ht : t ∈ S.image (gtag K)) :
    t.2 = sq0 K ∨ t.1 = (1 : Fin 3) := by
  classical
  by_cases h : t.2 = sq0 K
  · exact Or.inl h
  · exact Or.inr (nzPart_fst_one K (S := S) (Finset.mem_filter.mpr ⟨ht, h⟩))

/-! ## 主定理：取等刻画 -/

/-- ★★★★ 像口径 = 全域口径 ⟺ 两片都取满。 -/
theorem orbit_card_eq_full_iff (K : Type u) [Field K] [DecidableEq K] [Fintype K]
    (S : Finset (K × K)) :
    Fintype.card (Quotient (msSub K S)) = 3 + Fintype.card (Quotient (neSetoid K))
      ↔ degSet K S = Finset.univ ∧ nzClassSet K S = Finset.univ := by
  classical
  rw [orbit_card_deg_add_nzClass K S]
  constructor
  · intro h
    have h1 : (degSet K S).card ≤ 3 := degSet_card_le_three K S
    have h2 : (nzClassSet K S).card ≤ Fintype.card (Quotient (neSetoid K)) :=
      Finset.card_le_univ _
    have hd : (degSet K S).card = 3 := by omega
    have hn : (nzClassSet K S).card = Fintype.card (Quotient (neSetoid K)) := by omega
    exact ⟨(degSet_card_eq_three_iff K S).mp hd, (nzClassSet_card_eq_full_iff K S).mp hn⟩
  · rintro ⟨hd, hn⟩
    rw [hd, hn]
    simp

/-- 判决合取。 -/
theorem subset_orbit_full_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K] [Fintype K] (S : Finset (K × K)),
        Fintype.card (Quotient (msSub K S)) = 3 + Fintype.card (Quotient (neSetoid K))
          ↔ degSet K S = Finset.univ ∧ nzClassSet K S = Finset.univ)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (S : Finset (K × K)),
        degPart K S ⊆ ({tag0 K, tag1 K, tag2 K} : Finset (Fin 3 × Quotient (sqSetoid K))))
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (S : Finset (K × K))
        {t : Fin 3 × Quotient (sqSetoid K)}, t ∈ S.image (gtag K) →
        t.2 = sq0 K ∨ t.1 = (1 : Fin 3)) :=
  ⟨fun S => orbit_card_eq_full_iff _ S,
    fun S => degPart_subset_tags _ S,
    fun S t ht => tag_shape _ S ht⟩

end MUFPF.SubsetOrbitFull
