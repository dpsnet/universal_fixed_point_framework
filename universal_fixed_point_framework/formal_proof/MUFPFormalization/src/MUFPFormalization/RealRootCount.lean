import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-!
# §250 T1 的第一件：ℝ 上的互异实根计数（最小可用件）

S3（`c_i`／`q_i` 的 4／2／0 根分档升定理）自第 300 批起挂在技术缺口 T1 上。本批把 T1 的第一件
做成机器可用的最小件，并**用三只具体四次式当场产出 4／2／0 三个判决**，证明这件最小件已经足够
承接 S3 的分档形态，而不是一个悬空的基建。

## 本 toolchain 的四处硬事实（探针实测，决定了路线）

1. `Polynomial.rootSet` 在本 toolchain 是 **`Set S`**，不是 `Finset`，且带 `p ≠ 0` 前提
   （`mem_rootSet : a ∈ p.rootSet S ↔ p ≠ 0 ∧ aeval a p = 0`）。故「数互异实根的个数」
   不能直接在 `rootSet` 上取 `.card`，本模块自建 Finset 口径 `distinctRoots p := p.roots.toFinset`。
2. **无** `Polynomial.differentiable`、**无** `exists_deriv_eq_zero`、**无** `exists_hasDerivAt_eq_slope`
   —— 即 Rolle／中值定理这条入口在本 toolchain 不可用。「根个数上界」因此不能走
   「`p` 的相邻两根之间必有 `p'` 的根」的递推，只能走**次数封顶**（`card_roots'`）。
3. `Finset.card_insert_of_not_mem`、`Finset.eq_empty_iff_forall_not_mem` **不存在**，
   故「下界」走 `Finset.one_lt_card`／`three_lt_card`（直接给见证，不造字面 Finset），
   「空集」走 `Finset.card_eq_zero` ＋ `ext`。
4. `compute_degree!` 可用；`p.eval x` 的点号形可用。另：本 toolchain 的 `Polynomial` 上有
   `instSub`／`instMul` 是 **noncomputable**，故常量多项式一律 `noncomputable def`。

## 路线（为什么这三条判决不需要 Rolle）

- **上界**：`distinctRoots p` 的元素都带重数落进 `p.roots`，故 `card ≤ p.roots.card ≤ p.natDegree`。
- **下界**：给见证。`one_lt_card` 两个互异见证 → `1 < card`；`three_lt_card` 四个互异见证 → `3 < card`。
- **乘法的根集**：`distinctRoots (p * q) = distinctRoots p ∪ distinctRoots q`（ℝ 是整区，`mul_eq_zero`），
  于是 `card ≤ card p + card q`，四次的 4 上界由两只二次的 2 相加得到。
- **重根的平方**：`distinctRoots (q ^ 2) = distinctRoots q`（`p = q = q` 的乘法式 ＋ 并集幂等），
  这把「`(X² − 1)²` 恰 2 根」直接归约到「`X² − 1` 恰 2 根」。
- **零根**：`(X² + 1)²` 处处严格正（`positivity`），故根集为空。

**未用的路线（本批明确不做，留给 T1 的第二件）**：Rolle。故本件对「任意四次式」不成立，
只对**已给出因子分解**的四次式有效；一般四次式的 4/2/0 判决仍缺一条「单调段」论证。
这条边界写进 §250.6，不掩盖。
-/

namespace MUFPF.RealRootCount

open Polynomial

/-! ### 一、互异实根集：Finset 口径 -/

/-- `p` 在 ℝ 上的**互异**实根集合。本 toolchain 的 `Polynomial.rootSet` 是 `Set` 且带 `p ≠ 0`，
故这里用「重数多重集去重」的口径自建 Finset。 -/
noncomputable def distinctRoots (p : ℝ[X]) : Finset ℝ := p.roots.toFinset

/-- 成员刻画：`a` 是 `p` 的互异实根 ⟺ `p.eval a = 0`（需 `p ≠ 0`，与 `mem_roots` 同前提）。 -/
theorem mem_distinctRoots {p : ℝ[X]} (hp : p ≠ 0) {a : ℝ} :
    a ∈ distinctRoots p ↔ p.eval a = 0 := by
  classical
  rw [distinctRoots, Multiset.mem_toFinset, Polynomial.mem_roots hp, Polynomial.IsRoot.def]

/-! ### 二、次数封顶（上界） -/

/-- **上界**：互异实根个数 ≤ `natDegree`。由「去重不增基数」＋`card_roots'`。 -/
theorem distinctRoots_card_le_natDegree (p : ℝ[X]) :
    (distinctRoots p).card ≤ p.natDegree := by
  classical
  calc (distinctRoots p).card ≤ p.roots.card := Multiset.toFinset_card_le p.roots
    _ ≤ p.natDegree := Polynomial.card_roots' p

