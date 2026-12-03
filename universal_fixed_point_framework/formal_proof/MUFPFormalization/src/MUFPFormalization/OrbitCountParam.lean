/-
# `OrbitCountParam`（§181，第 232 批）：`3 + k` 两档收尾——统一计数函数、奇特征 `n` 唯一、特征 2 商等价

## 定位

§177–§180 把 `k` 的对象、基数、截面性逐条机检，§179 把 `n` 的唯一性收口，但三处尾巴仍开：

1. §179.6-3：奇特征档 `3 + (p^n − 1)/2` 里的 `n` 唯一性没单独写（只写了特征 2 档 `2^n + 2`）；
2. §180.6-4：特征 2 下只知道「关系退化为相等」，没给 `Kˣ ≃ Quotient` 的类型级等价，也没给它的基数；
3. 两档闭式写在同一对象 `Nat.card (Quotient (ms K))` 的两条互不相干的定理里，
   「同一计数函数、两个分支」的形态不成立。

本批三件一并收，并**订正 §180.6-2 的一条失实记录**（见 §181.6）。

## 诚实边界（§181.6）

- `2^n + 2` 与 `3 + (p^n − 1)/2` 现在同是 `orbitCount` 的值，但**奇特征一支带 `−1 ∉ S` 前提**
  （`|Kˣ/±| = (q−1)/2` 的一般证明要「`±` 作用自由 ⇒ 纤维两点」，本批未写）；
- `∃! n` 仍是 `∃!`，未升成可计算函数（同 §179.6-1 挂账）；
- `orbitCount` 与 §143 的 `ms` 商是否**定义上**相等（而非仅基数相等）未证。
-/

import MUFPFormalization.CardPowerUniqueness
import MUFPFormalization.SquareSectionEquiv
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SquareImageShape
open MUFPF.SquarePairDichotomy
open MUFPF.SquareImageHalf
open MUFPF.SquareSectionEquiv
open MUFPF.FullInvariantImage
open MUFPF.SquareRootExistence
open MUFPF.NegOneSquare
open MUFPF.CharPBridge
open MUFPF.FieldOrbitComplete

namespace MUFPF.OrbitCountParam

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 统一计数函数 -/

/-- 统一计数：`3 + |Kˣ/±|`——不分档、不引用 `CharP` 的单一函数。 -/
noncomputable def orbitCount (K : Type u) [Field K] [Fintype K] [DecidableEq K] : ℕ :=
  3 + Nat.card (Quotient (unitSqSetoid K))

/-! ## 2. 特征 2：`Kˣ ≃ Kˣ/±`（关系退化为相等 ⟹ 商就是自己） -/

/-- ★★★★ 特征 2 下 `±` 商与 `Kˣ` 等价。 -/
noncomputable def charTwoQuotientEquiv (h2 : (2 : K) = 0) :
    Kˣ ≃ Quotient (unitSqSetoid K) :=
  Equiv.ofBijective (fun z => Quotient.mk (unitSqSetoid K) z)
    ⟨fun _z _w h => (unitSqSetoid_r_iff_eq_of_char_two h2).mp (Quotient.exact h),
     fun q => Quotient.inductionOn q (fun z => ⟨z, rfl⟩)⟩

/-- ★★★★ 特征 2 下商基数 `= |K| − 1`。 -/
theorem signQuotient_ncard_char_two (h2 : (2 : K) = 0) :
    Nat.card (Quotient (unitSqSetoid K)) = Fintype.card K - 1 := by
  have h := Nat.card_congr (charTwoQuotientEquiv (K := K) h2)
  rw [← h, card_units_nat_eq]

/-- ★★★★ `orbitCount` 的特征 2 档：`2^n + 2`。 -/
theorem orbitCount_char_two (hc : CharP K 2) :
    ∃ n : ℕ+, orbitCount K = 2 ^ (n : ℕ) + 2 := by
  haveI : CharP K 2 := hc
  obtain ⟨n, hn⟩ := card_eq_two_pow_of_charP_two (K := K) hc
  refine ⟨n, ?_⟩
  have h2 : (2 : K) = 0 := two_eq_zero_of_charP_two (K := K)
  have hq := signQuotient_ncard_char_two (K := K) h2
  rw [orbitCount, hq, hn]
  have hpos : 0 < 2 ^ (n : ℕ) := pow_pos (by norm_num) _
  omega

