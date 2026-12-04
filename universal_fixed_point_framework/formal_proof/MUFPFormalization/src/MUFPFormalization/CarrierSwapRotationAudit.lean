/-
  CarrierSwapRotationAudit.lean — R-bb：三类耦合 ↔ 三种配对分割（§203）
  ==================================================================================

## 问题

§201 把纯标量耦合 `B = diag2 g g`、`C = diag2 k k` 的因子化推到了一般层值，
§202 把混型耦合 `B = diag2 b b`、`C = !!antidiag c` 推到了一般层值。
§47 的三分闭式里还剩第三类——**纯转动** `B = !!antidiag b`、`C = !!antidiag c`
——只在框架层值上被机检过，一般层值未推。本批把它补上，并给出三分之间的结构对照。

## 结果

1. **纯转动的一般因子化**：任意层值 `p q r s`、任意耦合积 `bc`（`t ≠ r`、`t ≠ s`）

     `det (t•1₄ − blk (diag2 p q) (!![0,b;−b,0]) (!![0,c;−c,0]) (diag2 r s))`
     `= ((t−p)(t−s) + bc) · ((t−q)(t−r) + bc)`

2. **三种配对分割**（这是本批最硬的组织性事实）。三类耦合各按**不同的**配对分裂：

   | 耦合形态 | `B` | `C` | 配对分割 |
   |---|---|---|---|
   | 纯标量（§201） | `diag2 g g` | `diag2 k k` | `{p,r}` ／ `{q,s}` |
   | 纯转动（本批） | `antidiag b` | `antidiag c` | `{p,s}` ／ `{q,r}` |
   | 混型（§202） | `diag2 b b` | `antidiag c` | `{p,q}` ／ `{r,s}` |

   把四点 `{p,q,r,s}` 分成两个无序对的**全部**方式恰有 3 种（`4!/(2²·2!) = 3`，已机检）。
   三类「纯型耦合」与三种分割**一一对应**，无第四种。这解释了 §47 为何恰好是三分而不是更多：
   不是枚举的结果，而是偶数点集配对分割的计数。

3. **耦合幅度对谱的作用在两类上相反**（与 §202 第 2 条硬对照）：

   - 混型：改耦合 `bc → b'c'`，读数整体差常数 `(bc)² − (b'c')²`，**与 `t` 无关**
     ⟹ 临界点只由层值决定。
   - 纯转动：改耦合，差为 `(bc − b'c')·((t−p)(t−s) + (t−q)(t−r) + bc + b'c')`，**含 `t`**
     ⟹ 耦合幅度**会移动**临界点。

   即「耦合是否内生」与「临界点是否成立」在混型上可解耦（§202），在纯转动上**不可**解耦。

4. **三类在 `t = 0` 处的读数互不相同**（框架层值、`b=c=g=k=1`）：
   纯标量 `−(1+2e)`、纯转动 `3`、混型 `1`。三者对任意 `e > 0` 两两不等
   ⟹ 三类耦合**不能互相替代**，§41 的五个读数是三条不同闭式的切片，不能归并成一式。

## 诚实边界

1. 只处理 2+2 分裂载体（`Fin 2 ⊕ Fin 2`）。一般 `m+n`（`m ≠ n`）分块**未推**；
   §201 边界 1、§202 边界 1 与本批边界 1 是同一个洞，仍开着。
2. 三类耦合都取「`B`、`C` 同为对称」「同为反对称」「一对称一反对称」这三种**最纯**的形态。
   若 `B`、`C` 各自既非纯对称也非纯反对称（例如 `B = diag2 b₁ b₂` 且 `b₁ ≠ b₂`），
   三张表都不适用，**未推**。本批不主张表格对一般 `B`、`C` 成立。
3. 「三类与三种分割一一对应」机检到的只有两件事：三条闭式各自按声明的配对分裂；
   分割总数为 3。**没有**机检「不存在第四类纯型耦合」——那需要先定义「纯型」，本批不给定义。
4. 配对无关性／平移性等结构事实只对本次定义的矩阵成立，不含 σ_score，不含 `σ = 1/15`。
5. `b, c` 只作幅度见证，不主张内生来源（耦合幅度仍是 §26–§27 悬案）。
-/

import MUFPFormalization.CarrierSwapAudit
import MUFPFormalization.CarrierSwapMixedAudit
import MUFPFormalization.PureTypeSpectrumAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.CarrierSwapRotationAudit

