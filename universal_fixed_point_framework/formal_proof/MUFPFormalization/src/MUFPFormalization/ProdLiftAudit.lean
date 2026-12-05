/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: dpsnet
-/
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic
import MUFPFormalization.CharpolyStaggerLift
import MUFPFormalization.LiftBoundaryFourthCell

/-!
# §215 第四格「无限化」判定：`ℝ × ℝ` 上抬升成立

## 问题

§211 把 §210 的点值→多项式抬升边界切成三格（有限域／`ZMod 4` 型零因子／需无限），
§212 补出第四格：存在**无限非整环** `ZMod 4 × ℤ`，其上抬升仍失败（见证
`C ((2,0)) · (X² − X)`）。§212.8 登记的唯一开口是：**「`ℝ × ℝ` 上抬升引理是否反而成立」未证**。

## 结果

- 一般定理 `lift_holds_prod`：只要两个因子都是**无限整环**，`R × S` 上抬升**成立**；
  证明只需 `R` 无限（提供 `r₀ ∉ {0,1}`）＋ `S` 无限整环（提供分量零点判定）。
- `ℝ × ℝ` 是特例（`lift_holds_prod_real`），而 `ℝ × ℝ` 恰恰**不是整环**
  （`real_prod_not_domain`，见证 `(1,0)·(0,1) = 0`）。
- 与 §212 合取得双无限非整环对照（`infinite_nondomain_not_enough`）：
  同一「无限 + 非整环」前提下，`ℝ × ℝ` 抬升成立、`ZMod 4 × ℤ` 抬升失败。
- 机制定理 `zmod4_prod_witness_snd_zero`：`ZMod 4 × ℝ` 上任何见证的**第二分量必为零**，
  即见证全部住在第一因子的零因子结构里，第二因子只贡献一个「把分量系数杀掉」的 `0`。

## 机制

分量一：`P.eval (r,s) = (fst 分量在 r 的值, snd 分量在 s 的值)`（`eval_prod`）。
于是「对所有 `(r,s)`（`r ∉ {0,1}`）取零」迫使**两个分量各在一个无限集上取零**：
第一分量在无限集 `R ∖ {0,1}` 上取零，第二分量在**全部** `S` 上取零（因为 `r₀ ∉ {0,1}` 可任选）。
两个无限集各自把对应分量压成零多项式。`ZMod 4 × ℤ` 的见证之所以逃得掉，是因为
`ZMod 4` 只给两个「非零」点不行——它的第一分量在**全部** `ZMod 4` 上取零（`2·(c²−c) = 0`），
而第二分量恒为 `0`；即「周期零因子」让第一分量的零点集不是余有限，而是**全域**。

## 诚实边界

1. 只判 `{0,1}` 这一对点；一般 `a ≠ b` 未机检（`off_slice_kills_fst` 与
   `lift_holds_prod` 的 `r₀` 选取都钉在此对上）。
2. 一般定理要求**两个因子都是整环**；「一方非整环、另一方无限整环」是否成立**未判**
   （`ℝ[X]` 一类非整环因子仍是空白格）。
3. 未证明第四格的**充要判据**：只给「`ZMod 4 × ℤ` 失败 / 双无限整环积成立」两侧，
   中间的「何时失败」仍无分类。
4. `ZMod 4` 是具体见证载体；`ZMod p^k`（`k ≥ 2`）是否需要同形见证未机检。
5. 本模块不涉及 `√3` 清偿，不改动 `charpoly` 相关读数。
-/

open Polynomial

namespace MUFPF.ProdLiftAudit

/-! ## 一、分量求值：`P(r,s)` 拆成两个一元求值 -/

/-- ★★★★ `R × S` 上的多项式在 `(r,s)` 的值 = 两个投影分量各自的一元值。 -/
theorem eval_prod {R S : Type*} [CommRing R] [CommRing S]
    (P : Polynomial (R × S)) (r : R) (s : S) :
    P.eval (r, s) = ((P.map (RingHom.fst R S)).eval r, (P.map (RingHom.snd R S)).eval s) := by
  induction P using Polynomial.induction_on with
  | C a => simp
  | add p q hp hq => simp [hp, hq]
  | monomial n a ih =>
      simp
      rfl

theorem fst_map_eval {R S : Type*} [CommRing R] [CommRing S]
    (P : Polynomial (R × S)) (r : R) (s : S) :
    (P.eval (r, s)).1 = (P.map (RingHom.fst R S)).eval r := by
  rw [eval_prod]

theorem snd_map_eval {R S : Type*} [CommRing R] [CommRing S]
    (P : Polynomial (R × S)) (r : R) (s : S) :
    (P.eval (r, s)).2 = (P.map (RingHom.snd R S)).eval s := by
  rw [eval_prod]

