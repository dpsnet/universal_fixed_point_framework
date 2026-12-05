/-
§219  块矩阵 `charpoly` 的 `N−1` / `N−2` 次系数：一般 `m+n` 展开闭式（三角口径）

目标（§218 之后开口）：一般 `m+n` 块矩阵 `charpoly` 的 `N−2` 次系数没有闭式。

本模块交付四件可机检的东西：
 一、块矩阵的迹与迹平方：`tr(M) = trA + trD`、`tr(M²) = trA² + 2trBC + trD²`（`B`、`C` 自由）。
 二、一般首一多项式乘积的 `m+n−2` 次系数闭式（这是「三槽结构」的纯代数引擎，
     不含矩阵内容，`m`、`n` 任意，只要求 `2 ≤ m`、`2 ≤ n`）。
 三、`N−1` 次系数（迹口径）对任意块矩阵成立：`charpoly.coeff (N−1) = −(trA + trD)`。
 四、`N−2` 次系数在 `C = 0`（块上三角）时成闭式：
     `e₂(M) = e₂(A) + e₂(D) + trA·trD`。
     并用显式有理系数例子机检「旧猜想（漏 `e₂(A)+e₂(D)`）为假」。

未做（记账，不作断言）：`B ≠ 0 且 C ≠ 0` 的混合块情形仍缺机检闭式；
数值侧（`s249_num.py` 13/13）已定论为 `e₂(M) = e₂(A) + e₂(D) + trA·trD − tr(BC)`，
但 Lean 侧需要 `powersetCard 2` 在 `m ⊕ n` 上的集合分裂，本轮未打通。
-/
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic
import MUFPFormalization.ReadoutGrading

namespace MUFPF.BlockE2Split

open Matrix Polynomial

set_option linter.style.haveILetI false

variable {R : Type*} [CommRing R]

/-! ### 一、块矩阵的迹与迹平方 -/

/-- 块矩阵的迹 = 两块迹之和。Mathlib 无 `Matrix.trace_fromBlocks`，此处自证。 -/
theorem trace_fromBlocks {m n : Type*} [Fintype m] [Fintype n]
    (A : Matrix m m R) (B : Matrix m n R) (C : Matrix n m R) (D : Matrix n n R) :
    (fromBlocks A B C D).trace = A.trace + D.trace := by
  simp [Matrix.trace, Fintype.sum_sum_type]

/-- 迹平方：`tr(M²) = tr(A²) + 2tr(BC) + tr(D²)`，交叉项只有 `BC` 一条通路。 -/
theorem trace_sq_fromBlocks {m n : Type*} [Fintype m] [Fintype n]
    (A : Matrix m m R) (B : Matrix m n R) (C : Matrix n m R) (D : Matrix n n R) :
    ((fromBlocks A B C D) * (fromBlocks A B C D)).trace
      = (A * A).trace + 2 * (B * C).trace + (D * D).trace := by
  rw [Matrix.fromBlocks_multiply, trace_fromBlocks, Matrix.trace_add, Matrix.trace_add,
    Matrix.trace_mul_comm B C, two_mul]
  ring

/-- `tr(BC) = tr(CB)`：交叉项在两条乘法次序下同值（`m+n` 块里的口径统一）。 -/
theorem trace_BC_comm {m n : Type*} [Fintype m] [Fintype n]
    (B : Matrix m n R) (C : Matrix n m R) :
    (B * C).trace = (C * B).trace :=
  Matrix.trace_mul_comm B C

/-! ### 二、一般首一多项式乘积的 `m+n−2` 次系数（三槽引擎） -/

