/-
# `SignCosetSplit`（§182，第 233 批）：`Kˣ = H ⊔ (−1)H`——`±` 商的基数不再依赖 `−1 ∉ S`

## 定位

§178 给指数 2（`H.index = 2`），§180 把 `S` 与 `Kˣ/±` 升成等价但**只在 `−1 ∉ S`**，
§181 的统一计数函数因此对奇特征档仍带 `hneg`：`|Kˣ/±| = (q−1)/2` 只在截面情形有机检来源
（§181.6-4 原样挂账）。本批把这条前提**去掉**。

关键观察：`|Kˣ/±| = (q−1)/2` 与 `S` 无关，它是「`±` 作用自由」的纯群论后果——
对合 `z ↦ −z` 无不动点（`−1 ≠ 1`）时，每个 `±` 类恰两点。于是：

  `Kˣ ≃ Kˣ/± × Bool`    ⇒    `|Kˣ/±| · 2 = |Kˣ| = q − 1`

不等同于 §180 的「`S` 是商的一组代表」（那只在 `−1 ∉ S` 成立），而是**任何**奇特征域都成立的
计数事实。由此 `orbitCount` 的奇特征档**不再需要 `hneg`**。

## 两段内容

1. **群层分解**（`§182.2`）：`−1 ∉ H` 时 `z ∈ H` 与 `−z ∈ H` 恰好一支成立（陪集互补），
   故 `H ≠ ⊤`，且 `|Kˣ| = 2|H|`、`|H|·2 = q−1`——与 §178 的指数 2 互证（同一结论两条路）。
2. **商侧分裂**（`§182.3`）：显式造 `Quotient (unitSqSetoid K) × Bool ≃ Kˣ`（每类取一个 `choose` 代表，
   `Bool` 区分 `rep` 与 `−rep`），得 `|Kˣ/±| · 2 = |Kˣ|`，从而 `|Kˣ/±| = (q−1)/2`，
   再抬成 `orbitCount K = 3 + (p^n − 1)/2`（**无 `hneg`**）。

## 诚实边界（§182.6）

- 分裂等价靠 `Classical.choose` 选代表，`noncomputable`，无显式公式（同 §180.6-1）；
- `Bool` 的第二分量不是群里定义的 `±` 记号，只是「代表 / 代表取负」的标签，
  **没有**造 `ℤ/2` 作用、轨道、稳定子等 `MulAction` 结构；「自由」在此是「无不动点」的等价说法；
- 商**群**结构（`Kˣ/H ≅ ℤ/2`）仍未做，本批到集合层计数；
- 特征 2 档不在本批范围（由 §180／§181 的退化处理覆盖）。
-/

import MUFPFormalization.OrbitCountParam
import MUFPFormalization.SquareSectionEquiv
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SquareImageHalf
open MUFPF.SquarePairDichotomy
open MUFPF.SquareSectionEquiv
open MUFPF.CharTwoCollapse
open MUFPF.FullInvariantImage
open MUFPF.CharPBridge
open MUFPF.NegOneSquare
open MUFPF.OrbitCountParam
open MUFPF.FieldOrbitComplete

namespace MUFPF.SignCosetSplit

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 基本改写：单位取负的取值 -/

/-- ★★★ `(-z : Kˣ)` 的取值是 `-(z : K)`。 -/
theorem val_neg_unit (z : Kˣ) : ((-z : Kˣ) : K) = -(z : K) := by
  simp

/-- ★★★ 单位上的双重取负。 -/
theorem neg_neg_unit (z : Kˣ) : -(-z) = z := by
  apply Units.ext
  simp

/-! ## 2. 群层分解：`z ∈ H` 与 `-z ∈ H` 恰好一支 -/

/-- ★★★★★ `-1 ∉ H` 时陪集互补：`-z ∈ H ↔ z ∉ H`。 -/
theorem neg_mem_sqSubgroup_iff_not (h2 : (2 : K) ≠ 0)
    (hH : (-1 : Kˣ) ∉ sqSubgroup K) (z : Kˣ) :
    (-z ∈ sqSubgroup K) ↔ z ∉ sqSubgroup K := by
  have hm := Subgroup.mul_mem_iff_of_index_two (sqSubgroup_index_eq_two (K := K) h2)
    (a := (-1 : Kˣ)) (b := z)
  have hcoe : ((-1 : Kˣ) * z) = -z := by
    apply Units.ext
    rw [Units.val_mul]
    simp
  rw [← hcoe, hm]
  simp [hH]

