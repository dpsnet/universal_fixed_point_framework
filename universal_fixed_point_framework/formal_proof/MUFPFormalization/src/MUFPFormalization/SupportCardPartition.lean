/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §155 点集按支撑四分：四类基数 1, q−1, q−1, (q−1)²

## 内容

1. 四个支撑子类型：`ZeroPt`（零点）、`FirstPt`（第一轴非零）、`SecondPt`（第二轴非零）、
   `DoublePt`（双非零）。
2. ★★★★ 四条 `Equiv`：`zeroPtEquiv : ZeroPt ≃ PUnit`、`firstPtEquiv : FirstPt ≃ Kˣ`、
   `secondPtEquiv : SecondPt ≃ Kˣ`、`doublePtEquiv : DoublePt ≃ Kˣ × Kˣ`。
3. ★★★★ 四条基数：`card_zero_part = 1`、`card_first_part = |Kˣ|`、`card_second_part = |Kˣ|`、
   `card_double_part = |Kˣ|²`。
4. ★★★★ `card_units_add_one`：`|K| = |Kˣ| + 1`（由 `Fintype.card_units`）。
5. ★★★★ `support_card_sum`：`|K × K| = 1 + |Kˣ| + |Kˣ| + |Kˣ|²`。
6. `support_partition_verdict`：判决合取。

## 判决

点集的四类支撑基数与特征无关：`1, q−1, q−1, (q−1)²`，合计 `q²`。与 §147／§153 的**轨道**
四截面表（`1,1,1,2` 奇特征 ／ `1,1,1,1` 特征 2）对照可知：符号位只改写轨道层，不改写点层。

## 诚实边界

1. 本批给出四条 `Equiv` 与四条基数，合计恒等式走 `|K| = |Kˣ| + 1` 的算术；四类的互斥穷尽
   由 §147 `support_quadrichotomy` 保证，但未把 `classOf : K × K → Fin 4` 与四个子类型的
   fiber 等价显式写出（即未造 `K × K ≃ ZeroPt ⊕ FirstPt ⊕ SecondPt ⊕ DoublePt`）。
2. `doublePtEquiv` 用 `Kˣ × Kˣ` 而非 §144 的 `nzPair K`；两者等基数是 §144 `nzPair_card` 的内容。
3. 全部结论带 `[DecidableEq K]`（子类型 `Fintype` 需谓词可判定）。
-/

import MUFPFormalization.ThreePlusDouble
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.SupportCardPartition

universe u

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 四个支撑子类型 -/

