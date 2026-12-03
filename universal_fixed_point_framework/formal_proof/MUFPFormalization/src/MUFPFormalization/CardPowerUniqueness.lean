/-
# `CardPowerUniqueness`（§179，第 230 批）：`(p, n)` 唯一——素幂表示的底数就是特征、指数唯一

## 定位

§169 给的是**存在**：`[CharP K p] → ∃ n : ℕ+, |K| = p ^ n`（带 `Nat.Prime p`）。
但「`p` 与 `n` 是否唯一」从未成定理（§169 起的挂账项）。这不是装饰性问题：
`3 + k` 两档闭式（`2^n + 2` 与 `3 + (p^n − 1)/2`）都把 `n` 当参数写，若 `n` 不唯一，
那两条闭式就是「某个 `n` 之下的读数」，而不是 **`K` 的不变量**。

本批把唯一性做成四条，并把底数与特征打通：

1. 纯算术核：两个素数幂相等 ⇒ 底数相等且指数相等；
2. **底数 = 特征**（双向）：`(∃ n ≠ 0, |K| = p^n) ↔ (Nat.Prime p ∧ CharP K p)`；
3. **指数唯一**：`∃! n, n ≠ 0 ∧ |K| = p^n`（特征 2 给特例）；
4. **轨道计数唯一**：`∃! n, n ≠ 0 ∧ #(轨道空间) = 2^n + 2`——`2^n + 2` 里的 `n` 是 `K` 的函数。

## 诚实边界（§179.6）

- 唯一性只到「表示之间一致」，**没有**把 `n` 定义成一个函数（那需要 `Classical.choose`，
  与本线「`def` 前提未去」的挂账同型）；`∃!` 形态是能做到的最强形态；
- 底数 = 特征用到 `ringChar`（`CharP K (ringChar K)` 是 Mathlib 的低优先级实例），
  这只保证「特征作为 `ringChar` 的值」可判，**不**保证 `ringChar` 的可计算性；
- 奇特征档 `3 + (p^n − 1)/2` 的 `n` 唯一性未单独写（可由本批 `exponent_unique` 直接套，
  但涉及整除 `(p^n − 1)/2` 的唯一性论证，留作下一步）。
-/

import MUFPFormalization.SquareImageShape
import MUFPFormalization.NegOneSquare
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.SquareImageShape
open MUFPF.NegOneSquare
open MUFPF.FieldOrbitComplete

namespace MUFPF.CardPowerUniqueness

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 纯算术核 -/

/-- ★★★★ 素数幂相等 ⇒ 底数相等且指数相等（`Nat.Prime.pow_inj'` 的本项目接口）。 -/
theorem prime_pow_inj {p q m n : ℕ} (hp : Nat.Prime p) (hq : Nat.Prime q)
    (hm : m ≠ 0) (hn : n ≠ 0) (h : p ^ m = q ^ n) : p = q ∧ m = n :=
  hp.pow_inj' hq hm hn h

/-- ★★★★★ 任意两个素幂表示都一致：`|K| = p^m = q^n` ⇒ `p = q ∧ m = n`（不需要 `CharP`）。 -/
theorem card_pow_pair_unique {p q m n : ℕ} (hp : Nat.Prime p) (hq : Nat.Prime q)
    (hm : m ≠ 0) (hn : n ≠ 0)
    (h1 : Fintype.card K = p ^ m) (h2 : Fintype.card K = q ^ n) :
    p = q ∧ m = n :=
  prime_pow_inj hp hq hm hn (h1.symm.trans h2)

/-! ## 2. 底数 = 特征（双向） -/

/-- ★★★★ 同底两表示的指数相等。 -/
theorem exponent_unique {p m n : ℕ} (hp : Nat.Prime p) (hm : m ≠ 0) (hn : n ≠ 0)
    (h1 : Fintype.card K = p ^ m) (h2 : Fintype.card K = p ^ n) : m = n :=
  (prime_pow_inj hp hp hm hn (h1.symm.trans h2)).2

