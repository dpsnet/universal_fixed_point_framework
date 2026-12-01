/-
  §134 非零参数空间 = `K* / ±`：把 §133 判决 ③ 从散文变成机检（第 185 批）

## 问题

§133 把轨道空间拆成 `Quotient (ms K) ≃ Fin 3 ⊕ {q : Quotient (sqSetoid K) // q ≠ sq0 K}`，
并在判决 ③ 里写下「完全不变量收束为 `Quotient (ms K) ≃ Fin 3 ⊕ (K*/±)`」。
但右端第二项仍是 `sqSetoid` 在**整个** `K` 上的商去掉零类，**不是**「`K∖{0}` 模 `±`」。
这是 §133.7-2 明确登记的遗留：`{q // q ≠ sq0}` 与 `K*/±` 的子类型同构没做。

本批补这一格：把右端第二项换成真正的「非零元素模 `±`」。

## 做法

在子类型 `{x : K // x ≠ 0}` 上直接定义 `±` 关系

    neRel a b := (a : K) = (b : K) ∨ (a : K) = -(b : K)

（不用 `sqSetoid` 的限制，因为 `sqSetoid` 的载体是整个 `K`，限制到子类型要处理
`Setoid.comap` 与 `Quotient` 的相容性，反而更绕）。`neRel` 的自反／对称／传递都是
域上的一次重写（传递用 `neg_neg`），于是 `neSetoid` 是 `K*` 上的等价关系，`K*/±` 就是
`Quotient (neSetoid K)`。

两向映射全部走 `Quotient.out`：

    classOfNe a  = ⟨sqClass K a, _⟩            -- `K*` 的元素 ↦ 非零 `±` 类
    neOfClass u  = ⟨Quotient.out u.1, _⟩       -- 非零 `±` 类 ↦ `K*` 的代表元

方向正确性靠两条：`sqClass_zero_eq_iff`（`sqClass x = sq0 ↔ x = 0`）保证两侧的非零约束
互相搬运；`sqClass_out`（`sqClass K (out q) = q`）保证取代表元不改变类。

## 结果

1. `neRel`／`neRel_refl`／`neRel_symm`／`neRel_trans`／`neSetoid`／`neClass`／`neClass_eq_iff`。
2. `neRel_iff_sq`／`neClass_sq_eq`：非零 `±` 类 = 平方值类（`(a)² = (b)²`），沿用 §130 的
   无零因子分解，不需开方。
3. `classOfNe`／`neOfClass` 与两条 `_val` 化简引理。
4. ★★★ `nzToNe_neToNz`／`neToNz_nzToNe`：两向互逆。
5. ★★★★ `nonzeroParamEquiv`：`{q // q ≠ sq0 K} ≃ Quotient (neSetoid K)`。
6. ★★★★ `orbit_space_equiv_three_plus_ne`：`Quotient (ms K) ≃ Fin 3 ⊕ Quotient (neSetoid K)`。
7. `orbit_space_ne_verdict`：判决合取。

## 判决

1. **§133 判决 ③ 的散文已落地**：右端第二项不再是「`K`/`±` 去掉零类」，而是
   `Quotient (neSetoid K)` = `K*/±` 本身；§133.7-2 关闭。
2. **两条路线同值**：`{q // q ≠ sq0}` 与 `K*/±` 类型级同构，故 §131 的「`3 + k`」里的 `k`
   可以读作「`K*` 的 `±` 类数」，与网格上「非零 `bc` 类数」是两个不同的计数
   （前者对全域，后者只对乘积像），不可混用。
3. **`±` 类 = 平方值类**：`neClass_sq_eq` 把右端再等价地读成 `K*` 的平方值空间，
   这解释了为什么 §130 全程不需要开方。

## 诚实边界

1. 仍是类型级同构，**没有** `MulAction`／轨道-稳定子（`K* × {±1}` 作用未形式化）。
2. 两向映射经 `Quotient.out`（`Classical.choice`），故 `noncomputable`。
3. 未做一般子集 `S ⊆ K × K` 上的对应分解（§133.7-1 仍在）。
4. 未给 `Quotient (neSetoid K)` 的基数公式（对有限域应是 `(p−1)/2`，留待数值脚本对照，
   未在 Lean 里机检）。
-/

import MUFPFormalization.OrbitImageDecomposition
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.NonzeroParamSpace

open MUFPF.FieldOrbitComplete
open MUFPF.ZeroClassFieldGeneric
open MUFPF.GridTagCount
open MUFPF.OrbitImageDecomposition

universe u

/-! ## `K*` 上的 `±` 关系 -/

