/-
  §64 1+1 分块的 det 闭式：两侧同时奇异不强迫整块奇异（第 115 批）

## 问题

§62.5 记下一个数值见证：`t = 1`、`A = D = I₁`、`B = 2`、`C = 1` 时，两侧层块 `t•1 − A`、`t•1 − D`
同时奇异，而整块 `det = −2 ≠ 0`。这在数值上推翻了 §59.7-1 的「两侧同时奇异 ⟹ 公共谱点强迫整块奇异」
的说法，但一直没进 Lean——卡点是库内没有 `1+1` 分块 `2×2` 的通用 det 引理
（`det_fromBlocks_*` 家族每条都要求某对角块可逆）。

本批自建这条引理：把 `Fin 1 ⊕ Fin 1` 的块矩阵搬到 `Fin 2`（`finSumFinEquiv`），用 `det_fin_two` 读数，
从而得到 `1+1` 情形的 det 闭式，并把 §62.5 的见证机检化。

## 结果（10 条定理，零 sorry）

1. `finSum_symm_zero` / 2. `finSum_symm_one`：索引换算，供 `simp` 把 `finSumFinEquiv.symm 0/1` 化到 `inl 0 / inr 0`。
3. `blk11_submatrix`：`[[a,b],[c,d]]` 在 `Fin 2` 坐标下就是 `!![a, b; c, d]`。
4. `det_blk11`：`det [[a,b],[c,d]] = a*d − b*c`（**库内第一条 1+1 分块 det 闭式**）。
5. `shift_fin_one`：`t•1 − !![a] = !![t − a]`。
6. `det_shift_fin_one`：`det (t•1 − !![a]) = t − a`。
7. `det_shift_blk11`：`det (t•1 − [[a,b],[c,d]]) = (t−a)(t−d) − b*c`。
8. `both_layer_singular_whole_det`：两侧层块同时奇异 ⟹ 整块 `det = −(b*c)`。
9. `witness_s62_case`：§62.5 的数值见证机检化，`det = −2`。
10. `both_singular_common_point_verdict`：`b*c ≠ 0` 时，公共谱点 `t = a = d` 上两侧层块都奇异而整块可逆。

## 判决

1. `1+1` 分块把 §59 的 Schur 公式完全展开：`det_shift_blk11` 与 Schur 形式在 `1+1` 上重合，
   但**不需要任何可逆性假设**（这正是 §59.7-1 缺的那一段）。
2. 两侧同时奇异只给出 `(t−a)(t−d) = 0` 两条约束，整块 `det` 仍剩 `−(b*c)` 这一项 ⟹
   「两侧奇异 ⟹ 整块奇异」**当且仅当** `b*c = 0`；这不是一般规律，只是耦合为零时的退化。
3. 于是 §59.7-1 的措辞必须收窄为「**单侧**为零 ⟹ 层积 det」；§62 已在此范围内收口，
   本批给出其补集（两侧同时奇异）的完整读数。

## 诚实边界

1. 只做 `1+1` 分块（`Fin 1 ⊕ Fin 1`），不做一般 `m+n`；一般情形仍无 det 引理。
2. 「`t•1 − A` 奇异 ⟺ `t = a`」在此只对 `1×1` 成立，故第 2 条判决限于 `1+1`。
3. 在 `ℝ` 上陈述。
4. 不主张层归属可读（那正是否面结论）。
-/

import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unnecessarySeqFocus false

namespace MUFPF.OneOneBlockDetAudit

open Matrix

/-- `Fin 1 ⊕ Fin 1` 的 1+1 分块：`[[a, b], [c, d]]`（`inl` 为 A 侧，`inr` 为 D 侧）。 -/
abbrev blk11 (a b c d : ℝ) : Matrix (Fin 1 ⊕ Fin 1) (Fin 1 ⊕ Fin 1) ℝ :=
  Matrix.fromBlocks !![a] !![b] !![c] !![d]

/-- 索引换算：`finSumFinEquiv.symm 0 = inl 0`。 -/
theorem finSum_symm_zero :
    (finSumFinEquiv (m := 1) (n := 1)).symm (0 : Fin 2) = Sum.inl 0 := by
  have h : (0 : Fin 2) = Fin.castAdd 1 (0 : Fin 1) := Fin.ext rfl
  rw [h, finSumFinEquiv_symm_apply_castAdd]

/-- 索引换算：`finSumFinEquiv.symm 1 = inr 0`。 -/
theorem finSum_symm_one :
    (finSumFinEquiv (m := 1) (n := 1)).symm (1 : Fin 2) = Sum.inr 0 := by
  have h : (1 : Fin 2) = Fin.natAdd 1 (0 : Fin 1) := Fin.ext rfl
  rw [h, finSumFinEquiv_symm_apply_natAdd]

