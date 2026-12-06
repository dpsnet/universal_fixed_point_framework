import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.SlotDomain
import MUFPFormalization.NewtonTwo
import MUFPFormalization.NewtonThree
import MUFPFormalization.AugmentTrace
import MUFPFormalization.AugBlock
import MUFPFormalization.E3AugGeneral

set_option linter.style.haveILetI false

/-!
# §249 一般 `n` 的 Newton 三次恒等式 `6·e₃ = p₁³ − 3 p₁ p₂ + 2 p₃`

§223 的 `newton_three_trace_form` 只在 `Fin 3` 上成立（那里 `e₃ = det`，故右端写成 `6 * det`）。
本模块把同一恒等式推到**任意 `n`、任意 `CommRing`**，即 §224 边界第 2 条的清偿：

`6 * esymmSum M 3 univ = M.trace ^ 3 - 3 * M.trace * (M*M).trace + 2 * (M*M*M).trace`。

路线（不除法、不展开行列式）：

1. `aug_self`：任意 `M : Matrix (Fin (n+1)) (Fin (n+1)) R` 等于「其左上 `n × n` 子阵的 `aug`」。
   借 §241 的四条 `aug` 分格求值（`aug_castSucc_castSucc` 等）逐格回代。
2. 增量侧两边都已现成：`newton3_increment`（§225）给 `Φ(aug) − Φ(A) = 6X`，
   `two_mul_esymmSum_three_aug`（§242）给 `2 e₃(aug) − 2 e₃(A) = 2X`，其中
   `X = d·e₂(A) − tr A·cut b c + cross A b c`，两端**同一个** `X`。
   于是 `3·(2X) = 6X` 给出 `Φ(aug) − 6 e₃(aug) = Φ(A) − 6 e₃(A)`：量 `Φ − 6e₃` 在增广下不变。
3. 归纳：`n = 0` 两侧皆 `0`；`n+1` 用 `aug_self` 把 `M` 换成 `aug`，用不变性 + 归纳假设闭合。

副产品：`newton3Form_eq_six_mul_det_fin_three` 在 `Fin 3` 上重得 §223 的主定理，
但**完全不经 `det_fin_three` 的六项展开**——两条独立路线的交叉验证，
也是「§223 的 `Fin 3` 特例没有丢失」的机器可见证明。
-/

open Matrix

namespace MUFPF.NewtonThreeGeneral

variable {R : Type*} [CommRing R]

/-! ### 一、自增广分解 -/

/-- `Fin (n+1)` 的任一元素或是 `castSucc`，或是 `last`。 -/
theorem exists_castSucc_or_eq_last {n : ℕ} (i : Fin (n + 1)) :
    (∃ i' : Fin n, i = Fin.castSucc i') ∨ i = Fin.last n := by
  by_cases h : (i : ℕ) < n
  · exact Or.inl ⟨⟨(i : ℕ), h⟩, Fin.ext rfl⟩
  · refine Or.inr (Fin.ext ?_)
    have := i.isLt
    simp only [Fin.val_last]
    omega

