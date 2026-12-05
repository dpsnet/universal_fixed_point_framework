/-
# §225 `AugmentTrace`：一维增广的迹代数

本模块把「往 `n × n` 矩阵里插入一个下标」这件事机检化：给定
`A : Matrix (Fin n) (Fin n) R`、`b c : Fin n → R`、`d : R`，构造

    aug A b c d : Matrix (Fin (n+1)) (Fin (n+1)) R ,   aug = [[A, b], [c, d]]

并算出它的一阶、二阶、三阶迹的**闭式**。这是 §224.7 那四条差分式
（`p₁`、`p₂`、`p₃`、`e₃` 的增量）的地基：那四条此前只是手算恒等式，
本模块把其中的迹侧三式与 `k = 3` 的合并形态（`Φ = tr³ − 3 tr·tr₂ + 2 tr₃`）
全部机检。

## 1. 记号

- `cut b c = ∑ i, b i * c i`（对应手算里的 `s`）；
- `cross A b c = ∑ i, ∑ j, A i j * b j * c i`（对应手算里的 `t = c A b`）；
- `newton3Form M = tr M³ − 3 tr M · tr M² + 2 tr M³`（即 `6 e₃` 的迹表达式，
  `k = 3` 侧与 `e₃` 等价的定论形态，见 §223 `six_esymmSum_three`）。

## 2. 定义与四条入口

`aug` 用 `dite` 三分支（`i < n` 与 `j < n` 四个象限）定义。
关键实测事实：四条入口引理 `aug_cc`（`A` 块）、`aug_cl`（`b` 行）、
`aug_lc`（`c` 列）、`aug_ll`（`d` 角）**一律 `by simp [aug]` 即可自动闭合**，
不需要显式写 `dif_pos` / `dif_neg`（那两个已 deprecated，会报 warning）。
四条引理不需要环结构，故加 `omit [CommRing R] in` 以消 `unusedSectionVars`。

## 3. 三阶迹的闭式（本模块的主体）

- 一阶：`trace_aug : tr(aug) = tr A + d`。
- 二阶入口四条：`sq_cc : (M²) 的 A 块 = (A²) i j + b i c j`；
  `sq_cl : (M²) 的 b 列 = ∑ k A i k b k + b i d`；
  `sq_lc : (M²) 的 c 行 = ∑ k c k A k j + d c j`；
  `sq_ll : (M²) 的角 = cut b c + d²`。
- 二阶迹：`trace_aug_sq : tr(M²) = tr(A²) + d² + 2 cut b c`。
- 三阶入口两条：`cube_cc`（`(M·M²)` 的 A 块，展开成 `∑ k A i k ((A²) k j + b k c j)`
  加 `b i ((∑ k c k A k j) + d c j)`）、`cube_ll`（角的同型展开）。
- 三阶迹：`trace_aug_cube : tr(M³) = tr(A³) + 3 cross A b c + 3 d cut b c + d³`。

装配用的四条分块引理 `block1`–`block4` 各自独立成 lemma（`block2`/`block3`
都归到 `cross + d·cut`，正是手算里「两处 `Σ_{a≠b}` 相消」的机检对应物）。

## 4. `k = 3` 的增量形态

`newton3_increment`：

    Φ(aug A b c d) − Φ(A) = 6 ( d · e₂(A) − tr(A) · cut b c + cross A b c )

其中 `Φ = newton3Form`、`e₂(A) = e2sum A univ`（§221）。证明只用一条外部输入：
§221 的 `newton_two`（`2 e₂(A) = tr(A)² − tr(A²)`，不给任何除法前提），
经 `linear_combination (-3 * d) * h2` 一次消元闭合。

与 §224.7 手算的对应：手算第 4 式写 `e₃(M) = e₃(A) + d·e₂(A) − X + Y`，
其中 `X = Σ_{i≠j} A ii b j c j`、`Y = Σ_{i≠j} A ij b j c i`。手算给出的恒等式
`X − Y = tr(A)·s − t` 使 `−X + Y = −tr(A) s + t`，故两条形态等价；
本模块不做 `X`、`Y` 的分拆（那需要 `pair_offdiag` 一类的对角/非对角双射，
是遗留开口），直接把 `−X + Y` 作为整体以 `cross` 承接。

## 5. 两条证伪（哪些项不可去掉）

- `sq_term_not_removable`：取 `n = 1`、`A = 0`、`b = c = 1`、`d = 0`，
  则 `tr(M²) = 2 ≠ 1`——`2 cut b c` 这一项不能省。
- `t_term_not_removable`：取 `n = 1`、`A = 1`、`b = c = 1`、`d = 0`，
  则 `cross = 1`，把 `3 cross` 去掉会推出 `3 = 0`——`cross` 项不能省。

