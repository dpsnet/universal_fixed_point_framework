/-
§221  Newton k=2 的通用机检：`2 e₂(M) = (tr M)² − tr(M²)`

§220 把「混合块 `B ≠ 0 ∧ C ≠ 0` 的 `e₂` 无闭式」（§219.7 边界一）**归约**成一条与块结构无关
的通用矩阵恒等式，并以该恒等式为假设给出混合块闭式（`e2_fromBlocks_of_newton`）。
本模块清偿这条假设：对任意 `CommRing R`、任意有限 `n`，恒等式本身成立。

证明路线（不引入除法，故对任意 `CommRing R` 有效）：
 一、`e2term M t`：支撑集 `t` 上的主子式 `det (M.submatrix ↑t ↑t)`；
     `e2sum M s`：`s` 的全部二元子集上的主子式之和。
 二、`e2term_pair`：二元支撑上的主子式 = `M a a * M b b − M a b * M b a`
     （经 `Equiv.ofBijective` 与 `det_fin_two` 落到 `Fin 2`）。
 三、`e2sum_insert`：插入新指标 `x` 时 `e2sum` 增量 = `∑_{j ∈ s} (M x x M j j − M x j M j x)`，
     用 `Finset.powersetCard_succ_insert` ＋ 两类子集互斥 ＋ `Finset.sum_image` 拆分。
 四、`sqsum_insert`：二次型双和 `∑_{i,j} M i j M j i` 的增量 = `2 ∑_j M x j M j x + (M x x)²`。
 五、`two_e2sum`：对支撑集归纳得 `2 e2sum M s = (∑_{i∈s} M i i)² − ∑_{i,j∈s} M i j M j i`。
 六、`newton_two`：取 `s = univ`，两侧改写成 `trace` 与 `trace (M * M)`。

交付（九件机检）：
 1. `e2term_pair`、2. `e2sum_insert`、3. `sqsum_insert`、4. `sum_pair_diff`、
 5. `two_e2sum`、6. `newton_two`（**支撑和形式，对全部 `n` 无条件成立**）、
 7. `two_coeff_card_sub_two`（`2 ≤ card n` 时桥到 `charpoly.coeff (N − 2)`）、
 8. `newton_two_coeff_one_iff`（`N = 1` 失效的**充要条件**：恰为 `2 tr M = 0`）、
 9. `newton_two_coeff_rat`（`ℚ` 上除以二的定论形式）。

边界（与 §220 的两条证伪对读）：§220 判定「`N = 0`、`N = 1` 时恒等式失效」。
本模块把该判定**加细**：支撑和形式在 `N = 0`、`N = 1` 仍真（两边皆 `0`），
失效的只是 `charpoly.coeff (N − 2)` 这一**表述**——因为 `N − 2` 在 `ℕ` 上下溢为 `0`，
把「空子集和」错接到 `0` 次系数（`N = 1` 时等于 `−tr M`）。
故紧的不是恒等式，而是归纳变量与系数槽的对应；`newton_two_coeff_one_iff` 给出该错位的
精确量：`2 tr M = 0`。

推论（清偿 §219.7 边界一）：`e2_fromBlocks_closed` 与 `e2_fromBlocks_rat` 把 §220 的
条件式闭式升为**无条件**定理，后者即 `s249_num.py` 数值侧定论
`e₂(M) = e₂(A) + e₂(D) + trA·trD − tr(BC)` 的机检形态（`ℚ` 上）。
-/
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic
import MUFPFormalization.MixedBlockE2

namespace MUFPF.NewtonTwo

open MUFPF.MixedBlockE2
open Matrix Polynomial

set_option linter.style.haveILetI false

variable {n : Type*} [Fintype n] [DecidableEq n]
variable {R : Type*} [CommRing R]

/-! ### 一、支撑集上的主子式与二元主子式和 -/

