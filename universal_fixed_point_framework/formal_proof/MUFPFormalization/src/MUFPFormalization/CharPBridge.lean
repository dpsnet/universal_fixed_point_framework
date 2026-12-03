/-
# `CharPBridge`（§176，第 227 批）：`-1 = 1 ⟺ p = 2`——特征的两侧都在类型级

## 定位

§175 把特征 2 一侧升到实例（`[CharP K 2] → (-1:K) = 1`），奇 `p` 一侧仍挂假设式
`h2 : (-1:K) ≠ 1`（§175.6-2 记「需对『域的特征是素数』这一事实的机检」）。本批把这一侧补上，
并把两侧合成**一条双向定理**：`(-1:K) = 1 ⟺ p = 2`。这是「特征」在类型级第一次被完全刻画：
`-1` 与 `1` 是否重合，等价于 `CharP` 的标号是否为 2。

## 结果

1. ★★★★`two_ne_zero_of_charP_ne_two`：`p ≠ 2 → (2:K) ≠ 0`（`p ∣ 2` + `p` 素数 ⟹ `p = 2`）；
2. ★★★★`neg_one_ne_one_of_charP_ne_two`：`p ≠ 2 → (-1:K) ≠ 1`；
3. ★★★★`neg_one_eq_one_iff_charP_two`：`(-1:K) = 1 ⟺ p = 2`（双向，**类型级**）；
4. ★★★★`square_root_verdict_charP_odd`：`p ≠ 2` 下 §175 的奇特征总表按实例重述。

## 诚实边界（§176.6）

- 本批只打通「特征标号」与「`±` 塌缩」这一条桥；**没有**引入 `K` 的 `F₂`-向量空间结构，
  §166 残余照旧；
- `p` 的素性来自 `CharP.char_is_prime_or_zero`（Mathlib），不是内生推导：这条依赖已登记，
  属「外部判别装置不作生成源」的边界内（它只判 `p` 是不是素数，不参与数值生成）；
- 「哪些 `c` 是平方」的判别仍未做（§174.6-1／§175.6-1 同一条）；
- `Fin n` 参数化、`(p, n)` 唯一性照旧挂账。
-/

import MUFPFormalization.SquareRootExistence
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.CharTwoCollapse
open MUFPF.SquareRootExistence
open MUFPF.UnitRootCount

namespace MUFPF.CharPBridge

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. `p ≠ 2` 一支、两侧合桥、奇特征总表 -/

/-- ★★★★ `p ≠ 2` 时 `(2:K) ≠ 0`（`p ∣ 2` + `p` 素数 ⟹ `p = 2`）。 -/
theorem two_ne_zero_of_charP_ne_two {p : ℕ} [CharP K p] (hp : p ≠ 2) : (2 : K) ≠ 0 := by
  intro h
  have hdvd : p ∣ 2 := (CharP.cast_eq_zero_iff K p 2).mp h
  have hp0 : p ≠ 0 := by
    rintro rfl
    exact absurd hdvd (by norm_num)
  rcases CharP.char_is_prime_or_zero K p with hprime | h0
  · have hle : p ≤ 2 := Nat.le_of_dvd (by norm_num) hdvd
    have hge : 2 ≤ p := hprime.two_le
    have : p = 2 := by omega
    exact hp this
  · exact absurd h0 hp0

/-- ★★★★ `p ≠ 2` 时 `(-1:K) ≠ 1`。 -/
theorem neg_one_ne_one_of_charP_ne_two {p : ℕ} [CharP K p] (hp : p ≠ 2) : (-1 : K) ≠ 1 := by
  intro h
  exact two_ne_zero_of_charP_ne_two (K := K) hp (neg_one_eq_one_iff_two_eq_zero.mp h)

/-- ★★★★ `(-1:K) = 1 ⟺ p = 2`——两侧合成的双向桥。 -/
theorem neg_one_eq_one_iff_charP_two {p : ℕ} [CharP K p] : ((-1 : K) = 1) ↔ p = 2 := by
  constructor
  · intro h
    have h2 : (2 : K) = 0 := neg_one_eq_one_iff_two_eq_zero.mp h
    have hdvd : p ∣ 2 := (CharP.cast_eq_zero_iff K p 2).mp h2
    have hp0 : p ≠ 0 := by
      rintro rfl
      exact absurd hdvd (by norm_num)
    rcases CharP.char_is_prime_or_zero K p with hprime | h0
    · have hle : p ≤ 2 := Nat.le_of_dvd (by norm_num) hdvd
      have hge : 2 ≤ p := hprime.two_le
      omega
    · exact absurd h0 hp0
  · intro hp
    subst hp
    exact neg_one_eq_one_of_charP_two (K := K)

/-- ★★★★ 奇特征（`p ≠ 2`）下 §175 的总表按实例重述。 -/
theorem square_root_verdict_charP_odd {p : ℕ} [CharP K p] (hp : p ≠ 2) :
    (∀ c : K, c ≠ 0 → ({y : K | y * y = c}.ncard = 0 ↔ ¬ ∃ z : K, z * z = c)) ∧
    (∀ c : K, c ≠ 0 → ({y : K | y * y = c}.ncard = 2 ↔ ∃ z : K, z * z = c)) ∧
    ({y : K | y * y = 0}.ncard = 1) :=
  square_root_verdict_odd (neg_one_ne_one_of_charP_ne_two (K := K) hp)

end MUFPF.CharPBridge
