/-
MUFPF · §202 换载体（下）：一般 2+2 对角载体的混型耦合因子化

§201 只做了纯标量耦合（`B = C = diag2 g g`）在任意 2+2 对角载体上的因子化，
结论是「结构在、数值随配对改变」。本批补另一半：**混型耦合**
（`B = diag2 b b` 对称、`C = !![0,c;−c,0]` 反对角）在任意层值上的闭式。

主定理：

  `det (t•1₄ − blk (diag2 p q) (diag2 b b) (!![0,c;−c,0]) (diag2 r s))`
      `= (t−p)(t−q)(t−r)(t−s) + (b·c)²`

与 §201 的纯标量形态对照，得到本批四条结构性事实：

1. **配对无关**：混型特征多项式是**四个层值的完全对称函数**——换配对（`p↔r`
   或 `q↔s`）读数一字不变。这与 §201 的纯标量形态正好相反（那里换配对必改读数）。
   故「换载体」这一操作对两类耦合的效果是**相反**的：纯标量下改配对即改数值，
   混型下改配对完全无效。
2. **耦合只作常数平移**：同层值、不同耦合幅度，特征多项式只差常数 `(bc)² − (b'c')²`。
   故临界点（`c₁/c₂/c₃` 那类对象）**与耦合幅度无关**，只由层值集合决定。
3. **根被锁在层值区间内**：`b·c ≠ 0` 时，若 `t` 高于全部四个层值或低于全部四个层值，
   特征多项式为正，不可能为零。故实根只可能落在 `[min λᵢ, max λᵢ]` 的三个内层带里
   （框架层值 `{0,1,2,1+e}` 下即 `(0,1)`、`(1,1+e)`、`(1+e,2)`）。这是
   §66／§71 的 4/2/0 分档的**结构来源**：分档不是数值巧合，而是「常数项抬升」
   与「内层带负值深度」的比较结果；4 根档确实存在（`(bc)²` 小到 0.1 时四根全实）。
4. **整体平移只平移谱**：把四个层值同时加 `d`，特征多项式就是原式在 `t−d` 处取值。
   故「换载体」若只是整体平移，临界点结构完全保留（只平移）。

边界：

- 只处理 2+2 分裂载体与混型耦合（`B` 对称、`C` 反对角）；其余耦合形态未推。
- 不给根个数定理（只给「层值区间外无根」这条必要条件），不给临界点闭式。
- 不含 σ_score 判定，不涉及框架常数 `σ = 1/15`。
- 本模块不主张混型耦合有内生来源（耦合幅度仍是 §26–§27 悬案）。
-/

import MUFPFormalization.CarrierSwapAudit
import MUFPFormalization.MixedQuarticRangeAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.CarrierSwapMixedAudit

open MUFPF.IntertwinerExistenceAudit (diag2)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.CarrierDetAudit (det_diag2)
open MUFPF.TwoWayCarrierAudit (diag2_mul_diag2 diag2_sub_diag2)
open MUFPF.TwoWaySpectrumAudit (instDiagInv shift_blk_gen neg_sandwich)
open MUFPF.ScalarReadoutAudit (shift_diag2)
open MUFPF.GNBridgeAudit (dlmin)
open MUFPF.SchurCarrierAudit (det_blk_schur)
open MUFPF.PureTypeSpectrumAudit (diag2_mul_antidiag diag2_sub_antidiag)
open MUFPF.MixedSymmetryAudit (mixedChar)
open MUFPF.MixedQuarticRangeAudit (mixed_char_coupling15_no_root)

abbrev M2 : Type := Matrix (Fin 2) (Fin 2) ℝ

/-! ## 主定理 -/

/-- ★★★★★ **混型耦合的一般因子化**（任意层值 `p q r s`、任意耦合 `b·c`；
    `t ≠ r`、`t ≠ s`）：
    `det (t•1₄ − blk (diag2 p q) (diag2 b b) (!![0,c;−c,0]) (diag2 r s))`
    `= (t−p)(t−q)(t−r)(t−s) + (b·c)²`。

    右手边对四个层值**完全对称**——混型读数不区分配对。§47 的框架闭式
    `t(t−1)(t−2)(t−(1+Δλ_min)) + (bc)²` 是 `p=0, q=2, r=1, s=1+Δλ_min` 的特例。 -/
