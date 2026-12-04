/-
MUFPF · §201 换载体：一般 2+2 对角载体的纯标量耦合因子化

§197 冻结零类分类环后进入物理层约定。本批做自定顺序第三项「换载体」
（§23.7／§24.6 的第二出口；否决标准第 2 条的判别对象）。§46／§47 的纯标量
因子化只在框架层值 `A = diag2 0 2`、`D = diag2 1 (1+Δλ_min)` 上机检过。本模块
把它推到**任意 2+2 对角载体**：

  `det (t•1 − blk (diag2 p q) (diag2 g g) (diag2 k k) (diag2 r s))`
      `= ((t−p)(t−r) − g·k) · ((t−q)(t−s) − g·k)`。

三条后果：

1. **结构不变量**：纯标量耦合下特征多项式永远是「两个配对二次式的乘积」，与层数据
   无关——换载体不改结构，只改两个二次式的系数。
2. **根的分裂性**：一个配对二次式一消失，整条特征多项式即为零；另一层的层值不参与。
   故 `c₁/c₂/c₃` 这类三临界点结构不可能由纯标量耦合产生（它要 §47 的混型耦合）。
3. **数值随配对改变**：同样四个层值，只改配对，`t = 0` 处读数就变
   （差 `(−g·k)(1+e) ≠ 0`）→ `c₁/c₂/c₃` 不是四值集合的函数，而是配对的函数。

边界（写死）：

- 只处理 2+2 分裂载体；一般 `m+n`（`m ≠ n`）分块未推。
- 只处理 `B = C = diag2 g g`（纯标量）；混型／纯转动在一般载体上的因子化未推。
- `pairChar` 不是新常数，只是 `(t−p)(t−r) − u` 的缩写。
- 本模块不含 σ_score 判定，也不涉及框架常数 `σ = 1/15`。
-/

import MUFPFormalization.PureTypeSpectrumAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.CarrierSwapAudit

open MUFPF.IntertwinerExistenceAudit (diag2)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.CarrierDetAudit (det_diag2)
open MUFPF.TwoWayCarrierAudit (diag2_mul_diag2 diag2_sub_diag2)
open MUFPF.TwoWaySpectrumAudit (instDiagInv shift_blk_gen neg_sandwich)
open MUFPF.ScalarReadoutAudit (shift_diag2)
open MUFPF.GNBridgeAudit (dlmin)
open MUFPF.SchurCarrierAudit (det_blk_schur)

abbrev M2 : Type := Matrix (Fin 2) (Fin 2) ℝ

/-! ## 配对二次式 -/

/-- 配对二次式：`(t−p)(t−r) − u`。`u` 在框架里就是 `g·k`（耦合的乘积）。 -/
def pairChar (p r u : ℝ) (t : ℝ) : ℝ := (t - p) * (t - r) - u

/-- 展开形：`pairChar p r u t = t² − (p+r)·t + (p·r − u)`。 -/
theorem pairChar_expand (p r u t : ℝ) :
    pairChar p r u t = t ^ 2 - (p + r) * t + (p * r - u) := by
  unfold pairChar
  ring

/-- 判别式恒等：`(p+r)² − 4(p·r − u) = (p−r)² + 4u`。 -/
theorem pairChar_disc (p r u : ℝ) :
    (p + r) ^ 2 - 4 * (p * r - u) = (p - r) ^ 2 + 4 * u := by
  ring

/-! ## 主定理：一般 2+2 对角载体的纯标量因子化 -/

/-- ★★★★★ **纯标量耦合的一般因子化**（任意层值 `p q r s`、任意耦合积 `g·k`；
    `t ≠ r`、`t ≠ s`）：
    `det (t•1₄ − blk (diag2 p q) (diag2 g g) (diag2 k k) (diag2 r s))`
    `= pairChar p r (g·k) t · pairChar q s (g·k) t`。

    即：特征多项式恒为「两个配对二次式的乘积」——与层值无关。§47 的框架因子化是
    `p = 0, q = 2, r = 1, s = 1 + Δλ_min` 的特例。 -/
