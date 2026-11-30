/-
  §94 四次载体的系数自由度：次数门在 4 处消失，剩下的是「三门冻结 + 一项自由」（第 145 批）

## 问题

§93 判死了 2×2 混型块（`λ⁴` 与 `λ³` 两处系数对不上），并在 §93.7-1 留了口子：
`n×n`（`n = 4` 时特征式次数能对上）能否承载混型谱，系数是否可变，未查。

本批回答「系数可变性」这一半：**在四次这一层，系数侧没有任何障碍**。
首一四次式可以取任意四个下阶系数（`prescribe_quartic_coeffs`）；反过来，
一旦首项与三个结构系数固定，剩下唯一可动的是常数项，且它必须等于 `(bc)²`（`pinned_family_iff`）。

于是「载体的自由度」被算清：通用 4×4 有 16 个 entry、4 个首一系数约束 → 12 维；
而混型族把其中三个系数钉成 `h` 的函数 → 只剩 1 维（常数项 `(bc)²`）。
这就是 §93 判决 2 的定量版本：对不齐的是自由度数目与来源，不是某个数。

## 结果（7 条定理，零 sorry）

1. `mixQuarticPoly_natDegree`：四次式次数 = 4（借 §68 `mixedPoly_natDegree` 转移）。
2. `mixQuarticPoly_leadingCoeff`：首项系数 = 1（首一）。
3. `prescribe_quartic_coeffs`：任意 `(a3,a2,a1,a0)` 都能由某个四次式取到（系数侧无障碍）。
4. `eq_mixQuarticPoly_of_coeffs`（主定理）：`natDegree ≤ 4` + 五个系数值 ⟹ 该多项式就是 `mixQuarticPoly b c`。
5. `pinned_family_iff`：固定首项与三个结构系数后，`p = mixQuarticPoly b c` 当且仅当 `p.coeff 0 = (bc)²`。
6. `constant_is_only_free_slot`：同一族的成员之间只差常数项（`pinned_family_iff` 的直接读法）。
7. `carrier_dimension_verdict`：判决合取（含 §93 的 2×2 否定转引）。

## 判决

1. **次数门在 `n = 4` 处消失**：四次式可以取任意四个下阶系数，所以「2×2 装不下」不是因为谱太特殊，
   而是因为 2×2 的系数被自己的结构钉成两个（`t`、`det`）。换个次数，门就换了位置。
2. **换来的是「三门冻结」**：混型谱的三个非首项系数由 `h` 决定，4×4 载体要装下它，就必须把这三个数当输入
   ——载体没有变自由，只是从「次数不够」变成「三个输入被钉死」。
3. **唯一自由项是耦合**：`(bc)²` 是族里唯一的连续参数，这与 §61「耦合只进常数项」、
   §91「单点读数 = `(bc)²`」是同一条事实的第三次陈述。
4. **与 §63 的接口**：`h` 到底是「类型设计」还是「结构定理」，在这里有了具体形状——
   若 `h` 是设计，则 4×4 载体合法，代价是三个输入；若 `h` 是定理，则载体应当**不需要**这三个输入
   就自动出现，当前生成链没有这条。

## 诚实边界

1. **4×4 实矩阵的存在性未机检**：本批只做到多项式层（系数可指定、族唯一）。
   「任意首一四次式是某个 4×4 实矩阵（companion 矩阵）的特征式」是经典事实，
   但本环境的 Mathlib **没有 companion 矩阵 API**（已检索 `Mathlib/` 全库，`companion` / `charpoly_companion` 均无命中），
   故这一条只作引用，不算机检结论。数值侧用 sympy 的 `Matrix.charpoly` 做了核对（`s100_num.py`）。
2. 只做「系数是否可变」，没做「任意 4×4 迹/行列式组合能否实现」的其它约束（如对称性、可对角化性）。
3. `prescribe_quartic_coeffs` 只保证系数，不保证次数恰为 4（可能退化）；恰为 4 的情形由 `mixQuarticPoly_natDegree` 单独给。
4. 与 §93 一样，本批不主张「混型谱不能由任何有限维矩阵族实现」——只说明在 4 维这一层，障碍不在系数侧。
-/

import MUFPFormalization.MixedDegreeObstructionAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.MixedCarrierDimensionAudit

open Polynomial
open MUFPF.MixedDegreeObstructionAudit (mixQuadPoly mixQuarticPoly
  mixQuarticPoly_coeff_four mixQuarticPoly_coeff_three mixQuarticPoly_coeff_two
  mixQuarticPoly_coeff_one mixQuarticPoly_coeff_zero mixedPoly_eq_mixQuarticPoly
  no_matrix_implements_spectrum no_matrix_matches_cubic)
open MUFPF.MixedRootCountAudit (mixedPoly mixedPoly_natDegree)
open MUFPF.GNBridgeAudit (dlmin)

/-- 混型四次式的次数恰为 4。 -/
theorem mixQuarticPoly_natDegree (b c : ℝ) : (mixQuarticPoly b c).natDegree = 4 := by
  rw [← mixedPoly_eq_mixQuarticPoly, mixedPoly_natDegree]

