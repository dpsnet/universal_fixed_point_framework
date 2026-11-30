/-
  §93 全 t 轴不可对齐：2×2 混型块给不出混型谱（次数与三次项双重障碍，第 144 批）

## 问题

§92 只判了 `t = 0` 这一行：矩阵读数 `det(0,s) = −s² − bc` 要等于谱读数 `(bc)²`，
方程 `s² = −bc(1+bc)` 的实解窗口只有 `bc ∈ [−1,0]`。那是**一行的残迹**，不是全部的结论。
本批把「全轴对齐不可能」做成否定式定理：不再逐点解方程，而是比较**多项式身份**。

## 做法

两边都写成多项式（变量 `λ`）：

- 矩阵层：`mixQuadPoly t s b c := X² − t·X + det`（2×2 块的特征多项式，`λ` 的二次）；
- 谱层：`mixQuarticPoly b c := monomial 4 1 + monomial 3 (−(4+h)) + monomial 2 (5+3h)
  + monomial 1 (−(2+2h)) + monomial 0 ((bc)²)`（§61 展开式，用 `monomial` 写法使每个系数可直接读出），
  并由 `funext` 桥接 §68 的 `mixedPoly`。

`mixQuadPoly_eval` 保证它逐点等于 §92 的 `mixCharPoly`，`mixQuarticPoly_eval` 保证逐点等于 `mixedChar`。
于是「全轴对齐」= 两个多项式相等，而两条独立的系数障碍各自都足以否定它：

1. **四次项**：谱层 `λ⁴` 系数 = 1，矩阵层 = 0；
2. **三次项**：谱层 `λ³` 系数 = `−(4+h) ≠ 0`（因 `4+h > 0`），矩阵层 = 0。

## 结果（17 条定理，2 定义，零 sorry）

1. `mixQuadPoly` / `mixQuarticPoly`（定义）、两者各自的 `eval` 引理。
2. `mixedPoly_eq_mixQuarticPoly`：与 §68 `mixedPoly` 的桥（`Polynomial.funext`）。
3. 谱层五个系数逐条钉住：`1`、`−(4+h)`、`5+3h`、`−(2+2h)`、`(bc)²`。
4. `mixedPoly_cubic_ne_zero`：`−(4+h) ≠ 0`。
5. 矩阵层两个零系数（`λ⁴`、`λ³`）。
6. `no_matrix_implements_spectrum`（四次项障碍）、`no_matrix_matches_cubic`（三次项障碍）。
7. `no_pointwise_alignment`：`¬ ∀ λ, mixCharPoly t s b c λ = mixedChar λ b c`。
8. `degree_obstruction_verdict`：判决合取。

## 判决

1. **§92 的窗口不是「参数没找对」，是「族错了」**：`t = 0` 上的窗口只是一行的残迹；
   全轴对齐要求多项式相等，而四次项与三次项两处对不上，任一处都足以否定。
2. **2×2 块至多给 2 个自由读数**（迹 `t`、行列式 `det`），混型谱的四个非首项系数
   却是**结构钉死**的（`4+h`、`5+3h`、`2+2h` 全由框架常数 `h` 决定，只有常数项 `(bc)²` 随耦合变）。
   所以对不齐的不是数值，是**自由度数目与来源**。
3. **`B = 15` 的第四道门**：`q = 225` 不仅过不了 §66 上界、§92 零迹窗口，连「写成某个 2×2 块」
   这一步都被次数/三次项障碍先挡住——不是「换个 `s` 试试」的问题。
4. **§91 的分工再收一格**：谱层的「四次」是结构（不是表示选择），矩阵层的「二次」也是结构；
   两层的差别不能靠更换载体消掉，只能靠**承认它们不是同族**。

## 诚实边界

1. 只比较 `2×2` 混型块与混型四次谱；`n×n` 块（`n ≥ 4`）能否承载四次谱未做——`n×n` 特征式次数
   为 `n`，`n = 4` 时次数能对上，但系数是否可变仍是另一回事（未机检）。
2. `mixedPoly_eq_mixQuarticPoly` 与 `no_pointwise_alignment` 都用 `Polynomial.funext`；该引理依赖
   `ℝ` 无限且无零因子，属标准事实，本批直接引用（若版差异导致不可用，可退化为纯系数否定，不影响判决 1、3）。
