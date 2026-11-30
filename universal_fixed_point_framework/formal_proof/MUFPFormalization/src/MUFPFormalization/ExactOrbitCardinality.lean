import MUFPFormalization.FiniteOrbitCount
import MUFPFormalization.SupportDichotomyBothSides
import Mathlib.Tactic

/-!
# §123 精确轨道基数：实 `3 × 3` 网格上 `Fintype.card (Quotient gridSetoid) = 4`

§119 只给计数**等式**（轨道数 = 标签值域大小），把具体数字留给数值脚本；§121／§122 又把复侧计数
与双侧支撑补齐，但「4」这个数始终停在数值层。本模块把它落成机检的**基数等式**，并给出一个
**可计算的类函数**（`decide` 级可求值）：

- `repV : Fin 4 → Fin 3 × Fin 3`：四个代表点（原点 / `b` 轴 / `c` 轴 / 全支撑），
  按 `i.val` 直接定义（不用向量记法，使 `fin_cases` 给出的 `Fin.mk` 见证也能定义式归约）；
- `supp_rep_zero/one/two/three`：四代表支撑分别是 `∅` / `{1}` / `{0}` / `univ`
  —— 两两不同，这是单射的全部依据（`norm_num` 直接算实数值）；
- `cls : Fin 3 × Fin 3 → Fin 4`：**按指标定义的可计算类函数**（不查表、不取商），
  `cls_spec` 逐点给出 `gridSetoid (repV (cls g)) g` 的显式 `λ` 见证（九点穷举）；
- ★★ `rep_class_injective`（支撑互异）/ `rep_class_surjective`（九点穷举）⇒
  ★★★ `exact_grid_card : Fintype.card (Quotient gridSetoid) = 4`；
- ★★ `image_card : (univ.image cls).card = 4`：**由 `decide` 直接判定**；
- ★★ `cls_eq_of_move`：`cls` 是轨道不变量 ⇒ `orbit_card_eq_image_card`（§119 计数等式可求值）；
- `exact_count_verdict`：五合取。

判决：§119.7-1 登记的「只有等式、没有数字」在本实例上关闭——数字 4 既是基数定理，又是
`decide` 可复算的值。四点对应 §106 的三个零型加 §110 的非零满支撑类，即零区三分 + 非零区一分 = 4，
与 §122 的双侧判决（零区完备、非零区零分辨）逐项吻合。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ExactOrbitCardinality

open MUFPF.FiniteOrbitCount (cell ptR gridSetoid instFintypeQuotient)
open MUFPF.RealSupportOrbitAudit (suppR suppR_move)
open MUFPF.MixedZeroOrbitAudit (mixedMove)

/-! ## 四个代表点 -/

/-- 四个代表点：原点（`0`）、`b` 轴（`1`）、`c` 轴（`2`）、全支撑（`3`）。 -/
def repV (i : Fin 4) : Fin 3 × Fin 3 :=
  match i.val with
  | 0 => (1, 1)
  | 1 => (1, 2)
  | 2 => (2, 1)
  | _ => (2, 2)

/-! ## 四个代表的支撑 -/

/-- 原点代表：支撑空。 -/
theorem supp_rep_zero : suppR (ptR (repV 0)) = ∅ := by
  norm_num [repV, ptR, cell, suppR]

/-- `b = 0, c = 1`：支撑 `{1}`。 -/
theorem supp_rep_one : suppR (ptR (repV 1)) = ({(1 : Fin 2)} : Finset (Fin 2)) := by
  norm_num [repV, ptR, cell, suppR]

/-- `b = 1, c = 0`：支撑 `{0}`。 -/
theorem supp_rep_two : suppR (ptR (repV 2)) = ({(0 : Fin 2)} : Finset (Fin 2)) := by
  norm_num [repV, ptR, cell, suppR]

/-- `b = c = 1`：支撑满。 -/
theorem supp_rep_three : suppR (ptR (repV 3)) = (Finset.univ : Finset (Fin 2)) := by
  norm_num [repV, ptR, cell, suppR]

/-! ## 可计算的类函数 -/

/-- 按指标定义的类函数：`b = 0` 且 `c = 0` ↦ 0、`b = 0` ↦ 1、`c = 0` ↦ 2、否则 ↦ 3。 -/
def cls (g : Fin 3 × Fin 3) : Fin 4 :=
  if g.1 = 1 then (if g.2 = 1 then 0 else 1) else (if g.2 = 1 then 2 else 3)

/-- ★★ 每个点都与其 `cls` 代表同轨（九点穷举，显式 `λ` 见证）。 -/
theorem cls_spec (g : Fin 3 × Fin 3) : gridSetoid (repV (cls g)) g := by
  obtain ⟨a, b⟩ := g
  fin_cases a <;> fin_cases b
  · show gridSetoid (repV 3) ((0, 0) : Fin 3 × Fin 3)
    refine ⟨-1, by norm_num, Or.inl ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 2) ((0, 1) : Fin 3 × Fin 3)
    refine ⟨-1, by norm_num, Or.inl ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 3) ((0, 2) : Fin 3 × Fin 3)
    refine ⟨1, by norm_num, Or.inr ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 1) ((1, 0) : Fin 3 × Fin 3)
    refine ⟨-1, by norm_num, Or.inl ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 0) ((1, 1) : Fin 3 × Fin 3)
    refine ⟨1, by norm_num, Or.inl ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 1) ((1, 2) : Fin 3 × Fin 3)
    refine ⟨1, by norm_num, Or.inl ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 3) ((2, 0) : Fin 3 × Fin 3)
    refine ⟨-1, by norm_num, Or.inr ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 2) ((2, 1) : Fin 3 × Fin 3)
    refine ⟨1, by norm_num, Or.inl ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]
  · show gridSetoid (repV 3) ((2, 2) : Fin 3 × Fin 3)
    refine ⟨1, by norm_num, Or.inl ⟨?_, ?_⟩⟩ <;> norm_num [repV, ptR, cell]

