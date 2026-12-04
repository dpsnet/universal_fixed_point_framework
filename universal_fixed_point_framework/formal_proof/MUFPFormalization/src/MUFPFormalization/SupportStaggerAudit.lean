/-
MUFPF §209 —— 支撑错位：耦合进读数的**唯一通路**

问题
----
§206 给出：分裂载体的耦合 `B`、`C` 对 `char` 的前两阶系数（`t⁴`、`t³`）**全盲**；
§207 把"盲"精确刻成"两读数之差是常数 `κ`"，并给出四格数值表（两格盲、两格非盲）。
但两处都只是**判据**与**现象**，没给机制：耦合的哪些条目以什么形状进读数？
为什么某些摆法的 `κ` 不含 `√3`（即不含层值）？

结果
----
本模块把 2+2 的一块**完全展开**。答案是：耦合对读数的全部贡献只经

  · 四个「转置积」 `B i k * C k i`（各自线性一次，配以层值差的一次因子），
  · 一个常数 `det B * det C`。

成语式（`t ≠ r`、`t ≠ s`）：

  det (t•1₄ − blk (diag2 p q) B C (diag2 r s))
    = (t−r)(t−s)(t−p)(t−q)
      − (t−p)·[(t−s)·B₁₀C₀₁ + (t−r)·B₁₁C₁₁]
      − (t−q)·[(t−s)·B₀₀C₀₀ + (t−r)·B₀₁C₁₀]
      + det B · det C .

由此：

1. ★★★★★ `char_2x2_closed`：上式逐字机检。四个转置积正是 §207 四格的机制。
2. ★★★★★ `char_2x2_stagger`：若**四个转置积逐条为零**（「支撑错位」），
   中间两项整体消失，读数与解耦读数只差一个常数。
3. ★★★★★ `stagger_offset_eq_det_mul`：该常数 = `det B · det C`——
   **与 `t` 无关、与层值无关**。
4. ★★★★ `stagger_zero_coupling`：`C = 0` 是错位的极端，回到 §202 的单向盲。
5. ★★★★ `stagger_antidiag_diag`／`stagger_diag_antidiag`：两族具体错位对。
6. ★★★★ `delta_quadratic_form`：`Δ` 显式为 `t` 的**至多二次**式（重证 §206 盲宽 2）。
7. ★★★★ `trace_mul_eq_sum`：`tr (B·C) = Σ_{i,k} B i k · C k i`——四个转置积之和。
8. ★★★★ `stagger_implies_trace_zero`：错位 ⟹ 迹零，故 `t²` 系数为零。
9. ★★★★★ `trace_zero_not_stagger`：**逆不成立**——迹零但非错位的具体对存在。
   故"迹零"比"错位"严格更弱；`t²` 一阶的盲不等于全盲，这正是 §207 四格中
   "迹零卻非盲"两格的来源。
10. ★★★★★ `framework_stagger_offset`：框架摆法（`p=0, q=2, r=1, s=1+e`）
    上偏移 = `−(b·b′)·(c₀·c₁)`，**不含 `e`**——与 §207 实测 `κ` 不含 `√3` 一致。
11. ★★★★ `framework_stagger_reading`：同一摆法下一组具体数值的偏移读数。

诚实边界
--------
(1) 只做 **2+2**。一般 `m+n` 的同一展开式**未证**：§205 只给谱位移定律，
    展开闭式仍缺，本模块不触碰。
(2) 一律在 `ℝ` 上、**点值**形式（`t ≠ r`、`t ≠ s`）。**没有**升到 `charpoly`
    多项式等式：把点值恒等式经「余有限点集 + 无穷域」抬成多项式等式的那一步未做。
    `κ` 与 `charpoly` 常数项的关系沿用 §207 `offset_eq_coeff_zero`。
(3) 「错位」是**逐条**条件 `∀ i k, B i k * C k i = 0`，比「秩 ≤ 1」「迹零」都细。
    本模块未给"哪些 2×2 矩阵对满足它"的完整分类，只给两族实例与一个反例。