/-- ★★★★ 陪集覆盖：每个单位要么自己是平方，要么取负后是平方。 -/
theorem neg_or_mem (h2 : (2 : K) ≠ 0) (hH : (-1 : Kˣ) ∉ sqSubgroup K) (z : Kˣ) :
    z ∈ sqSubgroup K ∨ -z ∈ sqSubgroup K := by
  by_cases hz : z ∈ sqSubgroup K
  · exact Or.inl hz
  · exact Or.inr ((neg_mem_sqSubgroup_iff_not (K := K) h2 hH z).2 hz)

/-- ★★★★ 陪集不相交：`z` 与 `-z` 不能同时在 `H` 里。 -/
theorem not_mem_and_neg_mem (h2 : (2 : K) ≠ 0) (hH : (-1 : Kˣ) ∉ sqSubgroup K) (z : Kˣ) :
    ¬ (z ∈ sqSubgroup K ∧ -z ∈ sqSubgroup K) := by
  rintro ⟨h1, h2'⟩
  exact (neg_mem_sqSubgroup_iff_not (K := K) h2 hH z).1 h2' h1

/-- ★★★ `-1 ∉ H` ⟹ `H ≠ ⊤`（真子群）。 -/
theorem sqSubgroup_ne_top (hH : (-1 : Kˣ) ∉ sqSubgroup K) : sqSubgroup K ≠ ⊤ := by
  intro h
  exact hH (h ▸ Subgroup.mem_top (-1))

/-- ★★★★★ `|Kˣ| = 2·|H|`——指数 2 的基数形态（陪集路的独立表述）。 -/
theorem card_units_eq_two_mul (h2 : (2 : K) ≠ 0) :
    Nat.card Kˣ = 2 * Nat.card ↥(sqSubgroup K) := by
  have hc := (sqSubgroup K).card_mul_index
  rw [sqSubgroup_index_eq_two (K := K) h2] at hc
  omega

/-- ★★★★★ `|H|·2 = q − 1`——与 §177 的 `|S|` 闭式同值，但走的是群侧。 -/
theorem sqSubgroup_card_mul_two (h2 : (2 : K) ≠ 0) :
    Nat.card ↥(sqSubgroup K) * 2 = Fintype.card K - 1 := by
  have hc := (sqSubgroup K).card_mul_index
  rw [sqSubgroup_index_eq_two (K := K) h2, card_units_nat_eq] at hc
  omega

/-! ## 3. `±` 商的分裂：每类恰两点 -/

/-- ★★★★ 每个单位与它的相反数同类。 -/
theorem r_neg (z : Kˣ) : (unitSqSetoid K).r z (-z) := by
  rw [unitSqSetoid_r]
  exact Or.inr (by rw [val_neg_unit, neg_neg])

/-- ★★★★ 同类只有两种可能：相同或互为相反数。 -/
theorem eq_or_eq_neg_of_r {z w : Kˣ} (hr : (unitSqSetoid K).r z w) :
    w = z ∨ w = -z := by
  rcases hr with h | h
  · exact Or.inl h.symm
  · refine Or.inr ?_
    apply Units.ext
    rw [val_neg_unit]
    rw [h, neg_neg]

/-- 每个 `±` 类的一个代表（`Classical.choose`，无显式公式）。 -/
noncomputable def classRep (q : Quotient (unitSqSetoid K)) : Kˣ :=
  Classical.choose (Quotient.exists_rep q)

/-- 代表确实落在该类里。 -/
theorem classRep_mk (q : Quotient (unitSqSetoid K)) :
    Quotient.mk (unitSqSetoid K) (classRep (K := K) q) = q :=
  Classical.choose_spec (Quotient.exists_rep q)

/-- 分裂映射：`(类, Bool)` ↦ 代表或其相反数。 -/
noncomputable def signSplit (q : Quotient (unitSqSetoid K)) (b : Bool) : Kˣ :=
  cond b (-(classRep (K := K) q)) (classRep (K := K) q)

