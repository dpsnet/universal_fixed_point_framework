/-
# `OrbitCountUnique`（§183，第 234 批）：`(p, n)` 联合唯一与 `orbitCount` 的参数决定

## 定位

`3 + k` 这条链走到 §182 时，计数函数、两档闭式、`n` 的单侧唯一都已机检，但参数账仍有三处裂口：

1. §181 的 `orbitCount_char_two` 与 §182 的 `orbitCount_odd_general` 都只给 `∃ n`——**`n` 在 orbitCount
   侧没有唯一性**（§181 的 `∃!` 是 `ms` 侧，§179 的 `∃!` 也是 `ms` 侧）；
2. §179 的 `card_pow_pair_unique` 是**逐分量**结论（`p = q ∧ m = n`），没有升成积类型上的 `∃!`；
3. 没有任何定理把「`orbitCount` 的读数」直接写成 `(p, n)` 的函数。

本批三处一起收：`∃! n` 两份（两档各一）、`∃! (p, n)` 一份、以及 `orbitCount` 的**参数决定式**
（`if p = 2 then 2^n + 2 else 3 + (p^n − 1)/2`）。至此 `orbitCount : 有限域 → ℕ` 的取值被
`(p, n)` 唯一决定，而 `(p, n)` 本身由域唯一决定——读数链闭合到「域 ↦ (p,n) ↦ 计数」两级函数。

## 诚实边界（§183.6）

- `∃!` 只在 `CharP`／素幂前提下列出，**没有**把 witness 提成可计算函数（`Classical.choose` 会带入
  非可计算性，与 §179.6-1 同一挂账）；
- `orbitCount` 本身仍非可计算（`Nat.card` + `Fintype`）；
- 参数决定式的两档仍按 `p = 2` 分支，**没有**合成单一代数式（两档的差 `1/2` 与 `+2` 不同源）；
- 商群结构、逐元平方判别两条空白不在本批范围。
-/

import MUFPFormalization.SignCosetSplit
import MUFPFormalization.CardPowerUniqueness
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
open MUFPF.SquareRootExistence
open MUFPF.NegOneSquare
open MUFPF.OrbitCountParam
open MUFPF.FieldOrbitComplete
open MUFPF.SignCosetSplit
open MUFPF.CardPowerUniqueness

namespace MUFPF.OrbitCountUnique

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. `orbitCount` 侧的指数唯一（两档各一） -/

/-- ★★★★★ 特征 2 档：`orbitCount K = 2^n + 2` 里的 `n` 唯一（`orbitCount` 侧，非 `ms` 侧）。 -/
theorem orbitCount_two_pow_unique (hc : CharP K 2) :
    ∃! n : ℕ+, orbitCount K = 2 ^ (n : ℕ) + 2 := by
  obtain ⟨n, hn⟩ := orbitCount_char_two (K := K) hc
  refine ⟨n, hn, ?_⟩
  intro m hm
  have h1 : 2 ^ (m : ℕ) + 2 = 2 ^ (n : ℕ) + 2 := hm.symm.trans hn
  have h2 : 2 ^ (m : ℕ) = 2 ^ (n : ℕ) := Nat.add_right_cancel h1
  exact Subtype.ext (Nat.pow_right_injective (le_refl 2) h2)

/-- ★★★★★ 奇特征档：`orbitCount K = 3 + (p^n − 1)/2` 里的 `n` 唯一（不含 `−1 ∉ S`）。 -/
theorem orbitCount_odd_pow_unique (p : ℕ) (hc : CharP K p) (hp2 : p ≠ 2) :
    ∃! n : ℕ+, orbitCount K = 3 + (p ^ (n : ℕ) - 1) / 2 := by
  obtain ⟨n, hn⟩ := orbitCount_odd_general (K := K) p hc hp2
  obtain ⟨-, hpprime, -⟩ := card_eq_pow_prime_of_charP (K := K) p hc
  refine ⟨n, hn, ?_⟩
  intro m hm
  have h1 : 3 + (p ^ (m : ℕ) - 1) / 2 = 3 + (p ^ (n : ℕ) - 1) / 2 := hm.symm.trans hn
  have h2 : (p ^ (m : ℕ) - 1) / 2 = (p ^ (n : ℕ) - 1) / 2 := Nat.add_left_cancel h1
  have h3 : p ^ (m : ℕ) = p ^ (n : ℕ) := pow_eq_of_div_two_eq hpprime hp2 h2
  exact Subtype.ext (Nat.pow_right_injective hpprime.two_le h3)

/-! ## 2. `(p, n)` 联合唯一（积类型 `∃!`） -/

/-- ★★★★ `(p, n)` 的一个见证：`p = ringChar K`。 -/
theorem prime_pow_pair_exists :
    ∃ pn : ℕ × ℕ+, Nat.Prime pn.1 ∧ Fintype.card K = pn.1 ^ ((pn.2 : ℕ)) := by
  obtain ⟨n, hp, hcard⟩ :=
    card_eq_pow_prime_of_charP (K := K) (ringChar K) (inferInstance : CharP K (ringChar K))
  exact ⟨(ringChar K, n), hp, hcard⟩