omit [CommRing R] in
/-- **自增广分解**：`M = aug (M 的左上 `n × n` 子阵) (末列去掉末元) (末行去掉末元) (角元)`。 -/
theorem aug_self {n : ℕ} (M : Matrix (Fin (n + 1)) (Fin (n + 1)) R) :
    MUFPF.AugmentTrace.aug (M.submatrix Fin.castSucc Fin.castSucc)
        (fun i => M (Fin.castSucc i) (Fin.last n)) (fun j => M (Fin.last n) (Fin.castSucc j))
        (M (Fin.last n) (Fin.last n)) = M := by
  ext i j
  obtain (⟨i', rfl⟩ | rfl) := exists_castSucc_or_eq_last i
  · obtain (⟨j', rfl⟩ | rfl) := exists_castSucc_or_eq_last j
    · rw [MUFPF.AugBlock.aug_castSucc_castSucc, Matrix.submatrix_apply]
    · rw [MUFPF.AugBlock.aug_castSucc_last]
  · obtain (⟨j', rfl⟩ | rfl) := exists_castSucc_or_eq_last j
    · rw [MUFPF.AugBlock.aug_last_castSucc]
    · rw [MUFPF.AugBlock.aug_last_last]

/-! ### 二、`e₂` 的两种写法 -/

/-- `§221` 的 `e2sum` 与 `§222` 的 `esymmSum · 2` 在 `univ` 上相同。 -/
theorem e2sum_univ_eq_esymmSum_two {n : ℕ} (A : Matrix (Fin n) (Fin n) R) :
    MUFPF.NewtonTwo.e2sum A Finset.univ = MUFPF.SlotDomain.esymmSum A 2 Finset.univ := by
  simpa [MUFPF.NewtonTwo.e2sum] using
    (MUFPF.AugBlock.esymmSum_two_eq A Finset.univ).symm

/-! ### 三、`Φ − 6e₃` 在增广下不变 -/

/-- `Φ(aug) − Φ(A)` 写成 `e₂` 的 `esymmSum` 形式（`§225` 的 `newton3_increment` 换写 `e₂`）。 -/
theorem newton3Form_aug_diff {n : ℕ} (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    MUFPF.AugmentTrace.newton3Form (MUFPF.AugmentTrace.aug A b c d)
        - MUFPF.AugmentTrace.newton3Form A
      = 6 * (d * MUFPF.SlotDomain.esymmSum A 2 Finset.univ
          - A.trace * MUFPF.AugmentTrace.cut b c + MUFPF.AugmentTrace.cross A b c) := by
  rw [MUFPF.AugmentTrace.newton3_increment, e2sum_univ_eq_esymmSum_two]

/-- **不变性**：`Φ − 6e₃` 在「加一条边框」下不变。 -/
theorem newton3Form_sub_esymm_invariant {n : ℕ} (A : Matrix (Fin n) (Fin n) R)
    (b c : Fin n → R) (d : R) :
    MUFPF.AugmentTrace.newton3Form (MUFPF.AugmentTrace.aug A b c d)
        - 6 * MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3 Finset.univ
      = MUFPF.AugmentTrace.newton3Form A
        - 6 * MUFPF.SlotDomain.esymmSum A 3 Finset.univ := by
  have h1 := newton3Form_aug_diff A b c d
  have h2 := MUFPF.E3AugGeneral.two_mul_esymmSum_three_aug A b c d
  have h2' :
      2 * MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3 Finset.univ
          - 2 * MUFPF.SlotDomain.esymmSum A 3 Finset.univ
        = 2 * (d * MUFPF.SlotDomain.esymmSum A 2 Finset.univ
          - A.trace * MUFPF.AugmentTrace.cut b c + MUFPF.AugmentTrace.cross A b c) := by
    rw [h2]; ring
  linear_combination h1 - 3 * h2'

/-- 归纳步：若 `A` 上恒等式成立，则 `aug A b c d` 上也成立。 -/
theorem six_esymmSum_three_of_aug {n : ℕ} (A : Matrix (Fin n) (Fin n) R)
    (b c : Fin n → R) (d : R)
    (hA : 6 * MUFPF.SlotDomain.esymmSum A 3 Finset.univ
      = MUFPF.AugmentTrace.newton3Form A) :
    6 * MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3 Finset.univ
      = MUFPF.AugmentTrace.newton3Form (MUFPF.AugmentTrace.aug A b c d) := by
  have h := newton3Form_sub_esymm_invariant A b c d
  linear_combination -h + hA

/-! ### 四、主定理 -/

/-- **一般 `n` 的 Newton 三次恒等式**（不除法、任意 `CommRing`）：

`6·e₃(M) = (tr M)³ − 3·tr M·tr(M²) + 2·tr(M³)`。 -/
theorem six_esymmSum_three_general : ∀ (n : ℕ) (M : Matrix (Fin n) (Fin n) R),
    6 * MUFPF.SlotDomain.esymmSum M 3 Finset.univ = MUFPF.AugmentTrace.newton3Form M
  | 0, M => by
      have h0 : MUFPF.SlotDomain.esymmSum M 3 (Finset.univ : Finset (Fin 0)) = 0 :=
        MUFPF.SlotDomain.esymmSum_univ_eq_zero_of_lt M (by simp)
      rw [h0, MUFPF.AugmentTrace.newton3Form]
      simp [Matrix.trace]
  | n + 1, M => by
      have hA := six_esymmSum_three_general n (M.submatrix Fin.castSucc Fin.castSucc)
      have hstep := six_esymmSum_three_of_aug (M.submatrix Fin.castSucc Fin.castSucc)
        (fun i => M (Fin.castSucc i) (Fin.last n)) (fun j => M (Fin.last n) (Fin.castSucc j))
        (M (Fin.last n) (Fin.last n)) hA
      rwa [aug_self M] at hstep

/-! ### 五、与 `§223` 的交叉验证（`Fin 3` 上重得主定理，不经六项展开） -/

/-- `Fin 3` 上 `e₃ = det`（`§222` 的 `esymmSum_top` 在 `card = 3` 处）。 -/
theorem esymmSum_three_univ_fin_three (M : Matrix (Fin 3) (Fin 3) R) :
    MUFPF.SlotDomain.esymmSum M 3 Finset.univ = M.det := by
  simpa using MUFPF.SlotDomain.esymmSum_top M

/-- `Fin 3` 上 `Φ = 6·det`：与 `§223` 的 `newton_three_trace_form` 同结论，路线不同。 -/
theorem newton3Form_eq_six_mul_det_fin_three (M : Matrix (Fin 3) (Fin 3) R) :
    MUFPF.AugmentTrace.newton3Form M = 6 * M.det := by
  rw [← six_esymmSum_three_general 3 M, esymmSum_three_univ_fin_three]

/-! ### 六、除法形式（`ℚ` 上） -/

/-- `ℚ` 上的除法形式：`e₃(M) = (p₁³ − 3 p₁ p₂ + 2 p₃) / 6`，任意 `n`。 -/
theorem esymmSum_three_rat_general {n : ℕ} (M : Matrix (Fin n) (Fin n) ℚ) :
    MUFPF.SlotDomain.esymmSum M 3 Finset.univ
      = (M.trace ^ 3 - 3 * M.trace * (M * M).trace + 2 * (M * M * M).trace) / 6 := by
  have h := six_esymmSum_three_general n M
  rw [MUFPF.AugmentTrace.newton3Form] at h
  linear_combination h / 6

/-! ### 七、数值定锚（`n = 4`，`ℚ`） -/

/-- 定锚矩阵：`tr = 13`、`tr(M²) = 53`、`tr(M³) = 259`、`e₃ = 108`。 -/
def anchor4 : Matrix (Fin 4) (Fin 4) ℚ :=
  !![1, 2, 0, 0; 0, 3, 1, 0; 2, 0, 4, 1; 1, 1, 1, 5]

theorem anchor4_check :
    6 * MUFPF.SlotDomain.esymmSum anchor4 3 Finset.univ = MUFPF.AugmentTrace.newton3Form anchor4 :=
  six_esymmSum_three_general 4 anchor4

/-- 定锚读数：`6·e₃ = 648 = 13³ − 3·13·53 + 2·259`，且 `e₃ = 108`。 -/
theorem anchor4_value :
    MUFPF.SlotDomain.esymmSum anchor4 3 Finset.univ = 108
      ∧ MUFPF.AugmentTrace.newton3Form anchor4 = 648 := by
  constructor <;> native_decide

/-- 第二个定锚（`n = 5`）：确认归纳不只在 `n = 4` 停住。 -/
def anchor5 : Matrix (Fin 5) (Fin 5) ℚ :=
  !![1, 2, 0, 0, 1; 0, 3, 1, 0, 0; 2, 0, 4, 1, 2; 1, 1, 1, 5, 0; 0, 1, 2, 0, 3]

theorem anchor5_check :
    6 * MUFPF.SlotDomain.esymmSum anchor5 3 Finset.univ = MUFPF.AugmentTrace.newton3Form anchor5 :=
  six_esymmSum_three_general 5 anchor5

end MUFPF.NewtonThreeGeneral