/-- ★★★★ 分裂映射满射：任一单位由其类和「是否需要取负」唯一确定来源。 -/
theorem signSplit_surjective :
    Function.Surjective (fun p : Quotient (unitSqSetoid K) × Bool =>
      signSplit (K := K) p.1 p.2) := by
  intro z
  set q : Quotient (unitSqSetoid K) := Quotient.mk (unitSqSetoid K) z with hq
  have hr : (unitSqSetoid K).r (classRep (K := K) q) z := by
    apply Quotient.exact
    rw [classRep_mk, hq]
  rcases eq_or_eq_neg_of_r (K := K) hr with h | h
  · refine ⟨(q, false), ?_⟩
    simp [signSplit, h]
  · refine ⟨(q, true), ?_⟩
    simp [signSplit, h]

/-- ★★★★★ 分裂映射单射（`−1 ≠ 1` 时无不动点，`Bool` 两支不重） 。 -/
theorem signSplit_injective (hne : (-1 : K) ≠ 1) :
    Function.Injective (fun p : Quotient (unitSqSetoid K) × Bool =>
      signSplit (K := K) p.1 p.2) := by
  rintro ⟨q1, b1⟩ ⟨q2, b2⟩ h
  have hrep1 := classRep_mk (K := K) q1
  have hrep2 := classRep_mk (K := K) q2
  cases b1 <;> cases b2 <;> simp only [signSplit, Bool.cond_false, Bool.cond_true] at h
  · have hq : q1 = q2 := by rw [← hrep1, ← hrep2, h]
    subst hq
    rfl
  · have hr : (unitSqSetoid K).r (classRep (K := K) q1) (classRep (K := K) q2) :=
      Or.inr (by simpa using congrArg Units.val h)
    have hq : q1 = q2 := by rw [← hrep1, ← hrep2]; exact Quotient.sound hr
    subst hq
    have hone : (1 : Kˣ) = -1 := by
      have := congrArg (fun t : Kˣ => t * (classRep (K := K) q1)⁻¹) h
      simpa using this
    have hv : (-1 : K) = 1 := by
      have h1 : (1 : K) = (-1 : K) := by simpa using congrArg Units.val hone
      exact h1.symm
    exact absurd hv hne
  · have hr : (unitSqSetoid K).r (classRep (K := K) q1) (classRep (K := K) q2) :=
      Or.inr (by
        have hv : -((classRep (K := K) q1 : Kˣ) : K) = ((classRep (K := K) q2 : Kˣ) : K) := by
          simpa using congrArg Units.val h
        rw [← hv, neg_neg])
    have hq : q1 = q2 := by rw [← hrep1, ← hrep2]; exact Quotient.sound hr
    subst hq
    have hone : (-1 : Kˣ) = 1 := by
      have := congrArg (fun t : Kˣ => t * (classRep (K := K) q1)⁻¹) h
      simpa using this
    exact absurd (by simpa using congrArg Units.val hone) hne
  · have hq : q1 = q2 := by
      have h2' : -(classRep (K := K) q1) = -(classRep (K := K) q2) := h
      have h3 : classRep (K := K) q1 = classRep (K := K) q2 := neg_inj.mp h2'
      rw [← hrep1, ← hrep2]
      exact congrArg (fun t : Kˣ => Quotient.mk (unitSqSetoid K) t) h3
    subst hq
    rfl

/-- ★★★★★ `Kˣ/± × Bool ≃ Kˣ`——`±` 商的分裂等价。 -/
noncomputable def signSplitEquiv (hne : (-1 : K) ≠ 1) :
    Quotient (unitSqSetoid K) × Bool ≃ Kˣ :=
  Equiv.ofBijective _ ⟨signSplit_injective (K := K) hne, signSplit_surjective (K := K)⟩

/-- ★★★★★ `|Kˣ/±| · 2 = |Kˣ|`——`±` 作用自由的计数后果（**不假设 `−1 ∉ S`**）。 -/
theorem signQuotient_mul_two (hne : (-1 : K) ≠ 1) :
    Nat.card (Quotient (unitSqSetoid K)) * 2 = Nat.card Kˣ := by
  have hb : Nat.card Bool = 2 := by simp
  have h := Nat.card_congr (signSplitEquiv (K := K) hne)
  rw [Nat.card_prod, hb] at h
  exact h

/-- ★★★★★ 奇特征下 `|Kˣ/±| = (q−1)/2`——**去掉 §180 的 `−1 ∉ S` 前提**。 -/
theorem signQuotient_ncard_eq_half_of_ne_two (h2 : (2 : K) ≠ 0) :
    Nat.card (Quotient (unitSqSetoid K)) = (Fintype.card K - 1) / 2 := by
  have hne : (-1 : K) ≠ 1 := fun h => h2 (neg_one_eq_one_iff_two_eq_zero.mp h)
  have hmul := signQuotient_mul_two (K := K) hne
  rw [card_units_nat_eq] at hmul
  have hdvd : 2 ∣ Fintype.card K - 1 :=
    ⟨Nat.card (Quotient (unitSqSetoid K)), by rw [mul_comm]; exact hmul.symm⟩
  have h1 : ((Fintype.card K - 1) / 2) * 2 = Fintype.card K - 1 := Nat.div_mul_cancel hdvd
  omega

