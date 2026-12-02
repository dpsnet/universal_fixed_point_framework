/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §145 双非零轨道的规范形与 `c = 1` 截面

§144 给出 `{双非零轨道} ≃ K*/(±)`，但**轨道内**的几何只以存在性出现（§144.7 边界 3）。
本模块把它补成构造性内容：

- `norm p = (bc p, 1)`：每个双非零轨道都经过 `c = 1` 截面（★★★★ `moveNZ_norm`）；
- ★★★★ `second_one_form`：截面上落在轨道里的点只有 `(bc, 1)` 与 `(−bc, 1)` 两种；
- ★★★★ `sliceSet_eq_pair`：整个截面恰是这两点；
- ★★★★ `sliceSet_ncard_odd = 2`（`(−1:K) ≠ 1`）／`sliceSet_ncard_char_two = 1`；
- ★★★★ `moveNZ_iff_norm_eq_or_flip`：轨道等价 ⟺ 规范形相等 **或** 第一坐标取负。

## 判决

双非零轨道的「`±`」不是抽象账：它就是 `c = 1` 截面上的两个点。
奇特征时截面恒有 2 点（`norm` 与 `flipFirst ∘ norm`），特征 2 时两点重合为 1 点——
这正好解释了 §140 的轨道大小 `2|Kˣ| → |Kˣ|` 与稳定子 `1 → 2` 的翻转。

## 诚实边界

1. 截面选在 `c = 1` 是任意的（也可取 `b = 1`），本模块不证两种截面的对应。
2. `sliceSet` 只覆盖双非零片；轴点与零点的「截面」需要另立（它们各只有 1 条轨道）。
3. 基数用 `Set.ncard`（不做 `Fintype` 实例）；`ncard` 对无限集为 0 的约定在这里不触发，
   因为截面被 `nzPair` 限制。
-/

import MUFPFormalization.DoubleOrbitLabel
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.CanonicalSlice

universe u

open MUFPF.DoubleOrbitLabel MUFPF.NonzeroParamSpace MUFPF.FieldOrbitComplete
open MUFPF.ZeroClassFieldGeneric MUFPF.CharTwoCollapse

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## 规范形与第一坐标取负 -/

/-- 规范形：第一坐标取乘积标签，第二坐标取 `1`。 -/
def norm (K : Type u) [Field K] (p : nzPair K) : nzPair K :=
  ⟨(bc K p, 1), (bc K p).2, one_ne_zero⟩

