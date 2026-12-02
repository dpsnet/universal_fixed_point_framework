/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §148 镜像截面 `b = 1`：两种规范形给出同一轨道账

§145.8 边界 1（§146.3 亦复述）留的是「截面选 `c = 1` 是任意的，也可取 `b = 1`，
本模块不证两种截面的对应」。本模块把**镜像选择**立成完整的平行结构：

- `swap p = (p.2, p.1)`：交换两坐标；`bc_swap`（标签不变）、`moveNZ_swap`（轨道关系不变）；
- `mirror p = (1, bc p)`：镜像规范形；★★★★ `moveNZ_mirror`；
- `sliceSnd K p = {q | moveNZ K p q ∧ q.1.1 = 1}`：镜像截面；
- ★★★★ `first_one_form`：轨道里落在镜像截面上的点，第二坐标必是 `±bc`；
- ★★★★ `sliceSnd_eq_pair`：截面恰是 `mirror p` 与「第二坐标取负」两点；
- ★★★★ `sliceSnd_ncard_odd = 2`／`sliceSnd_ncard_char_two = 1`；
- ★★★★ `slices_ncard_eq`：两截面点数恒等 —— **选 `c = 1` 还是 `b = 1` 不影响任何计数**；
- ★★★★ `sliceSnd_eq_image_sliceSet`：镜像截面就是「换位参数下的 `c = 1` 截面」的换位像；
- ★★★★ `moveNZ_iff_mirror_eq_or_flip`：轨道等价 ⟺ 镜像规范形相等或第二坐标取负。

## 判决

`c = 1` 与 `b = 1` 不是两个不同的理论选择：`swap` 把前者整体搬到后者（连参数一起换），
故两者的截面大小、`±` 二选一结构、`bc` 标签逐条相同。§145.8 边界 1 由「承认任意」升为
「任意性无后果」。

## 诚实边界

1. 仍不做 `Fintype` 实例化，基数走 `Set.ncard`（与 §145/§146 同口径）。
2. 两截面的同一性只给到「换位像」与「点数相等」，不给二者之间的 `nzPair K ≃ nzPair K` 显式同构
   （那正是 `swap` 本身，已作为 `def` 提供）。
3. 轴点与零点的「截面」（各 1 条轨道）仍不在此模块。
-/

import MUFPFormalization.CanonicalSlice
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.MirrorSlice

universe u

open MUFPF.DoubleOrbitLabel MUFPF.NonzeroParamSpace MUFPF.FieldOrbitComplete
open MUFPF.ZeroClassFieldGeneric MUFPF.CharTwoCollapse MUFPF.CanonicalSlice

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## 坐标交换 -/

/-- 交换两坐标。 -/
def swap (K : Type u) [Field K] (p : nzPair K) : nzPair K :=
  ⟨(p.1.2, p.1.1), p.2.2, p.2.1⟩

theorem swap_fst (p : nzPair K) : (swap K p).1.1 = p.1.2 := rfl

theorem swap_snd (p : nzPair K) : (swap K p).1.2 = p.1.1 := rfl

/-- 交换不改变乘积标签。 -/
theorem bc_swap (p : nzPair K) : bc K (swap K p) = bc K p :=
  Subtype.ext (by rw [bc_val, swap_fst, swap_snd, bc_val, mul_comm])

/-- 交换是对合。 -/
theorem swap_swap (p : nzPair K) : swap K (swap K p) = p := rfl

/-- ★★★★ 交换保持轨道关系。 -/
theorem moveNZ_swap (p q : nzPair K) :
    moveNZ K (swap K p) (swap K q) ↔ moveNZ K p q := by
  rw [moveNZ_iff_neRel_bc, moveNZ_iff_neRel_bc, bc_swap, bc_swap]

/-! ## 镜像规范形 -/

