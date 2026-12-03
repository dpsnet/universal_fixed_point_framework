/-
# `HalfExpParity`（§186，第 237 批）：`d` 的奇偶与 `4 ∣ p^n − 1`

§184 给 `(−1) ∈ S ↔ Even d`（`d := halfExp K`），§171 给 `(−1) ∈ S ↔ 4 ∣ q − 1`；
两条判据同源，却一直靠「同源」口头对齐。本批把它钉成等式：`Even d ↔ 4 ∣ (p^n − 1)`，
于是 §184 的指数侧与 §171／§170 的 `4` 侧在 `(p, n)` 参数上直接互推，不必再经 `Fintype.card K` 中转。

不用奇特征假设：`2 * d = q − 1`（§184 `two_mul_half_exp`）本来就是等式，两个方向都能在该等式上做算术平移。

## 接口

1. `two_mul_halfExp_pair`：`2 * d = p^n − 1`；
2. ★★★★★`even_halfExp_iff_four_dvd_pair`：`Even d ↔ 4 ∣ (p^n − 1)`；
3. ★★★★★`neg_one_mem_iff_four_dvd_pair`：`(−1) ∈ S ↔ 4 ∣ (p^n − 1)`；
4. ★★★★`four_dvd_card_iff_pair`：`4 ∣ q − 1 ↔ 4 ∣ (p^n − 1)`；
5. `squareMemDecidable`：`DecidablePred (· ∈ sqImageSet K)`（消 §184.6-3 的一半账）；
6. `half_exp_parity_verdict`：四合取判决。

## 边界

- 仍要 `h2 : (2:K) ≠ 0`（§184 的口径），特征 2 档不在范围（那里 `(−1) = 1`、`d` 无意义地取半）；
- `(p, n)` 仍是**输入**（`hcard`），不代取见证；
- `4 ∣ q − 1` 与 `4 ∣ p^n − 1` 的等价是 `hcard` 的直接改写，不含算术内容；
- `squareMemDecidable` 依赖 `h2` 作参数，故是 `def` 不是 `instance`：不进类型类搜索。
-/

import MUFPFormalization.CriterionParamBridge
import MUFPFormalization.NegOneSufficient
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

universe u

open MUFPF.EulerCriterion
open MUFPF.CriterionParamBridge
open MUFPF.SquareImageObject

namespace MUFPF.HalfExpParity

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-- ★★★★ `2 * d = p^n − 1`（取 `hcard` 后的 `two_mul_half_exp`）。 -/
theorem two_mul_halfExp_pair {p n : ℕ} (h2 : (2 : K) ≠ 0) (hcard : Fintype.card K = p ^ n) :
    2 * halfExp K = p ^ n - 1 := by
  rw [two_mul_half_exp h2, hcard]

/-- ★★★★★ `d` 偶 ⟺ `4 ∣ p^n − 1`：§184 的指数侧与 §171／§170 的 `4` 侧在此合流。 -/
theorem even_halfExp_iff_four_dvd_pair {p n : ℕ} (h2 : (2 : K) ≠ 0)
    (hcard : Fintype.card K = p ^ n) :
    Even (halfExp K) ↔ 4 ∣ p ^ n - 1 := by
  have h2d := two_mul_halfExp_pair (K := K) h2 hcard
  constructor
  · rintro ⟨k, hk⟩
    exact ⟨k, by omega⟩
  · rintro ⟨k, hk⟩
    exact ⟨k, by omega⟩

/-- ★★★★★ `(−1) ∈ S ⟺ 4 ∣ p^n − 1`。 -/
theorem neg_one_mem_iff_four_dvd_pair {p n : ℕ} (h2 : (2 : K) ≠ 0)
    (hcard : Fintype.card K = p ^ n) :
    (-1 : K) ∈ sqImageSet K ↔ 4 ∣ p ^ n - 1 := by
  rw [neg_one_mem_sqImageSet_iff h2, even_halfExp_iff_four_dvd_pair h2 hcard]

/-- ★★★★ `4 ∣ q − 1 ⟺ 4 ∣ p^n − 1`（纯 `hcard` 改写）。 -/
theorem four_dvd_card_iff_pair {p n : ℕ} (hcard : Fintype.card K = p ^ n) :
    4 ∣ Fintype.card K - 1 ↔ 4 ∣ p ^ n - 1 := by
  rw [hcard]

/-- ★★★★ `DecidablePred (· ∈ sqImageSet K)`：把 §184 的幂等式判定搬成判定类（依赖 `h2`，故为 `def`）。 -/
@[instance_reducible]
noncomputable def squareMemDecidable (h2 : (2 : K) ≠ 0) :
    DecidablePred (fun x : K => x ∈ sqImageSet K) :=
  fun x => decidable_of_iff (x ^ halfExp K = 1) (mem_sqImageSet_iff_pow_half h2 x).symm

/-- ★★★★★ 四合取判决：`d` 偶 ⟺ `4 ∣ p^n−1`；`−1 ∈ S` 的两侧写法；`4` 的两侧写法。 -/
theorem half_exp_parity_verdict {p n : ℕ} (h2 : (2 : K) ≠ 0)
    (hcard : Fintype.card K = p ^ n) :
    (2 * halfExp K = p ^ n - 1) ∧
    (Even (halfExp K) ↔ 4 ∣ p ^ n - 1) ∧
    ((-1 : K) ∈ sqImageSet K ↔ 4 ∣ p ^ n - 1) ∧
    (4 ∣ Fintype.card K - 1 ↔ 4 ∣ p ^ n - 1) :=
  ⟨two_mul_halfExp_pair h2 hcard,
   even_halfExp_iff_four_dvd_pair h2 hcard,
   neg_one_mem_iff_four_dvd_pair h2 hcard,
   four_dvd_card_iff_pair (K := K) hcard⟩

end MUFPF.HalfExpParity
