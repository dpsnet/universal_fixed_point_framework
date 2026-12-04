/-
# §197 零类分类闭环：读数的自反形态与「3」的标签无关性（第 248 批）

§90–§196 的「3 + k」链到此收束为两条并列的结论：

1. **读数的自反形态** ★★★★★`card_eq_orbitCount_closed_form`：
   `|K| = if p = 2 then oc − 2 else 2(oc − 3) + 1`
   ——基数由读数自身给出，`3 + k` 的 `k` 与 `|K|` 之间不再隔着任何未证桥梁；
   且 `|K| = oc − 2 ↔ p = 2`（★★★★★`card_eq_closed_form_iff`），退化档由**读数的形状**识别。
2. **「3」与标签解耦** ★★★★`degenerate_ncard_label_free`：
   三条退化轨道的基数 `3` 只要求三个互不相同的标号，与标号类型是 `Fin 4` 还是 `Fin n` 无关
   ——§162 起挂账的「`Fin n` 参数化」由此清掉（抽象版比 `Fin n` 版更强）。

## 诚实边界（§197.4）

- 自反形态仍是**两档 `if`**，未合成单一线性式（两档斜率不同：`1` 与 `2`，故不可能线性统一）；
- `oc` 仍是 `Nat.card` 口径，非可计算；`p` 的具体值不外露，只判「是否 2」；
- 标签无关性只覆盖**退化块**（三条），不含平方像块的标号；
- `|K| = 1` 不在考虑内。
-/
import MUFPFormalization.OrbitSizeDivision
import Mathlib.Tactic

open MUFPF.CharPDichotomy MUFPF.CharTwoDegeneration MUFPF.UnitSignAction
open MUFPF.OrbitCountParam MUFPF.FullInvariantImage MUFPF.CharDegreeRecovery
open MUFPF.OrbitSizeDivision

namespace MUFPF.ZeroClassClosure

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]

/-! ## §197.1 读数的自反形态 -/

/-- ★★★★★ 基数由读数自身给出：`|K| = if p = 2 then oc − 2 else 2(oc − 3) + 1`。 -/
theorem card_eq_orbitCount_closed_form {p : ℕ} [CharP K p] :
    Fintype.card K = if p = 2 then orbitCount K - 2 else 2 * (orbitCount K - 3) + 1 := by
  by_cases hp : p = 2
  · subst hp
    simpa using card_eq_orbitCount_sub_two_of_char_two (K := K)
  · have hif : (if p = 2 then orbitCount K - 2 else 2 * (orbitCount K - 3) + 1)
        = 2 * (orbitCount K - 3) + 1 := by simp [hp]
    rw [hif]
    exact card_eq_two_mul_orbitCount_sub_three_of_charP_ne_two (K := K) (p := p) hp

/-- ★★★★★ 退化档由**读数的形状**识别：`|K| = oc − 2 ↔ p = 2`。 -/
theorem card_eq_closed_form_iff {p : ℕ} [CharP K p] :
    (Fintype.card K = orbitCount K - 2) ↔ p = 2 := by
  have h3 : 3 ≤ orbitCount K := orbitCount_ge_three (K := K) (p := p)
  have hq : 1 < Fintype.card K := Fintype.one_lt_card
  constructor
  · intro h
    by_contra hp
    have hlin := card_eq_two_mul_orbitCount_sub_three_of_charP_ne_two (K := K) (p := p) hp
    omega
  · intro hp
    subst hp
    exact card_eq_orbitCount_sub_two_of_char_two (K := K)

/-! ## §197.2 「3」与标签解耦 -/

omit [Fintype K] [DecidableEq K] in
/-- ★★★★ 三条退化轨道的基数只要求三个互异标号：与标号类型无关（`Fin 4`／`Fin n` 通吃）。 -/
theorem degenerate_ncard_label_free {L : Type} (a b c : L) (hab : a ≠ b) (hac : a ≠ c)
    (hbc : b ≠ c) :
    Nat.card ↥({((a, (0 : K))), ((b, 0)), ((c, 0))} : Set (L × K)) = 3 := by
  have h1 : ((a, (0 : K))) ∉ ({((b, 0)), ((c, 0))} : Set (L × K)) := by
    intro h
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq] at h
    rcases h with h | h
    · exact hab h.1
    · exact hac h.1
  have h2 : ((b, (0 : K))) ∉ ({((c, 0))} : Set (L × K)) := by
    intro h
    simp only [Set.mem_singleton_iff, Prod.mk.injEq] at h
    exact hbc h.1
  rw [Nat.card_coe_set_eq]
  rw [show ({((a, (0 : K))), ((b, 0)), ((c, 0))} : Set (L × K))
      = insert ((a, (0 : K))) (insert ((b, 0)) {((c, 0))}) from rfl]
  rw [Set.ncard_insert_of_notMem h1, Set.ncard_insert_of_notMem h2, Set.ncard_singleton]

omit [Fintype K] [DecidableEq K] in
/-- `Fin 4` 版与本批抽象版一致（回归核对）。 -/
theorem degenerate_ncard_fin_four :
    Nat.card ↥({((0, (0 : K))), ((1, 0)), ((2, 0))} : Set (Fin 4 × K)) = 3 :=
  degenerate_ncard_label_free (K := K) (0 : Fin 4) 1 2 (by decide) (by decide) (by decide)

/-! ## §197.3 闭环汇总 -/

/-- ★★★★★ §197 六合取：自反形态 / 读数形状判档 / 统一商式 / 轨道-稳定子恒等式 /
二值化回读 / 「3」与标签解耦。 -/
theorem zero_class_closure_verdict {p : ℕ} [CharP K p] (u : Kˣ) {L : Type} (a b c : L)
    (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    (Fintype.card K = if p = 2 then orbitCount K - 2 else 2 * (orbitCount K - 3) + 1)
    ∧ ((Fintype.card K = orbitCount K - 2) ↔ p = 2)
    ∧ (orbitCount K = 3 + (Fintype.card K - 1) / orbitLength p)
    ∧ (Nat.card Kˣ = (orbitCount K - 3) * (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard)
    ∧ (orbitCount K = 3 + Nat.card Kˣ / (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard)
    ∧ (Nat.card ↥({((a, (0 : K))), ((b, 0)), ((c, 0))} : Set (L × K)) = 3) :=
  ⟨card_eq_orbitCount_closed_form (K := K) (p := p),
    card_eq_closed_form_iff (K := K) (p := p),
    orbitCount_unified (K := K) (p := p),
    units_ncard_eq_orbits_mul_orbit_ncard (K := K) (p := p) u,
    orbitCount_eq_three_add_units_div_orbit_ncard (K := K) (p := p) u,
    degenerate_ncard_label_free (K := K) a b c hab hac hbc⟩

end MUFPF.ZeroClassClosure