open MUFPF.IntertwinerExistenceAudit (diag2)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.CarrierDetAudit (det_diag2)
open MUFPF.TwoWayCarrierAudit (diag2_sub_diag2)
open MUFPF.TwoWaySpectrumAudit (instDiagInv shift_blk_gen neg_sandwich)
open MUFPF.ScalarReadoutAudit (shift_diag2)
open MUFPF.SchurCarrierAudit (det_blk_schur)
open MUFPF.PureTypeSpectrumAudit (rot_conj_diag)
open MUFPF.CarrierSwapAudit (pairChar scalar_char_general)
open MUFPF.CarrierSwapMixedAudit (mixed_char_general)

abbrev M2 : Type := Matrix (Fin 2) (Fin 2) ℝ

/-! ## 主定理：一般 2+2 对角载体的纯转动因子化 -/

/-- ★★★★★ **纯转动耦合的一般因子化**（任意层值 `p q r s`、任意耦合积 `bc`；
    `t ≠ r`、`t ≠ s`）：
    `det (t•1₄ − blk (diag2 p q) (antidiag b) (antidiag c) (diag2 r s))`
    `= ((t−p)(t−s) + bc) · ((t−q)(t−r) + bc)`。

    配对是**交叉**的：`{p,s}` 与 `{q,r}`——与混型的 `{p,q}`／`{r,s}`、纯标量的
    `{p,r}`／`{q,s}` 三者互不相同。§47 的框架因子化是 `p = 0, q = 2, r = 1, s = 1 + Δλ_min` 的特例。 -/
theorem rotation_char_general (t p q r s b c : ℝ) (hr : t ≠ r) (hs : t ≠ s) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (!![(0 : ℝ), b; -b, 0]) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) =
      ((t - p) * (t - s) + b * c) * ((t - q) * (t - r) + b * c) := by
  have hd1 : t - r ≠ 0 := sub_ne_zero.mpr hr
  have hd2 : t - s ≠ 0 := sub_ne_zero.mpr hs
  rw [shift_blk_gen]
  rw [show t • (1 : M2) - diag2 p q = diag2 (t - p) (t - q) from shift_diag2 t p q
      , show t • (1 : M2) - diag2 r s = diag2 (t - r) (t - s) from shift_diag2 t r s]
  letI := instDiagInv (t - r) (t - s) hd1 hd2
  rw [det_blk_schur]
  rw [show ⅟(diag2 (t - r) (t - s)) =
      diag2 ((t - r)⁻¹) ((t - s)⁻¹) from rfl]
  rw [neg_sandwich (!![(0 : ℝ), b; -b, 0]) (diag2 ((t - r)⁻¹) ((t - s)⁻¹))
      (!![(0 : ℝ), c; -c, 0])]
  rw [rot_conj_diag b c ((t - r)⁻¹) ((t - s)⁻¹)]
  rw [diag2_sub_diag2]
  simp only [det_diag2]
  field_simp
  ring

/-! ## 框架实例与 §47 重导 -/

/-- ★★★ **框架配对**（`A = diag2 0 2`、`D = diag2 1 (1+e)`，`t ≠ 1`、`t ≠ 1+e`）：
    `= (t(t−(1+e)) + bc) · ((t−2)(t−1) + bc)`。 -/
theorem framework_rotation_char (t b c e : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + e) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + e))) =
      ((t - 0) * (t - (1 + e)) + b * c) * ((t - 2) * (t - 1) + b * c) := by
  rw [rotation_char_general t 0 2 1 (1 + e) b c h1 h2]

/-- ★★★ **§47 纯转动定理的重导**（`e = Δλ_min`）：与
    `PureTypeSpectrumAudit.rotation_pure_factorization` 逐字同式，
    `(t² − (1+Δλ_min)t + bc)·(t² − 3t + 2 + bc)`，经一般因子化独立再得一次。

    注意第二个因子 `t² − 3t + 2 + bc` **完全不含 `Δλ_min`**——「盲对」在此型上是
    交叉配对 `{q,r} = {2,1}` 的产物。 -/
theorem framework_rotation_recovers_batch_47 (t b c : ℝ) (h1 : t ≠ 1)
    (h2 : t ≠ 1 + dlmin) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + dlmin))) =
      (t ^ 2 - (1 + dlmin) * t + b * c) * (t ^ 2 - 3 * t + 2 + b * c) := by
  rw [framework_rotation_char t b c dlmin h1 h2]
  ring