3. 不主张「混型谱不能由任何有限维矩阵族实现」——只否定 2×2 一族。
4. 系数值只用 §61/§68 的多项式形式，未重算 `h` 的数值界。
-/

import MUFPFormalization.MixedRootCountAudit
import MUFPFormalization.MixedMatrixReadingAudit
import MUFPFormalization.GNBridgeAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.MixedDegreeObstructionAudit

open Polynomial
open MUFPF.MixedRootCountAudit (mixedPoly mixedPoly_eval)
open MUFPF.MixedMatrixReadingAudit (mixDet mixCharPoly)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedSymmetryAudit (mixedChar mixedBase)

/-- 2×2 混型块的特征多项式（`λ` 的二次，写成多项式对象）。 -/
noncomputable def mixQuadPoly (t s b c : ℝ) : Polynomial ℝ :=
  X ^ 2 - C t * X + C (mixDet t s b c)

/-- 谱层混型多项式（`monomial` 写法，四个非首项系数全部钉死）。 -/
noncomputable def mixQuarticPoly (b c : ℝ) : Polynomial ℝ :=
  monomial 4 1 + monomial 3 (-(4 + dlmin)) + monomial 2 (5 + 3 * dlmin) +
    monomial 1 (-(2 + 2 * dlmin)) + monomial 0 ((b * c) ^ 2)

/-- 矩阵层多项式逐点等于 §92 的 `mixCharPoly`。 -/
theorem mixQuadPoly_eval (t s b c lam : ℝ) :
    (mixQuadPoly t s b c).eval lam = mixCharPoly t s b c lam := by
  simp [mixQuadPoly, mixCharPoly]

/-- 谱层多项式逐点等于 `mixedChar`。 -/
theorem mixQuarticPoly_eval (b c lam : ℝ) :
    (mixQuarticPoly b c).eval lam = mixedChar lam b c := by
  simp [mixQuarticPoly, mixedChar, mixedBase]
  ring

/-- 本批的谱层多项式与 §68 的 `mixedPoly` 是同一个多项式。 -/
theorem mixedPoly_eq_mixQuarticPoly (b c : ℝ) : mixedPoly b c = mixQuarticPoly b c := by
  apply Polynomial.funext
  intro x
  rw [mixedPoly_eval, mixQuarticPoly_eval]

/-- 谱层 `λ⁴` 系数恒为 1。 -/
theorem mixQuarticPoly_coeff_four (b c : ℝ) : (mixQuarticPoly b c).coeff 4 = 1 := by
  simp only [mixQuarticPoly, Polynomial.coeff_add, Polynomial.coeff_monomial]
  norm_num

/-- 谱层 `λ³` 系数恒为 `−(4+h)`。 -/
theorem mixQuarticPoly_coeff_three (b c : ℝ) : (mixQuarticPoly b c).coeff 3 = -(4 + dlmin) := by
  simp only [mixQuarticPoly, Polynomial.coeff_add, Polynomial.coeff_monomial]
  norm_num

/-- 谱层 `λ²` 系数恒为 `5+3h`。 -/
theorem mixQuarticPoly_coeff_two (b c : ℝ) :
    (mixQuarticPoly b c).coeff 2 = 5 + 3 * dlmin := by
  simp only [mixQuarticPoly, Polynomial.coeff_add, Polynomial.coeff_monomial]
  norm_num

/-- 谱层 `λ` 系数恒为 `−(2+2h)`。 -/
theorem mixQuarticPoly_coeff_one (b c : ℝ) :
    (mixQuarticPoly b c).coeff 1 = -(2 + 2 * dlmin) := by
  simp only [mixQuarticPoly, Polynomial.coeff_add, Polynomial.coeff_monomial]
  norm_num

/-- 谱层常数项恒为 `(bc)²`。 -/
theorem mixQuarticPoly_coeff_zero (b c : ℝ) : (mixQuarticPoly b c).coeff 0 = (b * c) ^ 2 := by
  simp only [mixQuarticPoly, Polynomial.coeff_add, Polynomial.coeff_monomial]
  norm_num

