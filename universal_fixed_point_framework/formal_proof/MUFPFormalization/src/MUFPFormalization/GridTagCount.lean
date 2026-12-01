/-
  §131 网格标签计数：把「3 + 非零伪模类数」做成定理（第 182 批）

## 问题

§128 的判决是「轨道数 = 3 + 非零伪模类数」，但它当时的形式是**逐点表**：
`Grid25Count` 把 25 点、9 点的标签集显式列出来再 `decide` 计数。§128.7-1／-2 因此登记两条开口：
「右项未参数化」与「`Fin n × Fin n` 参数化未做」。§130 给出全域完全不变量 `gtag` 之后，
这条判决才第一次有了可证的形状：标签集是 `gtag` 在网格上的像，而 `gtag` 的第一坐标只管零区、
第二坐标只管 `bc` 的 `±` 类——两者分工，故像的基数必然是「零区的固定几项 + 非零区的类数」。

## 做法

对有限值集 `V ⊆ K`，只看网格 `V × V`：

    tagSet V = (V × V).image (gtag K)
    bcClassSet V = { b · c : b ∈ V, b ≠ 0, c ∈ V } 的 `±` 类

主定理 `tagSet_card`：`0 ∈ V` 且 `V` 含非零元时，

    #(tagSet V) = 2 + #(bcClassSet V)

再补一条：`bcClassSet V` 必含 `sqClass 0`（取 `b ≠ 0, c = 0`），故

    #(tagSet V) = 3 + #(bcClassSet V \ {sqClass 0})

后者正是 §128 判决的「3 + 非零伪模类数」，右项从逐点表变成集合基数。

## 结果

1. `sq0`／`tag0`／`tag2`：零区的两个标签（原点、`c` 轴）。
2. `sqClass_zero_eq_iff`：`sqClass x = sqClass 0 ⟺ x = 0`（`bc` 的 `±` 类退化为零 ⟺ `bc = 0`）。
3. `gtag_zero_zero`／`gtag_zero_of_ne`／`gtag_of_ne_fst`：三种位置的标签形状。
4. ★★★ `tagSet_eq`：`tagSet V = {tag0} ∪ {tag2} ∪ (bcClassSet V 的单坐标提升)`。
5. ★★★★ `tagSet_card`：`#tagSet = 2 + #bcClassSet`。
6. ★★★★ `tagSet_card_three`：`#tagSet = 3 + #(bcClassSet \ {sqClass 0})`。
7. `grid_tag_count_verdict`：判决合取。

## 判决

1. **「3」现在是加法的左项，不是观察值**：`tagSet_card` 与 `tagSet_card_three` 对任意
   `V`（只要 `0 ∈ V` 且 `V` 含非零元）成立。§128 的 25 点表（实 6、复 5）、§123／§124 的 9 点表
   （实 4、复 5）都是它的代入实例。
2. **`btag` 的两个坐标各自负责一类信息**：第一坐标（`ztag`）只贡献常数项 2（原点 + `c` 轴），
   第二坐标（`bc` 的 `±` 类）贡献全部变动项。故网格变大时涨的全在右项——这解释了
   §128.4-2「实侧 4 → 6、复侧 9 → 25 点仍是 5」：复侧 25 点的值集 `{0, ±1, ±I}` 的乘积类数
   与 9 点值集相同。
3. **计数定理与轨道数之间还有一道坎**：`gtag` 是全域完全不变量，故网格上的轨道**只会更细**，
   `#轨道 ≥ #标签`。等号成立需要「同标签的网格点可用网格内见证连起来」这一饱和条件；
   本批不给该条件（属下一批），只把标签侧算准。数值探针（`s139_num.py`）在
   `V = {−1,0,1}`（4 轨）、`{−2,…,2}`（6 轨）、7 值网格（8 轨）、9 值网格（10 轨）上均与
   `3 + 非零类数` 相等，与其标签数相等，支持「这些网格饱和」。

## 诚实边界

1. 只处理 `V × V` 型网格；一般 `S ⊆ K × K` 的计数未做。
2. 不给饱和条件，故「轨道数 = 标签数」仍只是数值事实，不是定理。
3. `[DecidableEq K]` 与 `Quotient` 上的经典 `DecidableEq` 仍是技术前提。
-/

import MUFPFormalization.FieldOrbitComplete
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.GridTagCount

open MUFPF.FieldOrbitComplete
open MUFPF.ZeroClassFieldGeneric

universe u

variable {K : Type*} [Field K] [DecidableEq K]

/-- `Quotient (sqSetoid K)` 上的可判定相等（经典）。 -/
noncomputable instance instDecEqSqQuotient (K : Type*) [Field K] : DecidableEq (Quotient (sqSetoid K)) :=
  Classical.decEq _

/-- 零的 `±` 类：零区的标签第二坐标。 -/
def sq0 (K : Type*) [Field K] : Quotient (sqSetoid K) := sqClass K 0

/-- 原点标签 `(0, [0])`。 -/
def tag0 (K : Type*) [Field K] : Fin 3 × Quotient (sqSetoid K) := ((0 : Fin 3), sq0 K)

