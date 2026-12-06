/-
MUFPF.E4AugIncrement -- §244 / 第 296 批

`k = 4` 的增广增量（账本 **S1**）：把 §228 的斜率谱从 `k = 3` 补到 `k = 4`。

## 1. 结构式（一般 `n`）

对 `M = aug A b c d`（`A : n × n`、`b c : n` 向量、`d` 标量），按 4 阶主子式的指标集
`S ∋ last` 分裂（`S = {last} ∪ T`、`|T| = 3`），块行列式 `det[[P,u],[v,w]] = det(P)·w − vᵀ adj(P) u`，
而 3×3 的 `adj(P) = P² − tr(P)·P + e₂(P)·I`（Cayley–Hamilton），故

    e₄(aug) = e₄(A) + d · e₃(A) − W + V − U,

    W = Σ_|T|=3 c_Tᵀ A_TT² b_T，V = Σ_|T|=3 tr(A_TT) · (c_Tᵀ A_TT b_T)，
    U = Σ_|T|=3 e₂(A_TT) · (c_Tᵀ b_T)。

这是 §242 的 `k = 3` 版（`−tr A · cut + cross`，对应 2×2 的 `adj = tr·I − A`）的直接升阶。
`n = 3` 档退化：只有一个 4-子集（`univ`），`e₄(A) = 0`，`T = univ` 单点，故

    e₄(aug) = det(aug) = d · e₃(A) − W + V − U，且 `d` 的系数恰为 `e₃(A) = det A`。

## 2. 本批做的（n = 3 档，全部机检）

1. `det_aug_fin_three_closed`（**主式**，任意 `CommRing`）：
   `(aug A b c d).det = d·det A − cᵀA²b + tr A·(cᵀA b) − e₂(A)·(cᵀb)`。
   证法：§224 `det_fin_four` 的 24 项展开 + `simp (config := {decide := true}) [aug]`
   + `Fin.sum_univ_three` 展开三束 + `ring`。
2. `e4_aug_fin_three_rat`（`ℚ`）：把上式改写成 §222 的槽语言
   `esymmSum (aug) 4 univ = …`（`esymmSum_top` 把 `e₄` 压成 `det`，`two_esymmSum_eq` 把
   `esymmSum A 2 univ` 压回显式 `e₂`）。
3. `e4_aug_fin_three_slope_rat` / `e4_aug_fin_three_increment_rat`：**S1 的标的物**
   `e₄(aug, d+t) − e₄(aug, d) = t · e₃(A)`，即 `∂e₄(aug)/∂d = e₃(A)`。
4. `phi4_aug_fin_three`：与 §224 的 `Φ₄ = 24 det` 交叉核对
   `Φ₄(aug) = 24 · (d·det A − W + V − U)`。
5. `slope_ladder_k3_k4_fin_three`：阶梯对照 `∂e₃(aug)/∂d = e₂(A)`（§237）∧ `∂e₄(aug)/∂d = e₃(A)`。
6. 载体读数（§237/§233 的 `A = diag(0,2,1)`、`b = (3,1,0)`、`c = (1,1,1)`、`d = 1`）：
   `e₄ = −6`、`Φ₄ = −144`，分量 `det A = 0`、`tr = 3`、`e₂ = 2`、`W = 4`、`V = 2`、`U = 4`。
7. 证伪：`not_e4_slope_eq_e2` —— `k = 4` 的斜率**不是** `e₂(A)`（单位阵 `b = c = 0`
   给 `1 ≠ 3`）。这是本次「`k = 4` 的斜率读数须读 `e₃` 而非 `e₂`」的机检否定。

## 3. 边界自陈

1. **一般 `n` 未机检**：结构式 `e₄(aug) = e₄(A) + d·e₃(A) − W + V − U` 只在数值层面验证
   （`%TEMP%\s296_num.py`：`n = 3..6` 各 60 例、精确 `Fraction`，主式 240/240；
   反证「`U` 用全局 `e₂`」240/240 不等、「`V` 用 `trA·W`」240/240 不等、
   「漏 `d·e₃(A)`」223/240 不等）。Lean 侧只落 `n = 3` 档，`n ≥ 4` 的 `W/V/U` 三束
   需 3-子集的指标搬运（`Fin n \ {i} ≃ Fin 3`），未做 —— 登记为账本新开口 **S1n**。
