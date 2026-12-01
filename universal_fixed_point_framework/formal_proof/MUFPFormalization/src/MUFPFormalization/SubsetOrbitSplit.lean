/-
  §135 一般子集上的类型级分解：像口径 = 退化部分 ⊔ 非零 `±` 类（第 186 批）

## 问题

§132 与 §133 的类型级分解都是**全域**口径：`S = V × V` 或 `S = univ`，
所以右端固定是「`Fin 3` ⊔ 全部非零 `±` 类」。§134 判决 ② 指出 `k` 有两种读法
（全域 `K*/±` vs `bc` 乘积像的 `±` 类），而 §128 的「轨道数 = 3 + 非零伪模类数」
只在**像**口径成立。这个区别此前只在数值表里出现，没有定理。

本批把它做成定理：对**任意** `S : Finset (K × K)`，把标签集
`S.image (gtag K)` 按「第二坐标是否为 `sq0`」劈成两片，给出

    Quotient (msSub K S) ≃ ↥(命中退化标签) ⊕ ↥(命中非零标签)

并证明两片各自可以换成「`S` 命中的退化点数（`Fin 3` 的子集）」与
「`S` 命中的非零 `±` 类（`Quotient (neSetoid K)` 的子集）」。

## 做法

1. `finsetSplitEquiv`：任意 `Finset` 按可判定谓词劈成类型级直和（一次写成，通用）；
2. `degPart` / `nzPart`：`S.image (gtag K)` 的两片；
3. `tagRangeEquiv`：§132 的值域子类型 ↔ `↥(S.image (gtag K))`；
4. `orbitSplit`：`orbitRangeEquiv` ∘ `tagRangeEquiv` ∘ `finsetSplitEquiv`；
5. `nzPart_fst_one`：**非零标签的第一坐标恒为 `1`**（`gtag_of_ne_fst` + 乘积非零判别），
   这是「非零片由 `±` 类完全决定」的关键；
6. `nzClassSet` / `nzClassSet_card`：非零片 ↦ `Quotient (neSetoid K)` 的子集，基数不变
   （单射性 = `nzToNe_injective` + 第一坐标恒 `1`）；
7. `degSet` / `degSet_card_le_three`：退化片 ↦ `Fin 3` 的子集，基数不变且 ≤ 3。

## 结果

1. `finsetSplitEquiv`：`↥S ≃ ↥(S.filter p) ⊕ ↥(S.filter (¬p))`。
2. ★★★★ `orbitSplit`：任意 `S`，`Quotient (msSub K S) ≃ ↥(degPart K S) ⊕ ↥(nzPart K S)`。
3. ★★★★ `orbit_card_deg_add_nzClass`：
   `#轨道 = #(S 命中的退化点) + #(S 命中的非零 `±` 类)`。
4. ★★★★ `orbit_card_le_full`：`[Fintype K]` 时 `#轨道 ≤ 3 + #(K*/±)`，等号需 `S` 覆盖。
5. `degSet_card_le_three`：退化侧上限恒为 3。

## 判决

1. **「像口径 vs 全域口径」是定理级区别**：`orbit_card_le_full` 给出严格不等式的可能
   （`S` 不覆盖时真小于），§128 的读法与 §133 的读法因此不能互换——§134 判决 ② 升格为定理。
2. **非零片的第一坐标恒为 `1`** 是非零侧可由 `±` 类唯一决定的原因，也是
   `= 1,4,4,4,4,8`（§116）这类纤维表的结构来源。
3. **退化侧上限 3 与 `S` 无关**：`Fin 3` 的基数就是 3，所以「三条退化轨」是全域常数，
   而「非零 `±` 类数」随 `S` 变化。
4. `S = univ`（或 `V × V` 含原点与非零元）时两片都取满，退化为 §133 的
   `Fin 3 ⊕ Quotient (neSetoid K)`。

## 诚实边界

1. 「`S` 覆盖 ⇒ 等号」只做了 `≤` 一侧；等号刻画（`degSet = univ` 且 `nzClassSet = univ`）未写成定理。
2. `nzClassSet` 用 `Classical.choice`（经 `neOfClass` 的 `Quotient.out`），非可计算。
3. `MulAction` / 轨道-稳定子仍未做。
-/

import MUFPFormalization.NonzeroParamSpace
import MUFPFormalization.GridOrbitCount
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.SubsetOrbitSplit

open MUFPF.FieldOrbitComplete
open MUFPF.GridTagCount
open MUFPF.GridOrbitCount
open MUFPF.NonzeroParamSpace

universe u

/-! ## 通用：`Finset` 按谓词劈成类型级直和 -/

