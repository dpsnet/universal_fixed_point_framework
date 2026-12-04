/-
# §196 读数二值化的算术闭环：`k = |Kˣ| / 轨长`（第 247 批）

§195 把 `3 + k` 写成 `3 + |Kˣ| / ℓ(p)`，但 `ℓ(p)` 仍是**特征侧的参数**（`if p = 2 then 1 else 2`），
而 §195.7-5 明说「回读必须附特征档这一位，这一位不是读数的一部分」。本模块把这一位换成**作用侧的可观测量**：

* ★★★★★ `orbit_ncard_eq_orbitLength`：任一点轨道大小**恰等于** `ℓ(p)`——§195 的分母不是外加参数，
  就是轨道长度本身；
* ★★★★★ `units_ncard_eq_orbits_mul_orbit_ncard`：`|Kˣ| = (orbitCount − 3) · 轨长`（本作用的轨道-稳定子恒等式）；
* ★★★★★ `orbitCount_eq_three_add_units_div_orbit_ncard`：`orbitCount = 3 + |Kˣ| / 轨长`
  ——同一读数既可按「三 + 商集基数」计，也可按「三 + 单位数除以轨长」计；
* ★★★★★ `card_eq_of_orbitCount_eq_of_orbit_ncard_eq`：`(读数, 轨长)` 相等 ⟹ 基数相等。
  §195 要输入的「特征档」由轨长**替代**：轨长是可观测的（`ncard = 1` 或 `2`），不是外部知识。

## 诚实边界（§196.6）

- 轨长仍是 `ncard`（`Set.ncard`）口径，非可计算枚举；
- 恒等式在「两档各自」证明后用 `by_cases` 合并，未用一般的群作用轨道-稳定子定理（未引入 `Subgroup.index`）；
- `(读数, 轨长)` 只回读到**基数**，再由 §195 的素幂桥读 `(p, n)`；`p` 的具体值仍不外露；
- 作用群固定 `Multiplicative (ZMod 2)`，退化到 `|K| = 1` 不在考虑内。
-/
import MUFPFormalization.CharDegreeRecovery
import Mathlib.Tactic

open MUFPF.CharPDichotomy MUFPF.CharTwoDegeneration MUFPF.UnitSignAction
open MUFPF.OrbitCountParam MUFPF.FullInvariantImage MUFPF.CharDegreeRecovery

namespace MUFPF.OrbitSizeDivision

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]

/-- 读数的下界：`orbitCount ≥ 3`。 -/
theorem orbitCount_ge_three {p : ℕ} [CharP K p] : 3 ≤ orbitCount K := by
  rw [orbitCount_unified (K := K) (p := p)]
  exact Nat.le_add_right 3 _

/-! ## §196.1 轨长即分母 -/