theorem norm_fst (p : nzPair K) : (norm K p).1.1 = ((bc K p : {x : K // x ≠ 0}) : K) := rfl

theorem norm_snd (p : nzPair K) : (norm K p).1.2 = (1 : K) := rfl

/-- 规范形的标签就是原标签。 -/
theorem bc_norm (p : nzPair K) : bc K (norm K p) = bc K p :=
  Subtype.ext (by rw [bc_val, norm_fst, norm_snd, mul_one])

/-- 第一坐标取负（第二坐标不动）。 -/
def flipFirst (K : Type u) [Field K] (q : nzPair K) : nzPair K :=
  ⟨(-q.1.1, q.1.2), neg_ne_zero.mpr q.2.1, q.2.2⟩

theorem flipFirst_fst (q : nzPair K) : (flipFirst K q).1.1 = -q.1.1 := rfl

theorem flipFirst_snd (q : nzPair K) : (flipFirst K q).1.2 = q.1.2 := rfl

/-- 取负后标签变号。 -/
theorem bc_flipFirst_val (q : nzPair K) :
    ((bc K (flipFirst K q) : {x : K // x ≠ 0}) : K) = -((bc K q : {x : K // x ≠ 0}) : K) := by
  rw [bc_val, flipFirst_fst, flipFirst_snd, bc_val, neg_mul]

/-- `(−1:K) ≠ 1` 时非零元素不等于其相反数。 -/
theorem neg_ne_self (h : (-1 : K) ≠ 1) {x : K} (hx : x ≠ 0) : -x ≠ x := by
  intro h'
  have h0 : x + x = 0 := by
    nth_rewrite 2 [← h']
    exact add_neg_cancel x
  have h2 : (2 : K) * x = 0 := by
    rw [two_mul]
    exact h0
  rcases mul_eq_zero.mp h2 with h20 | hx0
  · exact h (neg_one_eq_one_iff_two_eq_zero.mpr h20)
  · exact hx hx0

/-- 特征 2 时元素等于其相反数。 -/
theorem eq_neg_self_char_two (h : (-1 : K) = 1) (x : K) : x = -x := by
  have h' : -x = (-1 : K) * x := (neg_one_mul x).symm
  rw [h, one_mul] at h'
  exact h'.symm

/-! ## 轨道命中截面 -/

/-- ★★★★ 每个双非零轨道都经过规范形。 -/
theorem moveNZ_norm (p : nzPair K) : moveNZ K p (norm K p) := by
  rw [moveNZ_iff_neRel_bc, bc_norm]
  exact neRel_refl K _

/-- ★★★★ 规范形取负后仍在同一轨道。 -/
theorem moveNZ_flipFirst_norm (p : nzPair K) : moveNZ K p (flipFirst K (norm K p)) := by
  rw [moveNZ_iff_neRel_bc]
  refine Or.inr ?_
  rw [bc_flipFirst_val, bc_norm, neg_neg]

/-! ## 截面上只有两个候选 -/

/-- ★★★★ 轨道里第二坐标为 `1` 的点，第一坐标必是 `bc` 或 `−bc`。 -/
theorem second_one_form (p q : nzPair K) (h : moveNZ K p q) (hq : q.1.2 = 1) :
    q.1.1 = ((bc K p : {x : K // x ≠ 0}) : K) ∨
      q.1.1 = -((bc K p : {x : K // x ≠ 0}) : K) := by
  rcases h with ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · left
    have hcz : p.1.2 = z := (div_eq_one_iff_eq hz).mp (hc.symm.trans hq)
    calc q.1.1 = z * p.1.1 := hb
      _ = p.1.2 * p.1.1 := by rw [hcz]
      _ = ((bc K p : {x : K // x ≠ 0}) : K) := by rw [bc_val p, mul_comm]
  · right
    have hcz : p.1.2 = z := (div_eq_one_iff_eq hz).mp (hc.symm.trans hq)
    calc q.1.1 = -(z * p.1.1) := hb
      _ = -(p.1.2 * p.1.1) := by rw [hcz]
      _ = -((bc K p : {x : K // x ≠ 0}) : K) := by rw [bc_val p, mul_comm]

/-- `c = 1` 截面。 -/
def sliceSet (K : Type u) [Field K] (p : nzPair K) : Set (nzPair K) :=
  {q | moveNZ K p q ∧ q.1.2 = 1}

theorem mem_sliceSet {p q : nzPair K} :
    q ∈ sliceSet K p ↔ moveNZ K p q ∧ q.1.2 = 1 := Iff.rfl

/-- ★★★★ 截面恰是 `norm p` 与 `flipFirst (norm p)` 两点（奇特征）。 -/
theorem sliceSet_eq_pair (p : nzPair K) (h : (-1 : K) ≠ 1) :
    sliceSet K p = {norm K p, flipFirst K (norm K p)} := by
  ext q
  constructor
  · intro hq
    obtain ⟨h1, h2⟩ := hq
    rcases second_one_form p q h1 h2 with hf | hf
    · left
      refine Subtype.ext (Prod.ext ?_ ?_)
      · show q.1.1 = ((bc K p : {x : K // x ≠ 0}) : K)
        exact hf
      · show q.1.2 = (1 : K)
        exact h2
    · right
      refine Subtype.ext (Prod.ext ?_ ?_)
      · show q.1.1 = -((bc K p : {x : K // x ≠ 0}) : K)
        exact hf
      · show q.1.2 = (1 : K)
        exact h2
  · intro hq
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hq
    rcases hq with rfl | rfl
    · exact ⟨moveNZ_norm p, norm_snd p⟩
    · exact ⟨moveNZ_flipFirst_norm p, flipFirst_snd (norm K p)⟩

/-- 奇特征下两点确实不同。 -/
theorem norm_ne_flip (p : nzPair K) (h : (-1 : K) ≠ 1) :
    norm K p ≠ flipFirst K (norm K p) := by
  intro h'
  have hh : ((bc K p : {x : K // x ≠ 0}) : K) =
      -((bc K p : {x : K // x ≠ 0}) : K) := by
    have hc := congrArg (fun q : nzPair K => q.1.1) h'
    simpa [norm_fst, flipFirst_fst] using hc
  exact neg_ne_self h (bc K p).2 hh.symm

/-- ★★★★ 奇特征：截面点数 = 2。 -/
theorem sliceSet_ncard_odd (p : nzPair K) (h : (-1 : K) ≠ 1) :
    (sliceSet K p).ncard = 2 := by
  rw [sliceSet_eq_pair p h, Set.ncard_pair (norm_ne_flip p h)]

/-- 特征 2 时两点重合。 -/
theorem norm_eq_flip_char_two (p : nzPair K) (h : (-1 : K) = 1) :
    norm K p = flipFirst K (norm K p) := by
  refine Subtype.ext (Prod.ext ?_ ?_)
  · show ((bc K p : {x : K // x ≠ 0}) : K) =
      -((bc K p : {x : K // x ≠ 0}) : K)
    exact eq_neg_self_char_two h _
  · show (1 : K) = 1
    rfl

/-- ★★★★ 特征 2：截面点数 = 1。 -/
theorem sliceSet_ncard_char_two (p : nzPair K) (h : (-1 : K) = 1) :
    (sliceSet K p).ncard = 1 := by
  have hp : sliceSet K p = {norm K p} := by
    ext q
    constructor
    · intro hq
      obtain ⟨h1, h2⟩ := hq
      rcases second_one_form p q h1 h2 with hf | hf
      · refine Subtype.ext (Prod.ext ?_ ?_)
        · show q.1.1 = ((bc K p : {x : K // x ≠ 0}) : K)
          exact hf
        · show q.1.2 = (1 : K)
          exact h2
      · refine Subtype.ext (Prod.ext ?_ ?_)
        · show q.1.1 = ((bc K p : {x : K // x ≠ 0}) : K)
          rw [← eq_neg_self_char_two h ((bc K p : {x : K // x ≠ 0}) : K)] at hf
          exact hf
        · show q.1.2 = (1 : K)
          exact h2
    · intro hq
      simp only [Set.mem_singleton_iff] at hq
      rcases hq with rfl
      exact ⟨moveNZ_norm p, norm_snd p⟩
  rw [hp, Set.ncard_singleton]

/-! ## 轨道等价 = 规范形相等或取负 -/

theorem norm_eq_norm_iff (p q : nzPair K) : norm K p = norm K q ↔ bc K p = bc K q := by
  constructor
  · intro h'
    have hb := congrArg (fun r : nzPair K => bc K r) h'
    rwa [bc_norm, bc_norm] at hb
  · intro h'
    refine Subtype.ext (Prod.ext ?_ ?_)
    · show ((bc K p : {x : K // x ≠ 0}) : K) = ((bc K q : {x : K // x ≠ 0}) : K)
      rw [h']
    · show (1 : K) = 1
      rfl

theorem norm_eq_flip_iff (p q : nzPair K) :
    norm K p = flipFirst K (norm K q) ↔
      ((bc K p : {x : K // x ≠ 0}) : K) = -((bc K q : {x : K // x ≠ 0}) : K) := by
  constructor
  · intro h'
    have hb := congrArg (fun r : nzPair K => r.1.1) h'
    simpa [norm_fst, flipFirst_fst] using hb
  · intro h'
    refine Subtype.ext (Prod.ext ?_ ?_)
    · show ((bc K p : {x : K // x ≠ 0}) : K) =
        -((bc K q : {x : K // x ≠ 0}) : K)
      exact h'
    · show (1 : K) = 1
      rfl

/-- ★★★★ 轨道等价 ⟺ 规范形相等或第一坐标取负。 -/
theorem moveNZ_iff_norm_eq_or_flip (p q : nzPair K) :
    moveNZ K p q ↔ (norm K p = norm K q ∨ norm K p = flipFirst K (norm K q)) := by
  rw [moveNZ_iff_neRel_bc]
  constructor
  · intro h
    rcases h with h | h
    · left
      exact (norm_eq_norm_iff p q).mpr (Subtype.ext h)
    · right
      exact (norm_eq_flip_iff p q).mpr h
  · intro h
    rcases h with h | h
    · refine Or.inl ?_
      exact congrArg (fun r : {x : K // x ≠ 0} => (r : K)) ((norm_eq_norm_iff p q).mp h)
    · refine Or.inr ?_
      exact (norm_eq_flip_iff p q).mp h

/-- 规范形幂等。 -/
theorem norm_idem (p : nzPair K) : norm K (norm K p) = norm K p :=
  (norm_eq_norm_iff _ _).mpr (bc_norm p)

/-- 规范化不改变轨道。 -/
theorem moveNZ_norm_norm_iff (p q : nzPair K) :
    moveNZ K (norm K p) (norm K q) ↔ moveNZ K p q := by
  rw [moveNZ_iff_neRel_bc, moveNZ_iff_neRel_bc, bc_norm, bc_norm]

/-- 判决：双非零轨道的 `±` 就是 `c = 1` 截面上的两个点。 -/
theorem canonical_slice_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), moveNZ K p (norm K p)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K), moveNZ K p q →
        q.1.2 = 1 → (q.1.1 = ((bc K p : {x : K // x ≠ 0}) : K) ∨
          q.1.1 = -((bc K p : {x : K // x ≠ 0}) : K))) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), (-1 : K) ≠ 1 →
        (sliceSet K p).ncard = 2) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), (-1 : K) = 1 →
        (sliceSet K p).ncard = 1) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K),
        moveNZ K p q ↔ (norm K p = norm K q ∨ norm K p = flipFirst K (norm K q))) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro K _ _ p
    exact moveNZ_norm p
  · intro K _ _ p q h hq
    exact second_one_form p q h hq
  · intro K _ _ p h
    exact sliceSet_ncard_odd p h
  · intro K _ _ p h
    exact sliceSet_ncard_char_two p h
  · intro K _ _ p q
    exact moveNZ_iff_norm_eq_or_flip p q

end MUFPF.CanonicalSlice