/-- 谱层 `λ⁴` 系数（对 §68 多项式）恒为 1。 -/
theorem mixedPoly_coeff_four (b c : ℝ) : (mixedPoly b c).coeff 4 = 1 := by
  rw [mixedPoly_eq_mixQuarticPoly, mixQuarticPoly_coeff_four]

/-- 谱层 `λ³` 系数（对 §68 多项式）恒为 `−(4+h)`。 -/
theorem mixedPoly_coeff_three (b c : ℝ) : (mixedPoly b c).coeff 3 = -(4 + dlmin) := by
  rw [mixedPoly_eq_mixQuarticPoly, mixQuarticPoly_coeff_three]

/-- 三次项系数非零：`4+h > 0`。 -/
theorem mixedPoly_cubic_ne_zero (b c : ℝ) : (mixedPoly b c).coeff 3 ≠ 0 := by
  rw [mixedPoly_coeff_three]
  intro h
  have hpos : 0 < 4 + dlmin := by linarith [dlmin_pos]
  linarith

/-- 矩阵层 `λ⁴` 系数恒为 0。 -/
theorem mixQuadPoly_coeff_four (t s b c : ℝ) : (mixQuadPoly t s b c).coeff 4 = 0 := by
  simp [mixQuadPoly]

/-- 矩阵层 `λ³` 系数恒为 0。 -/
theorem mixQuadPoly_coeff_three (t s b c : ℝ) : (mixQuadPoly t s b c).coeff 3 = 0 := by
  simp [mixQuadPoly]

/-- ★★★★ **四次项障碍**：2×2 块给不出混型谱。 -/
theorem no_matrix_implements_spectrum (t s b c : ℝ) :
    mixedPoly b c ≠ mixQuadPoly t s b c := by
  intro h
  have hc : (mixedPoly b c).coeff 4 = (mixQuadPoly t s b c).coeff 4 := by rw [h]
  rw [mixedPoly_coeff_four, mixQuadPoly_coeff_four] at hc
  norm_num at hc

/-- ★★★★ **三次项障碍**：同一否定的独立路径。 -/
theorem no_matrix_matches_cubic (t s b c : ℝ) :
    mixedPoly b c ≠ mixQuadPoly t s b c := by
  intro h
  have hc : (mixedPoly b c).coeff 3 = (mixQuadPoly t s b c).coeff 3 := by rw [h]
  rw [mixedPoly_coeff_three, mixQuadPoly_coeff_three] at hc
  have hpos : 0 < 4 + dlmin := by linarith [dlmin_pos]
  linarith

/-- ★★★★★ **逐点对齐不可能**：不存在 `(t,s)` 使两族在全轴上逐点相等。 -/
theorem no_pointwise_alignment (t s b c : ℝ) :
    ¬ ∀ lam : ℝ, mixCharPoly t s b c lam = mixedChar lam b c := by
  intro h
  have hp : mixQuadPoly t s b c = mixedPoly b c := by
    apply Polynomial.funext
    intro x
    rw [mixQuadPoly_eval, mixedPoly_eval]
    exact h x
  exact no_matrix_implements_spectrum t s b c hp.symm

/-- ★★★★ **判决合取**：两处系数障碍 + 系数表 + 逐点否定。 -/
theorem degree_obstruction_verdict (t s b c : ℝ) :
    (mixedPoly b c).coeff 4 = 1 ∧
      (mixedPoly b c).coeff 3 = -(4 + dlmin) ∧
      (mixQuadPoly t s b c).coeff 4 = 0 ∧
      (mixQuadPoly t s b c).coeff 3 = 0 ∧
      mixedPoly b c ≠ mixQuadPoly t s b c ∧
      (¬ ∀ lam : ℝ, mixCharPoly t s b c lam = mixedChar lam b c) := by
  exact ⟨mixedPoly_coeff_four b c, mixedPoly_coeff_three b c, mixQuadPoly_coeff_four t s b c,
    mixQuadPoly_coeff_three t s b c, no_matrix_implements_spectrum t s b c,
    no_pointwise_alignment t s b c⟩

end MUFPF.MixedDegreeObstructionAudit
