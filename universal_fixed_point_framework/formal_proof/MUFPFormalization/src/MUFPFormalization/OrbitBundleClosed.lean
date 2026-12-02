/-
MUFPF / §158：轨道束计数闭式——把「点数 = 轨道数 × 轨道大小」的因子换成域闭式。

§157 已把乘式写成定理，但「轨道数 `k`」仍是商类型基数，三块轴侧的乘式因子也没写成
`轨道数 × 轨道大小` 的形状。本批把两件事一起收束：

1. `k` 的域闭式：`2k = |Kˣ|`（奇特征）、`k = |Kˣ|`（特征 2），由 §148 `doubleOrbitCard`
   与 §146 `two_mul_neQuot_card`／`neQuot_card_char_two_sub` 合成；
2. 由此 `|nzPair| = k × 2|Kˣ| = |Kˣ|²`——与 §155 `card_double_part`（`Kˣ × Kˣ` 口径）
   两路同值，互为校验；
3. 四块全称：每块都写成 `轨道数 × 轨道大小`，轴侧轨道数取 1；
4. 合计：`1·1 + 1·|Kˣ| + 1·|Kˣ| + k·2|Kˣ| = |K|²`，即轨道束把点数算满。

依赖：§157 `OrbitBundleCount`、§148 `DoubleOrbitLabel`、§146 `SignHalving`、
§155 `SupportCardPartition`、§156 `SupportSplitEquiv`。
-/

import MUFPFormalization.OrbitBundleCount
import MUFPFormalization.SignHalving
import MUFPFormalization.DoubleOrbitLabel
import MUFPFormalization.SupportCardPartition
import MUFPFormalization.SupportSplitEquiv
import Mathlib.Tactic

universe u

open MUFPF.DoubleOrbitLabel MUFPF.NonzeroParamSpace MUFPF.SignHalving
  MUFPF.SupportCardPartition MUFPF.SupportSplitEquiv MUFPF.OrbitBundleCount

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

namespace MUFPF.OrbitBundleClosed

/-! ## `k` 的域闭式 -/

/-- ★★★★ 奇特征：`2 · #(双非零轨道) = |Kˣ|`。 -/
theorem two_mul_nzQuot_card (h2 : (-1 : K) ≠ 1) :
    2 * Nat.card (Quotient (nzSetoid K)) = Fintype.card Kˣ := by
  rw [doubleOrbitCard K, two_mul_neQuot_card (K := K) h2, card_units_eq (K := K)]

/-- ★★★★ 特征 2：`#(双非零轨道) = |Kˣ|`。 -/
theorem nzQuot_card_char_two (h2 : (-1 : K) = 1) :
    Nat.card (Quotient (nzSetoid K)) = Fintype.card Kˣ := by
  rw [doubleOrbitCard K, neQuot_card_char_two_sub (K := K) h2, card_units_eq (K := K)]

/-- ★★★★ 奇特征：`#(双非零轨道) = (|K| − 1)/2`（把 `k` 换成只含 `|K|` 的闭式）。 -/
theorem nzQuot_card_half (h2 : (-1 : K) ≠ 1) :
    Nat.card (Quotient (nzSetoid K)) = (Fintype.card K - 1) / 2 := by
  rw [doubleOrbitCard K, neQuot_card_odd (K := K) h2]

/-- ★★★★ 特征 2：`#(双非零轨道) = |K| − 1`。 -/
theorem nzQuot_card_char_two_sub (h2 : (-1 : K) = 1) :
    Nat.card (Quotient (nzSetoid K)) = Fintype.card K - 1 := by
  rw [doubleOrbitCard K, neQuot_card_char_two_sub (K := K) h2]

/-! ## 双非零片：乘式与闭式合流 -/

/-- 商基数与 `Fintype.card` 口径互换（§119 全局实例在两侧给同一数）。 -/
theorem nzQuot_card_eq_fintype_card :
    Nat.card (Quotient (nzSetoid K)) = Fintype.card (Quotient (nzSetoid K)) :=
  Nat.card_eq_fintype_card

/-- ★★★★ 奇特征：`|双非零片| = |Kˣ|²`（由乘式 + `2k = |Kˣ|` 合成）。 -/
theorem nzPair_card_closed (h2 : (-1 : K) ≠ 1) :
    Fintype.card (nzPair K) = Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [nzPair_card_via_orbits (K := K) h2, ← nzQuot_card_eq_fintype_card (K := K)]
  calc Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ)
      = (2 * Nat.card (Quotient (nzSetoid K))) * Fintype.card Kˣ := by ring
    _ = Fintype.card Kˣ * Fintype.card Kˣ := by rw [two_mul_nzQuot_card (K := K) h2]

