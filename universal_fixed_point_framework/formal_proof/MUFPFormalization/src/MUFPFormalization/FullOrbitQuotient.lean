/-
  §102 全空间轨道商：`Quot allSetoid ≃ ZeroKind ⊕ {t : ℝ // 0 < t}`（第 153 批）

## 问题

§100 与 §101 分别给出零类（3 轨）与非零类（连续多条）的商，但两块是**分开的对象**；
§101.7-1 留的正是它们的并。全空间的轨道账一直没有单一商。

## 做法

在**全体载体点** `ℝ × ℝ` 上用 `mixedMove` 建 `Setoid`（`mixedMove` 本身是等价关系），
取 `Quot`，再把商映到**求和类型** `ZeroKind ⊕ {t : ℝ // 0 < t}`：

- `allFun p`：按 `bc = 0` 分派——零类 `Sum.inl (kindOf ⟨p, ·⟩)`，非零类
  `Sum.inr (absProd ⟨p, ·⟩)`；
- `allFun_respects`：同轨则同值。零类用 `mixedMove_preserves_zero` 把 `qc` 也压到零，
  再走 §100 的 `kindOf_respects`；非零类走 §101 的 `absProd_respects`。
  （两侧分支由 `dite_eq_left` / `dite_eq_right` 展开。）
- `allEquiv`：正向 `Quot.lift allFun`；反向 `inl k ↦ (witness k)`、
  `inr t ↦ (t, 1)`。左逆走 `Quot.ind` + `Quot.sound`（零类用 `witness_kindOf_move`，
  非零类用 `witness_move`），右逆走 `kindOf_*` 与 `absProd_witness`。

## 结果

全空间轨道商与 `ZeroKind ⊕ ℝ_{>0}` 显式等价：零类 3 个点状轨道 + 非零类连续参数族，
一次拼成一个对象。

## 判决

1. **轨道商全线闭合**：§90.7-1 / §98.7-1 / §100.7-1 / §101.7-1 的「没有商空间」
   全部有对象；零类有限、非零类连续，二者由 `Sum` 拼合。
2. **计数分域成为类型事实**：`Sum` 的两支一支是 `Fintype`（3）、一支是连续统，
   任何统一记数都不存在。
3. **不改上层判决**：`B = 15` 门数仍四道。

## 诚实边界

1. 只在实载体点 `ℝ × ℝ` 上做；复载体未碰（§99/§101 同一开口）。
2. `ZeroKind` 的三支仍取 §100 的零类枚举；「3」的来源同 §100.7-3。
3. 没有把 `Sum` 与「全空间基数」直接相乘成基数定理（连续统一侧不做基数）。
-/

import MUFPFormalization.ZeroOrbitQuotient
import MUFPFormalization.NonzeroOrbitQuotient
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.FullOrbitQuotient

open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_symm mixedMove_trans
  mixedMove_sound mixedMove_preserves_zero)
open MUFPF.ZeroOrbitQuotient (zeroSet ZeroKind kindOf kindOf_origin kindOf_bAxis kindOf_cAxis
  kindOf_respects witness witness_kindOf_move)
open MUFPF.NonzeroOrbitQuotient (nzSet absProd absProd_respects absProd_witness witness_move)