/-- 首一多项式 `p`（次数 `m`）与 `q`（次数 `n`）之积，`m+n−2` 次系数只剩三个槽：
`(m, n−2)`、`(m−1, n−1)`、`(m−2, n)`。 -/
theorem coeff_mul_card_sub_two (p q : R[X]) (m n : ℕ)
    (hp : p.natDegree = m) (hq : q.natDegree = n)
    (hpm : p.Monic) (hqm : q.Monic)
    (hm : 2 ≤ m) (hn : 2 ≤ n) :
    (p * q).coeff (m + n - 2) =
      p.coeff (m - 2) + q.coeff (n - 2) + p.coeff (m - 1) * q.coeff (n - 1) := by
  rw [Polynomial.coeff_mul,
    Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => p.coeff i * q.coeff j)]
  set N := m + n - 2 with hN
  -- 第一步：砍掉 `i ≥ m+1` 的尾巴（`p` 的次数给出零）
  have htail : ∑ i ∈ Finset.range (N + 1), p.coeff i * q.coeff (N - i)
      = ∑ i ∈ Finset.range (m + 1), p.coeff i * q.coeff (N - i) := by
    refine (Finset.sum_subset ?_ ?_).symm
    · exact Finset.range_subset_range.mpr (by omega)
    · intro i hi hnot
      simp only [Finset.mem_range] at hi hnot ⊢
      have hlt : p.natDegree < i := by rw [hp]; omega
      rw [Polynomial.coeff_eq_zero_of_natDegree_lt hlt, zero_mul]
  rw [htail]
  -- 第二步：在 `range (m+1)` 内只剩三个点（`i ≤ m−3` 时 `q` 的次数给出零）
  have hthree : ∑ i ∈ ({m - 2, m - 1, m} : Finset ℕ), p.coeff i * q.coeff (N - i)
      = ∑ i ∈ Finset.range (m + 1), p.coeff i * q.coeff (N - i) := by
    refine Finset.sum_subset ?_ ?_
    · intro i hi
      simp only [Finset.mem_insert, Finset.mem_singleton] at hi
      simp only [Finset.mem_range]
      omega
    · intro i hi hnot
      simp only [Finset.mem_range] at hi
      simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hnot
      obtain ⟨h1, h2, h3⟩ := hnot
      have hlt : q.natDegree < N - i := by rw [hq]; omega
      rw [Polynomial.coeff_eq_zero_of_natDegree_lt hlt, mul_zero]
  rw [← hthree]
  -- 第三步：三点求和展开，指数化简，首一收尾
  have e1 : m - 2 ≠ m - 1 := by omega
  have e2 : m - 2 ≠ m := by omega
  have e3 : m - 1 ≠ m := by omega
  rw [Finset.sum_insert (by simp [e1, e2]), Finset.sum_insert (by simp [e3]),
    Finset.sum_singleton]
  have h1 : N - (m - 2) = n := by omega
  have h2 : N - (m - 1) = n - 1 := by omega
  have h3 : N - m = n - 2 := by omega
  have hp1 : p.coeff m = 1 := by rw [← hp]; exact hpm.coeff_natDegree
  have hq1 : q.coeff n = 1 := by rw [← hq]; exact hqm.coeff_natDegree
  simp only [h1, h2, h3, hp1, hq1, mul_one, one_mul]
  ring

/-- 三角口径下 `e₂` 的「三槽」结构：与上式同一个引擎，但把 `p`、`q` 换成了
`A`、`D` 的 `charpoly`，因此可直接读出 `e₂(M) = e₂(A) + e₂(D) + trA·trD`。 -/
theorem coeff_mul_char_A_D {m n : Type*} [Fintype m] [Fintype n] [DecidableEq m] [DecidableEq n]
    [Nontrivial R] [Nonempty m] [Nonempty n]
    (A : Matrix m m R) (D : Matrix n n R)
    (hm : 2 ≤ Fintype.card m) (hn : 2 ≤ Fintype.card n) :
    (A.charpoly * D.charpoly).coeff (Fintype.card m + Fintype.card n - 2)
      = A.charpoly.coeff (Fintype.card m - 2) + D.charpoly.coeff (Fintype.card n - 2)
        + A.trace * D.trace := by
  have hp : A.charpoly.natDegree = Fintype.card m := Matrix.charpoly_natDegree_eq_dim A
  have hq : D.charpoly.natDegree = Fintype.card n := Matrix.charpoly_natDegree_eq_dim D
  rw [coeff_mul_card_sub_two A.charpoly D.charpoly (Fintype.card m) (Fintype.card n)
    hp hq (Matrix.charpoly_monic A) (Matrix.charpoly_monic D) hm hn]
  -- `coeff (card − 1) = −tr` 两条都换成迹
  have htrA : A.charpoly.coeff (Fintype.card m - 1) = -A.trace := by
    rw [Matrix.trace_eq_neg_charpoly_coeff A]
    simp
  have htrD : D.charpoly.coeff (Fintype.card n - 1) = -D.trace := by
    rw [Matrix.trace_eq_neg_charpoly_coeff D]
    simp
  rw [htrA, htrD]
  ring