/-- 取值归零 ⟺ 两个分量各自归零。 -/
theorem eval_eq_zero_iff {R S : Type*} [CommRing R] [CommRing S]
    (P : Polynomial (R × S)) (r : R) (s : S) :
    P.eval (r, s) = 0 ↔
      (P.map (RingHom.fst R S)).eval r = 0 ∧ (P.map (RingHom.snd R S)).eval s = 0 := by
  rw [eval_prod, Prod.ext_iff]
  simp

/-! ## 二、抬升的一般形式（两个无限整环） -/

/-- ★★★★ 无限整环上的「除两点外取零 ⟹ 恒零」——§210 的 `ℝ` 版本的一般化。 -/
theorem poly_eq_zero_of_vanishes_off_gen {R : Type*} [CommRing R] [IsDomain R] [Infinite R]
    (a b : R) (P : Polynomial R) (h : ∀ t : R, t ≠ a → t ≠ b → P.eval t = 0) : P = 0 := by
  have hQ : P * (X - C a) * (X - C b) = 0 := by
    refine Polynomial.funext fun t => ?_
    have hz : (P * (X - C a) * (X - C b)).eval t = 0 := by
      simp only [eval_mul, eval_sub, eval_X, eval_C]
      by_cases h1 : t = a
      · rw [h1]; ring
      · by_cases h2 : t = b
        · rw [h2]; ring
        · rw [h t h1 h2]; ring
    simpa using hz
  have ha : (X - C a : Polynomial R) ≠ 0 := (monic_X_sub_C a).ne_zero
  have hb : (X - C b : Polynomial R) ≠ 0 := (monic_X_sub_C b).ne_zero
  rcases mul_eq_zero.mp hQ with h1 | h1
  · rcases mul_eq_zero.mp h1 with h2 | h2
    · exact h2
    · exact absurd h2 ha
  · exact absurd h1 hb

/-- §210 的 `ℝ` 版本是本条的特例（不是重复，而是被包含）。 -/
theorem vanishes_off_gen_subsumes (a b : ℝ) (P : Polynomial ℝ)
    (h : ∀ t : ℝ, t ≠ a → t ≠ b → P.eval t = 0) : P = 0 :=
  poly_eq_zero_of_vanishes_off_gen a b P h

/-- ★★★★ 固定一条切片 `r = c`：整条切片取零 ⟹ 第二分量恒零。 -/
theorem one_slice_kills_snd {R S : Type*} [CommRing R] [CommRing S] [IsDomain S] [Infinite S]
    (r : R) (P : Polynomial (R × S)) (h : ∀ s : S, P.eval (r, s) = 0) :
    P.map (RingHom.snd R S) = 0 := by
  refine Polynomial.funext fun s => ?_
  have hz : (P.map (RingHom.snd R S)).eval s = (P.eval (r, s)).2 := (snd_map_eval P r s).symm
  rw [hz, h s]
  simp

/-- ★★★★ 固定一条切片 `s = c`：在 `R ∖ {0,1}` 上取零 ⟹ 第一分量恒零。 -/
theorem off_slice_kills_fst {R S : Type*} [CommRing R] [CommRing S] [IsDomain R] [Infinite R]
    (s : S) (P : Polynomial (R × S)) (h : ∀ r : R, r ≠ 0 → r ≠ 1 → P.eval (r, s) = 0) :
    P.map (RingHom.fst R S) = 0 := by
  have h2 : ∀ t : R, t ≠ 0 → t ≠ 1 → (P.map (RingHom.fst R S)).eval t = 0 := by
    intro t ht0 ht1
    have hz : (P.map (RingHom.fst R S)).eval t = (P.eval (t, s)).1 := (fst_map_eval P t s).symm
    rw [hz, h t ht0 ht1]
    simp
  exact poly_eq_zero_of_vanishes_off_gen 0 1 _ h2

