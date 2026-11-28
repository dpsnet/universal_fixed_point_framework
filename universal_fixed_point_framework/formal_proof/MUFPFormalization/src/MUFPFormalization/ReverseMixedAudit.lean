/-
  ReverseMixedAudit.lean — R-ag：反向混型的归零集与同谱（§56）
  =========================================================

## 问题

§51 的三型判别里，混型只机检了一种朝向：`B = diag2 b b`（标量）、`C = !! [0,c;−c,0]`（转动）。
反朝向（`B` 转动、`C` 标量）在 §51.7-1 只登记为「预期同结论，但预期不等于机检」。
本批把反朝向显式机检，并给出比「同零集」更强的东西：**两种混型同谱**。

## 结果（15 条定理，零 sorry）

1. 反朝向载体 `revBlk b c := blk (diag2 0 2) !! [0,b;−b,0] (diag2 c c) (diag2 1 (1+h))`。
2. **A 侧闭式**（`t ≠ 0`、`t ≠ 2`）：`det (t•1₄ − revBlk b c) = t(t−1)(t−2)(t−(1+h)) + (b·c)²`
   ——与原混型 `mixed_char_closed` 的右式逐字相同。
3. **D 侧闭式**（`t ≠ 1`、`t ≠ 1+h`）：同一右式；两条 Schur 路线互补，`t = 0`、`t = 2`
   由 D 侧覆盖，`t = 1`、`t = 1+h` 由 A 侧读数覆盖。
4. **全 `t` 闭式** `rev_char_all`：四处分段拼接后的无假设版本。
5. 两个退化点读数：`det (1•1₄ − revBlk) = (b·c)²`、`det ((1+h)•1₄ − revBlk) = (b·c)²`。
6. 归零集：两处均为 `det = 0 ⟺ b·c = 0`（与原混型 `{0}` 一致）。
7. **全 `t` 同谱** `rev_equals_mixed_all`：两朝向逐点 `det` 相等，无附加条件。
8. 判决 `reverse_mixed_verdict`（六合取）⟹ §51.7-1 闭合，且由「同零集」加强为「同谱」。

## 机制读法

混型的谱只依赖两块耦合块的**行列式之积** `(det B)(det C) = b²c²`，与「哪一块承担转动」无关。
这不是「标量/转动可以互换角色」的物理主张，只是谱层面的对称：对角 × 反对角的错位结构在
两侧给出相同的 Schur 商；它也**不**提供「哪一侧才是物理耦合」的判据。

## 诚实边界

1. 全部结论固定在本载体 `Fin 2 ⊕ Fin 2` 与本层数据（`A_GR = diag2 0 2`、`A_SM = diag2 1 (1+h)`）。
2. 不主张「任意耦合块」都满足该闭式：稠密随机 2×2 块 50/50 不符（`|Δ| > 1e-8`，§56.5）。
3. `bc` 仍无内生来源（§26–§27 悬案）；本批不新增常数、不新增公设。
4. 载体无关性（`Fin 4` 或别的槽型）未试。
-/


import MUFPFormalization.PureTypeSpectrumAudit
import MUFPFormalization.SmRootAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.ReverseMixedAudit

open MUFPF.IntertwinerExistenceAudit (diag2 dlmin_in_unit_interval)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.CarrierDetAudit (det_diag2)
open MUFPF.TwoWayCarrierAudit (diag2_mul_diag2 diag2_sub_diag2)
open MUFPF.TwoWaySpectrumAudit (instDiagInv shift_blk_gen)
open MUFPF.ScalarReadoutAudit (shift_diag2)
open MUFPF.PureTypeSpectrumAudit (diag2_mul_antidiag diag2_sub_antidiag mixed_char_closed)
open MUFPF.SchurCarrierAudit (det_blk_schur)
open MUFPF.SmRootAudit (det_blk_schur_left shift_gr_at_one shift_sm_at_one
  shift_gr_at_sm_root shift_sm_at_sm_root)

abbrev M2 : Type := Matrix (Fin 2) (Fin 2) ℝ
abbrev M4 : Type := Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ

/-- 反向混型载体：`B` 转动、`C` 标量。 -/
noncomputable abbrev revBlk (b c : ℝ) : M4 :=
  blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (diag2 c c)
    (diag2 (1 : ℝ) (1 + dlmin))