2. **`n = 4` 的结构判据**（笔记 §244.5 记）：`e₄` 的五个 4×4 主子式中，含 `last` 的四个都是
   `n = 3` 档的 aug 实例，故其 `d`-系数为 `det(A_TT)`、四者之和 `= e₃(A)`；不含 `last` 的那个
   给 `e₄(A)`、与 `d` 无关。这条「`n = 4` = 四个 `n = 3` 实例之和」是本批唯一给出的
   一般 `n` 论证，但**未 Lean 化**。
3. 只在 `ℚ` 上做槽语言改写（第 2 条用到 `two_esymmSum_eq` 的除 2）；主式 `det_aug_fin_three_closed`
   与 `e3_fin_three_eq_det`、`e2poly_eq_e2Fin3` 保持任意 `CommRing`。
4. `e2poly` 与 §237 的 `e2Fin3` 逐字同值（`e2poly_eq_e2Fin3`）；本批不重定义载体。
5. 全模块无除法（除 ℚ 改写两处）、无 `sorry`、无 `: True` 式登记收尾。
-/
import MUFPFormalization.AugmentTrace
import MUFPFormalization.NewtonFour
import MUFPFormalization.SlotDomain
import MUFPFormalization.E3AugFinThree
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic

namespace MUFPF.E4AugIncrement

open Matrix

variable {R : Type*} [CommRing R]

/-! ### 一、`Fin 3` 档的三束标量（`n = 3` 退化下 `W`、`V`、`U` 的显式形式） -/

/-- `cᵀ b`。 -/
def dotF (u v : Fin 3 → R) : R := ∑ i, u i * v i

/-- `cᵀ A b`。 -/
def quadF (A : Matrix (Fin 3) (Fin 3) R) (c b : Fin 3 → R) : R :=
  ∑ i, ∑ j, c i * A i j * b j

/-- `cᵀ A² b`（`W` 在 `n = 3` 档的单点子）。 -/
def cubeF (A : Matrix (Fin 3) (Fin 3) R) (c b : Fin 3 → R) : R :=
  ∑ i, ∑ j, ∑ k, c i * A i j * A j k * b k

/-- `Fin 3` 上的 `e₂(A)`（三个 2×2 主子式之和的显式形式）。 -/
def e2poly (A : Matrix (Fin 3) (Fin 3) R) : R :=
  (A 0 0 * A 1 1 - A 0 1 * A 1 0) + (A 0 0 * A 2 2 - A 0 2 * A 2 0)
    + (A 1 1 * A 2 2 - A 1 2 * A 2 1)

/-! ### 二、`k = 4` 增广闭式（`n = 3` 档，任意 `CommRing`） -/

/-- **主式**：`det(aug A b c d) = d·det A − cᵀA²b + tr(A)·cᵀAb − e₂(A)·cᵀb`。 -/
theorem det_aug_fin_three_closed (A : Matrix (Fin 3) (Fin 3) R) (b c : Fin 3 → R) (d : R) :
    (MUFPF.AugmentTrace.aug A b c d).det
      = d * A.det - cubeF A c b + A.trace * quadF A c b - e2poly A * dotF c b := by
  rw [MUFPF.NewtonFour.det_fin_four]
  simp (config := { decide := true }) [MUFPF.AugmentTrace.aug, cubeF, quadF, dotF, e2poly,
    Matrix.det_fin_three, Matrix.trace, Matrix.diag, Fin.sum_univ_three]
  ring

/-- `Fin 3` 上 `e2poly` 与 §222 槽定义 `esymmSum A 2 univ` 同值（`ℚ`，除 2）。 -/
theorem e2poly_eq_esymmSum_two (A : Matrix (Fin 3) (Fin 3) ℚ) :
    e2poly A = MUFPF.SlotDomain.esymmSum A 2 Finset.univ := by
  have hA : e2poly A = (A.trace ^ 2 - (A * A).trace) / 2 := by
    simp [e2poly, Matrix.trace, Matrix.diag, Matrix.mul_apply, Fin.sum_univ_three]
    ring
  have h2 := MUFPF.SlotDomain.two_esymmSum_eq A (by simp : 2 ≤ Fintype.card (Fin 3))
  have hb : MUFPF.SlotDomain.esymmSum A 2 Finset.univ = (A.trace ^ 2 - (A * A).trace) / 2 := by
    rw [eq_div_iff (by norm_num : (2 : ℚ) ≠ 0), mul_comm]
    exact h2
  rw [hA, hb]