/-- `[[a, b], [c, d]]` 搬到 `Fin 2` 坐标后就是 `!![a, b; c, d]`。 -/
theorem blk11_submatrix (a b c d : ℝ) :
    (blk11 a b c d).submatrix (finSumFinEquiv (m := 1) (n := 1)).symm
        (finSumFinEquiv (m := 1) (n := 1)).symm = !![a, b; c, d] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [blk11, finSum_symm_zero, finSum_symm_one]

/-- ★ **1+1 分块 det 闭式**：`det [[a, b], [c, d]] = a*d − b*c`（无任何可逆性假设）。 -/
theorem det_blk11 (a b c d : ℝ) : Matrix.det (blk11 a b c d) = a * d - b * c := by
  rw [← Matrix.det_submatrix_equiv_self (finSumFinEquiv (m := 1) (n := 1)).symm (blk11 a b c d)]
  rw [Matrix.det_fin_two]
  simp [blk11, finSum_symm_zero, finSum_symm_one]

/-- `1×1` 层块的平移：`t•1 − !![a] = !![t − a]`。 -/
theorem shift_fin_one (t a : ℝ) : t • (1 : Matrix (Fin 1) (Fin 1) ℝ) - !![a] = !![t - a] := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [Matrix.sub_apply, Matrix.smul_apply]

/-- `1×1` 层块平移的 det：`det (t•1 − !![a]) = t − a`（故该层块奇异 ⟺ `t = a`）。 -/
theorem det_shift_fin_one (t a : ℝ) :
    Matrix.det (t • (1 : Matrix (Fin 1) (Fin 1) ℝ) - !![a]) = t - a := by
  rw [shift_fin_one, Matrix.det_fin_one_of]

/-- ★★ **1+1 分块平移的 det 闭式**：`det (t•1 − [[a,b],[c,d]]) = (t−a)(t−d) − b*c`。 -/
theorem det_shift_blk11 (t a b c d : ℝ) :
    Matrix.det (t • (1 : Matrix (Fin 1 ⊕ Fin 1) (Fin 1 ⊕ Fin 1) ℝ) - blk11 a b c d) =
      (t - a) * (t - d) - b * c := by
  rw [← Matrix.det_submatrix_equiv_self (finSumFinEquiv (m := 1) (n := 1)).symm
    (t • (1 : Matrix (Fin 1 ⊕ Fin 1) (Fin 1 ⊕ Fin 1) ℝ) - blk11 a b c d)]
  rw [Matrix.det_fin_two]
  simp [blk11, finSum_symm_zero, finSum_symm_one, Matrix.sub_apply, Matrix.smul_apply]

/-- ★★★ **两侧同时奇异的整块读数**：两侧层块同时奇异 ⟹ 整块 `det = −(b*c)`。
    故「两侧奇异 ⟹ 整块奇异」当且仅当 `b*c = 0`。 -/
theorem both_layer_singular_whole_det (t a b c d : ℝ)
    (h1 : Matrix.det (t • (1 : Matrix (Fin 1) (Fin 1) ℝ) - !![a]) = 0)
    (h2 : Matrix.det (t • (1 : Matrix (Fin 1) (Fin 1) ℝ) - !![d]) = 0) :
    Matrix.det (t • (1 : Matrix (Fin 1 ⊕ Fin 1) (Fin 1 ⊕ Fin 1) ℝ) - blk11 a b c d) =
      -(b * c) := by
  rw [det_shift_fin_one] at h1 h2
  rw [det_shift_blk11]
  rw [h1, h2]
  ring

/-- ★★ **§62.5 见证机检化**：`t = 1`、`A = D = I₁`、`B = 2`、`C = 1` 时整块 `det = −2 ≠ 0`。 -/
theorem witness_s62_case :
    Matrix.det ((1 : ℝ) • (1 : Matrix (Fin 1 ⊕ Fin 1) (Fin 1 ⊕ Fin 1) ℝ) - blk11 1 2 1 1) = -2 := by
  rw [det_shift_blk11]
  norm_num

/-- ★★★ **公共谱点判决**：`b*c ≠ 0` 时，`t = a = d` 上两侧层块都奇异，而整块可逆。 -/
theorem both_singular_common_point_verdict (a b c : ℝ) (hbc : b * c ≠ 0) :
    Matrix.det (a • (1 : Matrix (Fin 1) (Fin 1) ℝ) - !![a]) = 0 ∧
      Matrix.det (a • (1 : Matrix (Fin 1 ⊕ Fin 1) (Fin 1 ⊕ Fin 1) ℝ) - blk11 a b c a) ≠ 0 := by
  refine ⟨?_, ?_⟩
  · rw [det_shift_fin_one]
    ring
  · rw [det_shift_blk11]
    have h : (a - a) * (a - a) - b * c = -(b * c) := by ring
    rw [h]
    exact neg_ne_zero.mpr hbc

end MUFPF.OneOneBlockDetAudit