/-- 全空间分派：零类给三标号，非零类给连续读数。 -/
noncomputable def allFun (p : ℝ × ℝ) : ZeroKind ⊕ {t : ℝ // 0 < t} :=
  if h : p.1 * p.2 = 0 then Sum.inl (kindOf ⟨p, h⟩)
  else Sum.inr (absProd ⟨p, h⟩)

/-- ★★ 同轨 ⟹ 同分派值。 -/
theorem allFun_respects (p q : ℝ × ℝ) (h : mixedMove p.1 p.2 q.1 q.2) :
    allFun p = allFun q := by
  by_cases hp : p.1 * p.2 = 0
  · have hq : q.1 * q.2 = 0 := mixedMove_preserves_zero p.1 p.2 q.1 q.2 h hp
    rw [allFun, dite_eq_left hp, allFun, dite_eq_left hq]
    exact congrArg Sum.inl (kindOf_respects ⟨p, hp⟩ ⟨q, hq⟩ h)
  · have hq : q.1 * q.2 ≠ 0 := by
      intro h0
      exact hp (mixedMove_preserves_zero q.1 q.2 p.1 p.2 (mixedMove_symm _ _ _ _ h) h0)
    rw [allFun, dite_eq_right hp, allFun, dite_eq_right hq]
    exact congrArg Sum.inr (absProd_respects ⟨p, hp⟩ ⟨q, hq⟩ h)

/-- 全空间轨道 `Setoid`。 -/
def allSetoid : Setoid (ℝ × ℝ) where
  r := fun p q => mixedMove p.1 p.2 q.1 q.2
  iseqv :=
    ⟨fun p => mixedMove_refl p.1 p.2,
      fun h => mixedMove_symm _ _ _ _ h,
      fun h1 h2 => mixedMove_trans _ _ _ _ _ _ h1 h2⟩

/-- 商上的分派函数。 -/
noncomputable def allQuotFun : Quot allSetoid → (ZeroKind ⊕ {t : ℝ // 0 < t}) :=
  Quot.lift allFun (fun p q h => allFun_respects p q h)

/-- 计算引理：`allQuotFun (Quot.mk p) = allFun p`。 -/
theorem allQuotFun_mk (p : ℝ × ℝ) : allQuotFun (Quot.mk allSetoid p) = allFun p :=
  Quot.lift_mk allFun (fun p q h => allFun_respects p q h) p

/-- 反向：零类取三代表，非零类取 `(t, 1)`。 -/
def allInv (s : ZeroKind ⊕ {t : ℝ // 0 < t}) : Quot allSetoid :=
  match s with
  | Sum.inl k => Quot.mk allSetoid ((witness k).1)
  | Sum.inr t => Quot.mk allSetoid (((t.1, 1) : ℝ × ℝ))

/-- 零类代表的 `allFun` 复原其标号。 -/
theorem allFun_witness (k : ZeroKind) : allFun ((witness k).1) = Sum.inl k := by
  cases k with
  | origin =>
    have h0 : ((witness ZeroKind.origin).1).1 * ((witness ZeroKind.origin).1).2 = 0 := by
      simp [witness]
    rw [allFun, dite_eq_left h0]
    exact congrArg Sum.inl
      (kindOf_origin _ (by simp [witness]) (by simp [witness]))
  | bAxis =>
    have h0 : ((witness ZeroKind.bAxis).1).1 * ((witness ZeroKind.bAxis).1).2 = 0 := by
      simp [witness]
    rw [allFun, dite_eq_left h0]
    exact congrArg Sum.inl (kindOf_bAxis _ (by simp [witness]))
  | cAxis =>
    have h0 : ((witness ZeroKind.cAxis).1).1 * ((witness ZeroKind.cAxis).1).2 = 0 := by
      simp [witness]
    rw [allFun, dite_eq_left h0]
    exact congrArg Sum.inl
      (kindOf_cAxis _ (by simp [witness]) (by simp [witness]))

/-- 非零类代表 `(t,1)` 的 `allFun` 复原读数。 -/
theorem allFun_pos (t : {t : ℝ // 0 < t}) : allFun (((t.1, 1) : ℝ × ℝ)) = Sum.inr t := by
  have h0 : t.1 * 1 ≠ 0 := by simpa using ne_of_gt t.2
  rw [allFun, dite_eq_right h0]
  exact congrArg Sum.inr (absProd_witness t)

/-- ★★★ 全空间轨道商与求和类型的显式等价。 -/
noncomputable def allEquiv : Quot allSetoid ≃ (ZeroKind ⊕ {t : ℝ // 0 < t}) where
  toFun := allQuotFun
  invFun := allInv
  left_inv q := by
    induction q using Quot.ind with
    | mk p =>
      refine (congrArg allInv (allQuotFun_mk p)).trans ?_
      by_cases hp : p.1 * p.2 = 0
      · have hstep : allInv (allFun p) = Quot.mk allSetoid p := by
          rw [allFun, dite_eq_left hp]
          exact Quot.sound (witness_kindOf_move ⟨p, hp⟩)
        exact hstep
      · have hstep : allInv (allFun p) = Quot.mk allSetoid p := by
          rw [allFun, dite_eq_right hp]
          exact Quot.sound (witness_move ⟨p, hp⟩)
        exact hstep
  right_inv s := by
    rcases s with k | t
    · exact (allQuotFun_mk ((witness k).1)).trans (allFun_witness k)
    · exact (allQuotFun_mk (((t.1, 1) : ℝ × ℝ))).trans (allFun_pos t)

/-- ★★★★ 全空间轨道商判决：与 `ZeroKind ⊕ ℝ_{>0}` 等价、零类与非零类可分离。 -/
theorem full_orbit_quotient_verdict :
    Nonempty (Quot allSetoid ≃ (ZeroKind ⊕ {t : ℝ // 0 < t})) ∧
      (∀ p : ℝ × ℝ, allQuotFun (Quot.mk allSetoid p) = allFun p) ∧
      (∀ k : ZeroKind, allFun ((witness k).1) = Sum.inl k) ∧
      (∀ b c b' c' : ℝ, mixedMove b c b' c' → b * c = 0 → b' * c' = 0) :=
  ⟨⟨allEquiv⟩,
    fun p => allQuotFun_mk p,
    fun k => allFun_witness k,
    fun b c b' c' h hbc => mixedMove_preserves_zero b c b' c' h hbc⟩

end MUFPF.FullOrbitQuotient
