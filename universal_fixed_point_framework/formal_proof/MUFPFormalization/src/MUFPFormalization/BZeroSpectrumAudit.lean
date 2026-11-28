/-
  BZeroSpectrumAudit.lean — R-ad：谱完整性由「三角性」而非「耦合方向数」决定（§53）
  ==========================================================================

## 问题

§45 在 `C = 0`（上块三角）上判「谱给全部、只缺归属」；§46 在双向耦合（`B = C = s·1`，`s ≠ 0`）
上判「层值被推离谱」，并把这条登记为 `SPECTRUM_FACTOR_NONSCALAR`；§52.6-3 留的开口是：
**`B = 0`、`C ≠ 0` 一侧的谱恢复未单独机检**。本批补它，并把 §46/§52 的措辞订正到位。

## 结果

1. 三角律的另一半：`det (blk A 0 C D) = det A · det D`，对**任意** `A`、`C`、`D`、**不需要**
   `[Invertible D]`。做法：`(blk A 0 C D)ᵀ = blk Aᵀ Cᵀ 0 Dᵀ`，再用 §38 的左下零律 + `det_transpose`。
2. 谱平移的同型分解：`det (t•1₄ − blk A 0 C D) = det (t•1−A)·det (t•1−D)`（任意 `t`、任意 `C`）。
3. **框架实例 `B = 0` 的谱完全恢复**：`det (t•1₄ − blk A_GR 0 C A_SM) = 0`
   `⟺ t ∈ {0, 2, 1, 1 + Δλ_min}`，且**与 `C` 无关**——即使 `C ≠ 0`（含 `C` 可逆、`det C ≠ 0`）。
4. 混型零耦合分支：`mixBlk 0 c` 的谱同为 `{0, 2, 1, 1 + Δλ_min}`（`B = diag2 0 0 = 0`）。

## 判决

- **谱的完整性由三角性决定，不由耦合方向数决定**：只要 `B = 0` 或 `C = 0` 之一成立，
  载体就是分块三角，特征行列式 = 两层之积，四根齐全；**双向耦合**（`B ≠ 0` 且 `C ≠ 0`）才移动谱
  （§46 的 `det (2•1₄ − blk A_GR 1 1 A_SM) = −1`，`2` 离开谱）。
- 于是 §46 / §52 的措辞须订正：不是「`C ≠ 0` ⟹ 推离谱」，而是「`B ≠ 0` **且** `C ≠ 0` ⟹ 推离谱」。
  单向退化（无论哪一方向）仍是层并。
- 这条订正把退化链条收紧了一步：§38–§41 的 `det` 退化、§45 的「谱给全部」、§46 的「谱被推离」，
  三者的**分界不是耦合的方向，而是耦合的非三角性**。

## 诚实边界

1. 谱仍以「`det (t•1₄ − M) = 0`」逐点判定，不引入 `Polynomial` / `charpoly`，不主张代数重数。
2. 三角律对任意 `A, C, D` 成立，但「四根 = 层并」的**穷尽性**只在框架实例
   `A_GR = diag(0,2)`、`A_SM = diag(1, 1+Δλ_min)` 上机检；一般 `A, D` 只给乘积式，不列根。
3. 不判「入谱的 `t` 归哪一层」——归属仍是槽标号（§34），本批不触及。
4. 不判「双向载体是否仍是框架应有的载体」（§25 出口①的延伸）。
5. 不新增常数、不新增公设；`Δλ_min` 只引用 `GNBridgeAudit.dlmin`。
-/

import MUFPFormalization.CarrierSpectrumAudit
import MUFPFormalization.CarrierDetAudit
import MUFPFormalization.ZeroLocusTrichotomyAudit
import MUFPFormalization.TwoWaySpectrumAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.BZeroSpectrumAudit