/-- **恰好的判据**：若下界已达到次数，则个数恰为次数。这是「恰 `n` 根」判决的标准合成。 -/
theorem eq_natDegree_of_natDegree_le_card {p : ℝ[X]}
    (h : p.natDegree ≤ (distinctRoots p).card) : (distinctRoots p).card = p.natDegree :=
  le_antisymm (distinctRoots_card_le_natDegree p) h

/-! ### 三、根集的乘法与平方 -/

/-- **乘法分解**：`distinctRoots (p * q) = distinctRoots p ∪ distinctRoots q`（ℝ 是整区）。 -/
theorem distinctRoots_mul {p q : ℝ[X]} (hp : p ≠ 0) (hq : q ≠ 0) :
    distinctRoots (p * q) = distinctRoots p ∪ distinctRoots q := by
  classical
  have hpq : p * q ≠ 0 := mul_ne_zero hp hq
  ext a
  rw [Finset.mem_union, mem_distinctRoots hpq, mem_distinctRoots hp, mem_distinctRoots hq,
    Polynomial.eval_mul]
  exact mul_eq_zero

/-- **平方不增根**：`distinctRoots (q ^ 2) = distinctRoots q`（去重后重根不再重复计数）。 -/
theorem distinctRoots_pow_two {q : ℝ[X]} (hq : q ≠ 0) :
    distinctRoots (q ^ 2) = distinctRoots q := by
  rw [pow_two, distinctRoots_mul hq hq, Finset.union_idempotent]

/-! ### 四、介值取根（下界的构造入口） -/

/-- **变号取根（负→正）**：`a ≤ b`、`p.eval a < 0 < p.eval b` ⟹ 区间内有根。 -/
theorem exists_root_of_eval_neg_of_eval_pos {p : ℝ[X]} {a b : ℝ} (hab : a ≤ b)
    (ha : p.eval a < 0) (hb : 0 < p.eval b) : ∃ x ∈ Set.Icc a b, p.eval x = 0 := by
  have hcont : ContinuousOn (fun x => p.eval x) (Set.Icc a b) :=
    (Polynomial.continuous p).continuousOn
  have hmem : (0 : ℝ) ∈ Set.Icc (p.eval a) (p.eval b) := ⟨le_of_lt ha, le_of_lt hb⟩
  obtain ⟨x, hx, hx0⟩ := intermediate_value_Icc hab hcont hmem
  exact ⟨x, hx, hx0⟩

/-- **变号取根（正→负）**：`a ≤ b`、`p.eval a > 0 > p.eval b` ⟹ 区间内有根。 -/
theorem exists_root_of_eval_pos_of_eval_neg {p : ℝ[X]} {a b : ℝ} (hab : a ≤ b)
    (ha : 0 < p.eval a) (hb : p.eval b < 0) : ∃ x ∈ Set.Icc a b, p.eval x = 0 := by
  have hcont : ContinuousOn (fun x => p.eval x) (Set.Icc a b) :=
    (Polynomial.continuous p).continuousOn
  have hmem : (0 : ℝ) ∈ Set.Icc (p.eval b) (p.eval a) := ⟨le_of_lt hb, le_of_lt ha⟩
  obtain ⟨x, hx, hx0⟩ := intermediate_value_Icc' hab hcont hmem
  exact ⟨x, hx, hx0⟩

/-! ### 五、三只具体四次式：4／2／0 -/

/-- 二次因子 `X² − 1`（根 ±1）。 -/
noncomputable def quadOne : ℝ[X] := X ^ 2 - C 1

/-- 二次因子 `X² − 4`（根 ±2）。 -/
noncomputable def quadFour : ℝ[X] := X ^ 2 - C 4

/-- 四次式 `(X² − 1)(X² − 4) = X⁴ − 5X² + 4`：期望**恰 4** 个互异实根。 -/
noncomputable def quartFour : ℝ[X] := quadOne * quadFour

/-- 四次式 `(X² − 1)²`：期望**恰 2** 个互异实根（重根去重）。 -/
noncomputable def quartTwo : ℝ[X] := quadOne ^ 2

/-- 四次式 `(X² + 1)²`：期望**0** 个实根。 -/
noncomputable def quartZero : ℝ[X] := (X ^ 2 + C 1) ^ 2

theorem quadOne_natDegree : quadOne.natDegree = 2 := by
  simp only [quadOne]
  compute_degree!