/-- 支撑集 `t` 上的主子式 `det (M.submatrix ↑t ↑t)`。 -/
def e2term (M : Matrix n n R) (t : Finset n) : R :=
  (M.submatrix (fun i : ↥t => (i : n)) (fun i : ↥t => (i : n))).det

/-- `s` 的全部二元子集上的主子式之和（除以二即 `e₂`，此处保留整数系数以避开除法）。 -/
def e2sum (M : Matrix n n R) (s : Finset n) : R :=
  ∑ t ∈ s.powersetCard 2, e2term M t

omit [Fintype n] in
/-- 二元支撑上的主子式：`e2term M {a, b} = M a a * M b b − M a b * M b a`（`a ≠ b`）。 -/
lemma e2term_pair (M : Matrix n n R) {a b : n} (hab : a ≠ b) :
    e2term M {a, b} = M a a * M b b - M a b * M b a := by
  classical
  change (M.submatrix (Subtype.val : ↥({a, b} : Finset n) → n)
    (Subtype.val : ↥({a, b} : Finset n) → n)).det = M a a * M b b - M a b * M b a
  have ha : a ∈ ({a, b} : Finset n) := by simp
  have hb : b ∈ ({a, b} : Finset n) := by simp
  let f : ↥({a, b} : Finset n) → Fin 2 := fun x => if (x : n) = a then 0 else 1
  have hmem : ∀ x : ↥({a, b} : Finset n), (x : n) = a ∨ (x : n) = b := by
    intro x
    rcases Finset.mem_insert.mp x.2 with h | h
    · exact Or.inl h
    · exact Or.inr (Finset.mem_singleton.mp h)
  have hinj : Function.Injective f := by
    intro x y hxy
    rcases hmem x with hx | hx <;> rcases hmem y with hy | hy
    · exact Subtype.ext (hx.trans hy.symm)
    · exfalso
      have h1 : f x = 0 := by simp [f, hx]
      have h2 : f y = 1 := by simp [f, hy, Ne.symm hab]
      rw [h1, h2] at hxy
      exact absurd hxy (by decide)
    · exfalso
      have h1 : f x = 1 := by simp [f, hx, Ne.symm hab]
      have h2 : f y = 0 := by simp [f, hy]
      rw [h1, h2] at hxy
      exact absurd hxy (by decide)
    · exact Subtype.ext (hx.trans hy.symm)
  have hsurj : Function.Surjective f := by
    intro k
    fin_cases k
    · exact ⟨⟨a, ha⟩, by simp [f]⟩
    · exact ⟨⟨b, hb⟩, by simp [f, Ne.symm hab]⟩
  let e : ↥({a, b} : Finset n) ≃ Fin 2 := Equiv.ofBijective f ⟨hinj, hsurj⟩
  have h0 : e.symm 0 = ⟨a, ha⟩ := by
    apply e.injective
    rw [Equiv.apply_symm_apply]
    show (0 : Fin 2) = f ⟨a, ha⟩
    simp [f]
  have h1 : e.symm 1 = ⟨b, hb⟩ := by
    apply e.injective
    rw [Equiv.apply_symm_apply]
    show (1 : Fin 2) = f ⟨b, hb⟩
    simp [f, Ne.symm hab]
  let B : Matrix (Fin 2) (Fin 2) R := fun i j => M (e.symm i) (e.symm j)
  have hB : (M.submatrix (Subtype.val : ↥({a, b} : Finset n) → n)
      (Subtype.val : ↥({a, b} : Finset n) → n)) = B.submatrix e e := by
    ext x y
    simp [Matrix.submatrix, B]
  calc (M.submatrix (Subtype.val : ↥({a, b} : Finset n) → n)
        (Subtype.val : ↥({a, b} : Finset n) → n)).det
      = (B.submatrix e e).det := by rw [hB]
    _ = B.det := det_submatrix_equiv_self e B
    _ = B 0 0 * B 1 1 - B 0 1 * B 1 0 := det_fin_two B
    _ = M a a * M b b - M a b * M b a := by
      change M (e.symm 0) (e.symm 0) * M (e.symm 1) (e.symm 1) -
        M (e.symm 0) (e.symm 1) * M (e.symm 1) (e.symm 0) =
        M a a * M b b - M a b * M b a
      rw [h0, h1]

