/-
  §101 非零类轨道商：`Quot nzSetoid ≃ {t : ℝ // 0 < t}`（第 152 批）

## 问题

§100 只把**零类**（`bc = 0`）的轨道做成了商；§100.7-1 留的正是另一半：
非零类 `bc ≠ 0` 的轨道从未成为对象。§90 的 `mixedMove_complete` 已给出
非零类上的判据（`mixedMove ↔ (bc)² 相等`），但那是**关系**层面的等价，
不是商。

## 做法

把非零类点收成子类型 `nzSet := {p : ℝ × ℝ // p.1 * p.2 ≠ 0}`，用 `mixedMove`
建 `Setoid`，再取 `Quot`。关键读数选 `√((bc)²)`（即 `|bc|`）：

- `absProd : nzSet → {t : ℝ // 0 < t}`，`√((bc)²) > 0` 由 `bc ≠ 0` 给出；
- `absProd_respects`：同轨两点 `(bc)²` 相等（`mixedMove_sound`）⟹ 读数相等；
- `nzEquiv : Quot nzSetoid ≃ {t : ℝ // 0 < t}`：正向 `Quot.lift absProd`，
  反向 `t ↦ Quot.mk (t, 1)`；两侧用 `Quot.lift_mk` 与 `mixedMove_complete`
  收口（`(√((bc)²) * 1)² = (bc)²` 由 `Real.sq_sqrt` 给出）。

## 结果

读数是**连续参数**：非零类的轨道恰由 `|bc|` 参数化，商与正实数等基数。
`nz_orbits_distinct`：不同的 `t` give 不同的类（`invFun` 单射）。
`zero_not_in_nonzero`：`mixedMove_preserves_zero` 保证零类与非零类永不合并，
两个商是**不交**的两块。

## 判决

1. **§100.7-1 与 §90.7-1 彻底闭合**：零类 3 个轨道（§100）、非零类连续多条
   轨道（本批），全空间的轨道账两侧都有了商对象。
2. **轨道计数不是有限数**：非零类一侧的基数是连续统，任何「轨道个数 = n」
   的写法只在零类成立（§98 的 `3 + #P` 就是零类账）。
3. **不改上层判决**：`B = 15` 门数仍四道；本批只补商对象。

## 诚实边界

1. 未做**全空间**商（`zeroSet` 与 `nzSet` 的并）；两个商目前是分开的对象，
   「整块 ≃ ZeroKind ⊕ ℝ_{>0}」尚未机检。
2. 读数 `√((bc)²)` 与 `|bc|` 的等价用 `Real.sqrt_sq_eq_abs` 只是记录，未在
   主链上使用。
3. 复载体 `b,c : ℂ` 未碰（与 §99 同一处开口）。
-/

import MUFPFormalization.MixedZeroOrbitAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.NonzeroOrbitQuotient

open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_symm mixedMove_trans
  mixedMove_sound mixedMove_complete mixedMove_preserves_zero)

