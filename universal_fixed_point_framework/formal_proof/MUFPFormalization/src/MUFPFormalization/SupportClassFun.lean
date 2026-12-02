/-
MUFPF / §159：支撑集四分类函数——`classOf : K × K → Fin 4` 与其纤维等价。

§155 把点集按支撑切成四个子类型，§156 把四块拼成直和等价。两批都在「类型」层：
四块是四个**子类型**，没有把它们写成一个**函数**的纤维。本批补上：

1. `tagOf : K × K → Nat`（`0/1/2/3`），`classOf := ⟨tagOf, tagOf_lt_four⟩ : Fin 4`；
   `classOf` 是纯 `def`（只用 `if` 与 `DecidableEq K`），不含 `Classical`，可计算。
2. 四条 `classOf p = i ↔ 谓词`，四个方向都证（不只是「谓词 ⟹ 值」，还包括反解）。
3. 四条纤维等价：`{p // classOf p = i} ≃ ZeroPt K`／`FirstPt K`／`SecondPt K`／`DoublePt K`
   —— 把函数的口径与 §155 四个子类型焊死，闭合 §153 边界 3 的残余（`classOf` 与四个 fiber 的显式等价）。
4. 四条纤维基数 + `Fintype.card (K × K) = Σ i, |fiber i|`（`Equiv.sigmaFiberEquiv` + `card_sigma`），
   再算成 `1 + |Kˣ| + |Kˣ| + |Kˣ|²`——点数的第三条独立路径（不经 `card_prod`、不经直和）。

依赖：§155 `SupportCardPartition`（四个 abbrev 与四条基数）。
-/

import MUFPFormalization.SupportCardPartition
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

open MUFPF.SupportCardPartition

namespace MUFPF.SupportClassFun

universe u

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 分类函数 -/

/-- 支撑四分类的 `Nat` 标签：`0` 零点、`1` 第一轴、`2` 第二轴、`3` 双非零。 -/
def tagOf (p : K × K) : Nat :=
  if p.1 = 0 then (if p.2 = 0 then 0 else 1) else (if p.2 = 0 then 2 else 3)

/-- 标签值域是 `{0,1,2,3}`。 -/
theorem tagOf_lt_four (p : K × K) : tagOf p < 4 := by
  unfold tagOf
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- ★★★★ 支撑四分类函数；纯 `def`，不含 `Classical`。 -/
def classOf (p : K × K) : Fin 4 := ⟨tagOf p, tagOf_lt_four p⟩

/-- `classOf` 的底层值就是 `tagOf`（`rfl` 级）。 -/
theorem classOf_val (p : K × K) : (classOf p).val = tagOf p := rfl

/-- 判定律：`classOf p = i` 等价于 `tagOf p = i.val`。 -/
theorem classOf_eq_iff (p : K × K) (i : Fin 4) : classOf p = i ↔ tagOf p = i.val := by
  constructor
  · intro h
    rw [← h]
    rfl
  · intro h
    refine Fin.ext ?_
    rw [classOf_val]
    exact h

/-! ## 四条判定律（反解方向） -/

/-- `tagOf = 0` ⟺ 零点。 -/
theorem tagOf_zero_iff (p : K × K) : tagOf p = 0 ↔ p.1 = 0 ∧ p.2 = 0 := by
  unfold tagOf
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- `tagOf = 1` ⟺ 第一轴非零。 -/
theorem tagOf_first_iff (p : K × K) : tagOf p = 1 ↔ p.1 = 0 ∧ p.2 ≠ 0 := by
  unfold tagOf
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- `tagOf = 2` ⟺ 第二轴非零。 -/
theorem tagOf_second_iff (p : K × K) : tagOf p = 2 ↔ p.1 ≠ 0 ∧ p.2 = 0 := by
  unfold tagOf
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- `tagOf = 3` ⟺ 双非零。 -/
theorem tagOf_double_iff (p : K × K) : tagOf p = 3 ↔ p.1 ≠ 0 ∧ p.2 ≠ 0 := by
  unfold tagOf
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- ★★★★ `classOf p = 0` ⟺ 零点。 -/
theorem classOf_eq_zero_iff (p : K × K) : classOf p = 0 ↔ p.1 = 0 ∧ p.2 = 0 := by
  rw [classOf_eq_iff]
  have h : (0 : Fin 4).val = 0 := rfl
  rw [h, tagOf_zero_iff]

/-- ★★★★ `classOf p = 1` ⟺ 第一轴非零。 -/
theorem classOf_eq_one_iff (p : K × K) : classOf p = 1 ↔ p.1 = 0 ∧ p.2 ≠ 0 := by
  rw [classOf_eq_iff]
  have h : (1 : Fin 4).val = 1 := rfl
  rw [h, tagOf_first_iff]

/-- ★★★★ `classOf p = 2` ⟺ 第二轴非零。 -/
theorem classOf_eq_two_iff (p : K × K) : classOf p = 2 ↔ p.1 ≠ 0 ∧ p.2 = 0 := by
  rw [classOf_eq_iff]
  have h : (2 : Fin 4).val = 2 := rfl
  rw [h, tagOf_second_iff]

/-- ★★★★ `classOf p = 3` ⟺ 双非零。 -/
theorem classOf_eq_three_iff (p : K × K) : classOf p = 3 ↔ p.1 ≠ 0 ∧ p.2 ≠ 0 := by
  rw [classOf_eq_iff]
  have h : (3 : Fin 4).val = 3 := rfl
  rw [h, tagOf_double_iff]

/-! ## 求值律（正向，供计算） -/