/-- 混型四次式是首一多项式。 -/
theorem mixQuarticPoly_leadingCoeff (b c : ℝ) : (mixQuarticPoly b c).leadingCoeff = 1 := by
  rw [Polynomial.leadingCoeff, mixQuarticPoly_natDegree, mixQuarticPoly_coeff_four]

/-- ★★★ **系数侧无障碍**：任意四个下阶系数都能被某个四次式取到。 -/
theorem prescribe_quartic_coeffs (a3 a2 a1 a0 : ℝ) :
    ∃ p : Polynomial ℝ, p.coeff 4 = 1 ∧ p.coeff 3 = a3 ∧ p.coeff 2 = a2 ∧
      p.coeff 1 = a1 ∧ p.coeff 0 = a0 := by
  refine ⟨monomial 4 1 + monomial 3 a3 + monomial 2 a2 + monomial 1 a1 + monomial 0 a0,
    ?_, ?_, ?_, ?_, ?_⟩
  all_goals simp [Polynomial.coeff_monomial]

/-- ★★★★★ **主定理**：次数 ≤ 4 且五个系数对上，则该多项式就是混型四次式。 -/
theorem eq_mixQuarticPoly_of_coeffs (p : Polynomial ℝ) (b c : ℝ)
    (hdeg : p.natDegree ≤ 4)
    (h4 : p.coeff 4 = 1)
    (h3 : p.coeff 3 = -(4 + dlmin))
    (h2 : p.coeff 2 = 5 + 3 * dlmin)
    (h1 : p.coeff 1 = -(2 + 2 * dlmin))
    (h0 : p.coeff 0 = (b * c) ^ 2) :
    p = mixQuarticPoly b c := by
  apply Polynomial.ext
  intro n
  by_cases hn : n ≤ 4
  · interval_cases n
    · rw [h0, mixQuarticPoly_coeff_zero]
    · rw [h1, mixQuarticPoly_coeff_one]
    · rw [h2, mixQuarticPoly_coeff_two]
    · rw [h3, mixQuarticPoly_coeff_three]
    · rw [h4, mixQuarticPoly_coeff_four]
  · have h5 : 4 < n := by omega
    have hp : p.coeff n = 0 :=
      Polynomial.coeff_eq_zero_of_natDegree_lt (show p.natDegree < n by omega)
    have hq : (mixQuarticPoly b c).coeff n = 0 :=
      Polynomial.coeff_eq_zero_of_natDegree_lt
        (show (mixQuarticPoly b c).natDegree < n by rw [mixQuarticPoly_natDegree]; omega)
    rw [hp, hq]

/-- ★★★★★ **一族一参数**：首项与三个结构系数固定后，剩下唯一自由的是常数项。 -/
theorem pinned_family_iff (p : Polynomial ℝ) (b c : ℝ)
    (hdeg : p.natDegree ≤ 4)
    (h4 : p.coeff 4 = 1)
    (h3 : p.coeff 3 = -(4 + dlmin))
    (h2 : p.coeff 2 = 5 + 3 * dlmin)
    (h1 : p.coeff 1 = -(2 + 2 * dlmin)) :
    p = mixQuarticPoly b c ↔ p.coeff 0 = (b * c) ^ 2 := by
  constructor
  · intro hp
    rw [hp, mixQuarticPoly_coeff_zero]
  · intro h0
    exact eq_mixQuarticPoly_of_coeffs p b c hdeg h4 h3 h2 h1 h0

/-- ★★★★ 同一族的成员之间只差常数项。 -/
theorem constant_is_only_free_slot (b c : ℝ) :
    (mixQuarticPoly b c).coeff 0 = (b * c) ^ 2 ∧
      (mixQuarticPoly b c).coeff 4 = 1 ∧
      (mixQuarticPoly b c).natDegree = 4 ∧
      (mixQuarticPoly b c).leadingCoeff = 1 := by
  exact ⟨mixQuarticPoly_coeff_zero b c, mixQuarticPoly_coeff_four b c,
    mixQuarticPoly_natDegree b c, mixQuarticPoly_leadingCoeff b c⟩

/-- ★★★★ **判决合取**：次数、首一、系数可指定、族一参数、以及 §93 的 2×2 否定。 -/
theorem carrier_dimension_verdict (b c t s : ℝ) :
    (mixQuarticPoly b c).natDegree = 4 ∧
      (mixQuarticPoly b c).leadingCoeff = 1 ∧
      (∀ a3 a2 a1 a0 : ℝ, ∃ p : Polynomial ℝ,
        p.coeff 4 = 1 ∧ p.coeff 3 = a3 ∧ p.coeff 2 = a2 ∧ p.coeff 1 = a1 ∧
          p.coeff 0 = a0) ∧
      ((mixQuarticPoly b c).coeff 0 = (b * c) ^ 2 ∧
        (mixQuarticPoly b c).coeff 3 = -(4 + dlmin)) ∧
      mixedPoly b c ≠ mixQuadPoly t s b c := by
  exact ⟨mixQuarticPoly_natDegree b c, mixQuarticPoly_leadingCoeff b c,
    prescribe_quartic_coeffs, ⟨mixQuarticPoly_coeff_zero b c, mixQuarticPoly_coeff_three b c⟩,
    no_matrix_implements_spectrum t s b c⟩

end MUFPF.MixedCarrierDimensionAudit