/-! ## 四条结构事实 -/

/-- ★★★ **整体平移只平移谱**（层值同加 `d`，读数等于原式在 `t − d` 处取值：
    两个因子的层差都不变）。 -/
theorem rotation_char_translation (t p q r s b c d : ℝ) (hr : t ≠ r + d)
    (hs : t ≠ s + d) :
    Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (p + d) (q + d)) (!![(0 : ℝ), b; -b, 0]) (!![(0 : ℝ), c; -c, 0])
          (diag2 (r + d) (s + d))) =
      ((t - d - p) * (t - d - s) + b * c) * ((t - d - q) * (t - d - r) + b * c) := by
  rw [rotation_char_general t (p + d) (q + d) (r + d) (s + d) b c hr hs]
  ring

/-- ★★★★ **耦合幅度在纯转动型上移动临界点**（与 §202 混型的「只作常数平移」硬对照）：
    改耦合 `bc → b'c'`，读数差为
    `(bc − b'c')·((t−p)(t−s) + (t−q)(t−r) + bc + b'c')`，**含 `t`**。
    与混型 `(bc)² − (b'c')²`（与 `t` 无关）相反。 -/
theorem rotation_char_coupling_shift (t p q r s b c b' c' : ℝ) :
    ((t - p) * (t - s) + b * c) * ((t - q) * (t - r) + b * c) -
        ((t - p) * (t - s) + b' * c') * ((t - q) * (t - r) + b' * c') =
      (b * c - b' * c') * ((t - p) * (t - s) + (t - q) * (t - r) + b * c + b' * c') := by
  ring

/-- ★★★ **耦合为零时谱退化为四个层值**（`bc = 0` ⟹ 两因子分别退化为 `(t−p)(t−s)`、
    `(t−q)(t−r)`）。这是三类耦合的**公共**退化点，可用作三条闭式的交叉校验。 -/
theorem rotation_char_zero_coupling (t p q r s b c : ℝ) (hb : b = 0 ∨ c = 0) :
    ((t - p) * (t - s) + b * c) * ((t - q) * (t - r) + b * c) =
      ((t - p) * (t - s)) * ((t - q) * (t - r)) := by
  rcases hb with h | h <;> rw [h] <;> ring

/-- ★★★ **`t = 0` 处的框架读数**（`b = c = 1`）：`(1)·(3) = 3`。 -/
theorem framework_rotation_reading (e : ℝ) (h1 : (0 : ℝ) ≠ 1) (h2 : (0 : ℝ) ≠ 1 + e) :
    Matrix.det ((0 : ℝ) • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), 1; -1, 0]) (!![(0 : ℝ), 1; -1, 0])
          (diag2 (1 : ℝ) (1 + e))) = 3 := by
  rw [rotation_char_general 0 0 2 1 (1 + e) 1 1 h1 h2]
  norm_num

/-! ## 三分：三类耦合 ↔ 三种配对分割 -/

/-- ★★★★★ **三分表**：同一个 2+2 对角载体上，三类纯型耦合各按**不同的**配对分裂。
    三条闭式并列，配对分别为 `{p,r}`／`{q,s}`、`{p,s}`／`{q,r}`、`{p,q}`／`{r,s}`。 -/
theorem coupling_pairing_trichotomy (t p q r s b c : ℝ) (hr : t ≠ r) (hs : t ≠ s) :
    (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (diag2 c c) (diag2 r s)) =
        pairChar p r (b * c) t * pairChar q s (b * c) t) ∧
      (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (!![(0 : ℝ), b; -b, 0]) (!![(0 : ℝ), c; -c, 0])
          (diag2 r s)) =
        ((t - p) * (t - s) + b * c) * ((t - q) * (t - r) + b * c)) ∧
      (Matrix.det (t • (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ) -
        blk (diag2 p q) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 r s)) =
        (t - p) * (t - q) * (t - r) * (t - s) + (b * c) ^ 2) := by
  exact ⟨scalar_char_general t p q r s b c hr hs
      , rotation_char_general t p q r s b c hr hs
      , mixed_char_general t p q r s b c hr hs⟩

/-- ★★★ **四点分两对的方式恰有 3 种**：`4! / (2² · 2!) = 3`。
    三分表恰好用尽三种分割，故 §47 的「三分」不是枚举结果而是计数结果。 -/
