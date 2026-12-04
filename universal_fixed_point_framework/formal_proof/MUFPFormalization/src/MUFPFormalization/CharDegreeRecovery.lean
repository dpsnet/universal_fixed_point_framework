/-
# §195 特征与次数的回读：`|K| = p^n` 的类型化与计数单式（第 246 批）

§193／§194 把两档（`p = 2` 与 `p ≠ 2`）都升到了 `[CharP K p]` 下的类型级，并把读数
合成单条 `if` 式。但三处仍是开口：

1. 读数单式里的 `if` 是**分支**，不是一条代数式；
2. `|K| = p^n` 从未在库内证明，`n` 也从未升成函数（`CharP` 只经 §176 一条桥进入）；
3. 「`orbitCount` 不判别 `(p,n)`」（§183）没有说清**在什么条件下**可以回读。

本模块用 Mathlib `FiniteField.card`（`|K| = p ^ n`，外部域论事实，作桥不作生成源）
把三处一起收口：

* `charDegree`：`n` 升成函数，并给唯一性（同一 `p` 下 `|K| = p^n` 的指数唯一）；
* `orbitCount_unified`：`orbitCount K = 3 + (|K| − 1) / ℓ(p)`，
  `ℓ(p) = if p = 2 then 1 else 2` —— 两档合成**一条商式**，`ℓ` 就是 §194 的轨长；
* `orbitCount_units_div`：`3 + |Kˣ| / ℓ(p)` —— 「三 + 单位群模轨长」，即 `3 + k` 的商式版；
* `orbitCount_prime_pow`：`3 + (p^n − 1) / ℓ(p)`；
* 回读：`|K|` 决定读数；反向**逐档成立**——特征 2 档 `|K| = oc − 2`、
  奇特征档 `|K| = 2(oc − 3) + 1`，故「读数 + 特征档」⟹ 基数 ⟹ `(p,n)`；
* 反例：`orbitCount (ZMod 2) = orbitCount (ZMod 3) = 4`，故读数单独不决定 `|K|`（机检）。

## 诚实边界（§195.7）

- `|K| = p^n` 来自 Mathlib `FiniteField.card`（外部域论），本库只作桥、不内生；
- `charDegree` 用 `Classical.choose`，非可计算；唯一性用 `Nat.pow_right_injective`（需 `2 ≤ p`）；
- 素幂唯一性（`|K| = p^n = p'^m ⟹ p = p'`）来自 `Nat.Prime.pow_inj'`（外部数论）；
- 奇特征档的反演用奇偶性 `Odd.sub_odd`／`Nat.two_mul_div_two_of_even`，仍非可计算 `def`；
- 回读必须附「特征档」这一位（`card_eq_of_orbitCount_eq_of_branch` 的 `hbr` 是输入），
  读数本身不含该位——这正是 §183 负结论在类型级的精确形态；
- 未处理 `p = 0`（`CharP K 0` 只在零环出现，域上不出现）；
- `ZMod 2`／`ZMod 3` 的反例依赖 Mathlib 的 `ZMod` 域实例，属外部构造。
-/
import MUFPFormalization.CharPDichotomy
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Tactic

open MUFPF.CharPDichotomy MUFPF.OrbitCountParam MUFPF.FullInvariantImage
open MUFPF.CharTwoDegeneration

namespace MUFPF.CharDegreeRecovery

/-! ## §195.0 轨道长度参数 -/

/-- 轨道长度参数 `ℓ(p)`：`p = 2` 时 1，否则 2（即 §194 轨长二分的读数侧）。 -/
def orbitLength (p : ℕ) : ℕ := if p = 2 then 1 else 2

/-- `ℓ` 为正。 -/
theorem orbitLength_pos (p : ℕ) : 0 < orbitLength p := by
  unfold orbitLength
  split <;> norm_num

/-- `GF(2)` 的轨长参数是 1。 -/
theorem orbitLength_two : orbitLength 2 = 1 := rfl

section NoDecEq

variable {K : Type} [Field K] [Fintype K]

/-! ## §195.1 特征与次数：`|K| = p^n` 与 `n` 的函数化 -/

/-- `|K|` 是特征的素数幂（Mathlib `FiniteField.card` 的 `ℕ` 版本）。 -/
theorem card_eq_prime_pow (p : ℕ) [CharP K p] :
    ∃ n : ℕ, 0 < n ∧ Nat.Prime p ∧ Fintype.card K = p ^ n := by
  obtain ⟨n, hp, hq⟩ := FiniteField.card K p
  exact ⟨(n : ℕ), n.pos, hp, hq⟩

