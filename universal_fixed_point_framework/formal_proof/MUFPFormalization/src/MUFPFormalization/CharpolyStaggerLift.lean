/-
MUFPF §210 —— 从点值到特征多项式：错位偏移的**多项式化**

问题
----
§209 的全部结论都是「点值形态」：在 `t ≠ r`、`t ≠ s` 上

  det (t•1₄ − M) − det (t•1₄ − M₀) = det B · det C .

§207.6 第 1 项因此只被**部分**清偿：`blind_iff_det_offset` 要求的是对整个 `t`
（含 `t = r`、`t = s`）成立的恒等式，而 §209 在两点上不设值。
本模块补这一步，把 2+2 错位的偏移从「`h` 窗内的点值」升成**多项式恒等**。

结果
----
1. ★★★★ `poly_eq_zero_of_vanishes_off`：一般「抬升引理」——`ℝ` 上的多项式若在
   除至多两点外处处取零，则恒为零。证法：乘以 `(X − C a)(X − C b)` 后用
   `Polynomial.funext`，再在整环里约掉两个非零因子。
2. ★★★★★ `charpoly_stagger`：**多项式级恒等式**
   `charpoly M = charpoly M₀ + C (det B · det C)`，不带任何 `t ≠ …` 前提。
3. ★★★★★ `charpoly_stagger_coeff_zero`：零阶系数之差恰为 `det B · det C`，
   即 §207 的 `κ` 在多项式层的**定位**（与 `offset_eq_coeff_zero` 对接）。
4. ★★★★ `det_stagger_offset`：行列式差 `= det B · det C`。
   载体维数 4 为偶，符号 `(−1)⁴ = +1`，故系数差即行列式差。
5. ★★★★★ `charpoly_blind_of_one_sided`：`C = 0` 时 `charpoly` **逐项相等**
   （不是「差常数」，而是「差零」）——§202 单向盲的特征多项式级加强。
6. ★★★★ `framework_charpoly_stagger`：四载体框架实例
   （`B` 反对角、`C` 对角），偏移常数 `= −(b b′)(c₀ c₁)`。

诚实边界
--------
1. 抬升引理只对**无限整环**（此处 `ℝ`）成立；有限域、含零因子环上的反例本模块
   不构造、不查证——`Polynomial.funext` 的 `[Infinite]` 是硬门槛。
2. 仍只做 **2+2 一块**；一般 `m+n` 的多项式化未做（§205 只给谱位移定律）。
3. `charpoly_stagger` 给的是**形状**（差为常数）与**值**（该常数 = `det B · det C`），
   但值的来源是 §209 的点值式**搬运**而来；本模块不独立重新解释为何常数等于
   两块行列式之积。
4. 层值重根（`p = q` 或 `r = s`）未被前提排除，恒等式在这些退化点仍成立
   （因为已无 `t ≠ …` 前提）；但「支撑错位」作为判据的**语义**在重根下退化，
   本模块不作语义解释。
5. `t = r`、`t = s` 两点上本模块只证明等式**成立**，不主张 §209 的展开式在两点
   可写成同一形状（那里本来就带层值差因子）。
-/

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic
import MUFPFormalization.CharpolyBlindAudit
import MUFPFormalization.SupportStaggerAudit

namespace MUFPF.CharpolyStaggerLift

set_option linter.style.haveILetI false

open MUFPF.IntertwinerExistenceAudit (diag2)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.SupportStaggerAudit (M2 M4 char_2x2_stagger stagger_zero_coupling
  stagger_antidiag_diag)
open MUFPF.CharpolyBlindAudit (eval_charpoly_det_smul)

/-! ## 一、抬升引理：除至多两点外为零 ⟹ 恒为零 -/