/-! ## 基数等式 -/

/-- ★ 代表点与同轨点同类的存在形式。 -/
theorem point_rep (a b : Fin 3) : ∃ i : Fin 4, gridSetoid (repV i) (a, b) :=
  ⟨cls (a, b), cls_spec (a, b)⟩

/-- ★★ 四个代表两两不同类：支撑互异 + `decide` 判定具体 `Finset` 不等。 -/
theorem rep_class_injective :
    Function.Injective (fun i : Fin 4 =>
      (Quotient.mk gridSetoid (repV i) : Quotient gridSetoid)) := by
  intro i j h
  have hs : gridSetoid (repV i) (repV j) := Quotient.exact h
  have hsupp : suppR (ptR (repV i)) = suppR (ptR (repV j)) := suppR_move hs
  fin_cases i <;> fin_cases j <;> norm_num [repV, ptR, cell, suppR] at hsupp
  all_goals first | rfl | exact absurd hsupp (by decide)

/-- ★★ 每个类都被四个代表之一实现（九点穷举）。 -/
theorem rep_class_surjective :
    Function.Surjective (fun i : Fin 4 =>
      (Quotient.mk gridSetoid (repV i) : Quotient gridSetoid)) := by
  intro q
  refine Quotient.inductionOn q ?_
  intro g
  obtain ⟨a, b⟩ := g
  obtain ⟨i, hi⟩ := point_rep a b
  exact ⟨i, Quotient.sound hi⟩

/-- ★★★ 精确轨道基数：实 `3 × 3` 网格上恰有 4 条轨道。 -/
theorem exact_grid_card : Fintype.card (Quotient gridSetoid) = 4 := by
  have h1 : Fintype.card (Fin 4) ≤ Fintype.card (Quotient gridSetoid) :=
    Fintype.card_le_of_injective
      (fun i : Fin 4 => (Quotient.mk gridSetoid (repV i) : Quotient gridSetoid))
      rep_class_injective
  have h2 : Fintype.card (Quotient gridSetoid) ≤ Fintype.card (Fin 4) :=
    Fintype.card_le_of_surjective
      (fun i : Fin 4 => (Quotient.mk gridSetoid (repV i) : Quotient gridSetoid))
      rep_class_surjective
  have h3 : Fintype.card (Fin 4) = 4 := Fintype.card_fin 4
  omega

/-- ★★ `decide` 级计数：可计算类函数的值域大小是 4。 -/
theorem image_card : (Finset.univ.image cls).card = 4 := by decide

/-- ★★ `cls` 是轨道不变量：同轨 ⇒ 类标号相同。 -/
theorem cls_eq_of_move {a b : Fin 3 × Fin 3} (h : gridSetoid a b) : cls a = cls b := by
  have ha : (Quotient.mk gridSetoid (repV (cls a)) : Quotient gridSetoid) =
      Quotient.mk gridSetoid a := Quotient.sound (cls_spec a)
  have hb : (Quotient.mk gridSetoid (repV (cls b)) : Quotient gridSetoid) =
      Quotient.mk gridSetoid b := Quotient.sound (cls_spec b)
  have hab : (Quotient.mk gridSetoid a : Quotient gridSetoid) = Quotient.mk gridSetoid b :=
    Quotient.sound h
  have hchain : (Quotient.mk gridSetoid (repV (cls a)) : Quotient gridSetoid) =
      Quotient.mk gridSetoid (repV (cls b)) := by
    rw [ha, hab, ← hb]
  exact rep_class_injective hchain

/-- ★★ 轨道数 = 可计算类函数的值域大小（§119 计数等式在此实例上可求值）。 -/
theorem orbit_card_eq_image_card :
    Fintype.card (Quotient gridSetoid) = (Finset.univ.image cls).card := by
  rw [exact_grid_card, image_card]

/-- 五合取判词。 -/
theorem exact_count_verdict :
    (∀ g : Fin 3 × Fin 3, gridSetoid (repV (cls g)) g)
    ∧ (∀ a b : Fin 3 × Fin 3, gridSetoid a b → cls a = cls b)
    ∧ (Fintype.card (Quotient gridSetoid) = 4)
    ∧ ((Finset.univ.image cls).card = 4)
    ∧ Fintype.card (Quotient gridSetoid) = (Finset.univ.image cls).card :=
  ⟨cls_spec, fun _ _ h => cls_eq_of_move h, exact_grid_card, image_card,
    orbit_card_eq_image_card⟩

end MUFPF.ExactOrbitCardinality