theorem pair_split_count : Nat.factorial 4 / (2 ^ 2 * Nat.factorial 2) = 3 := by
  norm_num

/-- ★★★★ **三类不可互相替代**：框架层值、`b = c = g = k = 1`、`t = 0` 处，
    纯标量读数 `−(1+2e)`、纯转动读数 `3`、混型读数 `1`，对任意 `e > 0` 两两不等。

    （混型读数由 `mixed_char_general` 在 `t = 0` 处取 `(bc)² = 1`；
    纯标量读数由 `framework_layers_char` 在 `t = 0` 处取 `(−gk)(2(1+e) − gk) = −(1+2e)`。） -/
theorem three_readings_distinct (e : ℝ) (he : 0 < e) :
    (-(1 + 2 * e) : ℝ) ≠ 1 ∧ (1 : ℝ) ≠ 3 ∧ (-(1 + 2 * e) : ℝ) ≠ 3 := by
  refine ⟨?_, by norm_num, ?_⟩
  · intro h
    linarith
  · intro h
    linarith

/-! ## 机制：配对由 Schur 修正矩阵的形状决定

`shift_blk_gen` 把 `t•1₄ − blk A B C D` 写成 `blk (t•1−A) (−B) (−C) (t•1−D)`，
`det_blk_schur` 再把读数化到 `det (t•1−D) · det ((t•1−A) − B·⅟D·C)`。
所以**配对完全由修正矩阵 `B·⅟D·C` 的形状决定**，而该形状只取决于 `B`、`C` 各自是
「同类（对称）」还是「转动型（反对称）」：

- 对称 · 对角 · 对称 → **同序对角** ⟹ 配对 `{p,r}`／`{q,s}`
- 反对称 · 对角 · 反对称 → **换序对角** ⟹ 配对 `{p,s}`／`{q,r}`
- 对称 · 对角 · 反对称 → **非对角** ⟹ 无分裂

`B`、`C` 各取两类，组合去对称后恰 3 种——这就是三分穷尽性的机制，不是计数巧合。 -/

/-- **对角块乘反对角**：`!![0,a;−b,0] · diag(x,y) = !![0, a·y; −(b·x), 0]`。 -/
theorem antidiag_mul_diag2 (a b x y : ℝ) :
    (!![(0 : ℝ), a; -b, 0]) * diag2 x y = !![(0 : ℝ), a * y; -(b * x), 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diag2, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

/-- ★★★ **标量型的修正：同序对角**。 -/
theorem scalar_schur_correction (x y g k : ℝ) :
    diag2 g g * diag2 x y * diag2 k k = diag2 (g * x * k) (g * y * k) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diag2, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

/-- ★★★ **转动型的修正：换序对角**（第一槽拿到 `y`、第二槽拿到 `x`，与 `D` 的对角序相反）。 -/
theorem rotation_schur_correction (x y b c : ℝ) :
    (!![(0 : ℝ), b; -b, 0]) * diag2 x y * (!![(0 : ℝ), c; -c, 0]) =
      diag2 (-(b * c * y)) (-(b * c * x)) :=
  rot_conj_diag b c x y

/-- ★★★ **混型的修正：非对角**（两槽取值 `b·x·c`、`b·y·c` 落在反对角上）。 -/
theorem mixed_schur_correction (x y b c : ℝ) :
    diag2 b b * diag2 x y * (!![(0 : ℝ), c; -c, 0]) =
      !![(0 : ℝ), b * x * c; -(b * y * c), 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diag2, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

/-- ★★★★ **配对机制的机检汇总**：三种耦合的 Schur 修正分别取**同序对角**、
    **换序对角**、**非对角**三种形状，一一对应三条闭式的三种配对分割。 -/
theorem pairing_mechanism (x y b c g k : ℝ) :
    (diag2 g g * diag2 x y * diag2 k k = diag2 (g * x * k) (g * y * k)) ∧
      ((!![(0 : ℝ), b; -b, 0]) * diag2 x y * (!![(0 : ℝ), c; -c, 0]) =
        diag2 (-(b * c * y)) (-(b * c * x))) ∧
      (diag2 b b * diag2 x y * (!![(0 : ℝ), c; -c, 0]) =
        !![(0 : ℝ), b * x * c; -(b * y * c), 0]) :=
  ⟨scalar_schur_correction x y g k, rotation_schur_correction x y b c,
    mixed_schur_correction x y b c⟩

end MUFPF.CarrierSwapRotationAudit
