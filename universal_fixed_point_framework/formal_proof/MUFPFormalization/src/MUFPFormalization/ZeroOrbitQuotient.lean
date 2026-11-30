/-
  §100 零类轨道商恰三元素：`Quot` 口径的轨道计数（第 151 批）

## 问题

§90.7-1 与 §98.7-1 是同一条开口：零类「恰三轨」一直被形式化成
「封闭 + 互斥 + 穷尽」的**关系**陈述（`zero_class_exactly_three_orbits`），
或「代表集基数 `3 + #P`」的**有限集**陈述（`zero_class_orbit_card`），
但从来没有构造过**商空间**——「轨道个数」始终是一个被数出来的量，
不是被定义出来的对象。

## 做法

把零类点收成子类型 `zeroSet := {p : ℝ × ℝ // p.1 * p.2 = 0}`，
在它上面用 `mixedMove` 建立 `Setoid`，再取 `Quot`。然后把轨道商映到
三元素归纳类型

    inductive ZeroKind | origin | bAxis | cAxis

映射 `kindOf` 只用坐标判定（原点 / `b` 轴 / `c` 轴），良定义性由
`zero_class_exactly_three_orbits` 提供。于是：

1. `kindOf_respects`：同轨的两点同标号（用三分定理的 `.1`）；
2. `kindOf_eq_iff`：同标号 ⟺ 同轨（反方向用三条单轨定理）；
3. `witness`：三个标号各给一个具体代表（`(0,0)`、`(1,0)`、`(0,1)`），
   `witness_kindOf_move`：代表与原点同轨；
4. `kindEquiv : Quot zeroSetoid ≃ ZeroKind`：`Quot.lift` 给正向，
   `Quot.mk ∘ witness` 给反向，两侧由 `Quot.lift_mk` 与 `Quot.sound` 收口；
5. `zero_quot_card`：`Fintype.card (Quot zeroSetoid) = 3`——轨道个数成为
   **类型基数**，不再是数出来的量。

## 结果（13 条定理 / 7 个定义 + 1 归纳类型 / 零 sorry）

见模块正文；主定理 `zero_quot_card` 与 `kindOf_eq_iff`。

## 判决

1. **商口径闭合**：§90.7-1 与 §98.7-1 的「没有商空间」被补上——三轨现在是
   `Quot` 的基数 3，`Quot zeroSetoid ≃ ZeroKind` 是一个显式等价。
2. **两个口径互证**：§98 的代表集基数（`3 + #P`）与本批的商基数（3）在零类上
   给同一个数，前者数代表、后者数类，两条路线第一次同时存在。
3. **不改判决**：`B = 15` 门数仍四道；本批只换计数的形式化口径。

## 诚实边界

1. 只在**零类** `bc = 0` 上做；非零类的商（`(bc)²` 类的商）未构造。
2. `ZeroKind` 是三条轨道的手写枚举；「三」不是从结构里推出来的，
   而是从 §90 的三分定理读出来的。
3. 复系数版由 §99 的 `mixedMoveC ⟺ mixedMove` 直接搬运，本批不重复。
-/

import MUFPFormalization.MixedZeroOrbitAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.ZeroOrbitQuotient

open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_symm mixedMove_trans
  zero_trichotomy zero_class_exactly_three_orbits b_axis_single_orbit c_axis_single_orbit)