/-- ★★★★ 次数：`|K| = p ^ charDegree` 的指数（`Classical.choose`，非可计算）。 -/
noncomputable def charDegree (K : Type) [Field K] [Fintype K] (p : ℕ) [CharP K p] : ℕ :=
  ((FiniteField.card K p).choose : ℕ)

/-- 次数为正（`FiniteField.card` 给的是 `ℕ+`）。 -/
theorem charDegree_pos (p : ℕ) [CharP K p] : 0 < charDegree K p :=
  (FiniteField.card K p).choose.pos

/-- 次数非零。 -/
theorem charDegree_ne_zero (p : ℕ) [CharP K p] : charDegree K p ≠ 0 :=
  ne_of_gt (charDegree_pos (K := K) p)

/-- ★★★★★ 基数等于特征的次数次幂。 -/
theorem card_eq_pow_charDegree (p : ℕ) [CharP K p] :
    Fintype.card K = p ^ charDegree K p :=
  (FiniteField.card K p).choose_spec.2

/-- ★★★★★ 次数唯一：同一 `p` 下 `|K| = p^n` 的指数只能是 `charDegree`。 -/
theorem charDegree_unique (p : ℕ) [CharP K p] {n : ℕ}
    (h : Fintype.card K = p ^ n) : n = charDegree K p := by
  have hp : Nat.Prime p := (FiniteField.card K p).choose_spec.1
  have h2 : p ^ n = p ^ charDegree K p := by rw [← h, card_eq_pow_charDegree]
  exact Nat.pow_right_injective hp.two_le h2