(4) 未涉及 1+3／2+3 的同类机制；未给 `det B · det C ≠ 0` 的可用性条件。
(5) 四个转置积的系数里 `(t−p)`、`(t−q)` 分别只管住"行 1"与"行 0"——本模块
    未讨论 `p = q` 的退化（层值重根），该情形下展开式仍成立但"行/列"分不清。
-/

import Mathlib.Data.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.CarrierSwapRotationAudit

namespace MUFPF.SupportStaggerAudit

set_option linter.style.haveILetI false

open MUFPF.IntertwinerExistenceAudit (diag2)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.CarrierDetAudit (det_diag2)
open MUFPF.ScalarReadoutAudit (shift_diag2)
open MUFPF.TwoWaySpectrumAudit (instDiagInv shift_blk_gen neg_sandwich)
open MUFPF.SchurCarrierAudit (det_blk_schur)

/-- 2×2 实矩阵。 -/
abbrev M2 : Type := Matrix (Fin 2) (Fin 2) ℝ

/-- 4×4 分块实矩阵（`Fin 2 ⊕ Fin 2`）。 -/
abbrev M4 : Type := Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ

/-! ## 主定理：2+2 的完全展开 -/

/-- ★★★★★ **2+2 分裂载体的完全闭式**（任意层值 `p q r s`、任意耦合 `B`、`C`；
    `t ≠ r`、`t ≠ s`）：

    `det (t•1₄ − blk (diag2 p q) B C (diag2 r s))`
    `= (t−r)(t−s)(t−p)(t−q)`
    `  − (t−p)·[(t−s)·B₁₀C₀₁ + (t−r)·B₁₁C₁₁]`
    `  − (t−q)·[(t−s)·B₀₀C₀₀ + (t−r)·B₀₁C₁₀]`
    `  + det B · det C`。

    读法：耦合**只**经四个转置积 `B₁₀C₀₁`、`B₁₁C₁₁`、`B₀₀C₀₀`、`B₀₁C₁₀`
    与一个常数 `det B · det C` 进入读数。§201–§203 的三种「纯标量／纯转动／混型」
    都是本式在特定支撑上的投影。 -/
theorem char_2x2_closed (t p q r s : ℝ) (B C : M2) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : M4) - blk (diag2 p q) B C (diag2 r s)) =
      (t - r) * (t - s) * (t - p) * (t - q)
        - (t - p) * ((t - s) * (B 1 0 * C 0 1) + (t - r) * (B 1 1 * C 1 1))
        - (t - q) * ((t - s) * (B 0 0 * C 0 0) + (t - r) * (B 0 1 * C 1 0))
        + B.det * C.det := by
  have hd1 : t - r ≠ 0 := sub_ne_zero.mpr hr
  have hd2 : t - s ≠ 0 := sub_ne_zero.mpr hs
  rw [shift_blk_gen]
  rw [show t • (1 : M2) - diag2 p q = diag2 (t - p) (t - q) from shift_diag2 t p q,
    show t • (1 : M2) - diag2 r s = diag2 (t - r) (t - s) from shift_diag2 t r s]
  letI := instDiagInv (t - r) (t - s) hd1 hd2
  rw [det_blk_schur]
  rw [show ⅟(diag2 (t - r) (t - s)) =
      diag2 ((t - r)⁻¹) ((t - s)⁻¹) from rfl]
  rw [neg_sandwich B (diag2 ((t - r)⁻¹) ((t - s)⁻¹)) C]
  rw [det_diag2, Matrix.det_fin_two, Matrix.det_fin_two B, Matrix.det_fin_two C]
  simp [diag2, Matrix.mul_apply, Fin.sum_univ_two]
  field_simp
  ring

/-! ## 支撑错位：读数只差一个常数 -/

/-- ★★★★★ **支撑错位 ⟹ 耦合塌成常数**：若四个转置积逐条为零，则

    `det (t•1₄ − blk (diag2 p q) B C (diag2 r s)) = (t−p)(t−q)(t−r)(t−s) + det B · det C`。

    即：读数与解耦读数只差**一个与 `t` 无关的常数**——这正是 §207 的 `blind_iff_constant_offset`
    所要求的形状，本定理**生产**出该 `κ` 的闭式。 -/