/-! ### 二、插入指标时的两块增量 -/

omit [Fintype n] in
/-- 插入新指标 `x ∉ s`：`e2sum` 的增量恰为经过 `x` 的全部配对行列式之和。 -/
lemma e2sum_insert (M : Matrix n n R) {x : n} {s : Finset n} (hx : x ∉ s) :
    e2sum M (insert x s) = e2sum M s + ∑ j ∈ s, (M x x * M j j - M x j * M j x) := by
  classical
  have hstep := Finset.powersetCard_succ_insert (s := s) (x := x) hx 1
  have hdisj : Disjoint (s.powersetCard 2) ((s.powersetCard 1).image (insert x)) := by
    rw [Finset.disjoint_left]
    intro t ht1 ht2
    rw [Finset.mem_image] at ht2
    obtain ⟨u, _, htu⟩ := ht2
    have ht_sub : t ⊆ s := (Finset.mem_powersetCard.mp ht1).1
    have hxmem : x ∈ t := by rw [← htu]; exact Finset.mem_insert_self x u
    exact hx (ht_sub hxmem)
  have hinj : ∀ u ∈ s.powersetCard 1, ∀ v ∈ s.powersetCard 1,
      insert x u = insert x v → u = v := by
    intro u hu v hv huv
    have hxu : x ∉ u := fun h => hx ((Finset.mem_powersetCard.mp hu).1 h)
    have hxv : x ∉ v := fun h => hx ((Finset.mem_powersetCard.mp hv).1 h)
    rw [← Finset.erase_insert hxu, huv, Finset.erase_insert hxv]
  have h1 : ∑ t ∈ (s.powersetCard 1).image (insert x), e2term M t
      = ∑ j ∈ s, (M x x * M j j - M x j * M j x) := by
    rw [Finset.sum_image hinj]
    rw [Finset.powersetCard_one, Finset.sum_map]
    exact Finset.sum_congr rfl (fun j hj => e2term_pair M (fun h => hx (h ▸ hj)))
  unfold e2sum
  rw [hstep, Finset.sum_union hdisj, h1]

omit [Fintype n] in
/-- 二次型双和 `∑_{i,j} M i j * M j i` 插入 `x` 时的增量：`2 ∑_j M x j M j x + (M x x)²`。 -/
lemma sqsum_insert (M : Matrix n n R) {x : n} {s : Finset n} (hx : x ∉ s) :
    (∑ i ∈ insert x s, ∑ j ∈ insert x s, M i j * M j i)
      = (∑ i ∈ s, ∑ j ∈ s, M i j * M j i) + 2 * (∑ j ∈ s, M x j * M j x)
        + M x x * M x x := by
  classical
  have hinner : ∀ i, (∑ j ∈ insert x s, M i j * M j i)
      = M i x * M x i + ∑ j ∈ s, M i j * M j i := by
    intro i
    rw [Finset.sum_insert hx]
  rw [Finset.sum_insert hx]
  simp only [hinner]
  rw [Finset.sum_add_distrib]
  have hsym : (∑ i ∈ s, M i x * M x i) = ∑ j ∈ s, M x j * M j x :=
    Finset.sum_congr rfl (fun i _ => mul_comm (M i x) (M x i))
  rw [hsym]
  ring

omit [Fintype n] [DecidableEq n] in
/-- 把枢轴 `M x x` 提出配对差之和（`ring` 无法跨 `∑` 化简，需先证此式）。 -/
lemma sum_pair_diff (M : Matrix n n R) (x : n) (s : Finset n) :
    (∑ j ∈ s, (M x x * M j j - M x j * M j x))
      = M x x * (∑ j ∈ s, M j j) - ∑ j ∈ s, M x j * M j x := by
  rw [Finset.sum_sub_distrib, Finset.mul_sum]