/-- ★★★★★ 底数被任一特征候选钉死：`[CharP K q]` 且 `|K| = p^m` ⇒ `p = q`。 -/
theorem base_eq_charP (q : ℕ) (hc : CharP K q) {p m : ℕ} (hp : Nat.Prime p) (hm : m ≠ 0)
    (h : Fintype.card K = p ^ m) : p = q := by
  obtain ⟨n, hqn, hqcard⟩ := card_eq_pow_prime_of_charP (K := K) q hc
  have hpow : p ^ m = q ^ (n : ℕ) := by rw [← h, hqcard]
  exact (prime_pow_inj hp hqn hm n.pos.ne' hpow).1

/-- ★★★★★ 底数被特征钉死：`|K| = p^m`（`p` 素、`m ≠ 0`）⇒ `p = ringChar K`。 -/
theorem base_eq_ringChar {p m : ℕ} (hp : Nat.Prime p) (hm : m ≠ 0)
    (h : Fintype.card K = p ^ m) : p = ringChar K :=
  base_eq_charP (K := K) (ringChar K) (inferInstance : CharP K (ringChar K)) hp hm h

/-- ★★★★★ `|K|` 是 `p`（素）的正幂 ⇒ 特征是 `p`。 -/
theorem charP_of_card_eq_prime_pow {p m : ℕ} (hp : Nat.Prime p) (hm : m ≠ 0)
    (h : Fintype.card K = p ^ m) : CharP K p := by
  have hbase : p = ringChar K := base_eq_ringChar hp hm h
  rw [hbase]
  exact (inferInstance : CharP K (ringChar K))

/-- ★★★★★ **双向**：`|K|` 是 `p` 的正幂 ⟺ `p` 素且特征是 `p`。 -/
theorem card_pow_iff_charP (p : ℕ) (hp : Nat.Prime p) :
    (∃ n : ℕ, n ≠ 0 ∧ Fintype.card K = p ^ n) ↔ CharP K p := by
  constructor
  · rintro ⟨m, hm, h⟩
    exact charP_of_card_eq_prime_pow hp hm h
  · intro hc
    obtain ⟨n, hcard⟩ := card_eq_pow_of_charP (K := K) p hc
    exact ⟨(n : ℕ), n.pos.ne', hcard⟩

/-! ## 3. 指数唯一（`∃!` 形态） -/

/-- ★★★★★ 指数唯一：`[CharP K p]`、`p` 素时 `∃! n ≠ 0, |K| = p^n`。 -/
theorem existsUnique_exponent (p : ℕ) (hc : CharP K p) (hp : Nat.Prime p) :
    ∃! n : ℕ, n ≠ 0 ∧ Fintype.card K = p ^ n := by
  obtain ⟨n, -, hcard⟩ := card_eq_pow_prime_of_charP (K := K) p hc
  refine ⟨(n : ℕ), ⟨n.pos.ne', hcard⟩, ?_⟩
  rintro m ⟨hm, hmcard⟩
  exact exponent_unique hp hm n.pos.ne' hmcard hcard

/-- ★★★★ 特征 2 的指数唯一。 -/
theorem existsUnique_exponent_two (hc : CharP K 2) :
    ∃! n : ℕ, n ≠ 0 ∧ Fintype.card K = 2 ^ n :=
  existsUnique_exponent (K := K) 2 hc Nat.prime_two

/-! ## 4. 轨道计数的参数唯一 -/

/-- ★★★★★ 轨道计数 `2^n + 2` 里的 `n` 唯一——`3 + k` 的特征 2 档有了不变量参数。 -/
theorem orbit_count_two_pow_unique (hc : CharP K 2) :
    ∃! n : ℕ, n ≠ 0 ∧ Nat.card (Quotient (ms K)) = 2 ^ n + 2 := by
  obtain ⟨n, hn⟩ := orbit_space_ncard_of_charP_two_pow (K := K) hc
  refine ⟨(n : ℕ), ⟨n.pos.ne', hn⟩, ?_⟩
  rintro m ⟨hm, hmcard⟩
  have heq : Nat.card (Quotient (ms K)) = 2 ^ (n : ℕ) + 2 := hn
  have hm2 : 2 ^ m + 2 = 2 ^ (n : ℕ) + 2 := hmcard.symm.trans heq
  have hp2 : 2 ^ m = 2 ^ (n : ℕ) := by omega
  exact Nat.pow_right_injective (le_refl 2) hp2

/-! ## 5. 判决 -/

/-- ★★★★ 五合取判决：素幂一致 / 同底指数一致 / 底数即特征 / 双向判据 / 指数唯一。 -/
theorem card_power_uniqueness_verdict :
    (∀ {p q m n : ℕ}, Nat.Prime p → Nat.Prime q → m ≠ 0 → n ≠ 0 →
      Fintype.card K = p ^ m → Fintype.card K = q ^ n → p = q ∧ m = n) ∧
    (∀ {p m n : ℕ}, Nat.Prime p → m ≠ 0 → n ≠ 0 →
      Fintype.card K = p ^ m → Fintype.card K = p ^ n → m = n) ∧
    (∀ {p m : ℕ}, Nat.Prime p → m ≠ 0 → Fintype.card K = p ^ m → p = ringChar K) ∧
    (∀ (p : ℕ), Nat.Prime p →
      ((∃ n : ℕ, n ≠ 0 ∧ Fintype.card K = p ^ n) ↔ CharP K p)) ∧
    (∀ (p : ℕ) (hc : CharP K p), Nat.Prime p →
      ∃! n : ℕ, n ≠ 0 ∧ Fintype.card K = p ^ n) :=
  ⟨fun hp hq hm hn h1 h2 => card_pow_pair_unique hp hq hm hn h1 h2,
   fun hp hm hn h1 h2 => exponent_unique hp hm hn h1 h2,
   fun hp hm h => base_eq_ringChar hp hm h,
   fun p hp => card_pow_iff_charP p hp,
   fun p hc hp => existsUnique_exponent p hc hp⟩

end MUFPF.CardPowerUniqueness