theorem char_2x2_stagger (t p q r s : ℝ) (B C : M2) (hr : t ≠ r) (hs : t ≠ s)
    (h : ∀ i k : Fin 2, B i k * C k i = 0) :
    Matrix.det (t • (1 : M4) - blk (diag2 p q) B C (diag2 r s)) =
      (t - r) * (t - s) * (t - p) * (t - q) + B.det * C.det := by
  rw [char_2x2_closed t p q r s B C hr hs]
  have h00 := h 0 0
  have h01 := h 0 1
  have h10 := h 1 0
  have h11 := h 1 1
  rw [h00, h01, h10, h11]
  ring

/-- ★★★★★ **偏移恰为 `det B · det C`**：错位摆法下，读数减解耦读数不依赖 `t`、
    不依赖任何层值，只依赖两块的**行列式之积**。 -/
theorem stagger_offset_eq_det_mul (t p q r s : ℝ) (B C : M2) (hr : t ≠ r) (hs : t ≠ s)
    (h : ∀ i k : Fin 2, B i k * C k i = 0) :
    Matrix.det (t • (1 : M4) - blk (diag2 p q) B C (diag2 r s))
      - (t - p) * (t - q) * (t - r) * (t - s) = B.det * C.det := by
  rw [char_2x2_stagger t p q r s B C hr hs h]
  ring

/-- ★★★★ **`C = 0` 是错位的极端**：偏移为 `0`，读数完全等于解耦读数
    （与 §202 `one_way_det_blind` 的谱侧一致）。 -/
theorem stagger_zero_coupling (t p q r s : ℝ) (B : M2) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : M4) - blk (diag2 p q) B (0 : M2) (diag2 r s)) =
      (t - p) * (t - q) * (t - r) * (t - s) := by
  have h0 : ∀ i k : Fin 2, (B : M2) i k * (0 : M2) k i = 0 := by intro i k; simp
  have hdet : Matrix.det (0 : M2) = 0 := by
    rw [Matrix.det_fin_two]; simp
  have h := stagger_offset_eq_det_mul t p q r s B (0 : M2) hr hs h0
  rw [hdet, mul_zero, sub_eq_zero] at h
  rw [h]

/-! ## 两族具体错位对 -/