## 6. 边界

- 本批只做迹侧（`tr`、`tr²`、`tr³`），**未**触及 `det(aug A b c d)`；
  §224.7 的 `e₃` 侧靠 `Φ = 6 e₃` 的等价性绕开，`det` 侧的增广闭式仍是开口。
- `n = 0` 退化（`Fin 0` 增广到 `Fin 1`）未单列定理：此时 `cut`、`cross` 都是空和
  `0`，三式仍成立，但本批未写成独立声明。
- `newton3_increment` 右侧的 `e₂` 只到 `e2sum A univ`；把它换成 `det`（`n = 2` 时）
  或 `e₃`（`n = 3` 时）属于 §223/§224 的尺寸分叉，不在本批。
- 手算里 `X`、`Y` 的独立机检、以及 `pair_offdiag`／`pair_prod` 两条双射工具引理
  未做（遗留开口，见 §224.8）。
-/

import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.NewtonTwo

namespace MUFPF.AugmentTrace

open Matrix
open MUFPF.NewtonTwo

variable {n : ℕ} {R : Type*} [CommRing R]

def aug (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    Matrix (Fin (n + 1)) (Fin (n + 1)) R :=
  fun i j =>
    if hi : (i : ℕ) < n then
      if hj : (j : ℕ) < n then A ⟨i, hi⟩ ⟨j, hj⟩ else b ⟨i, hi⟩
    else if hj : (j : ℕ) < n then c ⟨j, hj⟩ else d

def cut (b c : Fin n → R) : R := ∑ i, b i * c i

def cross (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) : R :=
  ∑ i, ∑ j, A i j * b j * c i

def newton3Form {ι : Type*} [Fintype ι] (M : Matrix ι ι R) : R :=
  M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace

omit [CommRing R] in
@[simp] lemma aug_cc (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) (i j : Fin n) :
    aug A b c d (Fin.castSucc i) (Fin.castSucc j) = A i j := by simp [aug]

omit [CommRing R] in
@[simp] lemma aug_cl (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) (i : Fin n) :
    aug A b c d (Fin.castSucc i) (Fin.last n) = b i := by simp [aug]

omit [CommRing R] in
@[simp] lemma aug_lc (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) (j : Fin n) :
    aug A b c d (Fin.last n) (Fin.castSucc j) = c j := by simp [aug]

omit [CommRing R] in
@[simp] lemma aug_ll (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    aug A b c d (Fin.last n) (Fin.last n) = d := by simp [aug]

theorem trace_aug (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (aug A b c d).trace = A.trace + d := by
  simp [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_castSucc]

@[simp] lemma sq_cc (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) (i j : Fin n) :
    (aug A b c d * aug A b c d) (Fin.castSucc i) (Fin.castSucc j)
      = (A * A) i j + b i * c j := by
  rw [Matrix.mul_apply, Fin.sum_univ_castSucc, Matrix.mul_apply]
  simp

@[simp] lemma sq_cl (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) (i : Fin n) :
    (aug A b c d * aug A b c d) (Fin.castSucc i) (Fin.last n)
      = (∑ k, A i k * b k) + b i * d := by
  rw [Matrix.mul_apply, Fin.sum_univ_castSucc]
  simp

@[simp] lemma sq_lc (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) (j : Fin n) :
    (aug A b c d * aug A b c d) (Fin.last n) (Fin.castSucc j)
      = (∑ k, c k * A k j) + d * c j := by
  rw [Matrix.mul_apply, Fin.sum_univ_castSucc]
  simp

@[simp] lemma sq_ll (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (aug A b c d * aug A b c d) (Fin.last n) (Fin.last n) = cut b c + d * d := by
  rw [Matrix.mul_apply, Fin.sum_univ_castSucc, cut]
  simp
  exact Finset.sum_congr rfl (fun k _ => by ring)

theorem trace_aug_sq (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (aug A b c d * aug A b c d).trace = (A * A).trace + d ^ 2 + 2 * cut b c := by
  simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_castSucc, sq_cc, sq_ll,
    Finset.sum_add_distrib, cut]
  ring

/-! 立方 -/

@[simp] lemma cube_cc (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) (i j : Fin n) :
    (aug A b c d * (aug A b c d * aug A b c d)) (Fin.castSucc i) (Fin.castSucc j)
      = (∑ k, A i k * ((A * A) k j + b k * c j)) + b i * ((∑ k, c k * A k j) + d * c j) := by
  rw [Matrix.mul_apply, Fin.sum_univ_castSucc]
  simp

@[simp] lemma cube_ll (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (aug A b c d * (aug A b c d * aug A b c d)) (Fin.last n) (Fin.last n)
      = (∑ k, c k * ((∑ j, A k j * b j) + b k * d)) + d * (cut b c + d * d) := by
  rw [Matrix.mul_apply, Fin.sum_univ_castSucc]
  simp

lemma cross_left (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) :
    (∑ a, b a * ∑ k, c k * A k a) = cross A b c := by
  rw [cross]
  simp only [Finset.mul_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun a _ => by ring))

lemma cross_right (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) :
    (∑ a, c a * ∑ k, A a k * b k) = cross A b c := by
  rw [cross]
  simp only [Finset.mul_sum]
  exact Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j _ => by ring))

lemma block1 (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) :
    (∑ a, ∑ a', A a a' * ((A * A) a' a + b a' * c a))
      = (∑ a, ∑ a', A a a' * (A * A) a' a) + cross A b c := by
  rw [cross, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl (fun a _ => ?_)
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl (fun a' _ => by ring)

lemma block2 (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (∑ a, b a * ((∑ k, c k * A k a) + d * c a)) = cross A b c + d * cut b c := by
  have h1 : (∑ a, b a * ((∑ k, c k * A k a) + d * c a))
      = (∑ a, b a * (∑ k, c k * A k a)) + (∑ a, b a * (d * c a)) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun a _ => mul_add (b a) _ _)
  have h2 : (∑ a, b a * (d * c a)) = d * cut b c := by
    rw [cut, Finset.mul_sum]
    exact Finset.sum_congr rfl (fun a _ => by ring)
  rw [h1, cross_left, h2]

lemma block3 (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (∑ a, c a * ((∑ k, A a k * b k) + b a * d)) = cross A b c + d * cut b c := by
  have h1 : (∑ a, c a * ((∑ k, A a k * b k) + b a * d))
      = (∑ a, c a * (∑ k, A a k * b k)) + (∑ a, c a * (b a * d)) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl (fun a _ => mul_add (c a) _ _)
  have h2 : (∑ a, c a * (b a * d)) = d * cut b c := by
    rw [cut, Finset.mul_sum]
    exact Finset.sum_congr rfl (fun a _ => by ring)
  rw [h1, cross_right, h2]

lemma block4 (b c : Fin n → R) (d : R) : d * (cut b c + d * d) = d * cut b c + d ^ 3 := by ring

theorem trace_aug_cube (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (aug A b c d * aug A b c d * aug A b c d).trace
      = (A * A * A).trace + 3 * cross A b c + 3 * d * cut b c + d ^ 3 := by
  have hA : (A * A * A).trace = ∑ a, ∑ a', A a a' * (A * A) a' a := by
    rw [Matrix.mul_assoc]
    simp [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply]
  rw [Matrix.mul_assoc, hA]
  simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_castSucc, cube_cc, cube_ll]
  rw [Finset.sum_add_distrib, block1, block2, block3, block4]
  ring

theorem newton3_increment (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    newton3Form (aug A b c d) - newton3Form A
      = 6 * (d * e2sum A Finset.univ - A.trace * cut b c + cross A b c) := by
  have h2 : 2 * e2sum A Finset.univ = A.trace ^ 2 - (A * A).trace := by
    simpa [e2sum] using newton_two A
  simp only [newton3Form, trace_aug, trace_aug_sq, trace_aug_cube]
  linear_combination (-3 * d) * h2

theorem sq_term_not_removable :
    (aug (0 : Matrix (Fin 1) (Fin 1) ℚ) (fun _ => 1) (fun _ => 1) 0
        * aug (0 : Matrix (Fin 1) (Fin 1) ℚ) (fun _ => 1) (fun _ => 1) 0).trace
      ≠ ((0 : Matrix (Fin 1) (Fin 1) ℚ) * 0).trace + 0 ^ 2 := by
  rw [trace_aug_sq]
  simp [Matrix.trace, Matrix.diag_apply, cut]

theorem t_term_not_removable :
    (aug (1 : Matrix (Fin 1) (Fin 1) ℚ) (fun _ => 1) (fun _ => 1) 0
        * aug (1 : Matrix (Fin 1) (Fin 1) ℚ) (fun _ => 1) (fun _ => 1) 0
        * aug (1 : Matrix (Fin 1) (Fin 1) ℚ) (fun _ => 1) (fun _ => 1) 0).trace
      ≠ ((1 : Matrix (Fin 1) (Fin 1) ℚ) * 1 * 1).trace
        + 3 * 0 * cut (fun _ : Fin 1 => (1 : ℚ)) (fun _ : Fin 1 => 1) + 0 ^ 3 := by
  rw [trace_aug_cube]
  simp [cross, cut]

end MUFPF.AugmentTrace