/-- 非零元素上的 `±` 关系。 -/
def neRel (K : Type*) [Field K] (a b : {x : K // x ≠ 0}) : Prop :=
  (a : K) = (b : K) ∨ (a : K) = -(b : K)

theorem neRel_refl (K : Type*) [Field K] (a : {x : K // x ≠ 0}) : neRel K a a := Or.inl rfl

theorem neRel_symm (K : Type*) [Field K] {a b : {x : K // x ≠ 0}} (h : neRel K a b) :
    neRel K b a := by
  rcases h with h | h
  · exact Or.inl h.symm
  · exact Or.inr (by rw [h, neg_neg])

theorem neRel_trans (K : Type*) [Field K] {a b c : {x : K // x ≠ 0}}
    (h1 : neRel K a b) (h2 : neRel K b c) : neRel K a c := by
  rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
  · exact Or.inl (h1.trans h2)
  · exact Or.inr (by rw [h1, h2])
  · exact Or.inr (by rw [h1, h2])
  · exact Or.inl (by rw [h1, h2, neg_neg])

/-- `K*` 上的 `±` 等价关系。 -/
def neSetoid (K : Type*) [Field K] : Setoid {x : K // x ≠ 0} where
  r := neRel K
  iseqv := ⟨neRel_refl K, fun h => neRel_symm K h, fun h1 h2 => neRel_trans K h1 h2⟩

/-- `K*` 元素的 `±` 类。 -/
def neClass (K : Type*) [Field K] (a : {x : K // x ≠ 0}) : Quotient (neSetoid K) :=
  Quotient.mk (neSetoid K) a

/-- `neClass` 相等 ⟺ `±` 同类。 -/
theorem neClass_eq_iff (K : Type*) [Field K] (a b : {x : K // x ≠ 0}) :
    neClass K a = neClass K b ↔ (a : K) = (b : K) ∨ (a : K) = -(b : K) :=
  Quotient.eq

/-- `neRel` ⟺ 平方相等（域上无零因子；不开方）。 -/
theorem neRel_iff_sq (K : Type*) [Field K] (a b : {x : K // x ≠ 0}) :
    neRel K a b ↔ (a : K) ^ 2 = (b : K) ^ 2 :=
  sqRel_iff_sq (K := K) (a := (a : K)) (b := (b : K))

/-- 非零 `±` 类 = 平方值类。 -/
theorem neClass_sq_eq (K : Type*) [Field K] (a b : {x : K // x ≠ 0}) :
    neClass K a = neClass K b ↔ (a : K) ^ 2 = (b : K) ^ 2 := by
  rw [neClass_eq_iff]
  exact neRel_iff_sq K a b

/-! ## 取代表元 -/

/-- `sqClass K (Quotient.out q) = q`。 -/
theorem sqClass_out (K : Type*) [Field K] (q : Quotient (sqSetoid K)) :
    sqClass K (Quotient.out q) = q := by
  simp only [sqClass]
  exact Quotient.out_eq q

/-- `Quotient (neSetoid K)` 的代表元（`K*` 的元素）。 -/
noncomputable def outNe (K : Type*) [Field K] (v : Quotient (neSetoid K)) : {x : K // x ≠ 0} :=
  Quotient.out v

/-- 非零 `±` 类 ↦ `K*` 的代表元。 -/
noncomputable def neOfClass (K : Type*) [Field K] [DecidableEq K]
    (u : {q : Quotient (sqSetoid K) // q ≠ sq0 K}) : {x : K // x ≠ 0} :=
  ⟨Quotient.out u.1, fun h => u.2 (by rw [← sqClass_out K u.1, h]; rfl)⟩

/-- `K*` 的元素 ↦ 非零 `±` 类。 -/
noncomputable def classOfNe (K : Type*) [Field K] [DecidableEq K] (a : {x : K // x ≠ 0}) :
    {q : Quotient (sqSetoid K) // q ≠ sq0 K} :=
  ⟨sqClass K (a : K), fun h => a.2 ((sqClass_zero_eq_iff (K := K) (a : K)).mp h)⟩

theorem neOfClass_val (K : Type*) [Field K] [DecidableEq K]
    (u : {q : Quotient (sqSetoid K) // q ≠ sq0 K}) :
    (neOfClass K u : K) = Quotient.out u.1 := rfl

theorem classOfNe_val (K : Type*) [Field K] [DecidableEq K] (a : {x : K // x ≠ 0}) :
    (classOfNe K a).1 = sqClass K (a : K) := rfl

/-- 取代表元不改变 `±` 类。 -/
theorem neClass_out (K : Type*) [Field K] (a : {x : K // x ≠ 0}) :
    neClass K (outNe K (neClass K a)) = neClass K a :=
  Quotient.out_eq (neClass K a)

/-! ## 两向映射与互逆 -/

/-- 非零 `±` 类空间 → `K*/±`。 -/
noncomputable def nzToNe (K : Type*) [Field K] [DecidableEq K]
    (u : {q : Quotient (sqSetoid K) // q ≠ sq0 K}) : Quotient (neSetoid K) :=
  neClass K (neOfClass K u)

/-- `K*/±` → 非零 `±` 类空间。 -/
noncomputable def neToNz (K : Type*) [Field K] [DecidableEq K]
    (v : Quotient (neSetoid K)) : {q : Quotient (sqSetoid K) // q ≠ sq0 K} :=
  classOfNe K (outNe K v)

/-- 右逆：`neToNz ∘ nzToNe = id`。 -/
theorem neToNz_nzToNe (K : Type*) [Field K] [DecidableEq K] :
    ∀ u : {q : Quotient (sqSetoid K) // q ≠ sq0 K}, neToNz K (nzToNe K u) = u := by
  intro u
  apply Subtype.ext
  show sqClass K ((outNe K (neClass K (neOfClass K u)) : {x : K // x ≠ 0}) : K) = u.1
  have hrel : sqRel ((outNe K (neClass K (neOfClass K u)) : {x : K // x ≠ 0}) : K)
      (neOfClass K u : K) :=
    (neClass_eq_iff K _ _).mp (neClass_out K (neOfClass K u))
  have hval : sqClass K (neOfClass K u : K) = u.1 := sqClass_out K u.1
  rw [← hval]
  exact (sqClass_eq_iff K _ _).mpr hrel

/-- `neToNz` 的取值。 -/
theorem neToNz_apply (K : Type*) [Field K] [DecidableEq K] (v : Quotient (neSetoid K)) :
    neToNz K v = classOfNe K (outNe K v) := rfl

/-- 左逆：`nzToNe ∘ neToNz = id`。 -/
theorem nzToNe_neToNz (K : Type*) [Field K] [DecidableEq K] :
    ∀ v : Quotient (neSetoid K), nzToNe K (neToNz K v) = v := by
  intro v
  rw [neToNz_apply K]
  have hv : neClass K (outNe K v) = v := Quotient.out_eq v
  conv_rhs => rw [← hv]
  have hcls : sqClass K (Quotient.out (sqClass K (outNe K v : K))) =
      sqClass K (outNe K v : K) :=
    sqClass_out K (sqClass K (outNe K v : K))
  have hrel : sqRel (Quotient.out (sqClass K (outNe K v : K)) : K) (outNe K v : K) :=
    (sqClass_eq_iff K _ _).mp hcls
  have hval : (neOfClass K (classOfNe K (outNe K v)) : K) =
      Quotient.out (sqClass K (outNe K v : K)) := by
    show Quotient.out (classOfNe K (outNe K v)).1 = Quotient.out (sqClass K (outNe K v : K))
    rw [classOfNe_val]
  refine Quotient.sound ?_
  rcases hrel with h | h
  · apply Or.inl
    rw [hval]
    exact h
  · apply Or.inr
    rw [hval]
    exact h

/-- ★★★★ `{q // q ≠ sq0 K} ≃ K*/±`。 -/
noncomputable def nonzeroParamEquiv (K : Type*) [Field K] [DecidableEq K] :
    {q : Quotient (sqSetoid K) // q ≠ sq0 K} ≃ Quotient (neSetoid K) where
  toFun := nzToNe K
  invFun := neToNz K
  left_inv := neToNz_nzToNe K
  right_inv := nzToNe_neToNz K

/-- ★★★★ 轨道空间 ≃ `Fin 3 ⊔ K*/±`（§133 判决 ③ 的机检形态）。 -/
noncomputable def orbit_space_equiv_three_plus_ne (K : Type*) [Field K] [DecidableEq K] :
    Quotient (ms K) ≃ Fin 3 ⊕ Quotient (neSetoid K) :=
  (orbit_space_equiv_three_plus K).trans
    (Equiv.sumCongr (Equiv.refl (Fin 3)) (nonzeroParamEquiv K))

/-- 判决合取。 -/
theorem orbit_space_ne_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K],
        Nonempty (Quotient (ms K) ≃ Fin 3 ⊕ Quotient (neSetoid K))) :=
  fun {K} _ _ => ⟨orbit_space_equiv_three_plus_ne K⟩

end MUFPF.NonzeroParamSpace