/-! ### 三、支撑集形式的 Newton k=2 -/

omit [Fintype n] in
/-- 对任意支撑集 `s`：`2 e2sum M s = (∑_{i∈s} M i i)² − ∑_{i,j∈s} M i j M j i`。
注意此形式对 `s = ∅` 与 `s` 为单元集亦成立（两边皆 `0`）。 -/
lemma two_e2sum (M : Matrix n n R) (s : Finset n) :
    2 * e2sum M s = (∑ i ∈ s, M i i) ^ 2 - ∑ i ∈ s, ∑ j ∈ s, M i j * M j i := by
  classical
  induction s using Finset.induction with
  | empty =>
    have hz : (∑ t ∈ (∅ : Finset n).powersetCard 2, e2term M t) = 0 := by
      refine Finset.sum_eq_zero (fun t ht => ?_)
      obtain ⟨hsub, hcard⟩ := Finset.mem_powersetCard.mp ht
      rw [Finset.subset_empty] at hsub
      rw [hsub] at hcard
      simp at hcard
    simp [e2sum, hz]
  | insert x s hx ih =>
    rw [e2sum_insert M hx, Finset.sum_insert hx, sqsum_insert M hx, sum_pair_diff]
    linear_combination ih

/-- **Newton k=2（支撑和形式）**：对任意有限指标集无条件成立，
`2 · ∑_{|t|=2} det M|t = (tr M)² − tr(M²)`。 -/
theorem newton_two (M : Matrix n n R) :
    2 * (∑ t ∈ (Finset.univ : Finset n).powersetCard 2, e2term M t)
      = M.trace ^ 2 - Matrix.trace (M * M) := by
  simpa [e2sum, Matrix.trace, Matrix.diag, Matrix.mul_apply] using
    two_e2sum M (Finset.univ : Finset n)

/-! ### 四、桥到 `charpoly` 的 `N − 2` 槽 -/

/-- `2 ≤ N` 时支撑和形式即 `charpoly` 的 `N − 2` 次系数：
`2 · M.charpoly.coeff (N − 2) = (tr M)² − tr(M²)`。
桥接用 `Matrix.charpoly_coeff_eq_sum_minors`（`k = 2`）与 `(−1)² = 1`。 -/
theorem two_coeff_card_sub_two (M : Matrix n n R) (h2 : 2 ≤ Fintype.card n) :
    2 * M.charpoly.coeff (Fintype.card n - 2) = M.trace ^ 2 - Matrix.trace (M * M) := by
  have hbr := Matrix.charpoly_coeff_eq_sum_minors M 2 h2
  have hsign : (-1 : R) ^ 2 = 1 := by ring
  have hshift : (∑ s ∈ (Finset.univ : Finset n).powersetCard 2,
      (M.submatrix (Subtype.val : s → n) (Subtype.val : s → n)).det)
      = ∑ t ∈ (Finset.univ : Finset n).powersetCard 2, e2term M t := rfl
  rw [hbr, hsign, one_mul, hshift]
  exact newton_two M

/-- `ℚ` 上的除法形式：`e₂(M) = ((tr M)² − tr(M²)) / 2`。 -/
theorem newton_two_coeff_rat (M : Matrix n n ℚ) (h2 : 2 ≤ Fintype.card n) :
    M.charpoly.coeff (Fintype.card n - 2) = (M.trace ^ 2 - Matrix.trace (M * M)) / 2 := by
  have h := two_coeff_card_sub_two M h2
  linarith

