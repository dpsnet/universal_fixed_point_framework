/-
  §132 轨道 = 标签：不需要饱和条件（第 183 批）

## 问题

§131 把「3 + 非零伪模类数」做成了标签集的基数定理，但同节判决 3 与遗留 2 都留了一句：
「`#轨道 ≥ #标签`，等号需要饱和条件」。这句话把 §128 的「轨道数 = 3 + 非零伪模类数」
降级成「标签数 = 3 + 非零伪模类数」加六组数值证据。

本批要回答的是：那个「饱和条件」真的存在吗？

## 做法

不需要。§130 已经证明 `moveK_iff_gtag`：`moveK` 与 `gtag` 相等**互为充要**（全域、任意域）。
而轨道不过是 `moveK` 作为等价关系的类。故在任意子集 `S` 上，「`S` 内的轨道」就是
「`S` 与全域轨道之交」，其条数必然等于 `gtag` 在 `S` 上取值的个数——两者是同一划分的两种写法，
没有任何额外条件。

具体做法：把 `S` 看作类型 `↥S`，在其上取 `moveK` 的拉回等价关系 `msSub K S`，
再用 §119 的 `quotient_card_eq_image`（商基数 = 像基数，条件是 `hres` + `hinj`）：
`hres`／`hinj` 正好是 `moveK_iff_gtag` 的两个方向。得到

    #(Quotient (msSub K S)) = #(S.image (gtag K))

对 `S = V × V` 再用 §131 的 `tagSet_card_three`：

    #轨道 = 3 + #(bcClassSet V \ {sqClass 0})

## 结果

1. `msSub K S`：`↥S` 上的轨道等价关系。
2. ★★★★ `orbit_card_eq_tag_card`：任意 `S : Finset (K × K)`，`#轨道 = #标签`（无任何饱和条件）。
3. ★★★ `orbitRangeEquiv`：显式等价 `Quotient (msSub K S) ≃ gtag 在 S 上的值域`（调用 §118 `quotRangeEquiv`）。
4. ★★★★ `grid_orbit_card_three`：`S = V × V`、`0 ∈ V`、`V` 含非零元时，`#轨道 = 3 + 非零伪模类数`。
5. `orbit_tag_verdict`：判决合取。

## 判决

1. **「饱和条件」不存在**：§131.4-3 与 §131.7-2 的判断有误，本批订正。`moveK` 是全域等价关系
   且 `gtag` 是其完全不变量，故轨道划分与标签划分是**同一个划分**；「轨道更细」只可能发生在
   有人把见证限制在网格内（即错误地要求 `z ∈ V`）的时候——Lean 里的 `moveK` 从不要求这一点。
2. **§128 判决完全闭合**：`轨道数 = 3 + 非零伪模类数` 现在是两条定理的复合
   （`orbit_card_eq_tag_card` ∘ `tagSet_card_three`），逐点表退为特例。
3. **网格只是 `S` 的特例**：一般 `S ⊆ K × K` 的计数等于 `gtag` 在 `S` 上的像基数——
   这条与 `V` 是否为笛卡尔积、是否含原点全部无关；「3」只在 `V × V`（含原点与非零元）里出现。

## 诚实边界

1. `orbitRangeEquiv` 给的是「商 ≃ 值域子类型」的显式同构；「商 ≃ 像（`Finset` 口径）」那一半由基数定理 `orbit_card_eq_tag_card` 承担。
2. `[DecidableEq K]`／经典 `DecidableEq (Quotient …)` 仍是技术前提。
3. 轨道作为群作用的轨道（`MulAction`／稳定子）仍未做。
-/

import MUFPFormalization.GridTagCount
import MUFPFormalization.FiniteOrbitCount
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.GridOrbitCount

open MUFPF.FieldOrbitComplete
open MUFPF.ZeroClassFieldGeneric
open MUFPF.GridTagCount
open MUFPF.FiniteOrbitCount
open MUFPF.CompleteInvariantUniqueness (quotRangeEquiv)