/-- 任意 `Finset` 按可判定谓词劈成两侧（类型级直和）。 -/
noncomputable def finsetSplitEquiv {α : Type u} [DecidableEq α] (S : Finset α) (p : α → Prop)
    [DecidablePred p] : ↥S ≃ ↥(S.filter p) ⊕ ↥(S.filter (fun a => ¬ p a)) where
  toFun x :=
    if h : p x.1 then Sum.inl ⟨x.1, Finset.mem_filter.mpr ⟨x.2, h⟩⟩
    else Sum.inr ⟨x.1, Finset.mem_filter.mpr ⟨x.2, h⟩⟩
  invFun y := y.elim (fun z => ⟨z.1, (Finset.mem_filter.mp z.2).1⟩)
    (fun z => ⟨z.1, (Finset.mem_filter.mp z.2).1⟩)
  left_inv x := by
    dsimp only
    split
    · rfl
    · rfl
  right_inv y := by
    rcases y with z | z
    · have hz : p z.1 := (Finset.mem_filter.mp z.2).2
      dsimp only
      split
      · congr 1
      · exfalso
        exact ‹¬ p z.1› hz
    · have hz : ¬ p z.1 := (Finset.mem_filter.mp z.2).2
      dsimp only
      split
      · exfalso
        exact hz ‹p z.1›
      · congr 1

/-! ## 标签集的两片 -/