/-- 非零类点：`bc ≠ 0` 的载体点。 -/
abbrev nzSet : Type := {p : ℝ × ℝ // p.1 * p.2 ≠ 0}

/-- 非零类上的移动关系。 -/
def nmove (p q : nzSet) : Prop := mixedMove p.1.1 p.1.2 q.1.1 q.1.2

/-- 非零类上的轨道 `Setoid`。 -/
def nzSetoid : Setoid nzSet where
  r := nmove
  iseqv :=
    ⟨fun p => mixedMove_refl p.1.1 p.1.2,
      fun h => mixedMove_symm _ _ _ _ h,
      fun h1 h2 => mixedMove_trans _ _ _ _ _ _ h1 h2⟩

/-- 读数 `√((bc)²)`，落在正实数里。 -/
noncomputable def absProd (p : nzSet) : {t : ℝ // 0 < t} :=
  ⟨Real.sqrt ((p.1.1 * p.1.2) ^ 2),
    Real.sqrt_pos_of_pos (by rw [pow_two]; exact mul_self_pos.mpr p.2)⟩

/-- ★★ 同轨 ⟹ 同读数（`(bc)²` 相等）。 -/
theorem absProd_respects (p q : nzSet) (h : nmove p q) : absProd p = absProd q := by
  have hsq := mixedMove_sound p.1.1 p.1.2 q.1.1 q.1.2 h
  apply Subtype.ext
  show Real.sqrt ((p.1.1 * p.1.2) ^ 2) = Real.sqrt ((q.1.1 * q.1.2) ^ 2)
  rw [hsq]

/-- 商上的读数函数。 -/
noncomputable def nzQuotFun : Quot nzSetoid → {t : ℝ // 0 < t} :=
  Quot.lift absProd (fun p q h => absProd_respects p q h)

/-- 计算引理：`nzQuotFun (Quot.mk p) = absProd p`。 -/
theorem nzQuotFun_mk (p : nzSet) :
    nzQuotFun (Quot.mk nzSetoid p) = absProd p :=
  Quot.lift_mk absProd (fun p q h => absProd_respects p q h) p

/-- 每个正实数 `t` 都有代表 `(t, 1)`。 -/
def nzWitness (t : {t : ℝ // 0 < t}) : nzSet :=
  ⟨((t.1, 1) : ℝ × ℝ), by
    have ht : t.1 ≠ 0 := ne_of_gt t.2
    simpa using ht⟩

/-- 代表读到原值：`√((t*1)²) = t`。 -/
theorem absProd_witness (t : {t : ℝ // 0 < t}) : absProd (nzWitness t) = t := by
  apply Subtype.ext
  show Real.sqrt ((t.1 * 1) ^ 2) = t.1
  rw [mul_one]
  exact Real.sqrt_sq (le_of_lt t.2)

/-- ★★★ 每个非零点与其读数代表同轨。 -/
theorem witness_move (p : nzSet) : nmove (nzWitness (absProd p)) p := by
  have hpos : 0 < Real.sqrt ((p.1.1 * p.1.2) ^ 2) :=
    Real.sqrt_pos_of_pos (by rw [pow_two]; exact mul_self_pos.mpr p.2)
  have hsq : (Real.sqrt ((p.1.1 * p.1.2) ^ 2) * 1) ^ 2 = (p.1.1 * p.1.2) ^ 2 := by
    rw [mul_one]
    exact Real.sq_sqrt (sq_nonneg _)
  exact (mixedMove_complete (Real.sqrt ((p.1.1 * p.1.2) ^ 2)) 1 p.1.1 p.1.2
    (by simpa using ne_of_gt hpos)).2 hsq

/-- ★★★ 非零类轨道商与正实数的显式等价。 -/
noncomputable def nzEquiv : Quot nzSetoid ≃ {t : ℝ // 0 < t} where
  toFun := nzQuotFun
  invFun t := Quot.mk nzSetoid (nzWitness t)
  left_inv q := by
    induction q using Quot.ind with
    | mk p =>
      exact (congrArg (fun t => Quot.mk nzSetoid (nzWitness t)) (nzQuotFun_mk p)).trans
        (Quot.sound (witness_move p))
  right_inv t := by
    exact (nzQuotFun_mk (nzWitness t)).trans (absProd_witness t)

/-- ★★★ 读数不同 ⟹ 轨道不同（`invFun` 单射）。 -/
theorem nz_orbits_distinct (s t : {t : ℝ // 0 < t})
    (h : Quot.mk nzSetoid (nzWitness s) = Quot.mk nzSetoid (nzWitness t)) : s = t := by
  have h2 := congrArg nzQuotFun h
  rw [nzQuotFun_mk, nzQuotFun_mk] at h2
  rw [absProd_witness, absProd_witness] at h2
  exact h2

/-- ★★ 零类与非零类永不合并（`mixedMove` 保零）。 -/
theorem zero_not_in_nonzero (b c b' c' : ℝ) (h : mixedMove b c b' c') (hbc : b * c = 0) :
    b' * c' = 0 :=
  mixedMove_preserves_zero b c b' c' h hbc

/-- ★★★ 非零类轨道商判决：商 ≃ 正实数、读数参数化单射、零类隔离。 -/
theorem nonzero_orbit_quotient_verdict :
    Nonempty (Quot nzSetoid ≃ {t : ℝ // 0 < t}) ∧
      (∀ p : nzSet, nzQuotFun (Quot.mk nzSetoid p) = absProd p) ∧
      (∀ s t : {t : ℝ // 0 < t},
        Quot.mk nzSetoid (nzWitness s) = Quot.mk nzSetoid (nzWitness t) → s = t) ∧
      (∀ b c b' c' : ℝ, mixedMove b c b' c' → b * c = 0 → b' * c' = 0) :=
  ⟨⟨nzEquiv⟩,
    fun p => nzQuotFun_mk p,
    fun s t h => nz_orbits_distinct s t h,
    fun b c b' c' h hbc => zero_not_in_nonzero b c b' c' h hbc⟩

end MUFPF.NonzeroOrbitQuotient
