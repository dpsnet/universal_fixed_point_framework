/-
# `CriterionParamBridge`（§185，第 236 批）：判据指数 `d` 与 `(p, n)` 接桥

§184 把逐元平方判别收成 `x ^ d = 1`（`d := (|K| − 1)/2`），但 `d` 仍是基数表达式；
§183 已把 `orbitCount` 收成 `(p, n)` 的函数。两条读数各说各的，下游要同时用就得自己换轨。

本批把两条读数接到**同一对参数**上：`d = (p^n − 1)/2`，且 `orbitCount K = 3 + d`，
于是「平方判定」与「轨道计数」共用一份参数，不必再经 `Fintype.card K` 中转。

## 接口

1. `halfExp_eq_pair`：`|K| = p^n ⇒ d = (p^n − 1)/2`；
2. `mem_sqImageSet_iff_pow_pair`：Euler 判据的 `(p, n)` 形式；
3. `orbitCount_eq_three_add_halfExp`：`orbitCount K = 3 + d`（奇特征；`|Kˣ/±| = d` 由 §182 供）；
4. `orbitCount_eq_three_add_pow_pair`：`orbitCount K = 3 + (p^n − 1)/2`；
5. `squareTest_eq_pow_pair`：判定函数在同一参数下的求值式；
6. `criterion_param_verdict`：五合取判决。

## 边界

- `(p, n)` 是**输入**（`hcard : |K| = p^n`），不是 `∃` 见证；要接 §169／§170 的存在性须先取见证，
  本批不代取（`∃!` 侧的结论见 §183 `existsUnique_prime_pow_pair`）。
- `n = 0` 时 `p^0 = 1`，与域 `|K| ≥ 2` 冲突，故 `hcard` 自带 `n ≠ 0`；本批不显式加该前提。
- 未证 `d` 的奇偶与 `4 ∣ p^n − 1` 的等价（§184 已在 `−1` 侧给 `Even d` 版本）。
- 未把 `squareTest` 做成 `DecidablePred`（沿用 §184.6-3）。
-/

import MUFPFormalization.EulerCriterion
import MUFPFormalization.OrbitCountUnique
import MUFPFormalization.SignCosetSplit
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

universe u

open MUFPF.EulerCriterion
open MUFPF.OrbitCountParam
open MUFPF.SignCosetSplit
open MUFPF.SquareSectionEquiv
open MUFPF.SquareImageObject
open MUFPF.SquareImageHalf

namespace MUFPF.CriterionParamBridge

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-- ★★★★ `|K| = p^n ⇒ d = (p^n − 1)/2`。 -/
theorem halfExp_eq_pair {p n : ℕ} (hcard : Fintype.card K = p ^ n) :
    halfExp K = (p ^ n - 1) / 2 := by
  rw [halfExp, hcard]

/-- ★★★★★ Euler 判据的 `(p, n)` 形式：`x ∈ S ↔ x^((p^n − 1)/2) = 1`。 -/
theorem mem_sqImageSet_iff_pow_pair {p n : ℕ} (h2 : (2 : K) ≠ 0)
    (hcard : Fintype.card K = p ^ n) (x : K) :
    x ∈ sqImageSet K ↔ x ^ ((p ^ n - 1) / 2) = 1 := by
  rw [mem_sqImageSet_iff_pow_half h2, halfExp_eq_pair (K := K) hcard]

/-- ★★★★★ `orbitCount K = 3 + d`（奇特征）。 -/
theorem orbitCount_eq_three_add_halfExp (h2 : (2 : K) ≠ 0) :
    orbitCount K = 3 + halfExp K := by
  rw [orbitCount, signQuotient_ncard_eq_half_of_ne_two (K := K) h2]

/-- ★★★★★ `orbitCount K = 3 + (p^n − 1)/2`。 -/
theorem orbitCount_eq_three_add_pow_pair {p n : ℕ} (h2 : (2 : K) ≠ 0)
    (hcard : Fintype.card K = p ^ n) :
    orbitCount K = 3 + (p ^ n - 1) / 2 := by
  rw [orbitCount_eq_three_add_halfExp h2, halfExp_eq_pair (K := K) hcard]

/-- ★★★★★ 判定函数在同一参数下的求值式。 -/
theorem squareTest_eq_pow_pair {p n : ℕ} (h2 : (2 : K) ≠ 0)
    (hcard : Fintype.card K = p ^ n) (x : K) :
    squareTest h2 x = decide (x ^ ((p ^ n - 1) / 2) = 1) := by
  rw [squareTest, halfExp_eq_pair (K := K) hcard]

/-- ★★★★★ 五合取判决：`d` 的 `(p,n)` 形式 / 判据 / 计数 / 计数参数形式 / 判定函数。 -/
theorem criterion_param_verdict {p n : ℕ} (h2 : (2 : K) ≠ 0)
    (hcard : Fintype.card K = p ^ n) :
    (halfExp K = (p ^ n - 1) / 2) ∧
    (∀ x : K, x ∈ sqImageSet K ↔ x ^ ((p ^ n - 1) / 2) = 1) ∧
    (orbitCount K = 3 + halfExp K) ∧
    (orbitCount K = 3 + (p ^ n - 1) / 2) ∧
    (∀ x : K, squareTest h2 x = decide (x ^ ((p ^ n - 1) / 2) = 1)) :=
  ⟨halfExp_eq_pair (K := K) hcard,
   fun x => mem_sqImageSet_iff_pow_pair h2 hcard x,
   orbitCount_eq_three_add_halfExp h2,
   orbitCount_eq_three_add_pow_pair h2 hcard,
   fun x => squareTest_eq_pow_pair h2 hcard x⟩

end MUFPF.CriterionParamBridge