/-- ★★★★★ 任一点的轨道大小等于 `ℓ(p)`：§195 的分母就是轨道长度。 -/
theorem orbit_ncard_eq_orbitLength {p : ℕ} [CharP K p] (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = orbitLength p := by
  by_cases hp : p = 2
  · subst hp
    rw [orbit_ncard_one_of_charP_two (K := K) u, orbitLength_two]
  · have hℓ : orbitLength p = 2 := by simp [orbitLength, hp]
    rw [orbit_ncard_two_of_charP_ne_two (K := K) hp u, hℓ]

/-- 轨长为正。 -/
theorem orbit_ncard_pos {p : ℕ} [CharP K p] (u : Kˣ) :
    0 < (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard := by
  rw [orbit_ncard_eq_orbitLength (K := K) (p := p) u]
  exact orbitLength_pos p

/-! ## §196.2 轨道-稳定子恒等式（读数版） -/

/-- ★★★★★ `|Kˣ| = (orbitCount − 3) · 轨长`：本作用的轨道-稳定子恒等式。 -/
theorem units_ncard_eq_orbits_mul_orbit_ncard {p : ℕ} [CharP K p] (u : Kˣ) :
    Nat.card Kˣ
      = (orbitCount K - 3) * (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard := by
  have hU : Nat.card Kˣ = Fintype.card K - 1 := card_units_nat_eq (K := K)
  by_cases hp : p = 2
  · subst hp
    rw [orbitCount_charP_two (K := K), orbit_ncard_one_of_charP_two (K := K) u, hU]
    have hq : 1 < Fintype.card K := Fintype.one_lt_card
    omega
  · have hn : (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 2 :=
      orbit_ncard_two_of_charP_ne_two (K := K) hp u
    have hlin : Fintype.card K = 2 * (orbitCount K - 3) + 1 :=
      card_eq_two_mul_orbitCount_sub_three_of_charP_ne_two (K := K) (p := p) hp
    rw [hn, hU]
    omega

/-- 同式的 `ℓ` 形态：`|Kˣ| = (orbitCount − 3) · ℓ(p)`。 -/
theorem units_ncard_eq_orbits_mul_orbitLength {p : ℕ} [CharP K p] :
    Nat.card Kˣ = (orbitCount K - 3) * orbitLength p := by
  rw [← orbit_ncard_eq_orbitLength (K := K) (p := p) (1 : Kˣ)]
  exact units_ncard_eq_orbits_mul_orbit_ncard (K := K) (p := p) 1

/-- ★★★★★ 除法形态：`orbitCount = 3 + |Kˣ| / 轨长`（与 §195 `orbitCount_units_div` 同值，但分母是轨道大小）。 -/
theorem orbitCount_eq_three_add_units_div_orbit_ncard {p : ℕ} [CharP K p] (u : Kˣ) :
    orbitCount K = 3 + Nat.card Kˣ / (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard := by
  have hid := units_ncard_eq_orbits_mul_orbit_ncard (K := K) (p := p) u
  have hpos := orbit_ncard_pos (K := K) (p := p) u
  have hd : Nat.card Kˣ / (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard
      = orbitCount K - 3 := by
    rw [hid, Nat.mul_div_left _ hpos]
  rw [hd]
  have h3 := orbitCount_ge_three (K := K) (p := p)
  omega

/-! ## §196.3 轨长替代特征档 -/

/-- ★★★★★ 二值化回读：`(orbitCount, 轨长)` 相等 ⟹ 基数相等。
§195 需要的「特征档」由轨长给出，而轨长是作用侧的 `ncard`（1 或 2），不需要外部输入。 -/
theorem card_eq_of_orbitCount_eq_of_orbit_ncard_eq {L : Type} [Field L] [Fintype L]
    [DecidableEq L] (p p' : ℕ) [CharP K p] [CharP L p'] (u : Kˣ) (v : Lˣ)
    (hoc : orbitCount K = orbitCount L)
    (hn : (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard
      = (MulAction.orbit (Multiplicative (ZMod 2)) v).ncard) :
    Fintype.card K = Fintype.card L := by
  have hK := units_ncard_eq_orbits_mul_orbit_ncard (K := K) (p := p) u
  have hL := units_ncard_eq_orbits_mul_orbit_ncard (K := L) (p := p') v
  have hL' : Nat.card Lˣ
      = (orbitCount K - 3) * (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard := by
    rw [hoc, hn]; exact hL
  have hU := card_units_nat_eq (K := K)
  have hU' := card_units_nat_eq (K := L)
  have hq : 1 < Fintype.card K := Fintype.one_lt_card
  have hq' : 1 < Fintype.card L := Fintype.one_lt_card
  omega

/-- ★★★★ 再加 §195 的素幂桥：`(orbitCount, 轨长)` ⟹ `(p, n)` 的相等。 -/
theorem charDegree_eq_of_orbitCount_eq_of_orbit_ncard_eq {L : Type} [Field L] [Fintype L]
    [DecidableEq L] (p p' : ℕ) [CharP K p] [CharP L p'] (u : Kˣ) (v : Lˣ)
    (hoc : orbitCount K = orbitCount L)
    (hn : (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard
      = (MulAction.orbit (Multiplicative (ZMod 2)) v).ncard) :
    charDegree K p = charDegree L p' :=
  charDegree_eq_of_card_eq p p' (card_eq_of_orbitCount_eq_of_orbit_ncard_eq p p' u v hoc hn)

/-- 轨长单独决定特征档：`轨长 = 1 ⟺ p = 2`。 -/
theorem orbit_ncard_eq_one_iff_char_two {p : ℕ} [CharP K p] (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1 ↔ p = 2 := by
  rw [orbit_ncard_eq_orbitLength (K := K) (p := p) u]
  by_cases hp : p = 2
  · subst hp; simp [orbitLength]
  · have hℓ : orbitLength p = 2 := by simp [orbitLength, hp]
    rw [hℓ]
    exact ⟨fun h => absurd h (by norm_num), fun h => absurd h hp⟩

/-! ## §196.4 汇总判据 -/

/-- ★★★★★ §196 五合取：轨长即分母 + 轨道-稳定子恒等式 + 除法形态 + 二值化回读 + 轨长判档。 -/
theorem orbit_size_division_verdict {p : ℕ} [CharP K p] (u : Kˣ) :
    ((MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = orbitLength p)
    ∧ (Nat.card Kˣ = (orbitCount K - 3) * (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard)
    ∧ (orbitCount K = 3 + Nat.card Kˣ / (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard)
    ∧ (orbitCount K = 3 + Nat.card Kˣ / orbitLength p)
    ∧ ((MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 1 ↔ p = 2) :=
  ⟨orbit_ncard_eq_orbitLength (K := K) (p := p) u,
    units_ncard_eq_orbits_mul_orbit_ncard (K := K) (p := p) u,
    orbitCount_eq_three_add_units_div_orbit_ncard (K := K) (p := p) u,
    orbitCount_units_div (K := K) (p := p),
    orbit_ncard_eq_one_iff_char_two (K := K) (p := p) u⟩

end MUFPF.OrbitSizeDivision