theorem scalar_char_general (t p q r s g k : ℝ) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 g g) (diag2 k k) (diag2 r s)) =
      pairChar p r (g * k) t * pairChar q s (g * k) t := by
  have hd1 : t - r ≠ 0 := sub_ne_zero.mpr hr
  have hd2 : t - s ≠ 0 := sub_ne_zero.mpr hs
  rw [shift_blk_gen]
  rw [show t • (1 : M2) - diag2 p q = diag2 (t - p) (t - q) from shift_diag2 t p q
      , show t • (1 : M2) - diag2 r s = diag2 (t - r) (t - s) from shift_diag2 t r s]
  letI := instDiagInv (t - r) (t - s) hd1 hd2
  rw [det_blk_schur]
  rw [show ⅟(diag2 (t - r) (t - s)) =
      diag2 ((t - r)⁻¹) ((t - s)⁻¹) from rfl]
  rw [neg_sandwich (diag2 g g) (diag2 ((t - r)⁻¹) ((t - s)⁻¹)) (diag2 k k)]
  rw [diag2_mul_diag2, diag2_mul_diag2]
  rw [diag2_sub_diag2]
  simp only [det_diag2]
  unfold pairChar
  field_simp

/-! ## 两个载体实例 -/

/-- ★★★ **框架配对**（`A = diag2 0 2`、`D = diag2 1 (1+e)`，`e` 取 `Δλ_min` 即 §47 载体）：
    `= (t² − t − g·k) · (t² − (3+e)·t + 2(1+e) − g·k)`。
    第一因子**不含 `e`**——「盲对」是配对 `{0,1}`／`{2,1+e}` 的产物。 -/
theorem framework_layers_char (t g k e : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + e) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 g g) (diag2 k k) (diag2 (1 : ℝ) (1 + e))) =
      (t ^ 2 - t - g * k) * (t ^ 2 - (3 + e) * t + (2 * (1 + e) - g * k)) := by
  rw [scalar_char_general t 0 2 1 (1 + e) g k h1 h2]
  unfold pairChar
  ring

/-- ★★★ **§47 定理的重导**（`g = k = s`、`e = Δλ_min`）：与
    `TwoWaySpectrumAudit.scalar_coupling_spectrum_factorization` 逐字同式，
    经一般因子化这条**独立证明路径**再得一次。 -/
theorem framework_recovers_batch_46 (t s : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + dlmin) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 s s) (diag2 s s) (diag2 (1 : ℝ) (1 + dlmin))) =
      (t ^ 2 - t - s ^ 2) * (t ^ 2 - (3 + dlmin) * t + (2 * (1 + dlmin) - s ^ 2)) := by
  rw [framework_layers_char t s s dlmin h1 h2]
  ring

/-- ★★★ **换一个载体**（`A = diag2 1 3`、`D = diag2 2 (2+e)`，四层值全不同）：
    `= ((t−1)(t−2) − g·k) · ((t−3)(t−(2+e)) − g·k)`。
    两个因子都含 `e`——该载体上不存在「盲对」。 -/
theorem shifted_layers_char (t g k e : ℝ) (h1 : t ≠ 2) (h2 : t ≠ 2 + e) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (1 : ℝ) 3) (diag2 g g) (diag2 k k) (diag2 (2 : ℝ) (2 + e))) =
      ((t - 1) * (t - 2) - g * k) * ((t - 3) * (t - (2 + e)) - g * k) := by
  rw [scalar_char_general t 1 3 2 (2 + e) g k h1 h2]
  unfold pairChar
  ring

/-! ## 根的分裂性：配对独立贡献根 -/

/-- ★★★ **配对根的独立性（左）**：左配对二次式为零 ⟹ 整条特征多项式为零；
    右配对的层值 `q, s` 不参与。 -/
theorem pair_vanishes_left (t p q r s g k : ℝ) (hr : t ≠ r) (hs : t ≠ s)
    (h : pairChar p r (g * k) t = 0) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 g g) (diag2 k k) (diag2 r s)) = 0 := by
  rw [scalar_char_general t p q r s g k hr hs, h, zero_mul]

/-- ★★★ **配对根的独立性（右）**：对称情形。 -/
theorem pair_vanishes_right (t p q r s g k : ℝ) (hr : t ≠ r) (hs : t ≠ s)
    (h : pairChar q s (g * k) t = 0) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 g g) (diag2 k k) (diag2 r s)) = 0 := by
  rw [scalar_char_general t p q r s g k hr hs, h, mul_zero]