/-! ## 3. 奇特征档：`3 + (p^n − 1)/2` 的 `n` 唯一 -/

/-- ★★★ `p` 奇素时 `p^m − 1` 为偶数。 -/
theorem odd_pow_sub_one_even {p : ℕ} (hp : p.Prime) (h2 : p ≠ 2) (m : ℕ) :
    Even (p ^ m - 1) := by
  have hodd : Odd p := hp.odd_of_ne_two h2
  obtain ⟨k, hk⟩ : Odd (p ^ m) := hodd.pow
  exact ⟨k, by omega⟩

/-- ★★★★ 「除 2 后相等」⟹ 幂相等（`p` 奇素）。 -/
theorem pow_eq_of_div_two_eq {p : ℕ} (hp : p.Prime) (h2 : p ≠ 2) {m n : ℕ}
    (h : (p ^ m - 1) / 2 = (p ^ n - 1) / 2) : p ^ m = p ^ n := by
  have hm : p ^ m - 1 = 2 * ((p ^ m - 1) / 2) := by
    rw [mul_comm, Nat.div_mul_cancel (even_iff_two_dvd.mp (odd_pow_sub_one_even hp h2 m))]
  have hn : p ^ n - 1 = 2 * ((p ^ n - 1) / 2) := by
    rw [mul_comm, Nat.div_mul_cancel (even_iff_two_dvd.mp (odd_pow_sub_one_even hp h2 n))]
  have hcast : 2 * ((p ^ m - 1) / 2) = 2 * ((p ^ n - 1) / 2) := by rw [h]
  rw [← hm, ← hn] at hcast
  have hm1 : 0 < p ^ m := pow_pos (Nat.Prime.pos hp) m
  have hn1 : 0 < p ^ n := pow_pos (Nat.Prime.pos hp) n
  omega

/-- ★★★★★ 奇特征档 `n` 唯一：`3 + (p^n − 1)/2` 里的 `n` 是唯一的。 -/
theorem orbit_count_odd_unique (p : ℕ) (hc : CharP K p) (hp2 : p ≠ 2) :
    ∃! n : ℕ+, Nat.card (Quotient (ms K)) = 3 + (p ^ (n : ℕ) - 1) / 2 := by
  obtain ⟨n, hn⟩ := orbit_space_ncard_of_charP_odd (K := K) p hc hp2
  obtain ⟨-, hpprime, -⟩ := card_eq_pow_prime_of_charP (K := K) p hc
  refine ⟨n, hn, ?_⟩
  intro m hm
  have h1 : 3 + (p ^ (m : ℕ) - 1) / 2 = 3 + (p ^ (n : ℕ) - 1) / 2 := by rw [← hm, hn]
  have h2 : (p ^ (m : ℕ) - 1) / 2 = (p ^ (n : ℕ) - 1) / 2 := Nat.add_left_cancel h1
  have h3 : p ^ (m : ℕ) = p ^ (n : ℕ) := pow_eq_of_div_two_eq hpprime hp2 h2
  exact Subtype.ext (Nat.pow_right_injective hpprime.two_le h3)

/-! ## 4. `orbitCount` 的奇特征档（截面情形） -/

/-- ★★★★ `orbitCount` 在 `−1 ∉ S` 时为 `3 + (p^n − 1)/2`——与 §169 的轨道空间闭式同值。 -/
theorem orbitCount_odd_of_section (p : ℕ) (hc : CharP K p) (hp2 : p ≠ 2)
    (hneg : (-1 : K) ∉ sqImageSet K) :
    ∃ n : ℕ+, orbitCount K = 3 + (p ^ (n : ℕ) - 1) / 2 := by
  haveI : CharP K p := hc
  obtain ⟨n, hn⟩ := card_eq_pow_prime_of_charP (K := K) p hc
  refine ⟨n, ?_⟩
  have h2 : (2 : K) ≠ 0 := two_ne_zero_of_charP_ne_two (K := K) hp2
  have hq := signQuotient_ncard_eq_half (K := K) h2 hneg
  rw [orbitCount, hq, hn.2]