open MUFPF.IntertwinerExistenceAudit (diag2)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.CarrierDetAudit (det_blk_zero_lower_left det_diag2)
open MUFPF.CarrierSpectrumAudit (blk_smul_one blk_sub)
open MUFPF.ScalarReadoutAudit (det_shift_diag2)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.ZeroLocusTrichotomyAudit (mixBlk)
open MUFPF.TwoWaySpectrumAudit (two_not_in_two_way_spectrum)

abbrev M2 : Type := Matrix (Fin 2) (Fin 2) ℝ
abbrev M4 : Type := Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ

/-! ## 分块转置与三角律的另一半 -/

/-- 分块矩阵的转置交换两个非对角块：`(blk A B C D)ᵀ = blk Aᵀ Cᵀ Bᵀ Dᵀ`。 -/
theorem blk_transpose (A B C D : M2) :
    Matrix.transpose (blk A B C D) =
      blk (Matrix.transpose A) (Matrix.transpose C) (Matrix.transpose B)
        (Matrix.transpose D) := by
  ext p q
  rcases p with i | i <;> rcases q with j | j
  all_goals simp [blk, Matrix.transpose_apply]

/-- ★★ **三角律（右上零）**：`det (blk A 0 C D) = det A · det D`，对任意 `A`、`C`、`D`。
    不需要 `[Invertible D]`——这正是与 §39 的 Schur 补相比的关键差别。 -/
theorem det_blk_zero_upper_right (A C D : M2) :
    Matrix.det (blk A 0 C D) = Matrix.det A * Matrix.det D := by
  have ht : Matrix.transpose (blk A 0 C D) =
      blk (Matrix.transpose A) (Matrix.transpose C) 0 (Matrix.transpose D) := by
    rw [blk_transpose]
    simp
  calc Matrix.det (blk A 0 C D) = Matrix.det (Matrix.transpose (blk A 0 C D)) :=
        (Matrix.det_transpose (blk A 0 C D)).symm
    _ = Matrix.det (blk (Matrix.transpose A) (Matrix.transpose C) 0
          (Matrix.transpose D)) := by rw [ht]
    _ = Matrix.det (Matrix.transpose A) * Matrix.det (Matrix.transpose D) :=
        det_blk_zero_lower_left _ _ _
    _ = Matrix.det A * Matrix.det D := by
        rw [Matrix.det_transpose, Matrix.det_transpose]

/-- 谱平移（右上零）：`t • 1₄ − blk A 0 C D = blk (t•1−A) 0 (−C) (t•1−D)`。 -/
theorem shift_blk_upper_right (t : ℝ) (A C D : M2) :
    t • (1 : M4) - blk A 0 C D = blk (t • (1 : M2) - A) 0 (-C) (t • (1 : M2) - D) := by
  rw [blk_smul_one, blk_sub]
  simp

/-- ★★ **谱平移后的三角分解**（右上零）：特征行列式 = 两层特征行列式之积，
    对任意 `t`、任意 `A`、`C`、`D`。 -/
theorem det_shift_blk_upper_right (t : ℝ) (A C D : M2) :
    Matrix.det (t • (1 : M4) - blk A 0 C D) =
      Matrix.det (t • (1 : M2) - A) * Matrix.det (t • (1 : M2) - D) := by
  rw [shift_blk_upper_right, det_blk_zero_upper_right]

/-! ## 框架实例：`B = 0` 时四根齐全 -/

/-- 二因子乘积为零 ⟺ `t` 落在两层的四个谱值之一。 -/
theorem spectrum_iff_four (t : ℝ) :
    (Matrix.det (t • (1 : M2) - diag2 (0 : ℝ) 2) *
        Matrix.det (t • (1 : M2) - diag2 (1 : ℝ) (1 + dlmin)) = 0) ↔
      (t = 0 ∨ t = 2 ∨ t = 1 ∨ t = 1 + dlmin) := by
  rw [det_shift_diag2, det_shift_diag2]
  constructor
  · intro hz
    rcases mul_eq_zero.mp hz with hz1 | hz2
    · rcases mul_eq_zero.mp hz1 with h0 | h2
      · exact Or.inl (sub_eq_zero.mp h0)
      · exact Or.inr (Or.inl (sub_eq_zero.mp h2))
    · rcases mul_eq_zero.mp hz2 with h1 | hs
      · exact Or.inr (Or.inr (Or.inl (sub_eq_zero.mp h1)))
      · exact Or.inr (Or.inr (Or.inr (sub_eq_zero.mp hs)))
  · rintro (h0 | h2 | h1 | hs)
    · rw [h0]; ring
    · rw [h2]; ring
    · rw [h1]; ring
    · rw [hs]; ring