theorem classOf_zero (p : K × K) (h1 : p.1 = 0) (h2 : p.2 = 0) : classOf p = 0 :=
  (classOf_eq_zero_iff p).mpr ⟨h1, h2⟩

theorem classOf_first (p : K × K) (h1 : p.1 = 0) (h2 : p.2 ≠ 0) : classOf p = 1 :=
  (classOf_eq_one_iff p).mpr ⟨h1, h2⟩

theorem classOf_second (p : K × K) (h1 : p.1 ≠ 0) (h2 : p.2 = 0) : classOf p = 2 :=
  (classOf_eq_two_iff p).mpr ⟨h1, h2⟩

theorem classOf_double (p : K × K) (h1 : p.1 ≠ 0) (h2 : p.2 ≠ 0) : classOf p = 3 :=
  (classOf_eq_three_iff p).mpr ⟨h1, h2⟩

/-! ## 四条纤维等价 -/

/-- ★★★★ 零点纤维 ≃ `ZeroPt`。 -/
def fiberZeroEquiv : {p : K × K // classOf p = 0} ≃ ZeroPt K where
  toFun q := ⟨q.1, (classOf_eq_zero_iff q.1).mp q.2⟩
  invFun q := ⟨q.1, (classOf_eq_zero_iff q.1).mpr q.2⟩
  left_inv q := Subtype.ext rfl
  right_inv q := Subtype.ext rfl

/-- ★★★★ 第一轴纤维 ≃ `FirstPt`。 -/
def fiberFirstEquiv : {p : K × K // classOf p = 1} ≃ FirstPt K where
  toFun q := ⟨q.1, (classOf_eq_one_iff q.1).mp q.2⟩
  invFun q := ⟨q.1, (classOf_eq_one_iff q.1).mpr q.2⟩
  left_inv q := Subtype.ext rfl
  right_inv q := Subtype.ext rfl

/-- ★★★★ 第二轴纤维 ≃ `SecondPt`。 -/
def fiberSecondEquiv : {p : K × K // classOf p = 2} ≃ SecondPt K where
  toFun q := ⟨q.1, (classOf_eq_two_iff q.1).mp q.2⟩
  invFun q := ⟨q.1, (classOf_eq_two_iff q.1).mpr q.2⟩
  left_inv q := Subtype.ext rfl
  right_inv q := Subtype.ext rfl

/-- ★★★★ 双非零纤维 ≃ `DoublePt`。 -/
def fiberDoubleEquiv : {p : K × K // classOf p = 3} ≃ DoublePt K where
  toFun q := ⟨q.1, (classOf_eq_three_iff q.1).mp q.2⟩
  invFun q := ⟨q.1, (classOf_eq_three_iff q.1).mpr q.2⟩
  left_inv q := Subtype.ext rfl
  right_inv q := Subtype.ext rfl

/-! ## 四条纤维基数 -/

theorem card_fiber_zero : Fintype.card {p : K × K // classOf p = 0} = 1 := by
  rw [Fintype.card_congr (fiberZeroEquiv (K := K)), card_zero_part]

theorem card_fiber_first :
    Fintype.card {p : K × K // classOf p = 1} = Fintype.card Kˣ := by
  rw [Fintype.card_congr (fiberFirstEquiv (K := K)), card_first_part]

theorem card_fiber_second :
    Fintype.card {p : K × K // classOf p = 2} = Fintype.card Kˣ := by
  rw [Fintype.card_congr (fiberSecondEquiv (K := K)), card_second_part]

theorem card_fiber_double :
    Fintype.card {p : K × K // classOf p = 3} =
      Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [Fintype.card_congr (fiberDoubleEquiv (K := K)), card_double_part]

/-! ## 点数 = 四条纤维之和 -/

/-- ★★★★ 点数 = 四条纤维基数之和（`sigmaFiberEquiv` + `card_sigma`）。 -/
theorem card_via_classOf :
    Fintype.card (K × K) =
      ∑ i : Fin 4, Fintype.card {p : K × K // classOf p = i} := by
  calc Fintype.card (K × K)
      = Fintype.card (Σ i : Fin 4, {p : K × K // classOf p = i}) :=
        Fintype.card_congr (Equiv.sigmaFiberEquiv classOf).symm
    _ = ∑ i : Fin 4, Fintype.card {p : K × K // classOf p = i} :=
        Fintype.card_sigma

/-- ★★★★ 点数展开式：`1 + |Kˣ| + |Kˣ| + |Kˣ|²`（第三条独立路径）。 -/
theorem card_via_classOf_explicit :
    Fintype.card (K × K) =
      1 + Fintype.card Kˣ + Fintype.card Kˣ + Fintype.card Kˣ * Fintype.card Kˣ := by
  rw [card_via_classOf, Fin.sum_univ_four, card_fiber_zero, card_fiber_first,
    card_fiber_second, card_fiber_double]

/-! ## 判决 -/

/-- 判决合取：四条判定律 ∧ 四条纤维等价（以基数呈现）∧ 求和分解。 -/
theorem classOf_partition_verdict :
    (classOf ((0 : K), (0 : K)) = 0) ∧
      (∀ p : K × K, classOf p = 3 ↔ p.1 ≠ 0 ∧ p.2 ≠ 0) ∧
      (Fintype.card {p : K × K // classOf p = 1} = Fintype.card Kˣ) ∧
      (Fintype.card (K × K) =
        ∑ i : Fin 4, Fintype.card {p : K × K // classOf p = i}) :=
  ⟨classOf_zero (0, 0) rfl rfl, classOf_eq_three_iff, card_fiber_first,
    card_via_classOf⟩

end MUFPF.SupportClassFun