/-- ★★★★ 特征 2：`|双非零片| = |Kˣ|²`。 -/
theorem nzPair_card_closed_char_two (h2 : (-1 : K) = 1) :
    Fintype.card (nzPair K) = Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [nzPair_card_via_orbits_char_two (K := K) h2, ← nzQuot_card_eq_fintype_card (K := K),
    nzQuot_card_char_two (K := K) h2]

/-- ★★★★ 奇特征：`|DoublePt| = |Kˣ|²`（与 §155 `card_double_part` 同值，两路校验）。 -/
theorem doublePt_card_closed (h2 : (-1 : K) ≠ 1) :
    Fintype.card (DoublePt K) = Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [card_double_part_nzPair (K := K), nzPair_card_closed (K := K) h2]

/-- ★★★★ 特征 2：`|DoublePt| = |Kˣ|²`。 -/
theorem doublePt_card_closed_char_two (h2 : (-1 : K) = 1) :
    Fintype.card (DoublePt K) = Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [card_double_part_nzPair (K := K), nzPair_card_closed_char_two (K := K) h2]

/-! ## 四块全称：每块 = 轨道数 × 轨道大小 -/

/-- ★★★★ 奇特征：四块都写成 `轨道数 × 轨道大小`（轴侧各 1 轨，双非零 `k` 轨）。 -/
theorem all_blocks_orbit_bundle (h2 : (-1 : K) ≠ 1) :
    (Fintype.card (ZeroPt K) = 1 * 1) ∧
      (Fintype.card (FirstPt K) = 1 * Fintype.card Kˣ) ∧
      (Fintype.card (SecondPt K) = 1 * Fintype.card Kˣ) ∧
      (Fintype.card (DoublePt K) =
        Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [card_zero_part (K := K)]
  · rw [card_first_part (K := K), Nat.one_mul]
  · rw [card_second_part (K := K), Nat.one_mul]
  · rw [card_double_part_nzPair (K := K), nzPair_card_via_orbits (K := K) h2,
      nzQuot_card_eq_fintype_card (K := K)]

/-- ★★★★ 特征 2：四块乘式（双非零 `k` 轨，每轨 `|Kˣ|`）。 -/
theorem all_blocks_orbit_bundle_char_two (h2 : (-1 : K) = 1) :
    (Fintype.card (ZeroPt K) = 1 * 1) ∧
      (Fintype.card (FirstPt K) = 1 * Fintype.card Kˣ) ∧
      (Fintype.card (SecondPt K) = 1 * Fintype.card Kˣ) ∧
      (Fintype.card (DoublePt K) =
        Nat.card (Quotient (nzSetoid K)) * Fintype.card Kˣ) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [card_zero_part (K := K)]
  · rw [card_first_part (K := K), Nat.one_mul]
  · rw [card_second_part (K := K), Nat.one_mul]
  · rw [card_double_part_nzPair (K := K), nzPair_card_via_orbits_char_two (K := K) h2,
      nzQuot_card_eq_fintype_card (K := K)]

/-! ## 合计：轨道束把点数算满 -/

/-- ★★★★ 奇特征：`1·1 + 1·|Kˣ| + 1·|Kˣ| + k·2|Kˣ| = |K|²`。 -/
theorem orbit_bundle_sum_closed (h2 : (-1 : K) ≠ 1) :
    1 * 1 + 1 * Fintype.card Kˣ + 1 * Fintype.card Kˣ +
        Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) =
      Fintype.card K * Fintype.card K := by
  have hd : Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) =
      Fintype.card Kˣ * Fintype.card Kˣ := by
    rw [nzQuot_card_eq_fintype_card (K := K), ← nzPair_card_via_orbits (K := K) h2]
    exact nzPair_card_closed (K := K) h2
  rw [hd, card_units_add_one (K := K)]
  ring