/-! ## 4. 统一计数函数的奇特征档（无 `hneg`） -/

/-- ★★★★★ `orbitCount` 的奇特征档闭式：**不带 `−1 ∉ S`**（§181.6-3／§181.6-4 的闭合）。 -/
theorem orbitCount_odd_general (p : ℕ) (hc : CharP K p) (hp2 : p ≠ 2) :
    ∃ n : ℕ+, orbitCount K = 3 + (p ^ (n : ℕ) - 1) / 2 := by
  obtain ⟨n, -, hn⟩ := card_eq_pow_prime_of_charP (K := K) p hc
  refine ⟨n, ?_⟩
  have h2 : (2 : K) ≠ 0 := two_ne_zero_of_charP_ne_two (K := K) hp2
  have hq := signQuotient_ncard_eq_half_of_ne_two (K := K) h2
  rw [orbitCount, hq, hn]

/-- ★★★★ 奇特征两档一致：`orbitCount` 的闭式与 §181 截面情形同值。 -/
theorem orbitCount_odd_general_eq_section (p : ℕ) (hc : CharP K p) (hp2 : p ≠ 2)
    (hneg : (-1 : K) ∉ sqImageSet K) :
    ∃ n : ℕ+, orbitCount K = 3 + (p ^ (n : ℕ) - 1) / 2 ∧
      Nat.card (Quotient (ms K)) = orbitCount K := by
  obtain ⟨n, hn⟩ := orbitCount_odd_general (K := K) p hc hp2
  exact ⟨n, hn, (orbitCount_eq_orbit_space_ncard (K := K) p hc hp2 hneg).symm⟩

/-! ## 5. 判决 -/

/-- ★★★★★ 七合取判决：陪集互补 / 覆盖 / 不相交 / `H ≠ ⊤` / `|Kˣ| = 2|H|` /
`|Kˣ/±|·2 = |Kˣ|` / 奇档无前提闭式。 -/
theorem sign_coset_split_verdict :
    (∀ (_h2 : (2 : K) ≠ 0) (_hH : (-1 : Kˣ) ∉ sqSubgroup K) (z : Kˣ),
      (-z ∈ sqSubgroup K ↔ z ∉ sqSubgroup K)) ∧
    (∀ (_h2 : (2 : K) ≠ 0) (_hH : (-1 : Kˣ) ∉ sqSubgroup K) (z : Kˣ),
      z ∈ sqSubgroup K ∨ -z ∈ sqSubgroup K) ∧
    (∀ (_h2 : (2 : K) ≠ 0) (_hH : (-1 : Kˣ) ∉ sqSubgroup K) (z : Kˣ),
      ¬ (z ∈ sqSubgroup K ∧ -z ∈ sqSubgroup K)) ∧
    (∀ (_hH : (-1 : Kˣ) ∉ sqSubgroup K), sqSubgroup K ≠ ⊤) ∧
    (∀ (_h2 : (2 : K) ≠ 0),
      Nat.card Kˣ = 2 * Nat.card ↥(sqSubgroup K)) ∧
    (∀ (_hne : (-1 : K) ≠ 1),
      Nat.card (Quotient (unitSqSetoid K)) * 2 = Nat.card Kˣ) ∧
    (∀ (p : ℕ) (_hc : CharP K p) (_hp2 : p ≠ 2),
      ∃ n : ℕ+, orbitCount K = 3 + (p ^ (n : ℕ) - 1) / 2) :=
  ⟨fun h2 hH z => neg_mem_sqSubgroup_iff_not h2 hH z,
   fun h2 hH z => neg_or_mem h2 hH z,
   fun h2 hH z => not_mem_and_neg_mem h2 hH z,
   fun hH => sqSubgroup_ne_top hH,
   fun h2 => card_units_eq_two_mul h2,
   fun hne => signQuotient_mul_two hne,
   fun p hc hp2 => orbitCount_odd_general p hc hp2⟩

end MUFPF.SignCosetSplit