/-- ★★★★★ `(p, n)` 联合唯一：`|K| = p^n`（`p` 素、`n ≠ 0`）的参数对在积类型上唯一。 -/
theorem existsUnique_prime_pow_pair :
    ∃! pn : ℕ × ℕ+, Nat.Prime pn.1 ∧ Fintype.card K = pn.1 ^ ((pn.2 : ℕ)) := by
  obtain ⟨pn, hpn⟩ := prime_pow_pair_exists (K := K)
  refine ⟨pn, hpn, ?_⟩
  rintro ⟨q, n⟩ ⟨hq, hcard⟩
  obtain ⟨hpe, hne⟩ :=
    card_pow_pair_unique (K := K) hpn.1 hq pn.2.pos.ne' n.pos.ne' hpn.2 hcard
  exact Prod.ext hpe.symm (Subtype.ext hne.symm)

/-! ## 3. `orbitCount` 由 `(p, n)` 决定 -/

/-- ★★★★★ 参数决定式：`|K| = p^n`（`p` 素）时，读数只由 `(p, n)` 决定。 -/
theorem orbitCount_determined_by_pair (p n : ℕ) (hp : Nat.Prime p) (hn : n ≠ 0)
    (hcard : Fintype.card K = p ^ n) :
    orbitCount K = if p = 2 then 2 ^ n + 2 else 3 + (p ^ n - 1) / 2 := by
  have hc : CharP K p := charP_of_card_eq_prime_pow hp hn hcard
  by_cases hp2 : p = 2
  · subst hp2
    have h2z : (2 : K) = 0 := by
      haveI := hc
      exact two_eq_zero_of_charP_two (K := K)
    have hq : Nat.card (Quotient (unitSqSetoid K)) = Fintype.card K - 1 :=
      signQuotient_ncard_char_two (K := K) h2z
    have hpos : 0 < 2 ^ n := pow_pos (by norm_num) n
    have hmain : orbitCount K = 2 ^ n + 2 := by
      rw [orbitCount, hq, hcard]
      omega
    simpa using hmain
  · have h2 : (2 : K) ≠ 0 := two_ne_zero_of_charP_ne_two (K := K) hp2
    have hq := signQuotient_ncard_eq_half_of_ne_two (K := K) h2
    have hmain : orbitCount K = 3 + (p ^ n - 1) / 2 := by
      rw [orbitCount, hq, hcard]
    split_ifs
    exact hmain

/-- ★★★★ 同上，`(p, n)` 取唯一见证：读数 = `(p,n)` 的显函数。 -/
theorem orbitCount_reads_unique_pair :
    ∃ pn : ℕ × ℕ+, Nat.Prime pn.1 ∧ Fintype.card K = pn.1 ^ ((pn.2 : ℕ)) ∧
      orbitCount K = (if pn.1 = 2 then 2 ^ ((pn.2 : ℕ)) + 2
        else 3 + (pn.1 ^ ((pn.2 : ℕ)) - 1) / 2) := by
  obtain ⟨pn, hpn, -⟩ := existsUnique_prime_pow_pair (K := K)
  exact ⟨pn, hpn.1, hpn.2,
    orbitCount_determined_by_pair (K := K) pn.1 (pn.2 : ℕ) hpn.1 pn.2.pos.ne' hpn.2⟩

/-! ## 4. 判决 -/

/-- ★★★★★ 五合取判决：特征 2 指数唯一 / 奇特征指数唯一 / `(p,n)` 联合唯一 /
参数决定式 / 唯一见证下的读数式。 -/
theorem orbit_count_unique_verdict :
    (∀ (_hc : CharP K 2), ∃! n : ℕ+, orbitCount K = 2 ^ (n : ℕ) + 2) ∧
    (∀ (p : ℕ) (_hc : CharP K p) (_hp2 : p ≠ 2),
      ∃! n : ℕ+, orbitCount K = 3 + (p ^ (n : ℕ) - 1) / 2) ∧
    (∃! pn : ℕ × ℕ+, Nat.Prime pn.1 ∧ Fintype.card K = pn.1 ^ ((pn.2 : ℕ))) ∧
    (∀ (p n : ℕ) (_hp : Nat.Prime p) (_hn : n ≠ 0), Fintype.card K = p ^ n →
      orbitCount K = if p = 2 then 2 ^ n + 2 else 3 + (p ^ n - 1) / 2) ∧
    (∃ pn : ℕ × ℕ+, Nat.Prime pn.1 ∧ Fintype.card K = pn.1 ^ ((pn.2 : ℕ)) ∧
      orbitCount K = (if pn.1 = 2 then 2 ^ ((pn.2 : ℕ)) + 2
        else 3 + (pn.1 ^ ((pn.2 : ℕ)) - 1) / 2)) :=
  ⟨fun hc => orbitCount_two_pow_unique hc,
   fun p hc hp2 => orbitCount_odd_pow_unique p hc hp2,
   existsUnique_prime_pow_pair,
   fun p n hp hn hcard => orbitCount_determined_by_pair p n hp hn hcard,
   orbitCount_reads_unique_pair⟩

end MUFPF.OrbitCountUnique