/-- ★★★★ **反对角 `B` 配对角 `C` 错位**（逐条转置积为零）。 -/
theorem stagger_antidiag_diag (b b' c0 c1 : ℝ) :
    ∀ i k : Fin 2,
      (!![(0 : ℝ), b; b', 0] : M2) i k * (!![c0, (0 : ℝ); 0, c1] : M2) k i = 0 := by
  intro i k
  fin_cases i <;> fin_cases k <;> simp

/-- ★★★★ **对角 `B` 配反对角 `C` 错位**（镜像）。 -/
theorem stagger_diag_antidiag (b0 b1 c c' : ℝ) :
    ∀ i k : Fin 2,
      (!![b0, (0 : ℝ); 0, b1] : M2) i k * (!![(0 : ℝ), c; c', 0] : M2) k i = 0 := by
  intro i k
  fin_cases i <;> fin_cases k <;> simp

/-! ## `Δ` 的显式二次形与迹 -/

/-- ★★★★ **`Δ` 的耦合部分显式为 `t` 至多二次**（重证 §206 盲宽恰为 2：
    `t⁴`、`t³` 两阶不进耦合，耦合只到 `t²`）。 -/
theorem delta_quadratic_form (t p q r s : ℝ) (B C : M2) :
    (t - p) * ((t - s) * B 1 0 * C 0 1 + (t - r) * B 1 1 * C 1 1)
        + (t - q) * ((t - s) * B 0 0 * C 0 0 + (t - r) * B 0 1 * C 1 0)
      = (B 1 0 * C 0 1 + B 1 1 * C 1 1 + B 0 0 * C 0 0 + B 0 1 * C 1 0) * t ^ 2
        - (B 1 0 * C 0 1 * (p + s) + B 1 1 * C 1 1 * (p + r)
            + B 0 0 * C 0 0 * (q + s) + B 0 1 * C 1 0 * (q + r)) * t
        + (B 1 0 * C 0 1 * p * s + B 1 1 * C 1 1 * p * r
            + B 0 0 * C 0 0 * q * s + B 0 1 * C 1 0 * q * r) := by
  ring

/-- ★★★★ **迹就是四个转置积之和**：`tr (B·C) = Σ_{i,k} B i k · C k i`。
    故 `Δ` 的 `t²` 系数 = `−tr (B·C)`。 -/
theorem trace_mul_eq_sum (B C : M2) :
    (B * C).trace =
      B 0 0 * C 0 0 + B 0 1 * C 1 0 + B 1 0 * C 0 1 + B 1 1 * C 1 1 := by
  rw [Matrix.trace_fin_two]
  simp [Matrix.mul_apply, Fin.sum_univ_two]
  ring

/-- ★★★★ **错位 ⟹ 迹零**（故 `t²` 系数为零）。 -/
theorem stagger_implies_trace_zero (B C : M2)
    (h : ∀ i k : Fin 2, B i k * C k i = 0) : (B * C).trace = 0 := by
  rw [trace_mul_eq_sum]
  rw [h 0 0, h 0 1, h 1 0, h 1 1]
  ring

/-- ★★★★★ **逆不成立**：存在迹零却**非**错位的矩阵对。
    取 `B = 1`、`C = !![1,0;0,−1]`：`tr (B·C) = 1 − 1 = 0`，但 `B₀₀·C₀₀ = 1 ≠ 0`。
    这说明"`t²` 系数为零"只覆盖**一阶**盲，不等于全盲——§207 四格中
    "迹零卻非盲"的两格正由此而来。 -/
theorem trace_zero_not_stagger :
    ∃ B C : M2, (B * C).trace = 0 ∧ ¬ (∀ i k : Fin 2, B i k * C k i = 0) := by
  refine ⟨!![(1 : ℝ), 0; 0, 1], !![(1 : ℝ), 0; 0, -1], ?_, ?_⟩
  · rw [trace_mul_eq_sum]
    simp
  · intro h
    have h00 := h 0 0
    simp at h00

/-! ## 框架实例：偏移不含层值 -/

/-- ★★★★★ **框架摆法的偏移**（`A = diag2 0 2`、`D = diag2 1 (1+e)`，
    `B` 反对角 `!![0,b;b',0]`、`C` 对角 `!![c₀,0;0,c₁]`；`t ≠ 1`、`t ≠ 1+e`）：

    `偏移 = −(b·b′)·(c₀·c₁)`。

    右端**不含 `e`**——层值（含 `h` 与 `√3`）完全退出偏移。这与 §207 实测两格
    `κ = −1/42`、`−8/375` 皆不含 `√3` 是同一事实。 -/
theorem framework_stagger_offset (t e b b' c0 c1 : ℝ)
    (h1 : t ≠ 1) (h2 : t ≠ 1 + e) :
    Matrix.det (t • (1 : M4) - blk (diag2 0 2) (!![(0 : ℝ), b; b', 0])
        (!![c0, (0 : ℝ); 0, c1]) (diag2 1 (1 + e)))
      - (t - 0) * (t - 2) * (t - 1) * (t - (1 + e)) = -(b * b') * (c0 * c1) := by
  rw [stagger_offset_eq_det_mul t 0 2 1 (1 + e) _ _ h1 h2
    (stagger_antidiag_diag b b' c0 c1)]
  rw [Matrix.det_fin_two, Matrix.det_fin_two]
  simp
  try ring

/-- ★★★★ **同一摆法的具体读数**：`b = 1`、`b' = 2`、`c₀ = 3`、`c₁ = 7` 时偏移为 `−42`，
    与 `e`、`t` 皆无关（数值锚点，供 `s239_num.py` 对照）。 -/
theorem framework_stagger_offset_value (t e : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + e) :
    Matrix.det (t • (1 : M4) - blk (diag2 0 2) (!![(0 : ℝ), 1; 2, 0])
        (!![(3 : ℝ), 0; 0, 7]) (diag2 1 (1 + e)))
      - (t - 0) * (t - 2) * (t - 1) * (t - (1 + e)) = -42 := by
  rw [framework_stagger_offset t e 1 2 3 7 h1 h2]
  norm_num

end MUFPF.SupportStaggerAudit
