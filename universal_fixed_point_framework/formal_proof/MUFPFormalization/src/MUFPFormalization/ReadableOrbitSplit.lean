/-
  §137 类型级可读分解：轨道空间 ≃ 命中退化点 ⊔ 命中非零 ± 类（第 188 批）

## 问题

§135 的 `orbitSplit` 把轨道空间劈成 `↥(degPart) ⊕ ↥(nzPart)`——两片仍是**标签**（`gtag` 的值），
不是可读对象；§136 又把「两片何时取满」做成充要式。合起来缺的是一步：

    能不能把两片直接换成「`Fin 3` 的子集」与「`±` 类的子集」本身？

这一步不是装饰。`↥(degPart)` 与 `↥(nzPart)` 的元素是 `(Fin 3 × sqSetoid 的商)` 的二元组，
携带 `gtag` 的第二坐标；而「命中的退化点 ⊆ Fin 3」「命中的 `±` 类」才是外行可读的量。
若不做这一步，「轨道空间 = 3 + k」这句话里的两个加数就一直停在标签口径，
无法与 §128／§136 的计数对象直接对齐。

## 做法

三块，都靠「单射 + `Classical.choose` 取原像」把 `Finset` 像的两个子类型连起来。

1. **退化片**：`degSet = (degPart).image Prod.fst`（§135 定义），
   故 `degPre y := ⟨choose (y ∈ image fst), choose_spec.1⟩` 给原像，
   `degPartEquiv : ↥(degPart) ≃ ↥(degSet)`；单射性靠「退化点第二坐标恒 `sq0`」消掉第二坐标。
2. **非零片**：先定义可读标签 `nzOfPart t := nzToNe ⟨t.1.2, ·⟩`（`t : ↥(nzPart)`），
   于是 `nzClassSet = (nzPart.attach).image nzOfPart` 是 `rfl` 级的同一式；
   `nzOfPart` 的单射性就是 §135 的 `nzLabel_injective`（非零标签第一坐标恒 `1`，故只比第二坐标）。
   `nzPre` 取原像，`nzPartEquiv : ↥(nzPart) ≃ ↥(nzClassSet)`。
3. **主定理**：`orbitReadableSplit := orbitSplit.trans (sumCongr degPartEquiv nzPartEquiv)`：

       Quotient (msSub K S) ≃ ↥(degSet K S) ⊕ ↥(nzClassSet K S)

## 结果

1. ★★★★ `orbitReadableSplit`：轨道空间 ≃ 命中退化点 ⊔ 命中非零 `±` 类（类型级，任意 `S`）。
2. ★★★ `orbit_card_readable`：`#轨道 = #(degSet) + #(nzClassSet)`（作为推论重新得到 §135 的基数式，
   但两侧已是可读对象）。
3. `readable_split_verdict`：判决合取。

## 判决

1. **「3 + k」两端的口径至此统一**：左端 `Quotient (msSub K S)`（轨道），
   右端 `↥(degSet) ⊕ ↥(nzClassSet)`（命中退化点 ⊔ 命中 `±` 类），中间不再经过 `gtag`。
   §133 的「直和」与 §136 的「取满」现在共用同一对可读对象：取满就是右端两块分别等于
   `Fin 3` 与 `Quotient (neSetoid K)` 的全集。
2. **两个加数的性质分居两侧**：退化侧只有三个可能取值（上限是常数 `3`），
   非零侧随 `S` 变且由 `±` 类完全决定——这正是 §128 里 `k` 非平凡的来源。
3. **`gtag` 的第二坐标在退化侧是冗余的**：`degPartEquiv` 之所以成立，全靠「退化片第二坐标恒 `sq0`」，
   即退化信息完全由第一坐标（`Fin 3`）承担；这解释了 §131 为什么能把三条退化标签写成 `tag0/tag1/tag2`。

## 诚实边界

1. 仍是类型级同构，**没有** `MulAction`／轨道-稳定子。
2. 两向映射经 `Classical.choose`，`noncomputable`，不可计算。
3. 全空间闭式 `#(Quotient (ms K)) = 3 + #(K*/±)` 本批**未做**（见 §136.7-2 的路线），
   留待下一批：它需要 `bcClassSet K univ = univ`（每个平方类由 `b · 1` 实现）作桥。
4. `[DecidableEq K]` 仍是前提。
-/

import MUFPFormalization.SubsetOrbitFull
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.ReadableOrbitSplit

open MUFPF.FieldOrbitComplete
open MUFPF.GridTagCount
open MUFPF.GridOrbitCount
open MUFPF.NonzeroParamSpace
open MUFPF.OrbitImageDecomposition
open MUFPF.SubsetOrbitSplit

universe u

/-! ## 退化片：`↥(degPart) ≃ ↥(degSet)` -/

/-- 退化片元素的第二坐标恒为 `sq0`。 -/
theorem degPart_snd (K : Type u) [Field K] [DecidableEq K] {S : Finset (K × K)}
    {t : Fin 3 × Quotient (sqSetoid K)} (ht : t ∈ degPart K S) : t.2 = sq0 K :=
  (Finset.mem_filter.mp ht).2