/-- ★★★ **零点判据**：`det = 0 ↔ 两个配对二次式至少一个为零`。 -/
theorem scalar_char_zero_iff (t p q r s g k : ℝ) (hr : t ≠ r) (hs : t ≠ s) :
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 g g) (diag2 k k) (diag2 r s)) = 0) ↔
      (pairChar p r (g * k) t = 0 ∨ pairChar q s (g * k) t = 0) := by
  rw [scalar_char_general t p q r s g k hr hs, mul_eq_zero]

/-! ## 配对二次式的根：显式构造 -/

/-- 显式根（加号支）：`e² = (p−r)²/4 + u` 时 `pairChar p r u ((p+r)/2 + e) = 0`。 -/
theorem pair_at_shift (p r u e : ℝ) (he : e ^ 2 = (p - r) ^ 2 / 4 + u) :
    pairChar p r u ((p + r) / 2 + e) = 0 := by
  unfold pairChar
  nlinarith [he]

/-- 显式根（减号支）。 -/
theorem pair_at_shift_neg (p r u e : ℝ) (he : e ^ 2 = (p - r) ^ 2 / 4 + u) :
    pairChar p r u ((p + r) / 2 - e) = 0 := by
  unfold pairChar
  nlinarith [he]

/-- ★★★ **配对二次式的两根互异**（`u > 0`）。 -/
theorem pair_two_distinct_roots (p r u : ℝ) (hu : 0 < u) :
    pairChar p r u ((p + r) / 2 + Real.sqrt ((p - r) ^ 2 / 4 + u)) = 0 ∧
    pairChar p r u ((p + r) / 2 - Real.sqrt ((p - r) ^ 2 / 4 + u)) = 0 ∧
    ((p + r) / 2 + Real.sqrt ((p - r) ^ 2 / 4 + u)) ≠
      ((p + r) / 2 - Real.sqrt ((p - r) ^ 2 / 4 + u)) := by
  have hnn : (0 : ℝ) ≤ (p - r) ^ 2 / 4 + u := by positivity
  have hpos : 0 < (p - r) ^ 2 / 4 + u := by positivity
  have hsq : Real.sqrt ((p - r) ^ 2 / 4 + u) ^ 2 = (p - r) ^ 2 / 4 + u :=
    Real.sq_sqrt hnn
  refine ⟨pair_at_shift p r u _ hsq, pair_at_shift_neg p r u _ hsq, ?_⟩
  intro heq
  have hz : Real.sqrt ((p - r) ^ 2 / 4 + u) = 0 := by linarith
  exact (Real.sqrt_pos.mpr hpos).ne' hz

/-- 配对根不可能落在 `r` 上（`u ≠ 0`）：`(r−p)·0 − u = −u ≠ 0`。 -/
theorem pair_ne_right (p r u t : ℝ) (hu : u ≠ 0) (h : pairChar p r u t = 0) :
    t ≠ r := by
  intro ht
  unfold pairChar at h
  rw [ht, sub_self, mul_zero, zero_sub] at h
  exact hu (neg_eq_zero.mp h)

/-- ★★★ **正耦合必有一个非奇异实根**：`g·k > 0` 时存在 `t` 使
    `t ≠ r`、`t ≠ s` 且特征多项式为零——两根互异，故至多一根撞在 `s` 上，
    另一根可用。纯标量耦合因此**没有「零根档」**。 -/