/-- `e2poly` 与 §237 的 `e2Fin3` 逐字同值（只差括号方式）。 -/
theorem e2poly_eq_e2Fin3 (A : Matrix (Fin 3) (Fin 3) R) :
    e2poly A = MUFPF.E3AugFinThree.e2Fin3 A := by
  simp [e2poly, MUFPF.E3AugFinThree.e2Fin3]
  ring

/-- 槽语言版的 `k = 4` 增量式（`ℚ`）：左侧是 §222 的 `e₄`，右式即 §242 的 `k = 3` 式的升阶。 -/
theorem e4_aug_fin_three_rat (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d : ℚ) :
    MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 Finset.univ
      = d * A.det - cubeF A c b + A.trace * quadF A c b
        - MUFPF.SlotDomain.esymmSum A 2 Finset.univ * dotF c b := by
  have htop : MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 Finset.univ
      = (MUFPF.AugmentTrace.aug A b c d).det := by
    simpa using MUFPF.SlotDomain.esymmSum_top (MUFPF.AugmentTrace.aug A b c d)
  rw [htop, det_aug_fin_three_closed, e2poly_eq_esymmSum_two]

/-- `Fin 3` 上 `e₃(A) = det A`（`esymmSum_top` 的三阶实例）。 -/
theorem e3_fin_three_eq_det (A : Matrix (Fin 3) (Fin 3) R) :
    MUFPF.SlotDomain.esymmSum A 3 Finset.univ = A.det := by
  simpa using MUFPF.SlotDomain.esymmSum_top A

/-- **S1 的标的物**：`∂e₄(aug)/∂d = e₃(A) = det A`（`n = 3` 档）。 -/
theorem e4_aug_fin_three_slope_rat (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d t : ℚ) :
    MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c (d + t)) 4 Finset.univ
      - MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 Finset.univ
      = t * A.det := by
  rw [e4_aug_fin_three_rat, e4_aug_fin_three_rat]
  ring

/-- 槽语言形式的同一斜率：增量 = `t · e₃(A)`。 -/
theorem e4_aug_fin_three_increment_rat (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ)
    (d t : ℚ) :
    MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c (d + t)) 4 Finset.univ
      - MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 Finset.univ
      = t * MUFPF.SlotDomain.esymmSum A 3 Finset.univ := by
  rw [e4_aug_fin_three_slope_rat, e3_fin_three_eq_det]

/-! ### 三、与 §224 的 `Φ₄ = 24 det` 交叉核对 -/

/-- `Φ₄(aug) = 24 · (d·det A − W + V − U)`（`n = 3` 档）。 -/
theorem phi4_aug_fin_three (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d : ℚ) :
    let M := MUFPF.AugmentTrace.aug A b c d
    M.trace ^ 4 - 6 * M.trace ^ 2 * (M * M).trace + 3 * (M * M).trace ^ 2
        + 8 * M.trace * (M * M * M).trace - 6 * (M * M * M * M).trace
      = 24 * (d * A.det - cubeF A c b + A.trace * quadF A c b
        - MUFPF.SlotDomain.esymmSum A 2 Finset.univ * dotF c b) := by
  dsimp only
  rw [MUFPF.NewtonFour.newton_four_fin_four, det_aug_fin_three_closed, e2poly_eq_esymmSum_two]

/-! ### 四、斜率阶梯：`∂e₃ = e₂` 与 `∂e₄ = e₃` 的并列登记 -/