/-- 命中退化点的原像（`degSet = degPart.image Prod.fst`）。 -/
noncomputable def degPre (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K))
    (y : ↥(degSet K S)) : ↥(degPart K S) :=
  ⟨Classical.choose (Finset.mem_image.mp y.2),
    (Classical.choose_spec (Finset.mem_image.mp y.2)).1⟩

/-- 原像的第一坐标就是目标。 -/
theorem degPre_fst (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K))
    (y : ↥(degSet K S)) : (degPre K S y).1.1 = y.1 :=
  (Classical.choose_spec (Finset.mem_image.mp y.2)).2

/-- ★★★★ 退化片 ≃ 命中退化点。 -/
noncomputable def degPartEquiv (K : Type u) [Field K] [DecidableEq K]
    (S : Finset (K × K)) : ↥(degPart K S) ≃ ↥(degSet K S) where
  toFun t := ⟨t.1.1, Finset.mem_image.mpr ⟨t.1, t.2, rfl⟩⟩
  invFun := degPre K S
  left_inv t := by
    apply Subtype.ext
    apply Prod.ext
    · exact degPre_fst K S ⟨t.1.1, Finset.mem_image.mpr ⟨t.1, t.2, rfl⟩⟩
    · exact (degPart_snd K (degPre K S ⟨t.1.1, Finset.mem_image.mpr ⟨t.1, t.2, rfl⟩⟩).2).trans
        (degPart_snd K t.2).symm
  right_inv y := by
    apply Subtype.ext
    exact degPre_fst K S y

/-! ## 非零片：`↥(nzPart) ≃ ↥(nzClassSet)` -/

/-- 非零片的可读标签：`↥(nzPart) → K*/±`。 -/
noncomputable def nzOfPart (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K))
    (t : ↥(nzPart K S)) : Quotient (neSetoid K) :=
  nzToNe K ⟨t.1.2, (Finset.mem_filter.mp t.2).2⟩

/-- `nzOfPart` 在非零片上单射。 -/
theorem nzOfPart_injective (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Function.Injective (nzOfPart K S) :=
  fun x y h => nzLabel_injective K S x y h

/-- 命中 `±` 类的成员判定。 -/
theorem mem_nzClassSet_iff (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K))
    {q : Quotient (neSetoid K)} :
    q ∈ nzClassSet K S ↔ ∃ t : ↥(nzPart K S), nzOfPart K S t = q := by
  classical
  rw [nzClassSet, Finset.mem_image]
  constructor
  · rintro ⟨u, _, hu⟩
    exact ⟨u, hu⟩
  · rintro ⟨t, ht⟩
    exact ⟨t, Finset.mem_attach _ _, ht⟩

/-- 命中 `±` 类的原像。 -/
noncomputable def nzPre (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K))
    (q : ↥(nzClassSet K S)) : ↥(nzPart K S) :=
  Classical.choose ((mem_nzClassSet_iff K S).mp q.2)

/-- 原像的标签就是目标。 -/
theorem nzPre_spec (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K))
    (q : ↥(nzClassSet K S)) : nzOfPart K S (nzPre K S q) = q.1 :=
  Classical.choose_spec ((mem_nzClassSet_iff K S).mp q.2)

/-- ★★★★ 非零片 ≃ 命中非零 `±` 类。 -/
noncomputable def nzPartEquiv (K : Type u) [Field K] [DecidableEq K]
    (S : Finset (K × K)) : ↥(nzPart K S) ≃ ↥(nzClassSet K S) where
  toFun t := ⟨nzOfPart K S t, (mem_nzClassSet_iff K S).mpr ⟨t, rfl⟩⟩
  invFun := nzPre K S
  left_inv t :=
    nzOfPart_injective K S
      (nzPre_spec K S ⟨nzOfPart K S t, (mem_nzClassSet_iff K S).mpr ⟨t, rfl⟩⟩)
  right_inv q := by
    apply Subtype.ext
    exact nzPre_spec K S q

/-! ## 主定理：轨道空间 ≃ 可读两片 -/

/-- ★★★★ 轨道空间 ≃ 命中退化点 ⊔ 命中非零 `±` 类。 -/
noncomputable def orbitReadableSplit (K : Type u) [Field K] [DecidableEq K]
    (S : Finset (K × K)) :
    Quotient (msSub K S) ≃ ↥(degSet K S) ⊕ ↥(nzClassSet K S) :=
  (orbitSplit K S).trans (Equiv.sumCongr (degPartEquiv K S) (nzPartEquiv K S))

/-- ★★★ 基数版（两侧已是可读对象）。 -/
theorem orbit_card_readable (K : Type u) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Fintype.card (Quotient (msSub K S)) = (degSet K S).card + (nzClassSet K S).card := by
  classical
  rw [Fintype.card_congr (orbitReadableSplit K S), Fintype.card_sum,
    Fintype.card_coe, Fintype.card_coe]

/-- 判决合取。 -/
theorem readable_split_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K] (S : Finset (K × K)),
        Nonempty (Quotient (msSub K S) ≃ ↥(degSet K S) ⊕ ↥(nzClassSet K S)))
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (S : Finset (K × K)),
        Fintype.card (Quotient (msSub K S)) = (degSet K S).card + (nzClassSet K S).card) :=
  ⟨fun S => ⟨orbitReadableSplit _ S⟩, fun S => orbit_card_readable _ S⟩

end MUFPF.ReadableOrbitSplit
