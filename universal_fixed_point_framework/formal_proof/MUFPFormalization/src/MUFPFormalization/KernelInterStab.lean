/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §153 作用核 = 所有稳定子之交；三条退化截面各 1 点

## 内容

1. `kernel`：`{g | ∀ p, g • p = p}` 装成 `Subgroup (Kˣ × ℤˣ)`（单位、复合、逆三条闭合）。
2. ★★★★ `kernel_le_stab`：核含于**每个**稳定子（无条件，不分支特征）。
3. ★★★★ `kernel_eq_iInter`：核作为集合等于全体稳定子之交 `⋂ p, stab p`。
4. ★★★★ `kernel_eq_bot_iff`：`kernel = ⊥ ⟺ (−1:K) ≠ 1`（核平凡 ⟺ 作用忠实）。
5. ★★★★ `kernel_set_char_two`：`(−1:K) = 1` 时核恰为 `{1, (1,−1)}`。
6. 三条退化截面：`singleton_slice_zero`、`singleton_slice_first`、`singleton_slice_second`，
   以及 `degenerate_slice_ncard`（三者基数各为 1）。
7. `kernel_verdict`、`slice_verdict`：判决合取。

## 判决

1. **核是稳定子族的交**：一个群元固定全部点 ⟺ 它落在每个点的稳定子里。于是「核平凡」与「作用忠实」
   是同一件事（`kernel_eq_bot_iff`），§152 的核分类成为这条交等式在特征 2 处的取值。
2. **三条退化截面各恰好 1 点**：零点轨道 = `{(0,0)}`；第一轴轨道与 `{q.1 = 1}` 的交 = `{(1,0)}`；
   第二轴轨道与 `{q.2 = 1}` 的交 = `{(0,1)}`。加上 §145／§148 的双非零截面（奇特征 2 点、特征 2 下 1 点），
   四类截面点数表完整：`1, 1, 1, 2`（奇特征）或 `1, 1, 1, 1`（特征 2）。
3. 因此「每轨恰有一个退化代表」是轨道与截面相交基数的定理，不是约定。

## 诚实边界

1. 核的基数（`Nat.card (kernel K)`）未成定理：`Subtype` 上的 `Fintype` 需要 `∀ p` 在有限型上的可判定性，
   本批改用 `kernel_set_char_two` 的集合等式替代。
2. `kernel_eq_iInter` 是集合层等式，未升为 `Subgroup` 层的 `iInf`。
3. 三条退化截面只证「轨 ∩ 截面 = 单点」，未把四类截面拼成一个 `Fintype` 分解；
   四类合计数仍走 §149 的 `orbitSpaceSplit` 与 §151 的像基数。
4. `kernel` 的 `Normal` 性未显式登记（交换群下自动成立）。
5. 两条判决分开：`kernel_verdict` 不需要 `[DecidableEq K]`；`slice_verdict` 需要（沿用 §147 的前提）。
-/

import MUFPFormalization.ActionKernel
import MUFPFormalization.ThreeAxisOrbits
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.KernelInterStab

universe u

open MUFPF.OrbitAction MUFPF.OrbitStabilizer MUFPF.ZeroClassFieldGeneric

variable {K : Type u} [Field K]

/-! ## 核作为子群 -/