/-- ★★★★ 特征 2：`1·1 + 1·|Kˣ| + 1·|Kˣ| + k·|Kˣ| = |K|²`。 -/
theorem orbit_bundle_sum_closed_char_two (h2 : (-1 : K) = 1) :
    1 * 1 + 1 * Fintype.card Kˣ + 1 * Fintype.card Kˣ +
        Nat.card (Quotient (nzSetoid K)) * Fintype.card Kˣ =
      Fintype.card K * Fintype.card K := by
  have hd : Nat.card (Quotient (nzSetoid K)) * Fintype.card Kˣ =
      Fintype.card Kˣ * Fintype.card Kˣ := by
    rw [nzQuot_card_eq_fintype_card (K := K), ← nzPair_card_via_orbits_char_two (K := K) h2]
    exact nzPair_card_closed_char_two (K := K) h2
  rw [hd, card_units_add_one (K := K)]
  ring

omit [Field K] [DecidableEq K] in
/-- ★★★ 点数闭式：`|K × K| = |K|²`（特征无关）。 -/
theorem point_count_sq :
    Fintype.card (K × K) = Fintype.card K * Fintype.card K :=
  Fintype.card_prod K K

/-- ★★★★ 点数经轨道束重推：`|K × K| = 四块乘式之和 = |K|²`（不经 `card_prod`）。 -/
theorem point_count_via_bundle (h2 : (-1 : K) ≠ 1) :
    Fintype.card (K × K) =
      1 * 1 + 1 * Fintype.card Kˣ + 1 * Fintype.card Kˣ +
        Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) := by
  rw [support_card_via_equiv (K := K)]
  have hd : Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) =
      Fintype.card Kˣ * Fintype.card Kˣ := by
    rw [nzQuot_card_eq_fintype_card (K := K), ← nzPair_card_via_orbits (K := K) h2]
    exact nzPair_card_closed (K := K) h2
  rw [hd]
  ring

/-! ## 全部用 `|K|` 表达的闭式 -/

/-- ★★★★ 奇特征：`|双非零片| = (|K| − 1)²`（把 `|Kˣ|` 也换成 `|K|`）。 -/
theorem nzPair_card_sq (h2 : (-1 : K) ≠ 1) :
    Fintype.card (nzPair K) = (Fintype.card K - 1) * (Fintype.card K - 1) := by
  rw [nzPair_card_closed (K := K) h2, card_units_eq (K := K)]

/-- ★★★★ 特征 2：`|双非零片| = (|K| − 1)²`。 -/
theorem nzPair_card_sq_char_two (h2 : (-1 : K) = 1) :
    Fintype.card (nzPair K) = (Fintype.card K - 1) * (Fintype.card K - 1) := by
  rw [nzPair_card_closed_char_two (K := K) h2, card_units_eq (K := K)]

/-! ## 判决 -/

/-- 判决合取：`k` 的域闭式 ∧ 双非零片闭式 ∧ 四块乘式 ∧ 合计 = `|K|²`。 -/
theorem orbit_bundle_closed_verdict (h2 : (-1 : K) ≠ 1) :
    (2 * Nat.card (Quotient (nzSetoid K)) = Fintype.card Kˣ) ∧
      (Fintype.card (DoublePt K) = Fintype.card Kˣ * Fintype.card Kˣ) ∧
      (Fintype.card (FirstPt K) = 1 * Fintype.card Kˣ) ∧
      (1 * 1 + 1 * Fintype.card Kˣ + 1 * Fintype.card Kˣ +
          Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) =
        Fintype.card K * Fintype.card K) :=
  ⟨two_mul_nzQuot_card (K := K) h2, doublePt_card_closed (K := K) h2,
    (all_blocks_orbit_bundle (K := K) h2).2.1, orbit_bundle_sum_closed (K := K) h2⟩

/-- 判决（`|K|` 口径）：`k = (|K|−1)/2` ∧ 双非零片与 `DoublePt` 同为 `(|K|−1)²` ∧ 合计闭式。 -/
theorem orbit_bundle_closed_verdict_half (h2 : (-1 : K) ≠ 1) :
    Nat.card (Quotient (nzSetoid K)) = (Fintype.card K - 1) / 2 ∧
      Fintype.card (nzPair K) = (Fintype.card K - 1) * (Fintype.card K - 1) ∧
      Fintype.card (DoublePt K) = (Fintype.card K - 1) * (Fintype.card K - 1) ∧
      (1 * 1 + 1 * Fintype.card Kˣ + 1 * Fintype.card Kˣ +
          Nat.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) =
        Fintype.card K * Fintype.card K) :=
  ⟨nzQuot_card_half (K := K) h2, nzPair_card_sq (K := K) h2,
    by rw [card_double_part_nzPair (K := K)]; exact nzPair_card_sq (K := K) h2,
    orbit_bundle_sum_closed (K := K) h2⟩

end MUFPF.OrbitBundleClosed