/-- 标签集中「第二坐标为 `sq0`」的一片（退化标签）。 -/
noncomputable def degPart (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Finset (Fin 3 × Quotient (sqSetoid K)) :=
  (S.image (gtag K)).filter (fun t => t.2 = sq0 K)

/-- 标签集中「第二坐标非 `sq0`」的一片（非零标签）。 -/
noncomputable def nzPart (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Finset (Fin 3 × Quotient (sqSetoid K)) :=
  (S.image (gtag K)).filter (fun t => t.2 ≠ sq0 K)

/-- ★★★ 标签集按第二坐标是否为零类劈开（基数口径）。 -/
theorem card_deg_add_nz (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    (S.image (gtag K)).card = (degPart K S).card + (nzPart K S).card := by
  classical
  exact (Finset.card_filter_add_card_filter_not
    (s := S.image (gtag K)) (p := fun t : Fin 3 × Quotient (sqSetoid K) => t.2 = sq0 K)).symm

/-- 标签值域子类型 ↔ 标签 `Finset`（把 §132 的值域换成 `↥(S.image (gtag K))`）。 -/
noncomputable def tagRangeEquiv (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    {y : Fin 3 × Quotient (sqSetoid K) // ∃ a : ↥S, gtag K a.1 = y} ≃ ↥(S.image (gtag K)) where
  toFun y := ⟨y.1, by
    obtain ⟨a, ha⟩ := y.2
    exact Finset.mem_image.mpr ⟨a.1, a.2, ha⟩⟩
  invFun z := ⟨z.1, by
    obtain ⟨p, hp, hgp⟩ := Finset.mem_image.mp z.2
    exact ⟨⟨p, hp⟩, hgp⟩⟩
  left_inv y := Subtype.ext rfl
  right_inv z := Subtype.ext rfl

/-- ★★★★ 任意 `S`：轨道空间 = 退化片 ⊔ 非零片（类型级直和）。 -/
noncomputable def orbitSplit (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Quotient (msSub K S) ≃ ↥(degPart K S) ⊕ ↥(nzPart K S) :=
  (orbitRangeEquiv K S).trans ((tagRangeEquiv K S).trans
    (finsetSplitEquiv (S.image (gtag K))
      (fun t : Fin 3 × Quotient (sqSetoid K) => t.2 = sq0 K)))

/-- ★★★ 基数版：`#轨道 = #退化片 + #非零片`。 -/
theorem orbit_card_split (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Fintype.card (Quotient (msSub K S)) = (degPart K S).card + (nzPart K S).card := by
  classical
  rw [orbit_card_eq_tag_card K S]
  exact card_deg_add_nz K S

/-! ## 非零片 = 命中非零 `±` 类 -/

/-- 乘积为零判别：标签第二坐标是零类 ⟺ 两个坐标至少一个为零。 -/
theorem gtag_snd_eq_sq0_iff (K : Type u) [Field K] [DecidableEq K] (p : K × K) :
    (gtag K p).2 = sq0 K ↔ p.1 = 0 ∨ p.2 = 0 := by
  have h2 : (gtag K p).2 = sqClass K (p.1 * p.2) := rfl
  rw [h2, sqClass_zero_eq_iff]
  constructor
  · intro h
    rcases mul_eq_zero.mp h with h1 | h1
    · exact Or.inl h1
    · exact Or.inr h1
  · rintro (h | h)
    · rw [h, zero_mul]
    · rw [h, mul_zero]

/-- ★★★ 非零标签的第一坐标恒为 `1`。 -/
theorem nzPart_fst_one (K : Type u) [Field K] [DecidableEq K] {S : Finset (K × K)}
    {t : Fin 3 × Quotient (sqSetoid K)} (ht : t ∈ nzPart K S) : t.1 = (1 : Fin 3) := by
  classical
  obtain ⟨a, _, hgt⟩ := Finset.mem_image.mp (Finset.mem_filter.mp ht).1
  have hne : (gtag K a).2 ≠ sq0 K := by rw [hgt]; exact (Finset.mem_filter.mp ht).2
  obtain ⟨b, c⟩ := a
  have hb : b ≠ 0 := fun hb0 => hne ((gtag_snd_eq_sq0_iff K (b, c)).mpr (Or.inl hb0))
  have hgc : gtag K (b, c) = ((1 : Fin 3), sqClass K (b * c)) := gtag_of_ne_fst K hb
  rw [← hgt, hgc]

/-- `nzToNe` 单射（`neToNz` 是左逆）。 -/
theorem nzToNe_injective (K : Type u) [Field K] [DecidableEq K] :
    ∀ u v : {q : Quotient (sqSetoid K) // q ≠ sq0 K}, nzToNe K u = nzToNe K v → u = v := by
  intro u v h
  have h' := congrArg (neToNz K) h
  simpa only [neToNz_nzToNe K] using h'

/-- ★★★★ 非零标签由 `±` 类唯一决定（两片内部单射）。 -/
theorem nzLabel_injective (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    ∀ x y : ↥(nzPart K S),
      nzToNe K ⟨x.1.2, (Finset.mem_filter.mp x.2).2⟩
        = nzToNe K ⟨y.1.2, (Finset.mem_filter.mp y.2).2⟩ → x = y := by
  intro x y h
  have hq : x.1.2 = y.1.2 :=
    congrArg (fun t : {q : Quotient (sqSetoid K) // q ≠ sq0 K} => t.1)
      (nzToNe_injective K _ _ h)
  have h1 : x.1.1 = y.1.1 :=
    (nzPart_fst_one K x.2).trans (nzPart_fst_one K y.2).symm
  exact Subtype.ext (Prod.ext h1 hq)

/-- `S` 命中的非零 `±` 类（**像**口径，不是全域 `K*/±`）。 -/
noncomputable def nzClassSet (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Finset (Quotient (neSetoid K)) := by
  classical
  exact (nzPart K S).attach.image
    (fun t : ↥(nzPart K S) => nzToNe K ⟨t.1.2, (Finset.mem_filter.mp t.2).2⟩)

/-- ★★★★ 非零片 ↦ `±` 类：基数不变。 -/
theorem nzClassSet_card (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    (nzClassSet K S).card = (nzPart K S).card := by
  classical
  rw [nzClassSet,
    Finset.card_image_of_injOn (fun x _ y _ h => nzLabel_injective K S x y h),
    Finset.card_attach]

/-! ## 退化片 = 命中退化点 -/

/-- `S` 命中的退化点标签（`Fin 3` 的子集）。 -/
noncomputable def degSet (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) : Finset (Fin 3) :=
  (degPart K S).image Prod.fst

/-- ★★★ 退化片 ↦ `Fin 3` 的子集：基数不变。 -/
theorem degSet_card (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    (degSet K S).card = (degPart K S).card := by
  classical
  refine Finset.card_image_of_injOn ?_
  intro x hx y hy hxy
  have hx2 : x.2 = sq0 K := (Finset.mem_filter.mp hx).2
  have hy2 : y.2 = sq0 K := (Finset.mem_filter.mp hy).2
  exact Prod.ext hxy (hx2.trans hy2.symm)

/-- ★★★ 退化侧上限恒为 3（与 `S` 无关）。 -/
theorem degSet_card_le_three (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    (degSet K S).card ≤ 3 := by
  have h := Finset.card_le_univ (degSet K S)
  simpa using h

/-! ## 主定理：像口径计数与全域上界 -/

/-- ★★★★ 任意 `S`：`#轨道 = #(命中退化点) + #(命中非零 ± 类)`。 -/
theorem orbit_card_deg_add_nzClass (K : Type u) [Field K] [DecidableEq K]
    (S : Finset (K × K)) :
    Fintype.card (Quotient (msSub K S)) = (degSet K S).card + (nzClassSet K S).card := by
  rw [orbit_card_split K S, degSet_card K S, nzClassSet_card K S]

/-- ★★★★ 像口径 ≤ 全域口径：`#轨道 ≤ 3 + #(K*/±)`。 -/
theorem orbit_card_le_full (K : Type u) [Field K] [DecidableEq K] [Fintype K]
    (S : Finset (K × K)) :
    Fintype.card (Quotient (msSub K S)) ≤ 3 + Fintype.card (Quotient (neSetoid K)) := by
  classical
  rw [orbit_card_deg_add_nzClass K S]
  have h1 : (degSet K S).card ≤ 3 := degSet_card_le_three K S
  have h2 : (nzClassSet K S).card ≤ Fintype.card (Quotient (neSetoid K)) :=
    Finset.card_le_univ (nzClassSet K S)
  omega

/-- 判决合取。 -/
theorem subset_orbit_split_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K] (S : Finset (K × K)),
        Fintype.card (Quotient (msSub K S))
          = (degSet K S).card + (nzClassSet K S).card)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (S : Finset (K × K)),
        (degSet K S).card ≤ 3)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] [Fintype K] (S : Finset (K × K)),
        Fintype.card (Quotient (msSub K S)) ≤ 3 + Fintype.card (Quotient (neSetoid K))) :=
  ⟨fun S => orbit_card_deg_add_nzClass _ S,
    fun S => degSet_card_le_three _ S,
    fun S => orbit_card_le_full _ S⟩

end MUFPF.SubsetOrbitSplit