/-- `c` 轴标签 `(2, [0])`。 -/
def tag2 (K : Type*) [Field K] : Fin 3 × Quotient (sqSetoid K) := ((2 : Fin 3), sq0 K)

/-- 网格上的标签集：`gtag` 在 `V × V` 上的像。 -/
noncomputable def tagSet (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    Finset (Fin 3 × Quotient (sqSetoid K)) :=
  (V.product V).image (gtag K)

/-- `b ≠ 0` 的 `bc` 值的 `±` 类集合。 -/
noncomputable def bcClassSet (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    Finset (Quotient (sqSetoid K)) :=
  ((V.filter (fun x => x ≠ 0)).product V).image (fun p => sqClass K (p.1 * p.2))

/-- `bcClassSet` 的单坐标提升：把类放回 `ztag = 1` 的槽位。 -/
noncomputable def bcTagSet (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    Finset (Fin 3 × Quotient (sqSetoid K)) :=
  (bcClassSet K V).image (fun q => ((1 : Fin 3), q))

/-! ## 基本引理 -/

/-- `bc` 的 `±` 类为零 ⟺ `bc = 0`。 -/
theorem sqClass_zero_eq_iff (x : K) : sqClass K x = sq0 K ↔ x = 0 := by
  rw [sq0, sqClass_eq_iff]
  constructor
  · rintro (h | h)
    · exact h
    · rw [h]; simp
  · intro h
    exact Or.inl h

/-- 原点标签。 -/
theorem gtag_zero_zero (K : Type*) [Field K] [DecidableEq K] :
    gtag K ((0 : K), (0 : K)) = tag0 K := by
  refine Prod.ext (Fin.ext ?_) ?_
  · simp [gtag, ztag, tag0]
  · simp [gtag, tag0, sq0]

/-- `c` 轴标签（`c ≠ 0`）。 -/
theorem gtag_zero_of_ne (K : Type*) [Field K] [DecidableEq K] {c : K} (hc : c ≠ 0) :
    gtag K ((0 : K), c) = tag2 K := by
  refine Prod.ext (Fin.ext ?_) ?_
  · simp [gtag, ztag, hc, tag2]
  · simp [gtag, tag2, sq0, zero_mul]

/-- 非零 `b` 的标签：`ztag = 1`、第二坐标为 `bc` 的类。 -/
theorem gtag_of_ne_fst (K : Type*) [Field K] [DecidableEq K] {b c : K} (hb : b ≠ 0) :
    gtag K (b, c) = ((1 : Fin 3), sqClass K (b * c)) := by
  refine Prod.ext (Fin.ext ?_) rfl
  simp [gtag, ztag, hb]

/-! ## 标签集的分解 -/

/-- ★★★ 标签集分解：原点、`c` 轴、非零区三块互不相交。 -/
theorem tagSet_eq (K : Type*) [Field K] [DecidableEq K] (V : Finset K)
    (h0 : 0 ∈ V) (hne : ∃ x ∈ V, x ≠ 0) :
    tagSet K V = insert (tag0 K) (insert (tag2 K) (bcTagSet K V)) := by
  classical
  ext g
  constructor
  · intro hg
    obtain ⟨p, hp, hgp⟩ := Finset.mem_image.mp hg
    obtain ⟨b, c⟩ := p
    obtain ⟨hb, hc⟩ := Finset.mem_product.mp hp
    rw [← hgp]
    by_cases hb0 : b = 0
    · rw [hb0]
      by_cases hc0 : c = 0
      · rw [hc0, gtag_zero_zero]
        exact Finset.mem_insert_self _ _
      · rw [gtag_zero_of_ne K hc0]
        exact Finset.mem_insert_of_mem (Finset.mem_insert_self _ _)
    · rw [gtag_of_ne_fst K hb0]
      refine Finset.mem_insert_of_mem (Finset.mem_insert_of_mem ?_)
      refine Finset.mem_image.mpr ⟨sqClass K (b * c), ?_, rfl⟩
      exact Finset.mem_image.mpr
        ⟨(b, c), Finset.mem_product.mpr ⟨Finset.mem_filter.mpr ⟨hb, hb0⟩, hc⟩, rfl⟩
  · intro hg
    rcases Finset.mem_insert.mp hg with rfl | hg
    · exact Finset.mem_image.mpr ⟨(0, 0), Finset.mem_product.mpr ⟨h0, h0⟩, gtag_zero_zero K⟩
    · rcases Finset.mem_insert.mp hg with rfl | hg
      · obtain ⟨x, hx, hx0⟩ := hne
        exact Finset.mem_image.mpr ⟨(0, x), Finset.mem_product.mpr ⟨h0, hx⟩,
          gtag_zero_of_ne K hx0⟩
      · obtain ⟨q, hq, rfl⟩ := Finset.mem_image.mp hg
        obtain ⟨p, hp, rfl⟩ := Finset.mem_image.mp hq
        obtain ⟨hb, hc⟩ := Finset.mem_product.mp hp
        obtain ⟨hbV, hb0⟩ := Finset.mem_filter.mp hb
        exact Finset.mem_image.mpr ⟨p, Finset.mem_product.mpr ⟨hbV, hc⟩, gtag_of_ne_fst K hb0⟩

/-- `tag0` 不在 `bcTagSet` 里（第一坐标不同）。 -/
theorem tag0_notMem_bcTagSet (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    tag0 K ∉ bcTagSet K V := by
  classical
  intro h
  obtain ⟨q, _, hq⟩ := Finset.mem_image.mp h
  have := congrArg Prod.fst hq
  simp [tag0] at this

/-- `tag2` 不在 `bcTagSet` 里。 -/
theorem tag2_notMem_bcTagSet (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    tag2 K ∉ bcTagSet K V := by
  classical
  intro h
  obtain ⟨q, _, hq⟩ := Finset.mem_image.mp h
  have := congrArg Prod.fst hq
  simp [tag2] at this

/-- `tag0` 不在 `insert tag2 (bcTagSet)` 里。 -/
theorem tag0_notMem_insert (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    tag0 K ∉ insert (tag2 K) (bcTagSet K V) := by
  classical
  intro h
  rcases Finset.mem_insert.mp h with h' | h'
  · have := congrArg Prod.fst h'
    simp [tag0, tag2] at this
  · exact tag0_notMem_bcTagSet K V h'

/-! ## 计数 -/

/-- `bcTagSet` 是 `bcClassSet` 沿单坐标提升的像。 -/
theorem bcTagSet_eq (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    bcTagSet K V = (bcClassSet K V).image (fun q => ((1 : Fin 3), q)) := by
  classical
  simp only [bcTagSet, bcClassSet, Finset.image_image]

/-- `bcTagSet` 与 `bcClassSet` 等基数。 -/
theorem bcTagSet_card (K : Type*) [Field K] [DecidableEq K] (V : Finset K) :
    (bcTagSet K V).card = (bcClassSet K V).card := by
  classical
  rw [bcTagSet_eq]
  refine Finset.card_image_of_injective _ ?_
  intro a b hab
  simpa using congrArg Prod.snd hab

/-- ★★★★ 网格标签计数：`#tagSet = 2 + #bcClassSet`。 -/
theorem tagSet_card (K : Type*) [Field K] [DecidableEq K] (V : Finset K)
    (h0 : 0 ∈ V) (hne : ∃ x ∈ V, x ≠ 0) :
    (tagSet K V).card = 2 + (bcClassSet K V).card := by
  classical
  rw [tagSet_eq K V h0 hne]
  rw [Finset.card_insert_of_notMem (tag0_notMem_insert K V)]
  rw [Finset.card_insert_of_notMem (tag2_notMem_bcTagSet K V)]
  rw [bcTagSet_card]
  omega

/-- `sqClass 0` 属于 `bcClassSet`（取 `b ≠ 0, c = 0`）。 -/
theorem sq0_mem_bcClassSet (K : Type*) [Field K] [DecidableEq K] (V : Finset K)
    (h0 : 0 ∈ V) (hne : ∃ x ∈ V, x ≠ 0) : sq0 K ∈ bcClassSet K V := by
  classical
  obtain ⟨x, hx, hx0⟩ := hne
  refine Finset.mem_image.mpr ⟨(x, 0), ?_, ?_⟩
  · exact Finset.mem_product.mpr ⟨Finset.mem_filter.mpr ⟨hx, hx0⟩, h0⟩
  · simp [sq0, sqClass]

/-- ★★★★ `#tagSet = 3 + 非零伪模类数`（§128 判决的定形）。 -/
theorem tagSet_card_three (K : Type*) [Field K] [DecidableEq K] (V : Finset K)
    (h0 : 0 ∈ V) (hne : ∃ x ∈ V, x ≠ 0) :
    (tagSet K V).card = 3 + (bcClassSet K V \ {sq0 K}).card := by
  classical
  have hmem : sq0 K ∈ bcClassSet K V := sq0_mem_bcClassSet K V h0 hne
  have hsplit : (bcClassSet K V \ {sq0 K}).card + 1 = (bcClassSet K V).card := by
    rw [Finset.sdiff_singleton_eq_erase]
    exact Finset.card_erase_add_one hmem
  rw [tagSet_card K V h0 hne, ← hsplit]
  omega

/-! ## 判决 -/

/-- 判决合取。 -/
theorem grid_tag_count_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K] (V : Finset K), 0 ∈ V →
        (∃ x ∈ V, x ≠ 0) → (tagSet K V).card = 2 + (bcClassSet K V).card)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (V : Finset K), 0 ∈ V →
        (∃ x ∈ V, x ≠ 0) → (tagSet K V).card = 3 + (bcClassSet K V \ {sq0 K}).card)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (x : K),
        sqClass K x = sq0 K ↔ x = 0) :=
  ⟨fun V h0 hne => tagSet_card _ V h0 hne,
    fun V h0 hne => tagSet_card_three _ V h0 hne,
    fun x => sqClass_zero_eq_iff x⟩

end MUFPF.GridTagCount