/-- 零点。 -/
abbrev ZeroPt (K : Type u) [Field K] : Type u := {p : K × K // p.1 = 0 ∧ p.2 = 0}

/-- 第一轴非零点（`b = 0`，`c ≠ 0`）。 -/
abbrev FirstPt (K : Type u) [Field K] : Type u := {p : K × K // p.1 = 0 ∧ p.2 ≠ 0}

/-- 第二轴非零点（`b ≠ 0`，`c = 0`）。 -/
abbrev SecondPt (K : Type u) [Field K] : Type u := {p : K × K // p.1 ≠ 0 ∧ p.2 = 0}

/-- 双非零点。 -/
abbrev DoublePt (K : Type u) [Field K] : Type u := {p : K × K // p.1 ≠ 0 ∧ p.2 ≠ 0}

/-! ## 四条等价 -/

/-- ★★★★ 零点类等价于 `Fin 1`。 -/
def zeroPtEquiv : ZeroPt K ≃ Fin 1 where
  toFun _ := 0
  invFun _ := ⟨(0, 0), rfl, rfl⟩
  left_inv p := by
    apply Subtype.ext
    show (0, 0) = p.1
    exact Prod.ext p.2.1.symm p.2.2.symm
  right_inv u := by fin_cases u; rfl

/-- ★★★★ 第一轴非零类等价于 `Kˣ`。 -/
def firstPtEquiv : FirstPt K ≃ Kˣ where
  toFun p := Units.mk0 p.1.2 p.2.2
  invFun u := ⟨(0, (u : K)), rfl, Units.ne_zero u⟩
  left_inv p := by
    apply Subtype.ext
    show (0, ((Units.mk0 p.1.2 p.2.2 : Kˣ) : K)) = p.1
    rw [Units.val_mk0]
    exact Prod.ext p.2.1.symm rfl
  right_inv u := Units.ext rfl

/-- ★★★★ 第二轴非零类等价于 `Kˣ`。 -/
def secondPtEquiv : SecondPt K ≃ Kˣ where
  toFun p := Units.mk0 p.1.1 p.2.1
  invFun u := ⟨((u : K), 0), Units.ne_zero u, rfl⟩
  left_inv p := by
    apply Subtype.ext
    show (((Units.mk0 p.1.1 p.2.1 : Kˣ) : K), 0) = p.1
    rw [Units.val_mk0]
    exact Prod.ext rfl p.2.2.symm
  right_inv u := Units.ext rfl

/-- ★★★★ 双非零类等价于 `Kˣ × Kˣ`。 -/
def doublePtEquiv : DoublePt K ≃ Kˣ × Kˣ where
  toFun p := (Units.mk0 p.1.1 p.2.1, Units.mk0 p.1.2 p.2.2)
  invFun q := ⟨((q.1 : K), (q.2 : K)), q.1.ne_zero, q.2.ne_zero⟩
  left_inv p := by
    apply Subtype.ext
    show (((Units.mk0 p.1.1 p.2.1 : Kˣ) : K), ((Units.mk0 p.1.2 p.2.2 : Kˣ) : K)) = p.1
    rw [Units.val_mk0, Units.val_mk0]
  right_inv q := Prod.ext (Units.ext rfl) (Units.ext rfl)

/-! ## 四条基数 -/

/-- ★★★★ 零点类基数 1。 -/
theorem card_zero_part : Fintype.card (ZeroPt K) = 1 := by
  rw [Fintype.card_congr zeroPtEquiv, Fintype.card_fin]

/-- ★★★★ 第一轴非零类基数 `|Kˣ|`。 -/
theorem card_first_part : Fintype.card (FirstPt K) = Fintype.card Kˣ :=
  Fintype.card_congr firstPtEquiv

/-- ★★★★ 第二轴非零类基数 `|Kˣ|`。 -/
theorem card_second_part : Fintype.card (SecondPt K) = Fintype.card Kˣ :=
  Fintype.card_congr secondPtEquiv

/-- ★★★★ 双非零类基数 `|Kˣ|²`。 -/
theorem card_double_part :
    Fintype.card (DoublePt K) = Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [Fintype.card_congr doublePtEquiv, Fintype.card_prod]

/-- ★★★★ `|K| = |Kˣ| + 1`。 -/
theorem card_units_add_one : Fintype.card K = Fintype.card Kˣ + 1 := by
  have hpos : 0 < Fintype.card K := Fintype.card_pos_iff.mpr ⟨0⟩
  rw [Fintype.card_units]
  omega

/-- ★★★★ 点集四类支撑基数之和 = `|K × K|`。 -/
theorem support_card_sum :
    Fintype.card (K × K) =
      1 + Fintype.card Kˣ + Fintype.card Kˣ + Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [Fintype.card_prod, card_units_add_one]
  ring

/-- 判决合取：四条基数 ∧ `|K| = |Kˣ| + 1` ∧ 合计恒等式。 -/
theorem support_partition_verdict :
    (Fintype.card (ZeroPt K) = 1) ∧
      (Fintype.card (FirstPt K) = Fintype.card Kˣ) ∧
      (Fintype.card (SecondPt K) = Fintype.card Kˣ) ∧
      (Fintype.card (DoublePt K) = Fintype.card Kˣ * Fintype.card Kˣ) ∧
      (Fintype.card K = Fintype.card Kˣ + 1) ∧
      (Fintype.card (K × K) =
        1 + Fintype.card Kˣ + Fintype.card Kˣ + Fintype.card Kˣ * Fintype.card Kˣ) :=
  ⟨card_zero_part, card_first_part, card_second_part, card_double_part,
    card_units_add_one, support_card_sum⟩

end MUFPF.SupportCardPartition