theorem mixed_char_general (t p q r s b c : ℝ) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) =
      (t - p) * (t - q) * (t - r) * (t - s) + (b * c) ^ 2 := by
  have hd1 : t - r ≠ 0 := sub_ne_zero.mpr hr
  have hd2 : t - s ≠ 0 := sub_ne_zero.mpr hs
  rw [shift_blk_gen]
  rw [show t • (1 : M2) - diag2 p q = diag2 (t - p) (t - q) from shift_diag2 t p q
      , show t • (1 : M2) - diag2 r s = diag2 (t - r) (t - s) from shift_diag2 t r s]
  letI := instDiagInv (t - r) (t - s) hd1 hd2
  rw [det_blk_schur]
  rw [show ⅟(diag2 (t - r) (t - s)) =
      diag2 ((t - r)⁻¹) ((t - s)⁻¹) from rfl]
  rw [neg_sandwich (diag2 b b) (diag2 ((t - r)⁻¹) ((t - s)⁻¹)) (!![(0 : ℝ), c; -c, 0])]
  rw [diag2_mul_diag2, diag2_mul_antidiag]
  rw [diag2_sub_antidiag]
  rw [det_diag2, Matrix.det_fin_two_of]
  field_simp
  ring

/-- ★★★ **框架配对的混型闭式**（`A = diag2 0 2`、`D = diag2 1 (1+e)`）：
    `= t·(t−1)·(t−2)·(t−(1+e)) + (b·c)²`。 -/
theorem framework_mixed_char (t b c e : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + e) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e))) =
      t * (t - 1) * (t - 2) * (t - (1 + e)) + (b * c) ^ 2 := by
  rw [mixed_char_general t 0 2 1 (1 + e) b c h1 h2]
  ring

/-- ★★★ **§47 混型定理的重导**（`e = Δλ_min`）：与
    `PureTypeSpectrumAudit.mixed_char_closed` 逐字同式，经一般因子化独立再得一次。 -/
theorem framework_mixed_recovers_batch_47 (t b c : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + dlmin) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + dlmin))) =
      t * (t - 1) * (t - 2) * (t - (1 + dlmin)) + (b * c) ^ 2 :=
  framework_mixed_char t b c dlmin h1 h2

/-! ## 与库内既有混型口径的桥接 -/

/-- ★★★★ **桥接**：§202 的一般闭式在框架配对上等于库内既有的 `mixedChar`。
    这条把「新推导」与「旧口径」钉成同一个对象，而非两套并行公式。 -/
theorem framework_mixed_eq_mixedChar (t b c : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + dlmin) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + dlmin))) = mixedChar t b c := by
  rw [framework_mixed_recovers_batch_47 t b c h1 h2]
  rfl

/-- ★★★ **`B = 15` 条件下的一般闭式无根**：经桥接直接继承 §66 的既有判决
    （`(bc)² = 225 > 81` ⟹ 全复谱），在 §202 的一般闭式上重述一次。 -/
theorem framework_mixed_coupling15_no_root (t b c : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + dlmin)
    (hb : b * c = 15) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + dlmin))) ≠ 0 := by
  rw [framework_mixed_eq_mixedChar t b c h1 h2]
  exact mixed_char_coupling15_no_root t b c hb

/-! ## 配对无关：换配对读数一字不变 -/

/-- ★★★★ **换配对（`p ↔ r`）读数完全不变**。与 §201 纯标量形态的
    `repairing_changes_char_value` 恰好相反：混型下改配对是**无效操作**。 -/
theorem mixed_char_swap_A (t p q r s b c : ℝ) (hp : t ≠ p) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) =
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 r q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 p s)) := by
  rw [mixed_char_general t p q r s b c hr hs
      , mixed_char_general t r q p s b c hp hs]
  ring

/-- ★★★★ **换配对（`q ↔ s`）读数完全不变**。 -/
theorem mixed_char_swap_D (t p q r s b c : ℝ) (hq : t ≠ q) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) =
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p s) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r q)) := by
  rw [mixed_char_general t p q r s b c hr hs
      , mixed_char_general t p s r q b c hr hq]
  ring

/-! ## 耦合只作常数平移 -/

/-- ★★★★ **耦合幅度只平移特征多项式**（层值不动、只换耦合 `b·c → b'·c'`）：
    两读数之差恰为 `(b·c)² − (b'·c')²`，与 `t` 无关。
    推论（写在 §202 笔记里）：临界点是层值集合的函数，**与耦合幅度无关**。 -/
theorem mixed_char_coupling_shift (t p q r s b c bp cp : ℝ) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) -
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 bp bp) (!![(0 : ℝ), cp; -cp, 0]) (diag2 r s)) =
      (b * c) ^ 2 - (bp * cp) ^ 2 := by
  rw [mixed_char_general t p q r s b c hr hs
      , mixed_char_general t p q r s bp cp hr hs]
  ring

/-! ## 外侧带无根 -/