/-- 作用核：固定全部点的群元。 -/
def kernel (K : Type u) [Field K] : Subgroup (Kˣ × ℤˣ) where
  carrier := {g | ∀ p : K × K, act g p = p}
  one_mem' := by
    intro p
    show (1 : Kˣ × ℤˣ) • p = p
    exact one_smul _ p
  mul_mem' := by
    intro a b ha hb p
    have hb' : b • p = p := hb p
    have ha' : a • p = p := ha p
    show (a * b) • p = p
    rw [mul_smul, hb', ha']
  inv_mem' := by
    intro a ha p
    have ha' : a • p = p := ha p
    show a⁻¹ • p = p
    have hw : a⁻¹ • p = a⁻¹ • (a • p) := by rw [ha']
    rw [hw, inv_smul_smul]

/-- ★★★★ 核的成员判别（定义展开）。 -/
theorem mem_kernel_iff (g : Kˣ × ℤˣ) :
    g ∈ kernel K ↔ ∀ p : K × K, act g p = p := Iff.rfl

/-- ★★★★ 核含于每个稳定子（无条件）。 -/
theorem kernel_le_stab (p : K × K) :
    kernel K ≤ MulAction.stabilizer (Kˣ × ℤˣ) p := by
  intro g hg
  exact MulAction.mem_stabilizer_iff.mpr (hg p)

/-- ★★★★ 核 = 全体稳定子之交（集合层）。 -/
theorem kernel_eq_iInter :
    (kernel K : Set (Kˣ × ℤˣ)) =
      ⋂ p : K × K, (MulAction.stabilizer (Kˣ × ℤˣ) p : Set (Kˣ × ℤˣ)) := by
  ext g
  show (∀ p : K × K, act g p = p) ↔ g ∈ ⋂ p : K × K,
    (MulAction.stabilizer (Kˣ × ℤˣ) p : Set (Kˣ × ℤˣ))
  rw [Set.mem_iInter]
  exact ⟨fun h p => MulAction.mem_stabilizer_iff.mpr (h p),
    fun h p => MulAction.mem_stabilizer_iff.mp (h p)⟩

/-- ★★★★ 核平凡 ⟺ 作用忠实（即 `(−1:K) ≠ 1`）。 -/
theorem kernel_eq_bot_iff : kernel K = ⊥ ↔ (-1 : K) ≠ 1 := by
  constructor
  · intro h
    by_contra hc
    have hf : ∀ g : Kˣ × ℤˣ, (∀ p : K × K, act g p = p) → g = 1 := by
      intro g hg
      have hmem : g ∈ kernel K := hg
      rw [h] at hmem
      exact Subgroup.mem_bot.mp hmem
    exact MUFPF.ActionKernel.not_faithful_of_char_two hc hf
  · intro hne
    refine le_antisymm ?_ bot_le
    intro g hg
    exact Subgroup.mem_bot.mpr (MUFPF.ActionKernel.faithful_of_ne_one hne g hg)

/-- ★★★★ 特征 2 下核恰为 `{1, (1,−1)}`。 -/
theorem kernel_set_char_two (h : (-1 : K) = 1) :
    (kernel K : Set (Kˣ × ℤˣ)) = {1, ((1 : Kˣ), (-1 : ℤˣ))} := by
  ext g
  show (∀ p : K × K, act g p = p) ↔
    g ∈ ({1, ((1 : Kˣ), (-1 : ℤˣ))} : Set (Kˣ × ℤˣ))
  rw [Set.mem_insert_iff, Set.mem_singleton_iff, MUFPF.ActionKernel.mem_kernel_iff]
  exact ⟨fun hk => hk.elim Or.inl (fun h' => Or.inr h'.1),
    fun hk => hk.elim Or.inl (fun h' => Or.inr ⟨h', h⟩)⟩

/-- 判决合取：核 = 交 ∧ 核 ⊆ 稳定子 ∧ 核平凡 ⟺ 忠实 ∧ 特征 2 核式。 -/
theorem kernel_verdict :
    ((kernel K : Set (Kˣ × ℤˣ)) =
        ⋂ p : K × K, (MulAction.stabilizer (Kˣ × ℤˣ) p : Set (Kˣ × ℤˣ))) ∧
      (∀ p : K × K, kernel K ≤ MulAction.stabilizer (Kˣ × ℤˣ) p) ∧
      (kernel K = ⊥ ↔ (-1 : K) ≠ 1) ∧
      ((-1 : K) = 1 → (kernel K : Set (Kˣ × ℤˣ)) = {1, ((1 : Kˣ), (-1 : ℤˣ))}) :=
  ⟨kernel_eq_iInter, kernel_le_stab, kernel_eq_bot_iff, kernel_set_char_two⟩

/-! ## 三条退化截面 -/

variable [DecidableEq K]

/-- ★★★★ 零点轨道恰为单点集。 -/
theorem singleton_slice_zero :
    {q : K × K | moveK (0 : K) 0 q.1 q.2} = {(0, 0)} := by
  ext q
  show moveK (0 : K) 0 q.1 q.2 ↔ q ∈ ({(0, 0)} : Set (K × K))
  rw [Set.mem_singleton_iff]
  exact MUFPF.ThreeAxisOrbits.moveK_zero_iff q

/-- ★★★★ 第一轴轨道与 `{q.1 = 1}` 的交恰为单点集。 -/
theorem singleton_slice_first :
    {q : K × K | moveK (1 : K) 0 q.1 q.2 ∧ q.1 = 1} = {(1, 0)} := by
  ext q
  constructor
  · rintro ⟨hm, h1⟩
    have h2 : q.2 = 0 := (moveK_snd_zero_iff hm).mp rfl
    exact Prod.ext h1 h2
  · intro hq
    rw [Set.mem_singleton_iff] at hq
    subst hq
    exact ⟨moveK_refl (1 : K) 0, rfl⟩

/-- ★★★★ 第二轴轨道与 `{q.2 = 1}` 的交恰为单点集。 -/
theorem singleton_slice_second :
    {q : K × K | moveK (0 : K) 1 q.1 q.2 ∧ q.2 = 1} = {(0, 1)} := by
  ext q
  constructor
  · rintro ⟨hm, h2⟩
    have h1 : q.1 = 0 := (moveK_fst_zero_iff hm).mp rfl
    exact Prod.ext h1 h2
  · intro hq
    rw [Set.mem_singleton_iff] at hq
    subst hq
    exact ⟨moveK_refl (0 : K) 1, rfl⟩

/-- ★★★★ 三条退化截面的基数均为 1。 -/
theorem degenerate_slice_ncard :
    ({q : K × K | moveK (0 : K) 0 q.1 q.2} : Set (K × K)).ncard = 1 ∧
      ({q : K × K | moveK (1 : K) 0 q.1 q.2 ∧ q.1 = 1} : Set (K × K)).ncard = 1 ∧
      ({q : K × K | moveK (0 : K) 1 q.1 q.2 ∧ q.2 = 1} : Set (K × K)).ncard = 1 := by
  refine ⟨?_, ?_, ?_⟩
  · rw [singleton_slice_zero]; exact Set.ncard_singleton _
  · rw [singleton_slice_first]; exact Set.ncard_singleton _
  · rw [singleton_slice_second]; exact Set.ncard_singleton _

/-- 判决合取：三条退化截面 = 单点 ∧ 三者基数均 1。 -/
theorem slice_verdict :
    ({q : K × K | moveK (0 : K) 0 q.1 q.2} = {(0, 0)}) ∧
      ({q : K × K | moveK (1 : K) 0 q.1 q.2 ∧ q.1 = 1} = {(1, 0)}) ∧
      ({q : K × K | moveK (0 : K) 1 q.1 q.2 ∧ q.2 = 1} = {(0, 1)}) ∧
      (({q : K × K | moveK (0 : K) 0 q.1 q.2} : Set (K × K)).ncard = 1) ∧
      (({q : K × K | moveK (1 : K) 0 q.1 q.2 ∧ q.1 = 1} : Set (K × K)).ncard = 1) ∧
      (({q : K × K | moveK (0 : K) 1 q.1 q.2 ∧ q.2 = 1} : Set (K × K)).ncard = 1) :=
  ⟨singleton_slice_zero, singleton_slice_first, singleton_slice_second,
    degenerate_slice_ncard.1, degenerate_slice_ncard.2.1, degenerate_slice_ncard.2.2⟩

end MUFPF.KernelInterStab
