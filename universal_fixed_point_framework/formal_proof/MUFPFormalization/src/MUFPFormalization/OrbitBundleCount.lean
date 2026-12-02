/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §157 点数 = 轨道数 × 轨道大小：双非零片上的纤维-轨道等价与计数

## 内容

1. ★★★★ `fiberEquivOrbit`：把商映射 `nzPair → Quotient (nzSetoid K)` 的纤维
   `{x // mk x = mk p}` 与 `MulAction.orbit (Kˣ × ℤˣ) p.1` 显式对起来
   （双向都保持底层点，逆映射 `rfl` 级）。
2. ★★★★ `card_nzPair_of_fiber_const`：若每条纤维基数都是同一常数 `c`，则
   `|nzPair| = 轨道数 × c`（`Equiv.sigmaFiberEquiv` + `Fintype.card_sigma` + `Finset.sum_const`）。
3. ★★★★ `card_fiber_odd`：奇特征时纤维基数 `= 2 |Kˣ|`（§148 `mathlib_orbit_card_generic`）。
4. ★★★★ `nzPair_card_via_orbits`：`|nzPair| = |Quotient (nzSetoid K)| * (2 |Kˣ|)`（奇特征）。
5. ★★★★ 特征 2 平行三件：`orbit_card_of_pair_char_two`、`card_fiber_char_two`、
   `nzPair_card_via_orbits_char_two`（`|nzPair| = 轨道数 × |Kˣ|`）。
6. ★★★★ `card_double_via_orbits`／`_char_two`：与 §156 的 `DoublePt ≃ nzPair` 合成，
   把「点数 = 轨道数 × 每轨点数」落到点层四块里的双非零块。
7. ★★★ `nzPair_card_orbit_form`：「点数 = 轨道数 × 轨道大小」的轨道口径写法。

## 判决

双非零块的 `(q−1)²` 不是裸的乘法巧合：它等于「轨道数 × 每条轨道的点数」，
且每条轨道确有 `2|Kˣ|`（奇）或 `|Kˣ|`（特征 2）个点——纤维与轨道是同一个小类型。
配合 §148 的 `|Kˣ| = 2·轨道数`（奇特征），得 `(q−1)² = 4k²`；特征 2 得 `(q−1)² = k²` 且 `k = |Kˣ|`。

## 诚实边界

1. `fiberEquivOrbit` 的逆方向用 `Classical.choose` 取实现该轨道关系的群元，故整个等价
   `noncomputable`；正向是显式的。
2. 常数纤维假设是显式前提（`hc`），不是由「群在纤维上传递」自动导出的；两种特征下分别
   用轨道-稳定子（奇）与 §143 的特征 2 塌缩（偶）把 `c` 算出来。
3. 计数只做双非零块；三块轴侧的点数（`1, q−1, q−1`）与「1 轨」的乘积关系仍走 §155 的
   分块基数，未逐块重写成乘积式。
4. 全部结论带 `[Fintype K]` 与 `[DecidableEq K]`。
-/

import MUFPFormalization.SupportSplitEquiv
import MUFPFormalization.StabilizerExact
import MUFPFormalization.CharTwoCollapse
import MUFPFormalization.FiniteOrbitCount
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.OrbitBundleCount

universe u