/-- ★★★ **层值全在 `t` 之下 ⟹ 无根**（`b·c ≠ 0`）：四个因子同为正，读数必正。 -/
theorem mixed_no_root_above_all (t p q r s b c : ℝ)
    (hp : p < t) (hq : q < t) (hr : r < t) (hs : s < t) (hbc : b * c ≠ 0) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) ≠ 0 := by
  have h1 : t ≠ r := ne_of_gt hr
  have h2 : t ≠ s := ne_of_gt hs
  rw [mixed_char_general t p q r s b c h1 h2]
  have a1 : 0 < t - p := sub_pos.mpr hp
  have a2 : 0 < t - q := sub_pos.mpr hq
  have a3 : 0 < t - r := sub_pos.mpr hr
  have a4 : 0 < t - s := sub_pos.mpr hs
  have hprod : 0 < (t - p) * (t - q) * (t - r) * (t - s) := by positivity
  have hsq : 0 < (b * c) ^ 2 := by
    rw [pow_two]
    exact mul_self_pos.mpr hbc
  nlinarith

/-- ★★★ **层值全在 `t` 之上 ⟹ 无根**：四个因子同为负，成对相乘为正，读数必正。 -/
theorem mixed_no_root_below_all (t p q r s b c : ℝ)
    (hp : t < p) (hq : t < q) (hr : t < r) (hs : t < s) (hbc : b * c ≠ 0) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) ≠ 0 := by
  have h1 : t ≠ r := ne_of_lt hr
  have h2 : t ≠ s := ne_of_lt hs
  rw [mixed_char_general t p q r s b c h1 h2]
  have a1 : t - p < 0 := sub_neg.mpr hp
  have a2 : t - q < 0 := sub_neg.mpr hq
  have a3 : t - r < 0 := sub_neg.mpr hr
  have a4 : t - s < 0 := sub_neg.mpr hs
  have hp1 : 0 < (t - p) * (t - q) := mul_pos_of_neg_of_neg a1 a2
  have hp2 : 0 < (t - r) * (t - s) := mul_pos_of_neg_of_neg a3 a4
  have hprod : 0 < (t - p) * (t - q) * (t - r) * (t - s) := by
    rw [mul_assoc]
    exact mul_pos hp1 hp2
  have hsq : 0 < (b * c) ^ 2 := by
    rw [pow_two]
    exact mul_self_pos.mpr hbc
  nlinarith

/-! ## 整体平移只平移谱 -/

/-- ★★★★ **层值整体平移 ⟹ 谱整体平移**：四个层值同加 `d`，读数等于原式在 `t−d` 处取值。
    故「换载体」若只是整体平移，临界点结构完全保留（只平移）。 -/
theorem mixed_char_translation (t p q r s d b c : ℝ) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det ((t + d) • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (p + d) (q + d)) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (r + d) (s + d))) =
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) := by
  have h1 : t + d ≠ r + d := by intro h; exact hr (by linarith)
  have h2 : t + d ≠ s + d := by intro h; exact hs (by linarith)
  rw [mixed_char_general (t + d) (p + d) (q + d) (r + d) (s + d) b c h1 h2
      , mixed_char_general t p q r s b c hr hs]
  ring

/-! ## 汇总判决 -/

/-- ★★★★★ **§202 换载体（下）判决**（六合取，全部在框架配对上实例化）：
    ① 一般层值上的混型闭式（框架层值处）；
    ② 换配对 `p↔r` 读数不变；
    ③ 换配对 `q↔s` 读数不变；
    ④ 层值全在 `t` 之下时无根；
    ⑤ 耦合幅度只平移读数；
    ⑥ 层值整体平移 `d` ⟹ 读数整体平移。 -/
theorem mixed_carrier_swap_verdict (t e b c bp cp d : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + e)
    (h3 : t ≠ 0) (h4 : t ≠ 2) (hbc : b * c ≠ 0) (hlo : (0 : ℝ) < t) (hmid : (2 : ℝ) < t)
    (htop : 1 + e < t) :
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e))) =
      t * (t - 1) * (t - 2) * (t - (1 + e)) + (b * c) ^ 2) ∧
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e))) =
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (1 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (0 : ℝ) (1 + e)))) ∧
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e))) =
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) (1 + e)) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) 2))) ∧
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e))) ≠ 0) ∧
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e))) -
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 bp bp) (!![(0 : ℝ), cp; -cp, 0])
          (diag2 (1 : ℝ) (1 + e))) =
      (b * c) ^ 2 - (bp * cp) ^ 2) ∧
    (Matrix.det ((t + d) • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 + d) (2 + d)) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 + d) (1 + e + d))) =
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e)))) := by
  refine ⟨framework_mixed_char t b c e h1 h2,
    mixed_char_swap_A t 0 2 1 (1 + e) b c h3 h1 h2,
    mixed_char_swap_D t 0 2 1 (1 + e) b c h4 h1 h2,
    mixed_no_root_above_all t 0 2 1 (1 + e) b c hlo hmid (by linarith) htop hbc,
    mixed_char_coupling_shift t 0 2 1 (1 + e) b c bp cp h1 h2, ?_⟩
  · rw [mixed_char_translation t 0 2 1 (1 + e) d b c h1 h2]

end MUFPF.CarrierSwapMixedAudit
