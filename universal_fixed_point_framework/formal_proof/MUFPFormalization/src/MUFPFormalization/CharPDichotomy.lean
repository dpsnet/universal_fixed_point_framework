/-
# §194 特征标号的类型级二分：轨长 1 或 2 由 `p` 决定（第 245 批）

§192 把「`±` 配对」升成 `Multiplicative (ZMod 2)` 对 `Kˣ` 的作用，但三条结构定理
（`orbit_ncard_two`／`stabilizer_eq_bot`／`ker_eq_bot`）都挂命题级前提 `(2:K) ≠ 0`；
§193 补上了退化档，但同样停在命题级 `(-1:K) = 1`。两批合起来只说明「两档各自成立」，
没有说明**档由什么决定**，也没有把两档并成一条判据。

本模块用 §176 的桥 `(-1:K) = 1 ↔ p = 2` 把两支升到 `[CharP K p]` 的类型环境，给出
`p` 的二分：

* 轨长：`p ≠ 2` 时恒 2、`p = 2` 时恒 1；双向判据 `ncard = 2 ↔ p ≠ 2`、`ncard = 1 ↔ p = 2`；
* 稳定子与作用核：`p ≠ 2` 时 `⊥`、`p = 2` 时 `⊤`，另有析取形态；
* 读数：`orbitCount K = 3 + (q−1)/2`（`p ≠ 2`）与 `|K| + 2`（`p = 2`），合成**单条** `if` 式；
* ★★★★★ `orbitCount_eq_card_add_two_iff`：`orbitCount K = |K| + 2 ↔ p = 2`——读数本身
  判别特征是否为 2。这与 §183「`orbitCount` 不判别 `(p,n)`」互补：它不分 `n`，但分 `p = 2`。

## 诚实边界（§194.6）

- 判别只在「给定 `|K|` 的读数」层面：`orbitCount` 不给 `n`，也不给 `p` 的具体值；
- `p` 的素性来自 `CharP.char_is_prime_or_zero`（§176 已登记的外部件，不作生成源）；
- 判别用到域上 `1 < |K|`（`Fintype.one_lt_card`），未处理 `|K| = 1` 的退化情形（域不存在）；
- 作用群仍固定 `Multiplicative (ZMod 2)`，未做任意阶 2 群的一般化；
- `Nat.card`／`Fintype.card` 混用照旧，`orbitCount` 非可计算。
-/
import MUFPFormalization.CharTwoDegeneration
import Mathlib.Tactic

open MUFPF.UnitSignAction MUFPF.CharTwoDegeneration MUFPF.CharPBridge
open MUFPF.OrbitCountParam MUFPF.SquareRootExistence

namespace MUFPF.CharPDichotomy

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]

/-! ## §194.1 轨长的二分 -/