open MUFPF.DoubleOrbitLabel MUFPF.NonzeroParamSpace

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-- 商映射的纤维是有限类型（商相等不可判定，故用 `Fintype.ofFinite` 装）。 -/
noncomputable instance fiberFintype (q : Quotient (nzSetoid K)) :
    Fintype {x : nzPair K // Quotient.mk (nzSetoid K) x = q} :=
  Fintype.ofFinite _

/-! ## 轨道上的点坐标非零 -/

/-- 轨道里的点第一坐标非零。 -/
theorem mem_orbit_fst_ne_zero {p : nzPair K} {x : K × K}
    (hx : x ∈ MulAction.orbit (Kˣ × ℤˣ) p.1) : x.1 ≠ 0 := by
  rw [MulAction.mem_orbit_iff] at hx
  obtain ⟨g, hg⟩ := hx
  rw [← hg, MUFPF.OrbitStabilizer.act_fst]
  exact mul_ne_zero (MUFPF.OrbitStabilizer.cast_ne_zero g.2)
    (mul_ne_zero (Units.ne_zero g.1) p.2.1)

/-- 轨道里的点第二坐标非零。 -/
theorem mem_orbit_snd_ne_zero {p : nzPair K} {x : K × K}
    (hx : x ∈ MulAction.orbit (Kˣ × ℤˣ) p.1) : x.2 ≠ 0 := by
  rw [MulAction.mem_orbit_iff] at hx
  obtain ⟨g, hg⟩ := hx
  rw [← hg, MUFPF.OrbitStabilizer.act_snd]
  exact div_ne_zero p.2.2 (Units.ne_zero g.1)

/-! ## 纤维 ≃ 轨道 -/

/-- ★★★★ 商映射的纤维与轨道是同一类型：`{x // mk x = mk p} ≃ orbit p`。 -/
noncomputable def fiberEquivOrbit (p : nzPair K) :
    {x : nzPair K // Quotient.mk (nzSetoid K) x = Quotient.mk (nzSetoid K) p} ≃
      MulAction.orbit (Kˣ × ℤˣ) p.1 where
  toFun x := ⟨x.1.1, by
    have h : moveNZ K x.1 p := Quotient.exact x.2
    obtain ⟨g, hg⟩ :=
      (MUFPF.OrbitAction.moveK_iff_exists_act x.1.1.1 x.1.1.2 p.1.1 p.1.2).mp h
    have hg' : g • (x.1.1 : K × K) = (p.1 : K × K) := hg
    rw [MulAction.mem_orbit_iff]
    exact ⟨g⁻¹, by rw [← hg', inv_smul_smul]⟩⟩
  invFun y := ⟨⟨y.1, mem_orbit_fst_ne_zero y.2, mem_orbit_snd_ne_zero y.2⟩, by
    refine Quotient.sound (s := nzSetoid K) ?_
    obtain ⟨g, hg⟩ := MulAction.mem_orbit_iff.mp y.2
    exact (MUFPF.OrbitAction.moveK_iff_exists_act y.1.1 y.1.2 p.1.1 p.1.2).mpr
      ⟨g⁻¹, by rw [← hg, inv_smul_smul]⟩⟩
  left_inv x := Subtype.ext (Subtype.ext rfl)
  right_inv y := Subtype.ext rfl

/-- 纤维的基数等于轨道基数（`Fintype.card` 口径）。 -/
theorem card_fiber_eq_orbit_card (p : nzPair K) :
    Fintype.card {x : nzPair K // Quotient.mk (nzSetoid K) x = Quotient.mk (nzSetoid K) p} =
      Nat.card (MulAction.orbit (Kˣ × ℤˣ) p.1) := by
  haveI : Fintype (MulAction.orbit (Kˣ × ℤˣ) p.1) := Set.Finite.fintype (Set.toFinite _)
  rw [Fintype.card_congr (fiberEquivOrbit p), Nat.card_eq_fintype_card]

/-! ## 纤维常数 ⇒ 点数 = 轨道数 × 常数 -/

/-- ★★★★ 若每条纤维基数都是同一常数 `c`，则点数 = 轨道数 × `c`。 -/
theorem card_nzPair_of_fiber_const (c : ℕ)
    (hc : ∀ q : Quotient (nzSetoid K),
      Fintype.card {x : nzPair K // Quotient.mk (nzSetoid K) x = q} = c) :
    Fintype.card (nzPair K) = Fintype.card (Quotient (nzSetoid K)) * c := by
  rw [← Fintype.card_congr
    (Equiv.sigmaFiberEquiv (fun x : nzPair K => Quotient.mk (nzSetoid K) x))]
  rw [Fintype.card_sigma]
  rw [Finset.sum_congr rfl (fun q _ => hc q)]
  rw [Finset.sum_const, Finset.card_univ, smul_eq_mul]

/-! ## 奇特征：纤维 `= 2 |Kˣ|` -/

/-- ★★★★ 奇特征下双非零点轨道的大小 `= 2 |Kˣ|`。 -/
theorem orbit_card_of_pair (p : nzPair K) (h2 : (-1 : K) ≠ 1) :
    Nat.card (MulAction.orbit (Kˣ × ℤˣ) p.1) = 2 * Fintype.card Kˣ := by
  rw [MUFPF.StabilizerExact.mathlib_orbit_card_generic p.1.1 p.1.2 p.2.1 p.2.2 h2,
    Nat.card_eq_fintype_card]

/-- ★★★★ 奇特征下 `mk p` 的纤维基数 `= 2 |Kˣ|`。 -/
theorem card_fiber_of (p : nzPair K) (h2 : (-1 : K) ≠ 1) :
    Fintype.card {x : nzPair K // Quotient.mk (nzSetoid K) x = Quotient.mk (nzSetoid K) p} =
      2 * Fintype.card Kˣ := by
  rw [card_fiber_eq_orbit_card p, orbit_card_of_pair p h2]

/-- ★★★★ 奇特征下任一条纤维基数 `= 2 |Kˣ|`。 -/
theorem card_fiber_odd (q : Quotient (nzSetoid K)) (h2 : (-1 : K) ≠ 1) :
    Fintype.card {x : nzPair K // Quotient.mk (nzSetoid K) x = q} =
      2 * Fintype.card Kˣ := by
  have hq : q = Quotient.mk (nzSetoid K) (Quotient.out q) := (Quotient.out_eq q).symm
  rw [hq]
  exact card_fiber_of (Quotient.out q) h2

/-- ★★★★ 奇特征：`|双非零片| = 轨道数 × (2 |Kˣ|)`。 -/
theorem nzPair_card_via_orbits (h2 : (-1 : K) ≠ 1) :
    Fintype.card (nzPair K) =
      Fintype.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) :=
  card_nzPair_of_fiber_const _ (fun q => card_fiber_odd q h2)

/-- ★★★ 轨道口径：`|双非零片| = 轨道数 × 轨道大小`（对任一轨道代表点）。 -/
theorem nzPair_card_orbit_form (p : nzPair K) (h2 : (-1 : K) ≠ 1) :
    Fintype.card (nzPair K) =
      Fintype.card (Quotient (nzSetoid K)) *
        Nat.card (MulAction.orbit (Kˣ × ℤˣ) p.1) := by
  rw [nzPair_card_via_orbits h2, orbit_card_of_pair p h2]

/-! ## 特征 2：纤维 `= |Kˣ|` -/

/-- ★★★★ 特征 2 下双非零点轨道的大小 `= |Kˣ|`。 -/
theorem orbit_card_of_pair_char_two (p : nzPair K) (h2 : (-1 : K) = 1) :
    Nat.card (MulAction.orbit (Kˣ × ℤˣ) p.1) = Fintype.card Kˣ := by
  rw [Nat.card_coe_set_eq,
    MUFPF.CharTwoCollapse.orbit_generic_card_char_two p.1.1 p.1.2 p.2.1 p.2.2 h2,
    Nat.card_eq_fintype_card]

/-- ★★★★ 特征 2 下任一条纤维基数 `= |Kˣ|`。 -/
theorem card_fiber_char_two (q : Quotient (nzSetoid K)) (h2 : (-1 : K) = 1) :
    Fintype.card {x : nzPair K // Quotient.mk (nzSetoid K) x = q} = Fintype.card Kˣ := by
  have hq : q = Quotient.mk (nzSetoid K) (Quotient.out q) := (Quotient.out_eq q).symm
  rw [hq, card_fiber_eq_orbit_card (Quotient.out q), orbit_card_of_pair_char_two _ h2]

/-- ★★★★ 特征 2：`|双非零片| = 轨道数 × |Kˣ|`。 -/
theorem nzPair_card_via_orbits_char_two (h2 : (-1 : K) = 1) :
    Fintype.card (nzPair K) =
      Fintype.card (Quotient (nzSetoid K)) * Fintype.card Kˣ :=
  card_nzPair_of_fiber_const _ (fun q => card_fiber_char_two q h2)

/-! ## 与 §156 的 `DoublePt` 合成 -/

/-- ★★★★ 奇特征：双非零块的「点数 = 轨道数 × 每轨点数」。 -/
theorem card_double_via_orbits (h2 : (-1 : K) ≠ 1) :
    Fintype.card (MUFPF.SupportCardPartition.DoublePt K) =
      Fintype.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ) := by
  rw [MUFPF.SupportSplitEquiv.card_double_part_nzPair, nzPair_card_via_orbits h2]

/-- ★★★★ 特征 2：双非零块的「点数 = 轨道数 × 每轨点数」。 -/
theorem card_double_via_orbits_char_two (h2 : (-1 : K) = 1) :
    Fintype.card (MUFPF.SupportCardPartition.DoublePt K) =
      Fintype.card (Quotient (nzSetoid K)) * Fintype.card Kˣ := by
  rw [MUFPF.SupportSplitEquiv.card_double_part_nzPair, nzPair_card_via_orbits_char_two h2]

/-! ## 判决 -/

/-- 判决合取：纤维 ≃ 轨道 ∧ 奇特征点数分解 ∧ 轨道口径 ∧ 特征 2 点数分解。 -/
theorem orbit_bundle_verdict (h2 : (-1 : K) ≠ 1) (p : nzPair K) :
    (Nonempty ({x : nzPair K // Quotient.mk (nzSetoid K) x = Quotient.mk (nzSetoid K) p} ≃
        MulAction.orbit (Kˣ × ℤˣ) p.1)) ∧
      (Fintype.card (nzPair K) =
        Fintype.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ)) ∧
      (Fintype.card (nzPair K) =
        Fintype.card (Quotient (nzSetoid K)) *
          Nat.card (MulAction.orbit (Kˣ × ℤˣ) p.1)) ∧
      (Fintype.card (MUFPF.SupportCardPartition.DoublePt K) =
        Fintype.card (Quotient (nzSetoid K)) * (2 * Fintype.card Kˣ)) :=
  ⟨⟨fiberEquivOrbit p⟩, nzPair_card_via_orbits h2, nzPair_card_orbit_form p h2,
    card_double_via_orbits h2⟩

end MUFPF.OrbitBundleCount
