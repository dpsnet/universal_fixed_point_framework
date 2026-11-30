import MUFPFormalization.ComplexNonzeroQuotient
import Mathlib.Tactic

/-!
# §105 复载体全空间商：`Quot cSetoid ≃ ZeroKind ⊕ Quot signSetoid`

§103 只给了复载体轨道的**标号判据**（`cmove_iff`），§104 只把**非零那一半**做成了具名商对象
（`Quot nzSetoid ≃ Quot signSetoid`）。全空间「零类三轨 ⊕ 非零 `±bc` 类」一直只是
`ZeroKind ⊕ Quot signSetoid` 这个**类型写法**，没有等价，也就没有对象。

本模块把它补成对象，并把 §103.7-1／§104.7-1 的「整体 `Sum` 分派未机检」一次闭合：

- `kindOfC`：按坐标判零类三型（原点 / `b` 轴 / `c` 轴），与非零部分无关；
- `fullFun`：全空间分类器——`bc = 0` 走 `Sum.inl (kindOfC b c)`，否则走 `Sum.inr (bc 的 ± 类)`；
- `fullFun_respects`：`cmove` 下不变（零类用「哪一侧为零」守恒，非零类用 `bc` 的符号类）；
- `bwdFull`：`Sum.inl k ↦ Quot.mk cSetoid (kindRep k)`，`Sum.inr r ↦ Quot.mk cSetoid (w, 1)`；
- `bwd_fwd_Full` / `fwd_bwd_Full`：双向 round trip，`fullEquiv` 四项齐全。

于是「零类 3 轨 + 非零 `±bc` 类」第一次成为**一个类型的等价**，而不只是两个标号的并。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ComplexFullQuotient

open MUFPF.ZeroOrbitQuotient (ZeroKind card_kind)
open MUFPF.ComplexOrbitLabelAudit (cmove cmove_refl cmove_prod_zero_iff cmove_prod_sign
  cmove_zero_left_iff cmove_zero_right_iff cSetoid)
open MUFPF.ComplexNonzeroQuotient (signSet signRel signSetoid)

/-- 零类三型的坐标判定（与非零部分无关，故对任意 `b c` 有定义）。 -/
noncomputable def kindOfC (b c : ℂ) : ZeroKind :=
  if b = 0 ∧ c = 0 then ZeroKind.origin else if b = 0 then ZeroKind.cAxis else ZeroKind.bAxis

/-- 原点支。 -/
theorem kindOfC_origin (b c : ℂ) (hb : b = 0) (hc : c = 0) :
    kindOfC b c = ZeroKind.origin := by
  unfold kindOfC
  rw [ite_eq_left (show b = 0 ∧ c = 0 from ⟨hb, hc⟩)]

/-- `c` 轴支（`b = 0`、`c ≠ 0`）。 -/
theorem kindOfC_cAxis (b c : ℂ) (hb : b = 0) (hc : c ≠ 0) :
    kindOfC b c = ZeroKind.cAxis := by
  unfold kindOfC
  rw [ite_eq_right (by rintro ⟨-, h2⟩; exact hc h2)]
  rw [ite_eq_left hb]

/-- `b` 轴支（`b ≠ 0`）。 -/
theorem kindOfC_bAxis (b c : ℂ) (hb : b ≠ 0) : kindOfC b c = ZeroKind.bAxis := by
  unfold kindOfC
  rw [ite_eq_right (by rintro ⟨h1, -⟩; exact hb h1)]
  rw [ite_eq_right hb]