/-- ★★ **`B = 0` 的框架载体谱**：`det (t•1₄ − blk A_GR 0 C A_SM) = 0 ⟺ t ∈ {0, 2, 1, 1+h}`，
    对**任意** `C`（含 `C ≠ 0`）。 -/
theorem upper_right_spectrum_iff (C : M2) (t : ℝ) :
    Matrix.det (t • (1 : M4) - blk (diag2 (0 : ℝ) 2) 0 C (diag2 (1 : ℝ) (1 + dlmin))) = 0 ↔
      (t = 0 ∨ t = 2 ∨ t = 1 ∨ t = 1 + dlmin) := by
  rw [det_shift_blk_upper_right t (diag2 (0 : ℝ) 2) C (diag2 (1 : ℝ) (1 + dlmin))]
  exact spectrum_iff_four t

/-- ★ **`B = 0` 时四个层值全是特征根**（对任意 `C`）。 -/
theorem upper_right_four_roots (C : M2) :
    Matrix.det ((0 : ℝ) • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) 0 C (diag2 (1 : ℝ) (1 + dlmin))) = 0 ∧
      Matrix.det ((2 : ℝ) • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) 0 C (diag2 (1 : ℝ) (1 + dlmin))) = 0 ∧
      Matrix.det ((1 : ℝ) • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) 0 C (diag2 (1 : ℝ) (1 + dlmin))) = 0 ∧
      Matrix.det ((1 + dlmin) • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) 0 C (diag2 (1 : ℝ) (1 + dlmin))) = 0 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · exact (upper_right_spectrum_iff C 0).mpr (Or.inl rfl)
  · exact (upper_right_spectrum_iff C 2).mpr (Or.inr (Or.inl rfl))
  · exact (upper_right_spectrum_iff C 1).mpr (Or.inr (Or.inr (Or.inl rfl)))
  · exact (upper_right_spectrum_iff C (1 + dlmin)).mpr (Or.inr (Or.inr (Or.inr rfl)))

/-- 框架实例的下耦合块取单位反对角（`C ≠ 0`）：谱仍然齐全。 -/
theorem nonzero_C_keeps_root_two (c : ℝ) :
    Matrix.det ((2 : ℝ) • (1 : M4) -
      blk (diag2 (0 : ℝ) 2) 0 (!![(0 : ℝ), c; -c, 0]) (diag2 (1 : ℝ) (1 + dlmin))) = 0 :=
  (upper_right_spectrum_iff (!![(0 : ℝ), c; -c, 0]) 2).mpr (Or.inr (Or.inl rfl))

/-! ## 混型零耦合分支 -/

/-- `diag2 0 0 = 0`。 -/
theorem diag2_zero_zero : diag2 (0 : ℝ) (0 : ℝ) = (0 : M2) := by
  ext i j
  fin_cases i <;> fin_cases j
  all_goals simp [diag2]

/-- 混型在 `B = 0` 时的分块形态：耦合块退化为右上零。 -/
theorem mixBlk_zero_decomp (c : ℝ) :
    mixBlk 0 c = blk (diag2 (0 : ℝ) 2) 0 (!![(0 : ℝ), c; -c, 0])
      (diag2 (1 : ℝ) (1 + dlmin)) := by
  simp [mixBlk, diag2_zero_zero]