/-- ★★★★ **抬升引理**。`ℝ` 上多项式 `P` 若在除 `a`、`b` 之外处处取零，则 `P = 0`。

    证法：设 `Q = P · (X − C a) · (X − C b)`。对任意 `t`：若 `t = a` 或 `t = b`，
    因子已为零；否则由假设 `P.eval t = 0`。故 `Q` 在**全部** `t` 上取零，
    `Polynomial.funext` 给出 `Q = 0`。`ℝ[X]` 是整环，而 `X − C a`、`X − C b`
    皆首一故非零，两步 `mul_eq_zero` 即得 `P = 0`。 -/
theorem poly_eq_zero_of_vanishes_off (a b : ℝ) (P : Polynomial ℝ)
    (h : ∀ t : ℝ, t ≠ a → t ≠ b → P.eval t = 0) : P = 0 := by
  have ha : (Polynomial.X - Polynomial.C a : Polynomial ℝ) ≠ 0 :=
    (Polynomial.monic_X_sub_C a).ne_zero
  have hb : (Polynomial.X - Polynomial.C b : Polynomial ℝ) ≠ 0 :=
    (Polynomial.monic_X_sub_C b).ne_zero
  have hf : ∀ t : ℝ,
      (P * (Polynomial.X - Polynomial.C a) * (Polynomial.X - Polynomial.C b)).eval t = 0 := by
    intro t
    simp only [Polynomial.eval_mul, Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_C]
    by_cases h1 : t = a
    · rw [h1]; ring
    · by_cases h2 : t = b
      · rw [h2]; ring
      · rw [h t h1 h2]; ring
  have hzero : P * (Polynomial.X - Polynomial.C a) * (Polynomial.X - Polynomial.C b) = 0 :=
    Polynomial.funext (fun t => by simpa using hf t)
  rcases mul_eq_zero.mp hzero with h1 | h1
  · rcases mul_eq_zero.mp h1 with h2 | h2
    · exact h2
    · exact absurd h2 ha
  · exact absurd h1 hb

/-! ## 二、主定理：错位偏移升成特征多项式恒等式 -/

/-- ★★★★★ **错位偏移的多项式形态**。若四个转置积逐条为零（支撑错位），则

    `charpoly (blk (diag2 p q) B C (diag2 r s))
      = charpoly (blk (diag2 p q) 0 0 (diag2 r s)) + C (det B · det C)`。

    与 §209 `char_2x2_stagger` 的差别：**不带 `t ≠ r`、`t ≠ s`**。
    这正是 §207 `blind_iff_det_offset` 所要求的恒等形状，且常数项被**算出**。 -/
theorem charpoly_stagger (p q r s : ℝ) (B C : M2)
    (h : ∀ i k : Fin 2, B i k * C k i = 0) :
    (blk (diag2 p q) B C (diag2 r s)).charpoly
      = (blk (diag2 p q) (0 : M2) (0 : M2) (diag2 r s)).charpoly
        + Polynomial.C (B.det * C.det) := by
  have hM : ∀ t : ℝ, t ≠ r → t ≠ s →
      ((blk (diag2 p q) B C (diag2 r s)).charpoly).eval t
        = ((blk (diag2 p q) (0 : M2) (0 : M2) (diag2 r s)).charpoly).eval t
          + B.det * C.det := by
    intro t hr hs
    rw [← eval_charpoly_det_smul (blk (diag2 p q) B C (diag2 r s)) t,
      ← eval_charpoly_det_smul (blk (diag2 p q) (0 : M2) (0 : M2) (diag2 r s)) t,
      char_2x2_stagger t p q r s B C hr hs h,
      stagger_zero_coupling t p q r s (0 : M2) hr hs]
    ring
  have hD : (blk (diag2 p q) B C (diag2 r s)).charpoly
      - (blk (diag2 p q) (0 : M2) (0 : M2) (diag2 r s)).charpoly
      - Polynomial.C (B.det * C.det) = 0 := by
    apply poly_eq_zero_of_vanishes_off r s
    intro t hr hs
    simp only [Polynomial.eval_sub, Polynomial.eval_C]
    rw [hM t hr hs]
    ring
  linear_combination hD