/-- 三型分类只依赖「哪一侧为零」。 -/
theorem kindOfC_congr {b c b' c' : ℂ} (hb : b = 0 ↔ b' = 0) (hc : c = 0 ↔ c' = 0) :
    kindOfC b c = kindOfC b' c' := by
  by_cases hb0 : b = 0
  · have hb0' : b' = 0 := hb.mp hb0
    by_cases hc0 : c = 0
    · rw [kindOfC_origin b c hb0 hc0, kindOfC_origin b' c' hb0' (hc.mp hc0)]
    · have hc0' : c' ≠ 0 := fun h => hc0 (hc.mpr h)
      rw [kindOfC_cAxis b c hb0 hc0, kindOfC_cAxis b' c' hb0' hc0']
  · have hb0' : b' ≠ 0 := fun h => hb0 (hb.mpr h)
    rw [kindOfC_bAxis b c hb0, kindOfC_bAxis b' c' hb0']

/-- 全空间分类器：零类看三型，非零类看 `bc` 的 `±` 类。 -/
noncomputable def fullFun (p : ℂ × ℂ) : ZeroKind ⊕ Quot signSetoid :=
  if h : p.1 * p.2 = 0 then Sum.inl (kindOfC p.1 p.2)
  else Sum.inr (Quot.mk signSetoid ⟨p.1 * p.2, h⟩)

/-- 零分支的取值。 -/
theorem fullFun_zero (p : ℂ × ℂ) (h0 : p.1 * p.2 = 0) :
    fullFun p = Sum.inl (kindOfC p.1 p.2) := by
  unfold fullFun
  split
  · rfl
  · rename_i h
    exact absurd h0 h

/-- 非零分支的取值。 -/
theorem fullFun_ne (p : ℂ × ℂ) (hn : p.1 * p.2 ≠ 0) :
    fullFun p = Sum.inr (Quot.mk signSetoid ⟨p.1 * p.2, hn⟩) := by
  unfold fullFun
  split
  · rename_i h
    exact absurd h hn
  · rename_i h
    exact congrArg Sum.inr (Quot.sound (Or.inl rfl))

/-- ★★ 分类器在 `cmove` 下不变。 -/
theorem fullFun_respects : ∀ p q : ℂ × ℂ, cmove p.1 p.2 q.1 q.2 → fullFun p = fullFun q := by
  intro p q h
  by_cases h0 : p.1 * p.2 = 0
  · have h0' : q.1 * q.2 = 0 := (cmove_prod_zero_iff h).mpr h0
    refine (fullFun_zero p h0).trans ?_
    refine (congrArg Sum.inl
      (kindOfC_congr (cmove_zero_left_iff h) (cmove_zero_right_iff h))).trans ?_
    exact (fullFun_zero q h0').symm
  · have hn' : q.1 * q.2 ≠ 0 := fun hq => h0 ((cmove_prod_zero_iff h).mp hq)
    refine (fullFun_ne p h0).trans ?_
    refine (congrArg Sum.inr ?_).trans (fullFun_ne q hn').symm
    rcases cmove_prod_sign h with hh | hh
    · exact Quot.sound (Or.inl hh.symm)
    · exact Quot.sound (Or.inr (by
        show p.1 * p.2 = -(q.1 * q.2)
        rw [hh]
        ring))

/-- 零类三型的代表点。 -/
def kindRep : ZeroKind → ℂ × ℂ
  | ZeroKind.origin => (0, 0)
  | ZeroKind.bAxis => (1, 0)
  | ZeroKind.cAxis => (0, 1)

@[simp] theorem kindRep_origin : kindRep ZeroKind.origin = ((0, 0) : ℂ × ℂ) := rfl
@[simp] theorem kindRep_bAxis : kindRep ZeroKind.bAxis = ((1, 0) : ℂ × ℂ) := rfl
@[simp] theorem kindRep_cAxis : kindRep ZeroKind.cAxis = ((0, 1) : ℂ × ℂ) := rfl

/-- 代表点都在零类上。 -/
theorem kindRep_prod (k : ZeroKind) : (kindRep k).1 * (kindRep k).2 = 0 := by
  cases k
  · show (0 : ℂ) * 0 = 0
    ring
  · show (1 : ℂ) * 0 = 0
    ring
  · show (0 : ℂ) * 1 = 0
    ring

/-- 代表点的分类恰好回到它自己的标号。 -/
theorem kindOfC_kindRep (k : ZeroKind) : kindOfC (kindRep k).1 (kindRep k).2 = k := by
  cases k
  · show kindOfC (0 : ℂ) (0 : ℂ) = ZeroKind.origin
    exact kindOfC_origin 0 0 rfl rfl
  · show kindOfC (1 : ℂ) (0 : ℂ) = ZeroKind.bAxis
    exact kindOfC_bAxis 1 0 one_ne_zero
  · show kindOfC (0 : ℂ) (1 : ℂ) = ZeroKind.cAxis
    exact kindOfC_cAxis 0 1 rfl one_ne_zero

/-- ★★ 任意零类点都能移到它自己那一型的代表（一般退化轴，不只三点）。 -/
theorem zeroRep_move (p : ℂ × ℂ) (h0 : p.1 * p.2 = 0) :
    cmove p.1 p.2 (kindRep (kindOfC p.1 p.2)).1 (kindRep (kindOfC p.1 p.2)).2 := by
  by_cases hb : p.1 = 0
  · by_cases hc : p.2 = 0
    · rw [kindOfC_origin p.1 p.2 hb hc, kindRep_origin]
      rw [hb, hc]
      exact cmove_refl 0 0
    · rw [kindOfC_cAxis p.1 p.2 hb hc, kindRep_cAxis]
      show cmove p.1 p.2 0 1
      refine ⟨p.2, hc, Or.inl ⟨?_, ?_⟩⟩
      · show (0 : ℂ) = p.2 * p.1
        rw [hb, mul_zero]
      · show (1 : ℂ) = p.2 / p.2
        exact (div_self hc).symm
  · have hc : p.2 = 0 := (mul_eq_zero.mp h0).resolve_left hb
    rw [kindOfC_bAxis p.1 p.2 hb, kindRep_bAxis]
    show cmove p.1 p.2 1 0
    refine ⟨1 / p.1, one_div_ne_zero hb, Or.inl ⟨?_, ?_⟩⟩
    · show (1 : ℂ) = (1 / p.1) * p.1
      exact (div_mul_cancel₀ (1 : ℂ) hb).symm
    · show (0 : ℂ) = p.2 / (1 / p.1)
      rw [hc, zero_div]

/-- ★★ 任意非零点都能移到 `(bc, 1)`（取 `z = c`）。 -/
theorem nonzeroRep_move (p : ℂ × ℂ) (hn : p.1 * p.2 ≠ 0) :
    cmove p.1 p.2 (p.1 * p.2) 1 := by
  have hc : p.2 ≠ 0 := fun h => hn (by rw [h, mul_zero])
  refine ⟨p.2, hc, Or.inl ⟨?_, ?_⟩⟩
  · show p.1 * p.2 = p.2 * p.1
    ring
  · show (1 : ℂ) = p.2 / p.2
    exact (div_self hc).symm

/-- 正向映射（商到分类器值）。 -/
noncomputable def fwdFull : Quot cSetoid → (ZeroKind ⊕ Quot signSetoid) :=
  Quot.lift fullFun fullFun_respects

theorem fwdFull_mk (p : ℂ × ℂ) : fwdFull (Quot.mk cSetoid p) = fullFun p :=
  Quot.lift_mk fullFun fullFun_respects p

/-- `(w, 1)` 的乘积非零。 -/
theorem w_mul_one_ne (w : signSet) : w.1 * 1 ≠ 0 := by
  rw [mul_one]
  exact w.2

/-- 零标号 ↦ 其代表点。 -/
def bwdKind (k : ZeroKind) : Quot cSetoid :=
  Quot.mk cSetoid (kindRep k)

/-- `±` 类 ↦ `(w, 1)`。 -/
def bwdSignFun (w : signSet) : Quot cSetoid :=
  Quot.mk cSetoid (w.1, 1)

theorem bwdSignFun_respects : ∀ a b : signSet, signRel a b → bwdSignFun a = bwdSignFun b := by
  intro a b h
  rcases h with h | h
  · refine Quot.sound ⟨1, one_ne_zero, Or.inl ⟨?_, ?_⟩⟩
    · show b.1 = 1 * a.1
      rw [one_mul]
      exact h.symm
    · simp
  · refine Quot.sound ⟨1, one_ne_zero, Or.inr ⟨?_, ?_⟩⟩
    · show b.1 = -(1 * a.1)
      rw [one_mul, h]
      ring
    · simp

/-- 反向映射的 `±` 侧。 -/
def bwdSignQ : Quot signSetoid → Quot cSetoid :=
  Quot.lift bwdSignFun bwdSignFun_respects

theorem bwdSignQ_mk (w : signSet) :
    bwdSignQ (Quot.mk signSetoid w) = Quot.mk cSetoid (w.1, 1) :=
  Quot.lift_mk bwdSignFun bwdSignFun_respects w

/-- 反向映射（分类器值到商）。 -/
def bwdFull : (ZeroKind ⊕ Quot signSetoid) → Quot cSetoid
  | Sum.inl k => bwdKind k
  | Sum.inr r => bwdSignQ r

/-- 零侧的计算引理。 -/
theorem bwdFull_inl (k : ZeroKind) :
    bwdFull (Sum.inl k) = Quot.mk cSetoid (kindRep k) := rfl

/-- 非零侧的计算引理。 -/
theorem bwdFull_inr (w : signSet) :
    bwdFull (Sum.inr (Quot.mk signSetoid w)) = Quot.mk cSetoid (w.1, 1) := rfl

/-- ★★★ 反向 round trip。 -/
theorem bwd_fwd_Full (q : Quot cSetoid) : bwdFull (fwdFull q) = q :=
  Quot.ind (β := fun x => bwdFull (fwdFull x) = x) (fun p => by
    by_cases h0 : p.1 * p.2 = 0
    · calc bwdFull (fwdFull (Quot.mk cSetoid p))
          = bwdFull (fullFun p) := congrArg bwdFull (fwdFull_mk p)
        _ = bwdFull (Sum.inl (kindOfC p.1 p.2)) := by rw [fullFun_zero p h0]
        _ = Quot.mk cSetoid (kindRep (kindOfC p.1 p.2)) := rfl
        _ = Quot.mk cSetoid p := (Quot.sound (r := cSetoid) (zeroRep_move p h0)).symm
    · calc bwdFull (fwdFull (Quot.mk cSetoid p))
          = bwdFull (fullFun p) := congrArg bwdFull (fwdFull_mk p)
        _ = bwdFull (Sum.inr (Quot.mk signSetoid ⟨p.1 * p.2, h0⟩)) := by rw [fullFun_ne p h0]
        _ = Quot.mk cSetoid ((p.1 * p.2, 1) : ℂ × ℂ) := rfl
        _ = Quot.mk cSetoid p := (Quot.sound (r := cSetoid) (nonzeroRep_move p h0)).symm) q

/-- ★★★ 正向 round trip。 -/
theorem fwd_bwd_Full (y : ZeroKind ⊕ Quot signSetoid) : fwdFull (bwdFull y) = y := by
  rcases y with k | r
  · calc fwdFull (bwdFull (Sum.inl k))
        = fwdFull (Quot.mk cSetoid (kindRep k)) := rfl
      _ = fullFun (kindRep k) := fwdFull_mk (kindRep k)
      _ = Sum.inl (kindOfC (kindRep k).1 (kindRep k).2) := fullFun_zero (kindRep k) (kindRep_prod k)
      _ = Sum.inl k := by rw [kindOfC_kindRep k]
  · refine Quot.ind (β := fun x => fwdFull (bwdFull (Sum.inr x)) = Sum.inr x) (fun w => ?_) r
    calc fwdFull (bwdFull (Sum.inr (Quot.mk signSetoid w)))
        = fwdFull (Quot.mk cSetoid ((w.1, 1) : ℂ × ℂ)) := rfl
      _ = fullFun ((w.1, 1) : ℂ × ℂ) := fwdFull_mk ((w.1, 1) : ℂ × ℂ)
      _ = Sum.inr (Quot.mk signSetoid ⟨w.1 * 1, w_mul_one_ne w⟩) :=
            fullFun_ne ((w.1, 1) : ℂ × ℂ) (w_mul_one_ne w)
      _ = Sum.inr (Quot.mk signSetoid w) := congrArg Sum.inr (Quot.sound (Or.inl (mul_one w.1)))

/-- ★★★★ 全空间商对象：`Quot cSetoid ≃ ZeroKind ⊕ Quot signSetoid`。 -/
noncomputable def fullEquiv : Quot cSetoid ≃ (ZeroKind ⊕ Quot signSetoid) where
  toFun := fwdFull
  invFun := bwdFull
  left_inv := bwd_fwd_Full
  right_inv := fwd_bwd_Full

/-- 零类与非零类在商上真的不同（`Sum` 分派非平凡）。 -/
theorem nonzero_not_zero_class :
    Quot.mk cSetoid ((1, 1) : ℂ × ℂ) ≠ Quot.mk cSetoid ((1, 0) : ℂ × ℂ) := by
  intro h
  have hf : fullFun ((1, 1) : ℂ × ℂ) = fullFun ((1, 0) : ℂ × ℂ) :=
    (fwdFull_mk ((1, 1) : ℂ × ℂ)).symm.trans
      ((congrArg fwdFull h).trans (fwdFull_mk ((1, 0) : ℂ × ℂ)))
  have h1 : ∃ v : Quot signSetoid, fullFun ((1, 1) : ℂ × ℂ) = Sum.inr v := by
    refine ⟨_, fullFun_ne ((1, 1) : ℂ × ℂ) ?_⟩
    rw [mul_one]
    exact one_ne_zero
  have h0 : ∃ k : ZeroKind, fullFun ((1, 0) : ℂ × ℂ) = Sum.inl k := by
    refine ⟨_, fullFun_zero ((1, 0) : ℂ × ℂ) ?_⟩
    rw [mul_zero]
  rcases h1 with ⟨v, hv⟩
  rcases h0 with ⟨k, hk⟩
  have heq : Sum.inr v = Sum.inl k := by
    rw [← hv]
    rw [← hk]
    exact hf
  cases heq

/-- 判决：全空间商存在；分类器双向 round trip；零与非零两类不塌。 -/
theorem complex_full_quotient_verdict :
    Nonempty (Quot cSetoid ≃ (ZeroKind ⊕ Quot signSetoid))
    ∧ (∀ (p : ℂ × ℂ) (_ : p.1 * p.2 = 0), fullFun p = Sum.inl (kindOfC p.1 p.2))
    ∧ (∀ (p : ℂ × ℂ) (hn : p.1 * p.2 ≠ 0),
        fullFun p = Sum.inr (Quot.mk signSetoid ⟨p.1 * p.2, hn⟩))
    ∧ (∀ p q : ℂ × ℂ, cmove p.1 p.2 q.1 q.2 → fullFun p = fullFun q)
    ∧ (∀ q : Quot cSetoid, bwdFull (fwdFull q) = q)
    ∧ (∀ y : ZeroKind ⊕ Quot signSetoid, fwdFull (bwdFull y) = y)
    ∧ (Quot.mk cSetoid ((1, 1) : ℂ × ℂ) ≠ Quot.mk cSetoid ((1, 0) : ℂ × ℂ)) :=
  ⟨⟨fullEquiv⟩, fullFun_zero, fullFun_ne, fullFun_respects,
    bwd_fwd_Full, fwd_bwd_Full, nonzero_not_zero_class⟩

end MUFPF.ComplexFullQuotient