/-- **`N = 1` 边界失效的充要条件**：单元矩阵上
`2 · charpoly.coeff (N − 2) = (tr M)² − tr(M²)` 成立 **当且仅当** `2 tr M = 0`。
即 `N − 2` 在 `ℕ` 上的下溢不是「恒等式不真」，而是「系数槽错位」，错位量恰为 `−2 tr M`。 -/
theorem newton_two_coeff_one_iff (M : Matrix (Fin 1) (Fin 1) R) :
    (2 * M.charpoly.coeff (Fintype.card (Fin 1) - 2) = M.trace ^ 2 - (M * M).trace)
      ↔ 2 * M.trace = 0 := by
  have hcard : Fintype.card (Fin 1) - 2 = 0 := rfl
  have htr : M.trace = M 0 0 := Matrix.trace_fin_one M
  have hsq : (M * M).trace = M 0 0 * M 0 0 := by
    rw [Matrix.trace_fin_one]
    simp [Matrix.mul_apply]
  have hd : M 0 0 = (-1 : R) ^ Fintype.card (Fin 1) * M.charpoly.coeff 0 := by
    rw [← Matrix.det_eq_sign_charpoly_coeff M, Matrix.det_fin_one]
  have hsign : (-1 : R) ^ Fintype.card (Fin 1) = -1 := by norm_num
  rw [hsign] at hd
  have hc : M.charpoly.coeff 0 = -M 0 0 := by linear_combination hd
  rw [hcard, hc, htr, hsq]
  constructor <;> intro h <;> linear_combination -h

/-! ### 五、清偿 §219.7 边界一：混合块闭式无条件成立 -/

/-- **混合块 `e₂` 闭式（无条件，`2·` 形式）**：`2 ≤ card m`、`2 ≤ card n` 时
`2 e₂(fromBlocks A B C D) = 2 (e₂(A) + e₂(D) + trA·trD − tr(BC))`，
对任意 `B`、`C` 成立。§220 的条件式 `e2_fromBlocks_of_newton` 在此以 `newton_two` 兑现假设。 -/
theorem e2_fromBlocks_closed {m k : Type*} [Fintype m] [Fintype k]
    [DecidableEq m] [DecidableEq k]
    (A : Matrix m m R) (B : Matrix m k R) (C : Matrix k m R) (D : Matrix k k R)
    (hm : 2 ≤ Fintype.card m) (hk : 2 ≤ Fintype.card k) :
    2 * (fromBlocks A B C D).charpoly.coeff (Fintype.card m + Fintype.card k - 2)
      = 2 * (A.charpoly.coeff (Fintype.card m - 2) + D.charpoly.coeff (Fintype.card k - 2)
          + A.trace * D.trace - (B * C).trace) := by
  refine e2_fromBlocks_of_newton A B C D ?_ (two_coeff_card_sub_two A hm)
    (two_coeff_card_sub_two D hk)
  rw [← Fintype.card_sum]
  exact two_coeff_card_sub_two (fromBlocks A B C D) (by rw [Fintype.card_sum]; omega)

/-- **§219.7 边界一的定论（`ℚ` 上）**：去掉因子二，
`e₂(M) = e₂(A) + e₂(D) + trA·trD − tr(BC)`，即 `s249_num.py` 数值侧 275＋110 例所命中的闭式。 -/
theorem e2_fromBlocks_rat {m k : Type*} [Fintype m] [Fintype k]
    [DecidableEq m] [DecidableEq k]
    (A : Matrix m m ℚ) (B : Matrix m k ℚ) (C : Matrix k m ℚ) (D : Matrix k k ℚ)
    (hm : 2 ≤ Fintype.card m) (hk : 2 ≤ Fintype.card k) :
    (fromBlocks A B C D).charpoly.coeff (Fintype.card m + Fintype.card k - 2)
      = A.charpoly.coeff (Fintype.card m - 2) + D.charpoly.coeff (Fintype.card k - 2)
        + A.trace * D.trace - (B * C).trace := by
  have h := e2_fromBlocks_closed (R := ℚ) A B C D hm hk
  linarith

end MUFPF.NewtonTwo