theorem quadFour_natDegree : quadFour.natDegree = 2 := by
  simp only [quadFour]
  compute_degree!

theorem quadOne_ne_zero : quadOne ≠ 0 := by
  intro h
  have h2 := quadOne_natDegree
  rw [h] at h2
  simp at h2

theorem quadFour_ne_zero : quadFour ≠ 0 := by
  intro h
  have h2 := quadFour_natDegree
  rw [h] at h2
  simp at h2

theorem quartFour_ne_zero : quartFour ≠ 0 := by
  have h : quartFour = quadOne * quadFour := rfl
  rw [h]
  exact mul_ne_zero quadOne_ne_zero quadFour_ne_zero

theorem quartTwo_ne_zero : quartTwo ≠ 0 := by
  have h : quartTwo = quadOne ^ 2 := rfl
  rw [h]
  exact pow_ne_zero 2 quadOne_ne_zero

/-- `X² − 1` 的点值。 -/
theorem quadOne_eval (x : ℝ) : quadOne.eval x = x ^ 2 - 1 := by
  simp [quadOne, Polynomial.eval_sub, Polynomial.eval_pow, Polynomial.eval_X]

/-- `X² − 4` 的点值。 -/
theorem quadFour_eval (x : ℝ) : quadFour.eval x = x ^ 2 - 4 := by
  simp [quadFour, Polynomial.eval_sub, Polynomial.eval_pow, Polynomial.eval_X]

/-- `(X² − 1)(X² − 4)` 的点值：`(x² − 1)(x² − 4)`。 -/
theorem quartFour_eval (x : ℝ) : quartFour.eval x = (x ^ 2 - 1) * (x ^ 2 - 4) := by
  have h : quartFour = quadOne * quadFour := rfl
  rw [h, Polynomial.eval_mul, quadOne_eval, quadFour_eval]

theorem quadOne_eval_one : quadOne.eval 1 = 0 := by
  rw [quadOne_eval]; norm_num

theorem quadOne_eval_neg_one : quadOne.eval (-1) = 0 := by
  rw [quadOne_eval]; norm_num

theorem quadFour_eval_two : quadFour.eval 2 = 0 := by
  rw [quadFour_eval]; norm_num

theorem quadFour_eval_neg_two : quadFour.eval (-2) = 0 := by
  rw [quadFour_eval]; norm_num

/-! ### 六、上界三条 -/

theorem card_le_two_quadOne : (distinctRoots quadOne).card ≤ 2 := by
  calc (distinctRoots quadOne).card ≤ quadOne.natDegree := distinctRoots_card_le_natDegree quadOne
    _ = 2 := quadOne_natDegree

theorem card_le_two_quadFour : (distinctRoots quadFour).card ≤ 2 := by
  calc (distinctRoots quadFour).card ≤ quadFour.natDegree := distinctRoots_card_le_natDegree quadFour
    _ = 2 := quadFour_natDegree

theorem card_le_four_quartFour : (distinctRoots quartFour).card ≤ 4 := by
  classical
  have hunion : distinctRoots quartFour = distinctRoots quadOne ∪ distinctRoots quadFour := by
    have h : quartFour = quadOne * quadFour := rfl
    rw [h, distinctRoots_mul quadOne_ne_zero quadFour_ne_zero]
  rw [hunion]
  calc (distinctRoots quadOne ∪ distinctRoots quadFour).card
      ≤ (distinctRoots quadOne).card + (distinctRoots quadFour).card := Finset.card_union_le _ _
    _ ≤ 2 + 2 := Nat.add_le_add card_le_two_quadOne card_le_two_quadFour
    _ = 4 := by norm_num

/-! ### 七、下界三条（见证式） -/

theorem two_le_card_quadOne : 2 ≤ (distinctRoots quadOne).card := by
  have h : 1 < (distinctRoots quadOne).card := by
    rw [Finset.one_lt_card]
    exact ⟨1, (mem_distinctRoots quadOne_ne_zero).mpr quadOne_eval_one,
      -1, (mem_distinctRoots quadOne_ne_zero).mpr quadOne_eval_neg_one, by norm_num⟩
  omega

theorem two_le_card_quadFour : 2 ≤ (distinctRoots quadFour).card := by
  have h : 1 < (distinctRoots quadFour).card := by
    rw [Finset.one_lt_card]
    exact ⟨2, (mem_distinctRoots quadFour_ne_zero).mpr quadFour_eval_two,
      -2, (mem_distinctRoots quadFour_ne_zero).mpr quadFour_eval_neg_two, by norm_num⟩
  omega