/-- `k = 3` 与 `k = 4` 两条斜率律的合取（前者引 §237，后者本批）。 -/
theorem slope_ladder_k3_k4_fin_three (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ)
    (d t : ℚ) :
    (MUFPF.NewtonFour.esymm3FinFour (MUFPF.AugmentTrace.aug A b c d)
        - MUFPF.NewtonFour.esymm3FinFour (MUFPF.AugmentTrace.aug A b c 0)
        = MUFPF.E3AugFinThree.e2Fin3 A * d)
      ∧ (MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c (d + t)) 4 Finset.univ
          - MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 Finset.univ
          = t * MUFPF.SlotDomain.esymmSum A 3 Finset.univ) :=
  ⟨MUFPF.E3AugFinThree.e3_aug_fin_three_slope A b c d, e4_aug_fin_three_increment_rat A b c d t⟩

/-! ### 五、载体读数（沿用 §237/§233 的 `A = diag(0,2,1)`、`b = (3,1,0)`、`c = (1,1,1)`） -/

def carrierA : Matrix (Fin 3) (Fin 3) ℚ := Matrix.diagonal ![0, 2, 1]

def carrierB : Fin 3 → ℚ := ![3, 1, 0]

def carrierC : Fin 3 → ℚ := ![1, 1, 1]

/-- `det(aug) = −6`（数值脚本 `s296b_num.py` 同值）。 -/
theorem carrier_det_fin_three : (MUFPF.AugmentTrace.aug carrierA carrierB carrierC 1).det = -6 := by
  native_decide

/-- `e₄(aug) = −6`（`n = 3` 档 `e₄ = det`）。 -/
theorem carrier_e4_fin_three :
    MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug carrierA carrierB carrierC 1) 4 Finset.univ
      = -6 := by
  rw [e4_aug_fin_three_rat]
  native_decide

/-- 载体分量：`det A = 0`、`tr = 3`、`e₂ = 2`、`W = 4`、`V = 2`、`U = 4`。 -/
theorem carrier_components_fin_three :
    carrierA.det = 0 ∧ carrierA.trace = 3 ∧ e2poly carrierA = 2
      ∧ cubeF carrierA carrierC carrierB = 4 ∧ quadF carrierA carrierC carrierB = 2
      ∧ dotF carrierC carrierB = 4 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> native_decide

/-- `Φ₄(aug) = −144 = 24 · (−6)`。 -/
theorem carrier_phi4_fin_three :
    let M := MUFPF.AugmentTrace.aug carrierA carrierB carrierC 1
    M.trace ^ 4 - 6 * M.trace ^ 2 * (M * M).trace + 3 * (M * M).trace ^ 2
        + 8 * M.trace * (M * M * M).trace - 6 * (M * M * M * M).trace = -144 := by
  dsimp only
  rw [phi4_aug_fin_three]
  native_decide

/-! ### 六、证伪：`k = 4` 的斜率读数不是 `e₂` -/

/-- **否定**：`k = 4` 的 `d`-斜率不能读成 `e₂(A)`（单位阵、`b = c = 0` 给 `1 ≠ 3`）。 -/
theorem not_e4_slope_eq_e2 :
    ¬ (∀ (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d : ℚ),
        MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c (d + 1)) 4 Finset.univ
          - MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 Finset.univ
          = MUFPF.SlotDomain.esymmSum A 2 Finset.univ) := by
  intro h
  have h1 := h 1 0 0 0
  have h2 := e4_aug_fin_three_slope_rat (A := 1) (b := 0) (c := 0) (d := 0) (t := 1)
  simp only [Matrix.det_one, one_mul] at h2
  rw [h2] at h1
  have ht : (1 : Matrix (Fin 3) (Fin 3) ℚ).trace = 3 := by
    simp [Matrix.trace, Matrix.diag]
  have h3 : MUFPF.SlotDomain.esymmSum (1 : Matrix (Fin 3) (Fin 3) ℚ) 2 Finset.univ = 3 := by
    have h := MUFPF.SlotDomain.two_esymmSum_eq (1 : Matrix (Fin 3) (Fin 3) ℚ) (by simp)
    have hsq : ((1 : Matrix (Fin 3) (Fin 3) ℚ) * 1).trace = 3 := by
      rw [Matrix.one_mul]
      exact ht
    rw [ht, hsq] at h
    norm_num at h
    linarith
  rw [h3] at h1
  norm_num at h1

end MUFPF.E4AugIncrement