/-- ★★★★★ **零阶系数差 = `det B · det C`**。这是 §207 的 `κ`
    （`offset_eq_coeff_zero` 所定义的量）在多项式层的**闭式**。 -/
theorem charpoly_stagger_coeff_zero (p q r s : ℝ) (B C : M2)
    (h : ∀ i k : Fin 2, B i k * C k i = 0) :
    (blk (diag2 p q) B C (diag2 r s)).charpoly.coeff 0
      - (blk (diag2 p q) (0 : M2) (0 : M2) (diag2 r s)).charpoly.coeff 0
      = B.det * C.det := by
  rw [charpoly_stagger p q r s B C h]
  simp
  try ring

/-- ★★★★ **行列式差 = `det B · det C`**。载体维数 4 为偶，`det_eq_sign_charpoly_coeff`
    的符号为 `(−1)⁴ = +1`，故零阶系数差就是行列式差——与 §207 D 段的
    `κ = (−1)^N · Δ det` 在 `N = 4` 上逐位一致。 -/
theorem det_stagger_offset (p q r s : ℝ) (B C : M2)
    (h : ∀ i k : Fin 2, B i k * C k i = 0) :
    (blk (diag2 p q) B C (diag2 r s)).det
      - (blk (diag2 p q) (0 : M2) (0 : M2) (diag2 r s)).det = B.det * C.det := by
  have hc : ∀ M : M4, M.det = M.charpoly.coeff 0 := by
    intro M
    rw [Matrix.det_eq_sign_charpoly_coeff]
    have h4 : Fintype.card (Fin 2 ⊕ Fin 2) = 4 := by simp
    rw [h4]
    norm_num
  rw [hc, hc]
  exact charpoly_stagger_coeff_zero p q r s B C h

/-- ★★★★★ **单向耦合的特征多项式级盲**：`C = 0` 时 `charpoly` 与解耦载体
    **逐项相等**（差不是「某常数」，而是零）。§202 的 `one_way_det_blind`
    只给读数盲；本定理把盲推到**整个特征多项式**。 -/
theorem charpoly_blind_of_one_sided (p q r s : ℝ) (B : M2) :
    (blk (diag2 p q) B (0 : M2) (diag2 r s)).charpoly
      = (blk (diag2 p q) (0 : M2) (0 : M2) (diag2 r s)).charpoly := by
  have h := charpoly_stagger p q r s B (0 : M2) (by intro i k; simp)
  simpa using h

/-! ## 三、四载体框架实例 -/

/-- ★★★★ **框架实例**：`B` 反对角、`C` 对角（§207 的「反/对」格）时，
    特征多项式与解耦特征多项式只差常数 `−(b b′)(c₀ c₁)`，
    与 §209 `framework_stagger_offset` 的点值式同值。 -/
theorem framework_charpoly_stagger (e b b' c0 c1 : ℝ) :
    (blk (diag2 0 2) (!![(0 : ℝ), b; b', 0]) (!![c0, (0 : ℝ); 0, c1])
      (diag2 1 (1 + e))).charpoly
      = (blk (diag2 0 2) (0 : M2) (0 : M2) (diag2 1 (1 + e))).charpoly
        + Polynomial.C (-(b * b' * (c0 * c1))) := by
  have h := charpoly_stagger 0 2 1 (1 + e)
    (!![(0 : ℝ), b; b', 0]) (!![c0, (0 : ℝ); 0, c1]) (stagger_antidiag_diag b b' c0 c1)
  rw [h]
  have hd : (!![(0 : ℝ), b; b', 0] : M2).det * (!![c0, (0 : ℝ); 0, c1] : M2).det
      = -(b * b' * (c0 * c1)) := by
    rw [Matrix.det_fin_two, Matrix.det_fin_two]
    simp
    try ring
  rw [hd]

end MUFPF.CharpolyStaggerLift