/-- 零类点：`bc = 0` 的载体点。 -/
abbrev zeroSet : Type := {p : ℝ × ℝ // p.1 * p.2 = 0}

/-- 零类的三条轨道（手写枚举）。 -/
inductive ZeroKind
  | origin
  | bAxis
  | cAxis
  deriving DecidableEq

/-- 三元素类型的有限性（手写，不用 `deriving Fintype`）。 -/
instance : Fintype ZeroKind where
  elems := {ZeroKind.origin, ZeroKind.bAxis, ZeroKind.cAxis}
  complete := by
    intro x
    cases x <;> simp

/-- `ZeroKind` 恰三个元素。 -/
theorem card_kind : Fintype.card ZeroKind = 3 := by
  decide

/-- 坐标判定：原点 / `b` 轴 / `c` 轴。 -/
noncomputable def kindOf (p : zeroSet) : ZeroKind :=
  if p.1.1 = 0 ∧ p.1.2 = 0 then ZeroKind.origin
  else if p.1.1 = 0 then ZeroKind.cAxis else ZeroKind.bAxis

/-- 原点支：`b = c = 0 ⟹ kindOf = origin`。 -/
theorem kindOf_origin (p : zeroSet) (hb : p.1.1 = 0) (hc : p.1.2 = 0) :
    kindOf p = ZeroKind.origin := by
  unfold kindOf
  rw [ite_eq_left (show p.1.1 = 0 ∧ p.1.2 = 0 from ⟨hb, hc⟩)]

/-- `c` 轴支：`b = 0 ∧ c ≠ 0 ⟹ kindOf = cAxis`。 -/
theorem kindOf_cAxis (p : zeroSet) (hb : p.1.1 = 0) (hc : p.1.2 ≠ 0) :
    kindOf p = ZeroKind.cAxis := by
  unfold kindOf
  rw [ite_eq_right (by rintro ⟨-, h2⟩; exact hc h2)]
  rw [ite_eq_left hb]

/-- `b` 轴支：`b ≠ 0 ⟹ kindOf = bAxis`（零类前提自动给 `c = 0`）。 -/
theorem kindOf_bAxis (p : zeroSet) (hb : p.1.1 ≠ 0) :
    kindOf p = ZeroKind.bAxis := by
  unfold kindOf
  rw [ite_eq_right (by rintro ⟨h1, -⟩; exact hb h1)]
  rw [ite_eq_right hb]

/-- 反向读出：`kindOf = origin ⟺ b = c = 0`。 -/
theorem kindOf_eq_origin_iff (p : zeroSet) :
    kindOf p = ZeroKind.origin ↔ (p.1.1 = 0 ∧ p.1.2 = 0) := by
  constructor
  · intro h
    rcases zero_trichotomy p.1.1 p.1.2 p.2 with ⟨hb, hc⟩ | ⟨hb, hc⟩ | ⟨hb, hc⟩
    · exact ⟨hb, hc⟩
    · rw [kindOf_bAxis p hb] at h
      exact absurd h (by simp)
    · rw [kindOf_cAxis p hb hc] at h
      exact absurd h (by simp)
  · rintro ⟨hb, hc⟩
    exact kindOf_origin p hb hc

/-- 反向读出：`kindOf = bAxis ⟺ b ≠ 0 ∧ c = 0`。 -/
theorem kindOf_eq_bAxis_iff (p : zeroSet) :
    kindOf p = ZeroKind.bAxis ↔ (p.1.1 ≠ 0 ∧ p.1.2 = 0) := by
  constructor
  · intro h
    rcases zero_trichotomy p.1.1 p.1.2 p.2 with ⟨hb, hc⟩ | ⟨hb, hc⟩ | ⟨hb, hc⟩
    · rw [kindOf_origin p hb hc] at h
      exact absurd h (by simp)
    · exact ⟨hb, hc⟩
    · rw [kindOf_cAxis p hb hc] at h
      exact absurd h (by simp)
  · rintro ⟨hb, -⟩
    exact kindOf_bAxis p hb

/-- 反向读出：`kindOf = cAxis ⟺ b = 0 ∧ c ≠ 0`。 -/
theorem kindOf_eq_cAxis_iff (p : zeroSet) :
    kindOf p = ZeroKind.cAxis ↔ (p.1.1 = 0 ∧ p.1.2 ≠ 0) := by
  constructor
  · intro h
    rcases zero_trichotomy p.1.1 p.1.2 p.2 with ⟨hb, hc⟩ | ⟨hb, hc⟩ | ⟨hb, hc⟩
    · rw [kindOf_origin p hb hc] at h
      exact absurd h (by simp)
    · rw [kindOf_bAxis p hb] at h
      exact absurd h (by simp)
    · exact ⟨hb, hc⟩
  · rintro ⟨hb, hc⟩
    exact kindOf_cAxis p hb hc

/-- 零类上的移动关系（作用在子类型上）。 -/
def zmove (p q : zeroSet) : Prop := mixedMove p.1.1 p.1.2 q.1.1 q.1.2

/-- 零类上的轨道 `Setoid`。 -/
def zeroSetoid : Setoid zeroSet where
  r := zmove
  iseqv :=
    ⟨fun p => mixedMove_refl p.1.1 p.1.2,
      fun h => mixedMove_symm _ _ _ _ h,
      fun h1 h2 => mixedMove_trans _ _ _ _ _ _ h1 h2⟩

/-- ★★ 同轨 ⟹ 同标号（良定义性）。 -/
theorem kindOf_respects (p q : zeroSet) (h : zmove p q) : kindOf p = kindOf q := by
  have htri := (zero_class_exactly_three_orbits p.1.1 p.1.2 q.1.1 q.1.2 p.2 q.2).1 h
  rcases htri with ⟨hb, hc, hb', hc'⟩ | ⟨hb, hc, hb', hc'⟩ | ⟨hb, hc, hb', hc'⟩
  · rw [kindOf_origin p hb hc, kindOf_origin q hb' hc']
  · rw [kindOf_bAxis p hb, kindOf_bAxis q hb']
  · rw [kindOf_cAxis p hb hc, kindOf_cAxis q hb' hc']

/-- 三个标号的具体代表。 -/
def witness : ZeroKind → zeroSet
  | ZeroKind.origin => ⟨((0, 0) : ℝ × ℝ), by norm_num⟩
  | ZeroKind.bAxis => ⟨((1, 0) : ℝ × ℝ), by norm_num⟩
  | ZeroKind.cAxis => ⟨((0, 1) : ℝ × ℝ), by norm_num⟩

/-- ★★ 代表与原点同轨。 -/
theorem witness_kindOf_move (p : zeroSet) : zmove (witness (kindOf p)) p := by
  rcases zero_trichotomy p.1.1 p.1.2 p.2 with ⟨hb, hc⟩ | ⟨hb, hc⟩ | ⟨hb, hc⟩
  · rw [kindOf_origin p hb hc]
    simp only [witness, zmove]
    rw [hb, hc]
    exact mixedMove_refl 0 0
  · rw [kindOf_bAxis p hb]
    simp only [witness, zmove]
    rw [hc]
    exact b_axis_single_orbit 1 0 p.1.1 0 (by norm_num) rfl hb rfl
  · rw [kindOf_cAxis p hb hc]
    simp only [witness, zmove]
    rw [hb]
    exact c_axis_single_orbit 0 1 0 p.1.2 rfl (by norm_num) rfl hc

/-- ★★★ 同标号 ⟺ 同轨。 -/
theorem kindOf_eq_iff (p q : zeroSet) : kindOf p = kindOf q ↔ zmove p q := by
  constructor
  · intro hk
    cases hkp : kindOf p with
    | origin =>
      have hp := (kindOf_eq_origin_iff p).1 hkp
      have hq := (kindOf_eq_origin_iff q).1 (by rw [hkp] at hk; exact hk.symm)
      unfold zmove
      rw [hp.1, hp.2, hq.1, hq.2]
      exact mixedMove_refl 0 0
    | bAxis =>
      have hp := (kindOf_eq_bAxis_iff p).1 hkp
      have hq := (kindOf_eq_bAxis_iff q).1 (by rw [hkp] at hk; exact hk.symm)
      exact b_axis_single_orbit p.1.1 p.1.2 q.1.1 q.1.2 hp.1 hp.2 hq.1 hq.2
    | cAxis =>
      have hp := (kindOf_eq_cAxis_iff p).1 hkp
      have hq := (kindOf_eq_cAxis_iff q).1 (by rw [hkp] at hk; exact hk.symm)
      exact c_axis_single_orbit p.1.1 p.1.2 q.1.1 q.1.2 hp.1 hp.2 hq.1 hq.2
  · intro h
    exact kindOf_respects p q h

/-- 商上的标号函数（`Quot.lift`），单独抽出以便给出计算引理。 -/
noncomputable def kindQuotFun : Quot zeroSetoid → ZeroKind :=
  Quot.lift kindOf (fun p q h => kindOf_respects p q h)

/-- 计算引理：`kindQuotFun (Quot.mk p) = kindOf p`。 -/
theorem kindQuotFun_mk (p : zeroSet) :
    kindQuotFun (Quot.mk zeroSetoid p) = kindOf p :=
  Quot.lift_mk kindOf (fun p q h => kindOf_respects p q h) p

/-- ★★★ 商与三标号类型的显式等价。 -/
noncomputable def kindEquiv : Quot zeroSetoid ≃ ZeroKind where
  toFun := kindQuotFun
  invFun k := Quot.mk zeroSetoid (witness k)
  left_inv q := by
    induction q using Quot.ind with
    | mk p =>
      exact (congrArg (fun k => Quot.mk zeroSetoid (witness k)) (kindQuotFun_mk p)).trans
        (Quot.sound (witness_kindOf_move p))
  right_inv k := by
    cases k with
    | origin =>
      exact (kindQuotFun_mk (witness ZeroKind.origin)).trans
        (kindOf_origin (witness ZeroKind.origin) (by simp [witness]) (by simp [witness]))
    | bAxis =>
      exact (kindQuotFun_mk (witness ZeroKind.bAxis)).trans
        (kindOf_bAxis (witness ZeroKind.bAxis) (by simp [witness]))
    | cAxis =>
      exact (kindQuotFun_mk (witness ZeroKind.cAxis)).trans
        (kindOf_cAxis (witness ZeroKind.cAxis) (by simp [witness]) (by simp [witness]))

/-- 轨道商是有限类型（经 `kindEquiv` 搬运）。 -/
noncomputable instance : Fintype (Quot zeroSetoid) := Fintype.ofEquiv ZeroKind kindEquiv.symm

/-- ★★★★ **轨道商恰三元素**：零类轨道个数 = 3（商口径）。 -/
theorem zero_quot_card : Fintype.card (Quot zeroSetoid) = 3 := by
  rw [Fintype.card_congr kindEquiv]
  exact card_kind

/-- ★★★ 商口径判决：商 ≃ 三标号、基数为 3、同标号 ⟺ 同轨。 -/
theorem zero_orbit_quotient_verdict :
    Fintype.card (Quot zeroSetoid) = 3 ∧
      (∀ p q : zeroSet, kindOf p = kindOf q ↔ zmove p q) ∧
      (∀ k : ZeroKind, kindEquiv (Quot.mk zeroSetoid (witness k)) = k) :=
  ⟨zero_quot_card, fun p q => kindOf_eq_iff p q, fun k => kindEquiv.right_inv k⟩

end MUFPF.ZeroOrbitQuotient