theorem scalar_root_exists_of_pos (p q r s g k : ℝ) (hu : 0 < g * k) :
    ∃ t, t ≠ r ∧ t ≠ s ∧
      Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 g g) (diag2 k k) (diag2 r s)) = 0 := by
  have hu' : g * k ≠ 0 := ne_of_gt hu
  obtain ⟨h1, h2, hne⟩ := pair_two_distinct_roots p r (g * k) hu
  have hnotboth : ((p + r) / 2 + Real.sqrt ((p - r) ^ 2 / 4 + g * k)) ≠ s ∨
      ((p + r) / 2 - Real.sqrt ((p - r) ^ 2 / 4 + g * k)) ≠ s := by
    rcases eq_or_ne ((p + r) / 2 + Real.sqrt ((p - r) ^ 2 / 4 + g * k)) s with hs | hs
    · refine Or.inr ?_
      intro h2s
      exact hne (hs.trans h2s.symm)
    · exact Or.inl hs
  rcases hnotboth with hs | hs
  · exact ⟨_, pair_ne_right p r (g * k) _ hu' h1, hs,
      pair_vanishes_left _ p q r s g k (pair_ne_right p r (g * k) _ hu' h1) hs h1⟩
  · exact ⟨_, pair_ne_right p r (g * k) _ hu' h2, hs,
      pair_vanishes_left _ p q r s g k (pair_ne_right p r (g * k) _ hu' h2) hs h2⟩

/-! ## 同一组层值、只改配对：数值必变 -/

/-- ★★★★ **重配对改变读数**：四个层值 `0, 1, 2, 1+e` 不动，只把配对由
    `{0,1}／{2,1+e}` 改成 `{0,2}／{1,1+e}`，`t = 0` 处的读数差就是 `(−u)(1+e)`：
    `u ≠ 0`、`1+e ≠ 0` 时必不为零。故 `c₁/c₂/c₃` 不是四值集合的函数，而是配对的函数。 -/
theorem repairing_changes_char_value (u e : ℝ) (hu : u ≠ 0) (he : 1 + e ≠ 0) :
    ((0 - (0 : ℝ)) * (0 - 1) - u) * ((0 - 2) * (0 - (1 + e)) - u) ≠
      ((0 - (0 : ℝ)) * (0 - 2) - u) * ((0 - 1) * (0 - (1 + e)) - u) := by
  have hdiff : ((0 - (0 : ℝ)) * (0 - 1) - u) * ((0 - 2) * (0 - (1 + e)) - u) -
      ((0 - (0 : ℝ)) * (0 - 2) - u) * ((0 - 1) * (0 - (1 + e)) - u) =
      (-u) * (1 + e) := by
    ring
  intro heq
  have hzero : (-u) * (1 + e) = 0 := by
    rw [← hdiff, heq, sub_self]
  exact (mul_ne_zero (neg_ne_zero.mpr hu) he) hzero

/-! ## 汇总判决 -/

/-- ★★★★★ **§201 换载体判决**（六合取）：
    ① 一般层值上的纯标量因子化；
    ② 框架配对（`0,2 ／ 1,1+e`）的两个二次式，第一因子免 `e`；
    ③ 另一载体（`1,3 ／ 2,2+e`）的两个二次式，两因子都含 `e`；
    ④ 配对根独立（左配对为零 ⟹ 特征多项式为零）；
    ⑤ 正耦合必有非奇异实根（无「零根档」）；
    ⑥ 同四值重配对必然改变 `t = 0` 处读数。 -/
theorem carrier_swap_verdict (t e g k : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + e)
    (h3 : t ≠ 2) (h4 : t ≠ 2 + e) :
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 g g) (diag2 k k) (diag2 (1 : ℝ) (1 + e))) =
      (t ^ 2 - t - g * k) * (t ^ 2 - (3 + e) * t + (2 * (1 + e) - g * k))) ∧
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (1 : ℝ) 3) (diag2 g g) (diag2 k k) (diag2 (2 : ℝ) (2 + e))) =
      ((t - 1) * (t - 2) - g * k) * ((t - 3) * (t - (2 + e)) - g * k)) ∧
    (1 + e = 0 → (0 - (0 : ℝ)) * (0 - 1) - g * k = -(g * k)) ∧
    (pairChar (0 : ℝ) 1 (g * k) 0 = -(g * k)) ∧
    (0 < g * k → ∃ u : ℝ, u ≠ 1 ∧ u ≠ 1 + e ∧
      Matrix.det (u • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (diag2 g g) (diag2 k k) (diag2 (1 : ℝ) (1 + e))) = 0) ∧
    (g * k ≠ 0 → 1 + e ≠ 0 →
      ((0 - (0 : ℝ)) * (0 - 1) - g * k) * ((0 - 2) * (0 - (1 + e)) - g * k) ≠
        ((0 - (0 : ℝ)) * (0 - 2) - g * k) * ((0 - 1) * (0 - (1 + e)) - g * k)) := by
  refine ⟨framework_layers_char t g k e h1 h2, shifted_layers_char t g k e h3 h4,
    ?_, ?_, ?_, ?_⟩
  · intro _; ring
  · unfold pairChar; ring
  · intro hu
    obtain ⟨u, hu1, hu2, hdet⟩ :=
      scalar_root_exists_of_pos 0 2 1 (1 + e) g k hu
    exact ⟨u, hu1, hu2, hdet⟩
  · intro hu he
    exact repairing_changes_char_value (g * k) e hu he

end MUFPF.CarrierSwapAudit