/-! ## 5. `−1 ∈ S` 时：商关系细分 `H` 的成员判定 -/

/-- ★★★★ `−1 ∈ S` 时同一 `±` 类的两元在 `H` 里同进同出（商无法区分「谁在 `S` 里」）。 -/
theorem r_imp_mem_iff (h : (-1 : K) ∈ sqImageSet K) {z w : Kˣ}
    (hr : (unitSqSetoid K).r z w) : (z ∈ sqSubgroup K ↔ w ∈ sqSubgroup K) := by
  rcases hr with rfl | hr
  · exact Iff.rfl
  · rw [← mem_sqImageSet_iff_mem_sqSubgroup z, ← mem_sqImageSet_iff_mem_sqSubgroup w,
      hr, neg_mem_sqImageSet_iff_of_neg_one_mem h (w : K)]

/-! ## 6. 两条通道同值：商侧计数 = 轨道枚举侧计数 -/

/-- ★★★★★ `orbitCount`（`±` 商侧）与 §168 的轨道空间基数（`ms` 枚举侧）同值——
两条彼此独立的通道在数值层打上等号。 -/
theorem orbitCount_eq_orbit_space_ncard (p : ℕ) (hc : CharP K p) (hp2 : p ≠ 2)
    (hneg : (-1 : K) ∉ sqImageSet K) :
    orbitCount K = Nat.card (Quotient (ms K)) := by
  have h2 : (2 : K) ≠ 0 := two_ne_zero_of_charP_ne_two (K := K) hp2
  have hq := signQuotient_ncard_eq_half (K := K) h2 hneg
  have hs := sqImageSet_ncard_eq_half (K := K) h2
  have h3 := orbit_space_ncard_eq_three_add_sqImageSet (K := K)
  rw [orbitCount, hq, h3, Nat.card_coe_set_eq, hs]

/-! ## 7. 判决 -/

/-- ★★★★★ 六合取判决：特征 2 商等价 / 商基数 / 计数函数两档 / 奇档 `n` 唯一 / 成员同进同出 /
两条通道同值。 -/
theorem orbit_count_param_verdict :
    (∀ (_h2 : (2 : K) = 0), Nonempty (Kˣ ≃ Quotient (unitSqSetoid K))) ∧
    (∀ (_h2 : (2 : K) = 0),
      Nat.card (Quotient (unitSqSetoid K)) = Fintype.card K - 1) ∧
    (∀ (_hc : CharP K 2), ∃ n : ℕ+, orbitCount K = 2 ^ (n : ℕ) + 2) ∧
    (∀ (p : ℕ) (_hc : CharP K p) (_hp2 : p ≠ 2),
      ∃! n : ℕ+, Nat.card (Quotient (ms K)) = 3 + (p ^ (n : ℕ) - 1) / 2) ∧
    (∀ (_h : (-1 : K) ∈ sqImageSet K) {z w : Kˣ}, (unitSqSetoid K).r z w →
      (z ∈ sqSubgroup K ↔ w ∈ sqSubgroup K)) ∧
    (∀ (p : ℕ) (_hc : CharP K p) (_hp2 : p ≠ 2), (-1 : K) ∉ sqImageSet K →
      orbitCount K = Nat.card (Quotient (ms K))) :=
  ⟨fun h2 => ⟨charTwoQuotientEquiv h2⟩,
   fun h2 => signQuotient_ncard_char_two h2,
   fun hc => orbitCount_char_two hc,
   fun p hc hp2 => orbit_count_odd_unique p hc hp2,
   fun h _ _ hr => r_imp_mem_iff h hr,
   fun p hc hp2 hneg => orbitCount_eq_orbit_space_ncard p hc hp2 hneg⟩

end MUFPF.OrbitCountParam