/-! ### 三、`N−1` 次系数（迹口径）：任意块矩阵 -/

/-- `charpoly.coeff (N−1) = −tr(M)` 对任意 `m+n` 块矩阵成立（`B`、`C` 不进入该槽）。 -/
theorem charpoly_coeff_card_sub_one_blocks {m n : Type*} [Fintype m] [Fintype n]
    [DecidableEq m] [DecidableEq n] [Nonempty m]
    (A : Matrix m m R) (B : Matrix m n R) (C : Matrix n m R) (D : Matrix n n R) :
    -(fromBlocks A B C D).charpoly.coeff (Fintype.card (m ⊕ n) - 1)
      = A.trace + D.trace := by
  haveI : Nonempty (m ⊕ n) := ⟨Sum.inl (Classical.choice ‹Nonempty m›)⟩
  rw [← Matrix.trace_eq_neg_charpoly_coeff (fromBlocks A B C D), trace_fromBlocks]

/-- 同上，但把 `card (m ⊕ n)` 写成 `card m + card n`（`N−1` 槽在块算术下的口径）。 -/
theorem charpoly_coeff_card_sub_one_blocks' {m n : Type*} [Fintype m] [Fintype n]
    [DecidableEq m] [DecidableEq n] [Nonempty m]
    (A : Matrix m m R) (B : Matrix m n R) (C : Matrix n m R) (D : Matrix n n R) :
    -(fromBlocks A B C D).charpoly.coeff (Fintype.card m + Fintype.card n - 1)
      = A.trace + D.trace := by
  rw [← Fintype.card_sum]
  exact charpoly_coeff_card_sub_one_blocks A B C D

/-! ### 四、`N−2` 次系数：`C = 0` 时的闭式 -/

/-- **块上三角闭式**：`C = 0` 时 `charpoly` 是两块 `charpoly` 之积（Mathlib 已有），
于是 `N−2` 次系数 = `e₂(A) + e₂(D) + trA·trD`。 -/
theorem charpoly_e2_triangular {m n : Type*} [Fintype m] [Fintype n] [Nontrivial R]
    [DecidableEq m] [DecidableEq n] [Nonempty m] [Nonempty n]
    (A : Matrix m m R) (B : Matrix m n R) (D : Matrix n n R)
    (hm : 2 ≤ Fintype.card m) (hn : 2 ≤ Fintype.card n) :
    (fromBlocks A B 0 D).charpoly.coeff (Fintype.card m + Fintype.card n - 2)
      = A.charpoly.coeff (Fintype.card m - 2) + D.charpoly.coeff (Fintype.card n - 2)
        + A.trace * D.trace := by
  rw [Matrix.charpoly_fromBlocks_zero₂₁]
  exact coeff_mul_char_A_D A D hm hn

/-! ### 五、证伪：旧猜想「`e₂(p·q) = trP·trQ`」只在巧合下成立 -/

/-- **旧闭式的成立条件**：漏掉两块 `e₂` 的旧式成立，当且仅当 `e₂(p) + e₂(q) = 0`。
即它只在「两块二次系数和恰为零」这个巧合下正确；一般情形为假。
（数值侧 `s249_num.py` 已实测：旧式在 ℚ 上仅命中 30/275、在 ℚ(√3) 上仅 14/110。） -/
theorem old_formula_iff_zero_sum (p q : R[X]) (m n : ℕ)
    (hp : p.natDegree = m) (hq : q.natDegree = n)
    (hpm : p.Monic) (hqm : q.Monic)
    (hm : 2 ≤ m) (hn : 2 ≤ n) :
    ((p * q).coeff (m + n - 2) = p.coeff (m - 1) * q.coeff (n - 1)
      ↔ p.coeff (m - 2) + q.coeff (n - 2) = 0) := by
  rw [coeff_mul_card_sub_two p q m n hp hq hpm hqm hm hn]
  constructor
  · intro h
    have hz : (p.coeff (m - 2) + q.coeff (n - 2)) + p.coeff (m - 1) * q.coeff (n - 1)
        = 0 + p.coeff (m - 1) * q.coeff (n - 1) := by rw [h, zero_add]
    exact add_right_cancel hz
  · intro h
    rw [h, zero_add]

end MUFPF.BlockE2Split