/-- `p ≠ 2` 档轨长 2：§192 `orbit_ncard_two` 经 §176 的 `(-1) ≠ 1` 取得前提。 -/
theorem orbit_ncard_two_of_charP_ne_two {p : ℕ} [CharP K p] (hp : p ≠ 2) (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 2 :=
  orbit_ncard_two (two_ne_zero_of_charP_ne_two (K := K) hp) u

/-- `p = 2` 档轨长 1：§193 `orbit_ncard_one_of_neg_one` 的类型级版本。 -/
theorem orbit_ncard_one_of_charP_two [CharP K 2] (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1 :=
  orbit_ncard_one_of_neg_one (neg_one_eq_one_of_charP_two (K := K)) u

/-- 轨长双向判据：`ncard = 2 ⟺ p ≠ 2`。 -/
theorem orbit_ncard_eq_two_iff {p : ℕ} [CharP K p] (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 2 ↔ p ≠ 2 := by
  constructor
  · intro h hp
    subst hp
    rw [orbit_ncard_one_of_charP_two (K := K) u] at h
    exact absurd h (by norm_num)
  · intro hp
    exact orbit_ncard_two_of_charP_ne_two hp u

/-- 轨长双向判据（另一侧）：`ncard = 1 ⟺ p = 2`。 -/
theorem orbit_ncard_eq_one_iff {p : ℕ} [CharP K p] (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1 ↔ p = 2 := by
  constructor
  · intro h
    by_contra hp
    have h2 := orbit_ncard_two_of_charP_ne_two (K := K) hp u
    rw [h2] at h
    exact absurd h (by norm_num)
  · intro hp
    subst hp
    exact orbit_ncard_one_of_charP_two (K := K) u

/-- 轨长只有 1 与 2 两种可能。 -/
theorem orbit_ncard_dichotomy {p : ℕ} [CharP K p] (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1
      ∨ (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 2 := by
  by_cases hp : p = 2
  · subst hp
    exact Or.inl (orbit_ncard_one_of_charP_two (K := K) u)
  · exact Or.inr (orbit_ncard_two_of_charP_ne_two (K := K) hp u)

/-! ## §194.2 稳定子与作用核的二分 -/

/-- `p ≠ 2` 档每点稳定子平凡。 -/
theorem stabilizer_eq_bot_of_charP_ne_two {p : ℕ} [CharP K p] (hp : p ≠ 2) (u : Kˣ) :
    MulAction.stabilizer (Multiplicative (ZMod 2)) u = ⊥ :=
  stabilizer_eq_bot (two_ne_zero_of_charP_ne_two (K := K) hp) u

/-- `p = 2` 档每点稳定子顶满。 -/
theorem stabilizer_eq_top_of_charP_two [CharP K 2] (u : Kˣ) :
    MulAction.stabilizer (Multiplicative (ZMod 2)) u = ⊤ :=
  stabilizer_eq_top_of_neg_one (neg_one_eq_one_of_charP_two (K := K)) u

/-- `p ≠ 2` 档作用忠实（核平凡）。 -/
theorem ker_eq_bot_of_charP_ne_two {p : ℕ} [CharP K p] (hp : p ≠ 2) :
    (toSign K).ker = ⊥ :=
  ker_eq_bot (two_ne_zero_of_charP_ne_two (K := K) hp)

/-- `p = 2` 档作用是平凡同态（核顶满）。 -/
theorem ker_eq_top_of_charP_two [CharP K 2] : (toSign K).ker = ⊤ :=
  ker_eq_top_of_neg_one (neg_one_eq_one_of_charP_two (K := K))

/-- 作用核只有平凡与顶满两种可能。 -/
theorem ker_eq_bot_or_top {p : ℕ} [CharP K p] :
    (toSign K).ker = ⊥ ∨ (toSign K).ker = ⊤ := by
  by_cases hp : p = 2
  · subst hp
    exact Or.inr (ker_eq_top_of_charP_two (K := K))
  · exact Or.inl (ker_eq_bot_of_charP_ne_two (K := K) hp)

/-! ## §194.3 读数的二分与单式 -/

/-- `p ≠ 2` 档读数 `3 + (|K| − 1)/2`。 -/
theorem orbitCount_of_charP_ne_two {p : ℕ} [CharP K p] (hp : p ≠ 2) :
    orbitCount K = 3 + (Fintype.card K - 1) / 2 := by
  rw [orbitCount_eq_three_add_action_orbits,
    orbit_quotient_ncard (two_ne_zero_of_charP_ne_two (K := K) hp)]

/-- 两档合成单式：`if p = 2` 时 `|K| + 2`，否则 `3 + (|K| − 1)/2`。 -/
theorem orbitCount_single_formula {p : ℕ} [CharP K p] :
    orbitCount K = if p = 2 then Fintype.card K + 2 else 3 + (Fintype.card K - 1) / 2 := by
  split
  · rename_i hp
    subst hp
    exact orbitCount_charP_two
  · rename_i hp
    exact orbitCount_of_charP_ne_two hp

/-- ★★★★★ 读数判别特征：`orbitCount K = |K| + 2 ⟺ p = 2`。
`p ≠ 2` 时读数严格小于 `|K| + 2`（`(|K|−1)/2 < |K|−1`，域上 `|K| ≥ 2`）。 -/
theorem orbitCount_eq_card_add_two_iff {p : ℕ} [CharP K p] :
    orbitCount K = Fintype.card K + 2 ↔ p = 2 := by
  constructor
  · intro h
    by_contra hp
    have h2 := orbitCount_of_charP_ne_two (K := K) hp
    have hq : 2 ≤ Fintype.card K := Fintype.one_lt_card
    have hpos : 0 < Fintype.card K - 1 := by omega
    have hlt : (Fintype.card K - 1) / 2 < Fintype.card K - 1 :=
      Nat.div_lt_self hpos (by norm_num)
    omega
  · intro hp
    subst hp
    exact orbitCount_charP_two

/-- 上条的否定形态：读数不等于 `|K| + 2` ⟺ 特征不为 2。 -/
theorem orbitCount_ne_card_add_two_iff {p : ℕ} [CharP K p] :
    orbitCount K ≠ Fintype.card K + 2 ↔ p ≠ 2 := by
  rw [Ne, orbitCount_eq_card_add_two_iff]

/-! ## §194.4 汇总判据 -/

/-- §194 五合取：轨长两向判据、`p = 2` 稳定子顶满、`p ≠ 2` 核平凡、读数单式。 -/
theorem char_p_dichotomy_verdict {p : ℕ} [CharP K p] (u : Kˣ) :
    ((MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 2 ↔ p ≠ 2)
    ∧ ((MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1 ↔ p = 2)
    ∧ (p = 2 → MulAction.stabilizer (Multiplicative (ZMod 2)) u = ⊤)
    ∧ (p ≠ 2 → (toSign K).ker = ⊥)
    ∧ (orbitCount K = if p = 2 then Fintype.card K + 2 else 3 + (Fintype.card K - 1) / 2) :=
  ⟨orbit_ncard_eq_two_iff u, orbit_ncard_eq_one_iff u,
    fun h => by subst h; exact stabilizer_eq_top_of_charP_two u,
    fun h => ker_eq_bot_of_charP_ne_two h, orbitCount_single_formula⟩

end MUFPF.CharPDichotomy