/-- ★★★★★ 两个无限整环之积上，除 `{0}×S ∪ {1}×S` 外取零 ⟹ 恒零。 -/
theorem lift_holds_prod {R S : Type*} [CommRing R] [CommRing S]
    [IsDomain R] [Infinite R] [IsDomain S] [Infinite S]
    (P : Polynomial (R × S)) (h : ∀ r : R, ∀ s : S, r ≠ 0 → r ≠ 1 → P.eval (r, s) = 0) :
    P = 0 := by
  have hfst : P.map (RingHom.fst R S) = 0 :=
    off_slice_kills_fst (0 : S) P (fun r h0 h1 => h r 0 h0 h1)
  have hex : ∃ r₀ : R, r₀ ≠ 0 ∧ r₀ ≠ 1 := by
    by_contra hcon
    push Not at hcon
    have hsub : (Set.univ : Set R) ⊆ ({0, 1} : Set R) := by
      intro x _
      have hx := hcon x
      by_cases h0 : x = 0
      · simp [h0]
      · have h1 := hx h0
        simp [h1]
    have hfin : (Set.univ : Set R).Finite :=
      Set.Finite.subset (Set.toFinite ({0, 1} : Set R)) hsub
    have hfR : Finite R := Set.finite_univ_iff.1 hfin
    exact Finite.not_infinite hfR ‹Infinite R›
  obtain ⟨r₀, hr₀⟩ := hex
  have hsnd : P.map (RingHom.snd R S) = 0 :=
    one_slice_kills_snd r₀ P (fun s => h r₀ s hr₀.1 hr₀.2)
  have hcoe : ∀ n, P.coeff n = 0 := by
    intro n
    have h1 := congrArg (fun p => Polynomial.coeff p n) hfst
    have h2 := congrArg (fun p => Polynomial.coeff p n) hsnd
    simp only [Polynomial.coeff_map, Polynomial.coeff_zero] at h1 h2
    refine Prod.ext ?_ ?_
    · simpa using h1
    · simpa using h2
  exact Polynomial.ext (fun n => by rw [hcoe n, Polynomial.coeff_zero])

/-! ## 三、`ℝ × ℝ`：抬升成立，尽管它非整环 -/

/-- ★★★★★ 第四格开口的直接答复：`ℝ × ℝ` 上抬升**成立**。 -/
theorem lift_holds_prod_real (P : Polynomial (ℝ × ℝ))
    (h : ∀ r s : ℝ, r ≠ 0 → r ≠ 1 → P.eval (r, s) = 0) : P = 0 :=
  lift_holds_prod P h

theorem no_witness_over_real_prod :
    ¬ ∃ P : Polynomial (ℝ × ℝ), P ≠ 0 ∧
      ∀ r s : ℝ, r ≠ 0 → r ≠ 1 → P.eval (r, s) = 0 := by
  rintro ⟨P, hP, hv⟩
  exact hP (lift_holds_prod_real P hv)

/-- `ℝ × ℝ` 非整环：`(1,0)·(0,1) = 0`。 -/
theorem real_prod_not_domain : ¬ IsDomain (ℝ × ℝ) := by
  intro h
  have hz : ((1, 0) : ℝ × ℝ) * (0, 1) = 0 := by simp
  rcases mul_eq_zero.mp hz with h1 | h1
  · have h2 : (1 : ℝ) = 0 := by simpa using congrArg Prod.fst h1
    exact one_ne_zero h2
  · have h2 : (1 : ℝ) = 0 := by simpa using congrArg Prod.snd h1
    exact one_ne_zero h2

/-! ## 四、`ZMod 4 × ℝ` 上见证的机制：第二分量被迫为零 -/

/-- ★★★★ `ZMod 4 × ℝ` 上任何见证的**第二分量恒零**：见证只住在第一因子的零因子结构里。 -/
theorem zmod4_prod_witness_snd_zero (P : Polynomial (ZMod 4 × ℝ))
    (h : ∀ t : ZMod 4 × ℝ, t ≠ 0 → t ≠ 1 → P.eval t = 0) :
    P.map (RingHom.snd (ZMod 4) ℝ) = 0 := by
  refine one_slice_kills_snd (2 : ZMod 4) P ?_
  intro s
  refine h (2, s) ?_ ?_
  · intro hh
    have h1 : (2 : ZMod 4) = 0 := congrArg Prod.fst hh
    revert h1
    decide
  · intro hh
    have h1 : (2 : ZMod 4) = 1 := congrArg Prod.fst hh
    revert h1
    decide

/-! ## 五、总判定：无限 + 非整环不足以决定成败 -/

/-- ★★★★★ 「无限 + 非整环」不是判据：同前提下两种相反结论并存。 -/
theorem infinite_nondomain_not_enough :
    (¬ IsDomain (ℝ × ℝ))
      ∧ (∀ P : Polynomial (ℝ × ℝ),
          (∀ r s : ℝ, r ≠ 0 → r ≠ 1 → P.eval (r, s) = 0) → P = 0)
      ∧ ¬ (∀ P : Polynomial (ZMod 4 × ℤ),
            (∀ t : ZMod 4 × ℤ, t ≠ 0 → t ≠ 1 → P.eval t = 0) → P = 0) :=
  ⟨real_prod_not_domain, lift_holds_prod_real,
    MUFPF.LiftBoundaryFourthCell.lift_fails_prod_infinite ℤ⟩

end MUFPF.ProdLiftAudit