theorem four_le_card_quartFour : 4 ≤ (distinctRoots quartFour).card := by
  have h : 3 < (distinctRoots quartFour).card := by
    rw [Finset.three_lt_card]
    refine ⟨1, ?_, -1, ?_, 2, ?_, -2, ?_,
      by norm_num, by norm_num, by norm_num, by norm_num, by norm_num, by norm_num⟩
    · exact (mem_distinctRoots quartFour_ne_zero).mpr (by rw [quartFour_eval]; norm_num)
    · exact (mem_distinctRoots quartFour_ne_zero).mpr (by rw [quartFour_eval]; norm_num)
    · exact (mem_distinctRoots quartFour_ne_zero).mpr (by rw [quartFour_eval]; norm_num)
    · exact (mem_distinctRoots quartFour_ne_zero).mpr (by rw [quartFour_eval]; norm_num)
  omega

/-! ### 八、三档判决 -/

/-- **判决一（4）**：`(X² − 1)(X² − 4)` 恰 4 个互异实根。 -/
theorem card_quartFour : (distinctRoots quartFour).card = 4 :=
  le_antisymm card_le_four_quartFour four_le_card_quartFour

/-- **判决二（2）**：`(X² − 1)²` 恰 2 个互异实根（平方去重后与 `X² − 1` 同根集）。 -/
theorem card_quartTwo : (distinctRoots quartTwo).card = 2 := by
  have h : quartTwo = quadOne ^ 2 := rfl
  rw [h, distinctRoots_pow_two quadOne_ne_zero]
  exact le_antisymm card_le_two_quadOne two_le_card_quadOne

/-- `(X² + 1)²` 处处严格正。 -/
theorem quartZero_eval_pos (a : ℝ) : 0 < quartZero.eval a := by
  have he : quartZero.eval a = (a ^ 2 + 1) ^ 2 := by
    simp [quartZero, Polynomial.eval_pow, Polynomial.eval_add, Polynomial.eval_X]
  rw [he]
  positivity

theorem quartZero_ne_zero : quartZero ≠ 0 := by
  intro h
  have hp := quartZero_eval_pos 0
  rw [h] at hp
  simp at hp

/-- **判决三（0）**：`(X² + 1)²` 无实根。 -/
theorem card_quartZero : (distinctRoots quartZero).card = 0 := by
  refine Finset.card_eq_zero.mpr ?_
  ext a
  refine ⟨?_, by simp⟩
  intro hmem
  have hroot : quartZero.eval a = 0 := (mem_distinctRoots quartZero_ne_zero).mp hmem
  have hpos : 0 < quartZero.eval a := quartZero_eval_pos a
  rw [hroot] at hpos
  exact absurd hpos (lt_irrefl 0)

/-- **三档并列**：同一套最小件在 `4 / 2 / 0` 三种形态上都给出判决。 -/
theorem trio_dichotomy :
    (distinctRoots quartFour).card = 4 ∧ (distinctRoots quartTwo).card = 2 ∧
      (distinctRoots quartZero).card = 0 :=
  ⟨card_quartFour, card_quartTwo, card_quartZero⟩

/-! ### 九、介值取根的当场演示（保证第四节不是死代码） -/

/-- `(X² − 1)(X² − 4)` 在 `[−3, −3/2]` 内取根（符号 + → −）：这是「下界」在一般四次式上的
形态，与 `three_lt_card` 的见证路线互相独立。 -/
theorem quartFour_root_in_neg_interval :
    ∃ x ∈ Set.Icc (-3 : ℝ) (-3 / 2), quartFour.eval x = 0 := by
  have hleft : quartFour.eval (-3 : ℝ) = 40 := by
    rw [quartFour_eval]; norm_num
  have hright : quartFour.eval (-3 / 2 : ℝ) = -35 / 16 := by
    rw [quartFour_eval]; norm_num
  exact exists_root_of_eval_pos_of_eval_neg (by norm_num) (by rw [hleft]; norm_num)
    (by rw [hright]; norm_num)

/-- `(X² − 1)(X² − 4)` 在 `[3/2, 3]` 内取根（符号 − → +）。 -/
theorem quartFour_root_in_pos_interval :
    ∃ x ∈ Set.Icc (3 / 2 : ℝ) 3, quartFour.eval x = 0 := by
  have hleft : quartFour.eval (3 / 2 : ℝ) = -35 / 16 := by
    rw [quartFour_eval]; norm_num
  have hright : quartFour.eval (3 : ℝ) = 40 := by
    rw [quartFour_eval]; norm_num
  exact exists_root_of_eval_neg_of_eval_pos (by norm_num) (by rw [hleft]; norm_num)
    (by rw [hright]; norm_num)

end MUFPF.RealRootCount