/-- ★★ **混型零耦合分支的谱恢复**：`det (t•1₄ − mixBlk 0 c) = 0 ⟺ t ∈ {0,2,1,1+h}`。 -/
theorem mixed_b_zero_spectrum_iff (c : ℝ) (t : ℝ) :
    Matrix.det (t • (1 : M4) - mixBlk 0 c) = 0 ↔
      (t = 0 ∨ t = 2 ∨ t = 1 ∨ t = 1 + dlmin) := by
  have h : t • (1 : M4) - mixBlk 0 c =
      t • (1 : M4) - blk (diag2 (0 : ℝ) 2) 0 (!![(0 : ℝ), c; -c, 0])
        (diag2 (1 : ℝ) (1 + dlmin)) := by
    rw [mixBlk_zero_decomp]
  rw [h]
  exact upper_right_spectrum_iff (!![(0 : ℝ), c; -c, 0]) t

/-- 混型零耦合在 `t = 1`、`t = 1+h` 两点同时入谱（§52 的 `mixed_collapse_both_enter` 的谱解释）。 -/
theorem mixed_b_zero_two_entries (c : ℝ) :
    Matrix.det ((1 : ℝ) • (1 : M4) - mixBlk 0 c) = 0 ∧
      Matrix.det ((1 + dlmin) • (1 : M4) - mixBlk 0 c) = 0 := by
  constructor
  · exact (mixed_b_zero_spectrum_iff c 1).mpr (Or.inr (Or.inr (Or.inl rfl)))
  · exact (mixed_b_zero_spectrum_iff c (1 + dlmin)).mpr (Or.inr (Or.inr (Or.inr rfl)))

/-! ## 判决 -/

/-- ★★ **方向性判决**：三角律在右上零一侧同样成立（`det (blk A 0 C D) = det A · det D`，
    无需求逆）；框架实例 `B = 0` 时谱恒为 `{0, 2, 1, 1+h}` 且与 `C` 无关；
    混型零耦合分支同此；而双向耦合（`B = C = 1`）使 `2` 离开谱。
    ⟹ 谱完整性由三角性决定，不由耦合方向数决定。 -/
theorem directionality_verdict :
    (∀ A C D : M2, Matrix.det (blk A 0 C D) = Matrix.det A * Matrix.det D) ∧
    (∀ C : M2, ∀ t : ℝ,
        Matrix.det (t • (1 : M4) - blk (diag2 (0 : ℝ) 2) 0 C
          (diag2 (1 : ℝ) (1 + dlmin))) =
          Matrix.det (t • (1 : M2) - diag2 (0 : ℝ) 2) *
            Matrix.det (t • (1 : M2) - diag2 (1 : ℝ) (1 + dlmin))) ∧
    (∀ C : M2, ∀ t : ℝ,
        (Matrix.det (t • (1 : M4) - blk (diag2 (0 : ℝ) 2) 0 C
          (diag2 (1 : ℝ) (1 + dlmin))) = 0 ↔
          (t = 0 ∨ t = 2 ∨ t = 1 ∨ t = 1 + dlmin))) ∧
    (∀ c : ℝ, ∀ t : ℝ,
        (Matrix.det (t • (1 : M4) - mixBlk 0 c) = 0 ↔
          (t = 0 ∨ t = 2 ∨ t = 1 ∨ t = 1 + dlmin))) ∧
    (Matrix.det ((2 : ℝ) • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) (1 : M2) (1 : M2) (diag2 (1 : ℝ) (1 + dlmin))) ≠ 0) :=
  ⟨det_blk_zero_upper_right,
    fun C t => det_shift_blk_upper_right t (diag2 (0 : ℝ) 2) C (diag2 (1 : ℝ) (1 + dlmin)),
    upper_right_spectrum_iff, mixed_b_zero_spectrum_iff, two_not_in_two_way_spectrum⟩

end MUFPF.BZeroSpectrumAudit