/-- ★★★★ 特征由基数唯一决定：域上 `|K| = |L|` ⟹ `p = p'`（素幂唯一）。 -/
theorem char_eq_of_card_eq {L : Type} [Field L] [Fintype L] (p p' : ℕ)
    [CharP K p] [CharP L p'] (h : Fintype.card K = Fintype.card L) : p = p' := by
  have hp : Nat.Prime p := (FiniteField.card K p).choose_spec.1
  have hp' : Nat.Prime p' := (FiniteField.card L p').choose_spec.1
  have hK : Fintype.card K = p ^ charDegree K p := card_eq_pow_charDegree (K := K) p
  have hL : Fintype.card L = p' ^ charDegree L p' := card_eq_pow_charDegree (K := L) p'
  have hpow : p ^ charDegree K p = p' ^ charDegree L p' := by rw [← hK, h, hL]
  exact (hp.pow_inj' hp' (charDegree_ne_zero (K := K) p)
    (charDegree_ne_zero (K := L) p') hpow).1

/-- ★★★★ 次数由基数唯一决定。 -/
theorem charDegree_eq_of_card_eq {L : Type} [Field L] [Fintype L] (p p' : ℕ)
    [CharP K p] [CharP L p'] (h : Fintype.card K = Fintype.card L) :
    charDegree K p = charDegree L p' := by
  have hpp := char_eq_of_card_eq p p' h
  subst hpp
  have hK : Fintype.card K = p ^ charDegree K p := card_eq_pow_charDegree (K := K) p
  have hL : Fintype.card L = p ^ charDegree L p := card_eq_pow_charDegree (K := L) p
  have hpow : p ^ charDegree K p = p ^ charDegree L p := by rw [← hK, h, hL]
  exact Nat.pow_right_injective (Nat.Prime.two_le (FiniteField.card K p).choose_spec.1) hpow

end NoDecEq

section WithDecEq

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]

/-! ## §195.2 计数单式：`3 + (|K| − 1)/ℓ(p)` -/

/-- ★★★★★ 统一商式：`orbitCount K = 3 + (|K| − 1) / ℓ(p)`（两档合成一条代数式）。 -/
theorem orbitCount_unified (p : ℕ) [CharP K p] :
    orbitCount K = 3 + (Fintype.card K - 1) / orbitLength p := by
  rcases eq_or_ne p 2 with hp | hp
  · subst hp
    rw [orbitCount_charP_two, orbitLength_two, Nat.div_one]
    have hq : 1 < Fintype.card K := Fintype.one_lt_card
    omega
  · rw [orbitCount_single_formula]
    have hℓ : orbitLength p = 2 := by simp [orbitLength, hp]
    rw [hℓ]
    simp [hp]

/-- ★★★★★ 单位群商式：`orbitCount K = 3 + |Kˣ| / ℓ(p)` —— 读数 = 三 + 单位数模轨长。 -/
theorem orbitCount_units_div (p : ℕ) [CharP K p] :
    orbitCount K = 3 + Nat.card Kˣ / orbitLength p := by
  rw [orbitCount_unified, ← card_units_nat_eq]

/-- ★★★★★ 素数幂形态：`orbitCount K = 3 + (p^n − 1) / ℓ(p)`。 -/
theorem orbitCount_prime_pow (p : ℕ) [CharP K p] :
    orbitCount K = 3 + (p ^ charDegree K p - 1) / orbitLength p := by
  rw [orbitCount_unified, card_eq_pow_charDegree]

/-! ## §195.3 回读：基数 ⟷ 读数（逐档） -/

/-- ★★★★★ 基数决定读数：`|K| = |L|` ⟹ `orbitCount K = orbitCount L`。 -/
theorem orbitCount_eq_of_card_eq {L : Type} [Field L] [Fintype L] [DecidableEq L]
    (p p' : ℕ) [CharP K p] [CharP L p'] (h : Fintype.card K = Fintype.card L) :
    orbitCount K = orbitCount L := by
  have hpp := char_eq_of_card_eq p p' h
  subst hpp
  rw [orbitCount_single_formula (K := K) (p := p),
    orbitCount_single_formula (K := L) (p := p), h]

/-- ★★★★ 特征 2 档反演：`|K| = orbitCount − 2`。 -/
theorem card_eq_orbitCount_sub_two_of_char_two [CharP K 2] :
    Fintype.card K = orbitCount K - 2 := by
  have hK : orbitCount K = Fintype.card K + 2 := orbitCount_charP_two (K := K)
  omega

/-- ★★★★ 特征 2 档：读数相等 ⟹ 基数相等。 -/
theorem card_eq_of_orbitCount_eq_char_two {L : Type} [Field L] [Fintype L] [DecidableEq L]
    [CharP K 2] [CharP L 2] (h : orbitCount K = orbitCount L) :
    Fintype.card K = Fintype.card L := by
  have hK : orbitCount K = Fintype.card K + 2 := orbitCount_charP_two (K := K)
  have hL : orbitCount L = Fintype.card L + 2 := orbitCount_charP_two (K := L)
  omega

/-- ★★★★ 奇特征档反演：`|K| = 2(orbitCount − 3) + 1`（`|K|` 为奇 ⟹ `(|K|−1)/2` 整除复原）。 -/
theorem card_eq_two_mul_orbitCount_sub_three_of_charP_ne_two (p : ℕ) [CharP K p]
    (hp : p ≠ 2) : Fintype.card K = 2 * (orbitCount K - 3) + 1 := by
  have hpprime : Nat.Prime p := (FiniteField.card K p).choose_spec.1
  have hpodd : Odd p := by
    rcases hpprime.eq_two_or_odd with h2 | hodd
    · exact absurd h2 hp
    · exact Nat.odd_iff.mpr hodd
  have hqodd : Odd (Fintype.card K) := by
    rw [card_eq_pow_charDegree (K := K) p]
    exact hpodd.pow
  have heven : Even (Fintype.card K - 1) := Nat.Odd.sub_odd hqodd odd_one
  have hcalc : 2 * ((Fintype.card K - 1) / 2) + 1 = Fintype.card K := by
    rw [Nat.two_mul_div_two_of_even heven]
    have hq : 1 < Fintype.card K := Fintype.one_lt_card
    omega
  rw [orbitCount_of_charP_ne_two (K := K) hp]
  have hsub : 3 + (Fintype.card K - 1) / 2 - 3 = (Fintype.card K - 1) / 2 := by omega
  rw [hsub]
  exact hcalc.symm

/-- ★★★★ 奇特征档：读数相等 ⟹ 基数相等。 -/
theorem card_eq_of_orbitCount_eq_of_charP_ne_two {L : Type} [Field L] [Fintype L]
    [DecidableEq L] (p p' : ℕ) [CharP K p] [CharP L p'] (hp : p ≠ 2) (hp' : p' ≠ 2)
    (h : orbitCount K = orbitCount L) : Fintype.card K = Fintype.card L := by
  have hK := card_eq_two_mul_orbitCount_sub_three_of_charP_ne_two (K := K) (p := p) hp
  have hL := card_eq_two_mul_orbitCount_sub_three_of_charP_ne_two (K := L) (p := p') hp'
  omega

/-- ★★★★★ 逐档回读：给定「特征档」（`p = 2 ⟺ p' = 2`）与读数相等，基数相等。
这一位不能从读数内部取得——§183 负结论的类型级精确形态。 -/
theorem card_eq_of_orbitCount_eq_of_branch {L : Type} [Field L] [Fintype L] [DecidableEq L]
    (p p' : ℕ) [CharP K p] [CharP L p'] (hbr : p = 2 ↔ p' = 2)
    (h : orbitCount K = orbitCount L) : Fintype.card K = Fintype.card L := by
  by_cases hp : p = 2
  · have hp' : p' = 2 := hbr.mp hp
    subst hp
    subst hp'
    exact card_eq_of_orbitCount_eq_char_two h
  · have hp' : p' ≠ 2 := fun h' => hp (hbr.mpr h')
    exact card_eq_of_orbitCount_eq_of_charP_ne_two p p' hp hp' h

/-- ★★★★ 特征 2 档：读数单独决定次数 `n`（`oc = 2^n + 2`）。 -/
theorem charDegree_eq_of_orbitCount_eq_char_two {L : Type} [Field L] [Fintype L]
    [DecidableEq L] [CharP K 2] [CharP L 2] (h : orbitCount K = orbitCount L) :
    charDegree K 2 = charDegree L 2 :=
  charDegree_eq_of_card_eq 2 2 (card_eq_of_orbitCount_eq_char_two h)

/-- ★★★★ 逐档回读 + 基数：`(orbitCount, 特征档)` 决定 `(p, n)`。 -/
theorem charDegree_eq_of_orbitCount_eq_of_branch {L : Type} [Field L] [Fintype L]
    [DecidableEq L] (p p' : ℕ) [CharP K p] [CharP L p'] (hbr : p = 2 ↔ p' = 2)
    (h : orbitCount K = orbitCount L) : charDegree K p = charDegree L p' :=
  charDegree_eq_of_card_eq p p' (card_eq_of_orbitCount_eq_of_branch p p' hbr h)

/-! ## §195.4 反例：读数单独不决定基数 -/

/-- `GF(2)` 的读数：`4`。 -/
theorem orbitCount_zmod_two : orbitCount (ZMod 2) = 4 := by
  rw [orbitCount_charP_two (K := ZMod 2)]
  norm_num

/-- `GF(3)` 的读数：`4`。 -/
theorem orbitCount_zmod_three : orbitCount (ZMod 3) = 4 := by
  rw [orbitCount_of_charP_ne_two (K := ZMod 3) (p := 3) (by norm_num)]
  norm_num

/-- ★★★★ 反例：`GF(2)` 与 `GF(3)` 读数相同（4）而基数不同（2 ≠ 3）。 -/
theorem orbitCount_not_injective :
    orbitCount (ZMod 2) = orbitCount (ZMod 3)
      ∧ Fintype.card (ZMod 2) ≠ Fintype.card (ZMod 3) :=
  ⟨by rw [orbitCount_zmod_two, orbitCount_zmod_three], by norm_num⟩

/-! ## §195.5 汇总判据 -/

/-- ★★★★★ §195 六合取：素幂化 + 次数唯一 + 统一商式 + 单位群商式 + 素幂形态 + 奇档反演。 -/
theorem char_degree_recovery_verdict (p : ℕ) [CharP K p] :
    (Fintype.card K = p ^ charDegree K p)
    ∧ (∀ n : ℕ, Fintype.card K = p ^ n → n = charDegree K p)
    ∧ (orbitCount K = 3 + (Fintype.card K - 1) / orbitLength p)
    ∧ (orbitCount K = 3 + Nat.card Kˣ / orbitLength p)
    ∧ (orbitCount K = 3 + (p ^ charDegree K p - 1) / orbitLength p)
    ∧ (p ≠ 2 → Fintype.card K = 2 * (orbitCount K - 3) + 1) :=
  ⟨card_eq_pow_charDegree p, fun _ h => charDegree_unique p h,
    orbitCount_unified p, orbitCount_units_div p, orbitCount_prime_pow p,
    fun hp => card_eq_two_mul_orbitCount_sub_three_of_charP_ne_two (K := K) p hp⟩

end WithDecEq

end MUFPF.CharDegreeRecovery