/-- 镜像规范形：第一坐标取 `1`，第二坐标取乘积标签。 -/
def mirror (K : Type u) [Field K] (p : nzPair K) : nzPair K :=
  ⟨(1, (bc K p : {x : K // x ≠ 0})), one_ne_zero, (bc K p).2⟩

theorem mirror_fst (p : nzPair K) : (mirror K p).1.1 = (1 : K) := rfl

theorem mirror_snd (p : nzPair K) : (mirror K p).1.2 = ((bc K p : {x : K // x ≠ 0}) : K) := rfl

/-- 镜像规范形的标签就是原标签。 -/
theorem bc_mirror (p : nzPair K) : bc K (mirror K p) = bc K p :=
  Subtype.ext (by rw [bc_val, mirror_fst, mirror_snd, one_mul])

/-- ★★★★ 每个双非零轨道都经过镜像规范形。 -/
theorem moveNZ_mirror (p : nzPair K) : moveNZ K p (mirror K p) := by
  rw [moveNZ_iff_neRel_bc, bc_mirror]
  exact neRel_refl K _

/-- 第二坐标取负（第一坐标不动）。 -/
def flipSecond (K : Type u) [Field K] (q : nzPair K) : nzPair K :=
  ⟨(q.1.1, -q.1.2), q.2.1, neg_ne_zero.mpr q.2.2⟩

theorem flipSecond_fst (q : nzPair K) : (flipSecond K q).1.1 = q.1.1 := rfl

theorem flipSecond_snd (q : nzPair K) : (flipSecond K q).1.2 = -q.1.2 := rfl

/-- 第二坐标取负后标签变号。 -/
theorem bc_flipSecond_val (q : nzPair K) :
    ((bc K (flipSecond K q) : {x : K // x ≠ 0}) : K) = -((bc K q : {x : K // x ≠ 0}) : K) := by
  rw [bc_val, flipSecond_fst, flipSecond_snd, bc_val, mul_neg]

/-- ★★★★ 镜像规范形取负后仍在同一轨道。 -/
theorem moveNZ_flipSecond_mirror (p : nzPair K) :
    moveNZ K p (flipSecond K (mirror K p)) := by
  rw [moveNZ_iff_neRel_bc]
  refine Or.inr ?_
  rw [bc_flipSecond_val, bc_mirror, neg_neg]

/-! ## 镜像截面上只有两个候选 -/

/-- ★★★★ 轨道里第一坐标为 `1` 的点，第二坐标必是 `bc` 或 `−bc`。 -/
theorem first_one_form (p q : nzPair K) (h : moveNZ K p q) (hq : q.1.1 = 1) :
    q.1.2 = ((bc K p : {x : K // x ≠ 0}) : K) ∨
      q.1.2 = -((bc K p : {x : K // x ≠ 0}) : K) := by
  rcases h with ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · left
    have hz1 : z * p.1.1 = 1 := by rw [← hb, hq]
    have hqz : q.1.2 * z = p.1.2 := by
      rw [hc]
      exact div_mul_cancel₀ p.1.2 hz
    calc q.1.2 = q.1.2 * 1 := (mul_one _).symm
      _ = q.1.2 * (z * p.1.1) := by rw [hz1]
      _ = (q.1.2 * z) * p.1.1 := by rw [mul_assoc]
      _ = p.1.2 * p.1.1 := by rw [hqz]
      _ = ((bc K p : {x : K // x ≠ 0}) : K) := by rw [bc_val, mul_comm]
  · right
    have hz1 : -(z * p.1.1) = 1 := by rw [← hb, hq]
    have hqz : q.1.2 * z = p.1.2 := by
      rw [hc]
      exact div_mul_cancel₀ p.1.2 hz
    calc q.1.2 = q.1.2 * 1 := (mul_one _).symm
      _ = q.1.2 * (-(z * p.1.1)) := by rw [hz1]
      _ = -(q.1.2 * (z * p.1.1)) := by rw [mul_neg]
      _ = -((q.1.2 * z) * p.1.1) := by rw [mul_assoc]
      _ = -(p.1.2 * p.1.1) := by rw [hqz]
      _ = -((bc K p : {x : K // x ≠ 0}) : K) := by rw [bc_val, mul_comm]

/-- `b = 1` 截面（镜像截面）。 -/
def sliceSnd (K : Type u) [Field K] (p : nzPair K) : Set (nzPair K) :=
  {q | moveNZ K p q ∧ q.1.1 = 1}

theorem mem_sliceSnd {p q : nzPair K} :
    q ∈ sliceSnd K p ↔ moveNZ K p q ∧ q.1.1 = 1 := Iff.rfl

/-- ★★★★ 镜像截面恰是 `mirror p` 与 `flipSecond (mirror p)` 两点（奇特征）。 -/
theorem sliceSnd_eq_pair (p : nzPair K) (h : (-1 : K) ≠ 1) :
    sliceSnd K p = {mirror K p, flipSecond K (mirror K p)} := by
  ext q
  constructor
  · intro hq
    obtain ⟨h1, h2⟩ := hq
    rcases first_one_form p q h1 h2 with hf | hf
    · left
      refine Subtype.ext (Prod.ext ?_ ?_)
      · show q.1.1 = (1 : K)
        exact h2
      · show q.1.2 = ((bc K p : {x : K // x ≠ 0}) : K)
        exact hf
    · right
      refine Subtype.ext (Prod.ext ?_ ?_)
      · show q.1.1 = (1 : K)
        exact h2
      · show q.1.2 = -((bc K p : {x : K // x ≠ 0}) : K)
        exact hf
  · intro hq
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hq
    rcases hq with rfl | rfl
    · exact ⟨moveNZ_mirror p, mirror_fst p⟩
    · exact ⟨moveNZ_flipSecond_mirror p, flipSecond_fst (mirror K p)⟩

/-- 奇特征下镜像两点确实不同。 -/
theorem mirror_ne_flip (p : nzPair K) (h : (-1 : K) ≠ 1) :
    mirror K p ≠ flipSecond K (mirror K p) := by
  intro h'
  have hh : ((bc K p : {x : K // x ≠ 0}) : K) =
      -((bc K p : {x : K // x ≠ 0}) : K) := by
    have hc := congrArg (fun q : nzPair K => q.1.2) h'
    simpa [mirror_snd, flipSecond_snd] using hc
  exact neg_ne_self h (bc K p).2 hh.symm

/-- ★★★★ 奇特征：镜像截面点数 = 2。 -/
theorem sliceSnd_ncard_odd (p : nzPair K) (h : (-1 : K) ≠ 1) :
    (sliceSnd K p).ncard = 2 := by
  rw [sliceSnd_eq_pair p h, Set.ncard_pair (mirror_ne_flip p h)]

/-- 特征 2 时镜像两点重合。 -/
theorem mirror_eq_flip_char_two (p : nzPair K) (h : (-1 : K) = 1) :
    mirror K p = flipSecond K (mirror K p) := by
  refine Subtype.ext (Prod.ext ?_ ?_)
  · show (1 : K) = 1
    rfl
  · show ((bc K p : {x : K // x ≠ 0}) : K) =
      -((bc K p : {x : K // x ≠ 0}) : K)
    exact eq_neg_self_char_two h _

/-- ★★★★ 特征 2：镜像截面点数 = 1。 -/
theorem sliceSnd_ncard_char_two (p : nzPair K) (h : (-1 : K) = 1) :
    (sliceSnd K p).ncard = 1 := by
  have hp : sliceSnd K p = {mirror K p} := by
    ext q
    constructor
    · intro hq
      obtain ⟨h1, h2⟩ := hq
      rcases first_one_form p q h1 h2 with hf | hf
      · refine Subtype.ext (Prod.ext ?_ ?_)
        · show q.1.1 = (1 : K)
          exact h2
        · show q.1.2 = ((bc K p : {x : K // x ≠ 0}) : K)
          exact hf
      · refine Subtype.ext (Prod.ext ?_ ?_)
        · show q.1.1 = (1 : K)
          exact h2
        · show q.1.2 = ((bc K p : {x : K // x ≠ 0}) : K)
          rw [← eq_neg_self_char_two h ((bc K p : {x : K // x ≠ 0}) : K)] at hf
          exact hf
    · intro hq
      simp only [Set.mem_singleton_iff] at hq
      rcases hq with rfl
      exact ⟨moveNZ_mirror p, mirror_fst p⟩
  rw [hp, Set.ncard_singleton]

/-! ## 两种截面给出同一账 -/

/-- ★★★★ 两种截面的点数恒等：`c = 1` 与 `b = 1` 的选择不改变计数。 -/
theorem slices_ncard_eq (p : nzPair K) :
    (sliceSet K p).ncard = (sliceSnd K p).ncard := by
  by_cases h : (-1 : K) = 1
  · rw [sliceSet_ncard_char_two p h, sliceSnd_ncard_char_two p h]
  · rw [sliceSet_ncard_odd p h, sliceSnd_ncard_odd p h]

/-- ★★★★ 镜像截面 = 换位参数下 `c = 1` 截面的换位像。 -/
theorem sliceSnd_eq_image_sliceSet (p : nzPair K) :
    sliceSnd K p = swap K '' sliceSet K (swap K p) := by
  ext q
  constructor
  · intro hq
    obtain ⟨h1, h2⟩ := hq
    refine ⟨swap K q, ⟨(moveNZ_swap p q).mpr h1, ?_⟩, swap_swap q⟩
    rw [swap_snd]
    exact h2
  · rintro ⟨r, hr, rfl⟩
    obtain ⟨h1, h2⟩ := hr
    have h1' : moveNZ K (swap K p) (swap K (swap K r)) := by
      simpa [swap_swap] using h1
    exact ⟨(moveNZ_swap (p := p) (q := swap K r)).mp h1', by rw [swap_fst]; exact h2⟩

/-! ## 镜像版的完全性 -/

theorem mirror_eq_mirror_iff (p q : nzPair K) :
    mirror K p = mirror K q ↔ bc K p = bc K q := by
  constructor
  · intro h'
    have hb := congrArg (fun r : nzPair K => bc K r) h'
    rwa [bc_mirror, bc_mirror] at hb
  · intro h'
    refine Subtype.ext (Prod.ext ?_ ?_)
    · show (1 : K) = 1
      rfl
    · show ((bc K p : {x : K // x ≠ 0}) : K) = ((bc K q : {x : K // x ≠ 0}) : K)
      rw [h']

theorem mirror_eq_flip_iff (p q : nzPair K) :
    mirror K p = flipSecond K (mirror K q) ↔
      ((bc K p : {x : K // x ≠ 0}) : K) = -((bc K q : {x : K // x ≠ 0}) : K) := by
  constructor
  · intro h'
    have hb := congrArg (fun r : nzPair K => r.1.2) h'
    simpa [mirror_snd, flipSecond_snd] using hb
  · intro h'
    refine Subtype.ext (Prod.ext ?_ ?_)
    · show (1 : K) = 1
      rfl
    · show ((bc K p : {x : K // x ≠ 0}) : K) =
        -((bc K q : {x : K // x ≠ 0}) : K)
      exact h'

/-- ★★★★ 轨道等价 ⟺ 镜像规范形相等或第二坐标取负。 -/
theorem moveNZ_iff_mirror_eq_or_flip (p q : nzPair K) :
    moveNZ K p q ↔ (mirror K p = mirror K q ∨ mirror K p = flipSecond K (mirror K q)) := by
  rw [moveNZ_iff_neRel_bc]
  constructor
  · intro h
    rcases h with h | h
    · left
      exact (mirror_eq_mirror_iff p q).mpr (Subtype.ext h)
    · right
      exact (mirror_eq_flip_iff p q).mpr h
  · intro h
    rcases h with h | h
    · refine Or.inl ?_
      exact congrArg (fun r : {x : K // x ≠ 0} => (r : K)) ((mirror_eq_mirror_iff p q).mp h)
    · refine Or.inr ?_
      exact (mirror_eq_flip_iff p q).mp h

/-- 判决：镜像截面与 `c = 1` 截面是同一构造的换位，两者点数与判据逐条相同。 -/
theorem mirror_slice_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), moveNZ K p (mirror K p)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K), moveNZ K p q →
        q.1.1 = 1 → (q.1.2 = ((bc K p : {x : K // x ≠ 0}) : K) ∨
          q.1.2 = -((bc K p : {x : K // x ≠ 0}) : K))) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), (-1 : K) ≠ 1 →
        (sliceSnd K p).ncard = 2) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), (-1 : K) = 1 →
        (sliceSnd K p).ncard = 1) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K),
        (sliceSet K p).ncard = (sliceSnd K p).ncard) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K),
        sliceSnd K p = swap K '' sliceSet K (swap K p)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K),
        moveNZ K p q ↔ (mirror K p = mirror K q ∨ mirror K p = flipSecond K (mirror K q))) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro K _ _ p
    exact moveNZ_mirror p
  · intro K _ _ p q h hq
    exact first_one_form p q h hq
  · intro K _ _ p h
    exact sliceSnd_ncard_odd p h
  · intro K _ _ p h
    exact sliceSnd_ncard_char_two p h
  · intro K _ _ p
    exact slices_ncard_eq p
  · intro K _ _ p
    exact sliceSnd_eq_image_sliceSet p
  · intro K _ _ p q
    exact moveNZ_iff_mirror_eq_or_flip p q

end MUFPF.MirrorSlice