/-! ## 两块取负的形状 -/

/-- `−(!! [0,b;−b,0]) = !! [0,−b;b,0]`。 -/
theorem neg_rot_blk (b : ℝ) : -(!![(0 : ℝ), b; -b, 0] : M2) = !![(0 : ℝ), -b; b, 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.neg_apply] <;> ring

/-- `−(diag2 a b) = diag2 (−a) (−b)`。 -/
theorem neg_diag2 (a b : ℝ) : -(diag2 a b) = diag2 (-a) (-b) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [diag2, Matrix.neg_apply]

theorem diag2_mul_lowerBlk (p q b' : ℝ) :
    diag2 p q * !![(0 : ℝ), -b'; b', 0] = !![(0 : ℝ), p * (-b'); q * b', 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [diag2, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

theorem diag2_sub_lowerBlk (p q x y : ℝ) :
    diag2 p q - !![(0 : ℝ), x; y, 0] = !![p, -x; -y, q] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [diag2, Matrix.sub_apply]

theorem antidiagLower_mul_diag2 (a b p q : ℝ) :
    (!![(0 : ℝ), a; b, 0]) * diag2 p q = !![(0 : ℝ), a * q; b * p, 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [diag2, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

/-! ## 一般 `t`：反朝向的谱闭式 -/

/-- ★★ **反朝向混型的一般闭式**（A 侧 Schur，`t ≠ 0`、`t ≠ 2`）：
    `det (t•1₄ − revBlk b c) = t·(t−1)·(t−2)·(t−(1+h)) + (b·c)²`。 -/
theorem rev_char_generic (t b c : ℝ) (ht0 : t ≠ 0) (ht2 : t ≠ 2) :
    Matrix.det (t • (1 : M4) - revBlk b c) =
      t * (t - 1) * (t - 2) * (t - (1 + dlmin)) + (b * c) ^ 2 := by
  have hgr : t • (1 : M2) - diag2 (0 : ℝ) 2 = diag2 t (t - 2) := by
    rw [shift_diag2 t 0 2, sub_zero]
  have hsm : t • (1 : M2) - diag2 (1 : ℝ) (1 + dlmin) =
      diag2 (t - 1) (t - (1 + dlmin)) := by
    rw [shift_diag2 t 1 (1 + dlmin)]
  have ht2' : t - 2 ≠ 0 := sub_ne_zero.mpr ht2
  rw [shift_blk_gen, hgr, hsm, neg_rot_blk, neg_diag2]
  letI := instDiagInv t (t - 2) ht0 ht2'
  rw [det_blk_schur_left]
  rw [show ⅟(diag2 t (t - 2)) = diag2 (t⁻¹) ((t - 2)⁻¹) from rfl]
  rw [diag2_mul_diag2, diag2_mul_lowerBlk, diag2_sub_lowerBlk]
  rw [det_diag2, Matrix.det_fin_two_of]
  field_simp
  ring

/-- ★ **与原混型同谱**（`t ∉ {0,2}` 用本批闭式，`t ∉ {1,1+h}` 用 `mixed_char_closed`）。 -/
theorem rev_equals_mixed (t b c : ℝ) (ht0 : t ≠ 0) (ht2 : t ≠ 2)
    (ht1 : t ≠ 1) (hth : t ≠ 1 + dlmin) :
    Matrix.det (t • (1 : M4) - revBlk b c) =
      Matrix.det (t • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + dlmin))) := by
  rw [rev_char_generic t b c ht0 ht2, mixed_char_closed t b c ht1 hth]

/-! ## 两个退化点：`t = 1` -/

/-- ★★ **反朝向混型在 `t = 1` 的读数**：`det = (b·c)²`。 -/
theorem rev_reading_at_one (b c : ℝ) :
    Matrix.det ((1 : ℝ) • (1 : M4) - revBlk b c) = (b * c) ^ 2 := by
  have h1 : (1 : ℝ) ≠ 0 := one_ne_zero
  have h2 : (-1 : ℝ) ≠ 0 := by norm_num
  rw [shift_blk_gen, shift_gr_at_one, shift_sm_at_one, neg_rot_blk, neg_diag2]
  letI := instDiagInv (1 : ℝ) (-1) h1 h2
  rw [det_blk_schur_left]
  rw [show ⅟(diag2 (1 : ℝ) (-1)) = diag2 ((1 : ℝ)⁻¹) ((-1 : ℝ)⁻¹) from rfl]
  rw [diag2_mul_diag2, diag2_mul_lowerBlk, diag2_sub_lowerBlk]
  rw [det_diag2, Matrix.det_fin_two_of]
  ring

/-- ★ **反朝向混型在 `t = 1` 的归零集**：`det = 0 ⟺ b·c = 0`。 -/
theorem rev_zero_at_one_iff (b c : ℝ) :
    Matrix.det ((1 : ℝ) • (1 : M4) - revBlk b c) = 0 ↔ b * c = 0 := by
  rw [rev_reading_at_one b c]
  constructor
  · intro h
    rw [pow_two] at h
    exact mul_self_eq_zero.mp h
  · intro h
    rw [h]
    ring

/-! ## 两个退化点：`t = 1 + Δλ_min` -/

/-- ★★ **反朝向混型在 `t = 1+h` 的读数**：`det = (b·c)²`。 -/
theorem rev_reading_at_sm_root (b c : ℝ) :
    Matrix.det ((1 + dlmin) • (1 : M4) - revBlk b c) = (b * c) ^ 2 := by
  have h1 : (1 + dlmin) ≠ 0 := by linarith [dlmin_pos]
  have h2 : dlmin - 1 ≠ 0 := by
    have hlt : dlmin < 1 := dlmin_in_unit_interval.2
    linarith
  rw [shift_blk_gen, shift_gr_at_sm_root, shift_sm_at_sm_root, neg_rot_blk, neg_diag2]
  letI := instDiagInv (1 + dlmin) (dlmin - 1) h1 h2
  rw [det_blk_schur_left]
  rw [show ⅟(diag2 (1 + dlmin) (dlmin - 1)) =
      diag2 ((1 + dlmin)⁻¹) ((dlmin - 1)⁻¹) from rfl]
  rw [diag2_mul_diag2, diag2_mul_lowerBlk, diag2_sub_lowerBlk]
  rw [det_diag2, Matrix.det_fin_two_of]
  field_simp
  ring

/-- ★ **反朝向混型在 `t = 1+h` 的归零集**：`det = 0 ⟺ b·c = 0`。 -/
theorem rev_zero_at_sm_root_iff (b c : ℝ) :
    Matrix.det ((1 + dlmin) • (1 : M4) - revBlk b c) = 0 ↔ b * c = 0 := by
  rw [rev_reading_at_sm_root b c]
  constructor
  · intro h
    rw [pow_two] at h
    exact mul_self_eq_zero.mp h
  · intro h
    rw [h]
    ring

/-! ## 判决 -/

/-! ## 第二条路线：`D` 侧 Schur（覆盖 `t = 0`、`t = 2`） -/

/-- ★★ **反朝向混型的闭式（`D` 侧 Schur）**（`t ≠ 1`、`t ≠ 1+h`）：
    `det (t•1₄ − revBlk b c) = t·(t−1)·(t−2)·(t−(1+h)) + (b·c)²`。
    与 A 侧版本覆盖互补：本版覆盖 A 侧漏掉的 `t = 0`、`t = 2`，A 侧覆盖本版漏掉的
    `t = 1`、`t = 1+h`。 -/
theorem rev_char_generic_dside (t b c : ℝ) (h1 : t ≠ 1) (h2 : t ≠ 1 + dlmin) :
    Matrix.det (t • (1 : M4) - revBlk b c) =
      t * (t - 1) * (t - 2) * (t - (1 + dlmin)) + (b * c) ^ 2 := by
  have hd1 : t - 1 ≠ 0 := sub_ne_zero.mpr h1
  have hd2 : t - (1 + dlmin) ≠ 0 := sub_ne_zero.mpr h2
  have hgr : t • (1 : M2) - diag2 (0 : ℝ) 2 = diag2 t (t - 2) := by
    rw [shift_diag2 t 0 2, sub_zero]
  have hsm : t • (1 : M2) - diag2 (1 : ℝ) (1 + dlmin) =
      diag2 (t - 1) (t - (1 + dlmin)) := by
    rw [shift_diag2 t 1 (1 + dlmin)]
  rw [shift_blk_gen, hgr, hsm, neg_rot_blk, neg_diag2]
  letI := instDiagInv (t - 1) (t - (1 + dlmin)) hd1 hd2
  rw [det_blk_schur]
  rw [show ⅟(diag2 (t - 1) (t - (1 + dlmin))) =
      diag2 ((t - 1)⁻¹) ((t - (1 + dlmin))⁻¹) from rfl]
  rw [antidiagLower_mul_diag2, antidiagLower_mul_diag2, diag2_sub_lowerBlk]
  rw [det_diag2, Matrix.det_fin_two_of]
  field_simp
  ring

/-- ★★ **反朝向混型的闭式对一切 `t` 成立**（四处分段拼接：`t = 1`、`t = 1+h` 用读数，
    `t = 0`、`t = 2` 用 `D` 侧 Schur，其余用 A 侧 Schur）。 -/
theorem rev_char_all (t b c : ℝ) :
    Matrix.det (t • (1 : M4) - revBlk b c) =
      t * (t - 1) * (t - 2) * (t - (1 + dlmin)) + (b * c) ^ 2 := by
  by_cases h1 : t = 1
  · subst h1
    rw [rev_reading_at_one b c]
    ring
  · by_cases h2 : t = 1 + dlmin
    · subst h2
      rw [rev_reading_at_sm_root b c]
      ring
    · by_cases h0 : t = 0
      · subst h0
        exact rev_char_generic_dside 0 b c h1 h2
      · by_cases h2' : t = 2
        · subst h2'
          exact rev_char_generic_dside 2 b c h1 h2
        · exact rev_char_generic t b c h0 h2'

/-- ★★ **反朝向与原朝向在一切 `t` 上同谱**（逐点 `det` 相等，无附加条件）。 -/
theorem rev_equals_mixed_all (t b c : ℝ) :
    Matrix.det (t • (1 : M4) - revBlk b c) =
      Matrix.det (t • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0])
          (diag2 (1 : ℝ) (1 + dlmin))) := by
  by_cases h1 : t = 1
  · subst h1
    rw [rev_reading_at_one, MUFPF.SmRootAudit.mixed_reading_at_one]
  · by_cases h2 : t = 1 + dlmin
    · subst h2
      rw [rev_reading_at_sm_root, MUFPF.SmRootAudit.mixed_reading_at_sm_root]
    · rw [rev_char_all, mixed_char_closed t b c h1 h2]

/-- ★★ **反向混型判决**：两处读数 `= (b·c)²`、两处归零集 `⟺ bc = 0`、
    **全 `t` 闭式**与**全 `t` 与原混型同谱**。
    ⟹ §51.7-1 闭合（且加强为「同谱」，不只「同零集」）。 -/
theorem reverse_mixed_verdict :
    (∀ b c : ℝ, Matrix.det ((1 : ℝ) • (1 : M4) - revBlk b c) = (b * c) ^ 2) ∧
    (∀ b c : ℝ, Matrix.det ((1 + dlmin) • (1 : M4) - revBlk b c) = (b * c) ^ 2) ∧
    (∀ b c : ℝ, Matrix.det ((1 : ℝ) • (1 : M4) - revBlk b c) = 0 ↔ b * c = 0) ∧
    (∀ b c : ℝ, Matrix.det ((1 + dlmin) • (1 : M4) - revBlk b c) = 0 ↔ b * c = 0) ∧
    (∀ t b c : ℝ, Matrix.det (t • (1 : M4) - revBlk b c) =
      t * (t - 1) * (t - 2) * (t - (1 + dlmin)) + (b * c) ^ 2) ∧
    (∀ t b c : ℝ, Matrix.det (t • (1 : M4) - revBlk b c) =
      Matrix.det (t • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) (diag2 b b) (!![(0 : ℝ), c; -c, 0]) (diag2 (1 : ℝ) (1 + dlmin)))) := by
  refine ⟨rev_reading_at_one, rev_reading_at_sm_root, rev_zero_at_one_iff,
    rev_zero_at_sm_root_iff, rev_char_all, rev_equals_mixed_all⟩

end MUFPF.ReverseMixedAudit