universe u

variable {K : Type*} [Field K] [DecidableEq K]

/-- `S` 上的轨道等价关系（`moveK` 在子类型上的拉回）。 -/
def msSub (K : Type*) [Field K] [DecidableEq K] (S : Finset (K × K)) : Setoid ↥S where
  r p q := moveK p.1.1 p.1.2 q.1.1 q.1.2
  iseqv := ⟨fun p => moveK_refl p.1.1 p.1.2,
    fun {p q} h => moveK_symm h,
    fun {p q r} h1 h2 => moveK_trans h1 h2⟩

/-- 标签像与子类型上的像一致。 -/
theorem univ_image_gtag_eq (K : Type*) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    (Finset.univ.image (fun a : ↥S => gtag K a.1)) = S.image (gtag K) := by
  classical
  ext g
  simp only [Finset.mem_image, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨a, rfl⟩
    exact ⟨a.1, a.2, rfl⟩
  · rintro ⟨p, hp, rfl⟩
    exact ⟨⟨p, hp⟩, rfl⟩

/-- ★★★★ 任意子集上：轨道数 = 标签数（不需要饱和条件）。 -/
theorem orbit_card_eq_tag_card (K : Type*) [Field K] [DecidableEq K] (S : Finset (K × K)) :
    Fintype.card (Quotient (msSub K S)) = (S.image (gtag K)).card := by
  classical
  have hres : ∀ a b : ↥S, (msSub K S).r a b → gtag K a.1 = gtag K b.1 :=
    fun a b h => (moveK_iff_gtag K a.1.1 a.1.2 b.1.1 b.1.2).mp h
  have hinj : ∀ a b : ↥S, gtag K a.1 = gtag K b.1 → (msSub K S).r a b :=
    fun a b h => (moveK_iff_gtag K a.1.1 a.1.2 b.1.1 b.1.2).mpr h
  rw [quotient_card_eq_image (msSub K S) (fun a : ↥S => gtag K a.1) hres hinj,
    univ_image_gtag_eq K S]

/-- ★★★ 显式等价（不只基数）：`S` 内的轨道 ≃ `gtag` 在 `S` 上的值域。 -/
noncomputable def orbitRangeEquiv (K : Type*) [Field K] [DecidableEq K]
    (S : Finset (K × K)) :
    Quotient (msSub K S) ≃
      {y : Fin 3 × Quotient (sqSetoid K) // ∃ a : ↥S, gtag K a.1 = y} :=
  quotRangeEquiv (msSub K S) (fun a : ↥S => gtag K a.1)
    (fun a b h => (moveK_iff_gtag K a.1.1 a.1.2 b.1.1 b.1.2).mp h)
    (fun a b h => (moveK_iff_gtag K a.1.1 a.1.2 b.1.1 b.1.2).mpr h)

/-- ★★★★ `V × V` 网格：轨道数 = `3 + 非零伪模类数`。 -/
theorem grid_orbit_card_three (K : Type*) [Field K] [DecidableEq K] (V : Finset K)
    (h0 : 0 ∈ V) (hne : ∃ x ∈ V, x ≠ 0) :
    Fintype.card (Quotient (msSub K (V.product V)))
      = 3 + (bcClassSet K V \ {sq0 K}).card := by
  classical
  rw [orbit_card_eq_tag_card K (V.product V)]
  exact tagSet_card_three K V h0 hne

/-- 判决合取。 -/
theorem orbit_tag_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K] (S : Finset (K × K)),
        Fintype.card (Quotient (msSub K S)) = (S.image (gtag K)).card)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (V : Finset K), 0 ∈ V →
        (∃ x ∈ V, x ≠ 0) →
        Fintype.card (Quotient (msSub K (V.product V)))
          = 3 + (bcClassSet K V \ {sq0 K}).card) :=
  ⟨fun S => orbit_card_eq_tag_card _ S,
    fun V h0 hne => grid_orbit_card_three _ V h0 hne⟩

end MUFPF.GridOrbitCount
