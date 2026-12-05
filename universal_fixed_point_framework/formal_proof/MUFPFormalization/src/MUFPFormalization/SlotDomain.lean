/-
§222  系数槽对应的可用域：一般 `k` 的充要判据

§220／§221 反复撞到同一句话：「`2 ≤ N`」。§220 把它读成 Newton k=2 的前提，§221 把它加细为
「紧在系数槽 `charpoly.coeff (N − 2)`」。本模块把这句话对**一般 k** 说完：
        `charpoly.coeff (N − k) = (−1)^k · e_k  ⟺  (k ≤ N  ∨  det M = 0)`。

证明路线（不引入除法，对任意 `CommRing R` 有效）：
 一、`esymmSum M k s`：把 §221 的 `e2sum` 从 `k = 2` 抬到一般 `k`——`s` 的全部 k 元子集上的
     主子式之和。
 二、`k > N` 时 `e_k = 0`：k 元子集为空（`Finset.powersetCard_eq_empty`），和为空。
 三、Mathlib 的 `charpoly_coeff_eq_sum_minors` 只在 `k ≤ N` 时可用；`k > N` 时 `N − k` 在 `ℕ`
     上下溢为 `0`，槽塌到 `coeff 0`。
 四、`coeff 0 = (−1)^N · det`：把 `det_eq_sign_charpoly_coeff` 反解（`(−1)^N` 自逆）。
 五、`coeff 0 = 0 ⟺ det = 0`：按 `N` 奇偶分拆，`(−1)^N` 归约为 `1` 或 `−1`，两者皆可消。
 六、主定理 `slot_identity_iff`：`k ≤ N` 时用 Mathlib 引理；`k > N` 时两侧皆退化为
     「`coeff 0 = 0`」，再交给五。

交付（一件定义 ＋ 二十一件机检）：
 1. `esymmSum`（一般 k 的主子式和）；
 2. `esymmSum_eq_zero_of_card_lt`、3. `esymmSum_univ_eq_zero_of_lt`；
 4. `esymmSum_univ_eq_sum_minors`（与 Mathlib 口径的 `rfl` 桥）、5. `slot_of_le`；
 6. `neg_one_pow_sq`、7. `coeff_zero_eq_sign_det`、8. `coeff_zero_eq_zero_iff`、9. `slot_of_lt`；
 10. `slot_identity_iff`（**主定理**）、11. `slot_identity_fails`；
 12. `newton_three_fin_two_form`（`N = 2` 上 k=3 的定论形态，`e₃ = 0` 强制）、
 13. `esymmSum_three_fin_two`；
 14. `two_mul_not_cancelable_zmod_four`（`ℤ/4` 上 `2` 不可消去——为何 §221 只给倍式）；
 15. `slot_fails_fin_zero`、16. `slot_fails_fin_one`、17. `slot_holds_fin_two`；
 18. `esymmSum_zero`、19. `esymmSum_top`（两端槽：`e₀ = 1`、`e_N = det`）；
 20. `oversized_slots_collapse`、21. `oversized_identity_iff_same`（超尺寸盲性）；
 22. `two_esymmSum_eq`（**与 §221 的独立交叉验证**：不经支撑集归纳，改由系数桥重得同一恒等式）。

边界（本批自陈）：
 ① `slot_identity_iff` 是 `↔`，不声称「`k > N` 时两侧恒不等」——只在 `det ≠ 0` 时不等
    （`slot_identity_fails`）。
 ② 未给一般 k 的 Newton 递推 `k e_k = ∑_{i=1}^k (−1)^{i−1} e_{k−i} p_i`；`k = 3` 只做到
    `N = 2`（`e₃ = 0` 强制的那一档）。一般 `k = 3` 需先补「无序子集求和工具包」
    （`∑_{二元子集}` 与有序对偶和之间的双射），本批未做。
 ③ `newton_three_fin_two_form` 以 `trace`／`det` 表述，未走 `esymmSum`；两者的一致性
    经 `esymmSum_top` ＋ ②的缺口间接成立，未单独机检。
 ④ 只用到 `CommRing`；`Nontrivial R` 仅在三条见证（15–17）中出现，因为 `det = 1 ≠ 0` 需要。
-/
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic
import MUFPFormalization.NewtonTwo

namespace MUFPF.SlotDomain

open Matrix Polynomial

set_option linter.style.haveILetI false

variable {n : Type*} [Fintype n] [DecidableEq n]
variable {R : Type*} [CommRing R]

/-! ### 一、一般 k 的主子式和 -/

/-- `s` 的全部 k 元子集上的主子式之和。`k = 2` 时即 §221 的 `e2sum`；
保留整数形式（不除 `k!`），以便在任意 `CommRing` 上陈述。 -/
def esymmSum (M : Matrix n n R) (k : ℕ) (s : Finset n) : R :=
  ∑ t ∈ s.powersetCard k, (M.submatrix (fun i : ↥t => (i : n)) (fun i : ↥t => (i : n))).det

/-! ### 二、超尺寸子集为空 -/

omit [Fintype n] in
theorem esymmSum_eq_zero_of_card_lt (M : Matrix n n R) {k : ℕ} {s : Finset n} (h : s.card < k) :
    esymmSum M k s = 0 := by
  rw [esymmSum, Finset.powersetCard_eq_empty.mpr h, Finset.sum_empty]

theorem esymmSum_univ_eq_zero_of_lt (M : Matrix n n R) {k : ℕ} (h : Fintype.card n < k) :
    esymmSum M k Finset.univ = 0 := by
  refine esymmSum_eq_zero_of_card_lt M ?_
  rwa [Finset.card_univ]

/-! ### 三、`k ≤ N` 时的槽（Mathlib 口径的桥） -/

theorem esymmSum_univ_eq_sum_minors (M : Matrix n n R) (k : ℕ) :
    esymmSum M k Finset.univ
      = ∑ t ∈ Finset.univ.powersetCard k,
          (M.submatrix (Subtype.val : t → n) (Subtype.val : t → n)).det :=
  rfl

theorem slot_of_le (M : Matrix n n R) {k : ℕ} (hk : k ≤ Fintype.card n) :
    M.charpoly.coeff (Fintype.card n - k) = (-1 : R) ^ k * esymmSum M k Finset.univ := by
  rw [esymmSum_univ_eq_sum_minors, ← Matrix.charpoly_coeff_eq_sum_minors M k hk]

/-! ### 四、零次系数与行列式 -/

theorem neg_one_pow_sq (N : ℕ) : (-1 : R) ^ N * (-1 : R) ^ N = 1 := by
  rcases Nat.even_or_odd N with h | h
  · rw [h.neg_one_pow]; ring
  · rw [h.neg_one_pow]; ring

theorem coeff_zero_eq_sign_det (M : Matrix n n R) :
    M.charpoly.coeff 0 = (-1 : R) ^ Fintype.card n * M.det := by
  have h2 := neg_one_pow_sq (R := R) (Fintype.card n)
  have h1 := M.det_eq_sign_charpoly_coeff
  calc M.charpoly.coeff 0
      = ((-1 : R) ^ Fintype.card n * (-1 : R) ^ Fintype.card n) * M.charpoly.coeff 0 := by
        rw [h2, one_mul]
    _ = (-1 : R) ^ Fintype.card n * ((-1 : R) ^ Fintype.card n * M.charpoly.coeff 0) := by ring
    _ = (-1 : R) ^ Fintype.card n * M.det := by rw [← h1]

theorem coeff_zero_eq_zero_iff (M : Matrix n n R) :
    M.charpoly.coeff 0 = 0 ↔ M.det = 0 := by
  rw [coeff_zero_eq_sign_det M]
  rcases Nat.even_or_odd (Fintype.card n) with h | h
  · rw [h.neg_one_pow, one_mul]
  · rw [h.neg_one_pow, neg_mul, neg_eq_zero, one_mul]

/-! ### 五、超尺寸槽的塌缩 -/

theorem slot_of_lt (M : Matrix n n R) {k : ℕ} (h : Fintype.card n < k) :
    (M.charpoly.coeff (Fintype.card n - k) = 0) ↔ M.det = 0 := by
  rw [Nat.sub_eq_zero_of_le (le_of_lt h), coeff_zero_eq_zero_iff]

/-! ### 六、主定理：槽对应的可用域 -/

theorem slot_identity_iff (M : Matrix n n R) (k : ℕ) :
    (M.charpoly.coeff (Fintype.card n - k) = (-1 : R) ^ k * esymmSum M k Finset.univ)
      ↔ (k ≤ Fintype.card n ∨ M.det = 0) := by
  by_cases hk : k ≤ Fintype.card n
  · rw [slot_of_le M hk]
    exact iff_of_true rfl (Or.inl hk)
  · have hk' : Fintype.card n < k := Nat.lt_of_not_le hk
    have hz : esymmSum M k Finset.univ = 0 := esymmSum_univ_eq_zero_of_lt M hk'
    rw [hz, mul_zero, slot_of_lt M hk']
    exact ⟨fun h => Or.inr h, fun h => h.resolve_left hk⟩

theorem slot_identity_fails (M : Matrix n n R) {k : ℕ} (h : Fintype.card n < k) (hd : M.det ≠ 0) :
    M.charpoly.coeff (Fintype.card n - k) ≠ (-1 : R) ^ k * esymmSum M k Finset.univ := by
  intro hc
  have := (slot_identity_iff M k).mp hc
  rcases this with h1 | h1
  · omega
  · exact hd h1

/-! ### 七、`N = 2` 上 k = 3 的定论形态（`e₃ = 0` 强制） -/

theorem newton_three_fin_two_form (M : Matrix (Fin 2) (Fin 2) R) :
    M.trace * M.det - M.trace * (M * M).trace + (M * M * M).trace = 0 := by
  simp only [Matrix.trace_fin_two, Matrix.det_fin_two, Matrix.mul_apply, Fin.sum_univ_two]
  ring

theorem esymmSum_three_fin_two (M : Matrix (Fin 2) (Fin 2) R) :
    esymmSum M 3 Finset.univ = 0 := by
  refine esymmSum_univ_eq_zero_of_lt M ?_
  simp

/-! ### 八、`2` 不可消去的见证（为何 §221 只给倍式） -/

theorem two_mul_not_cancelable_zmod_four :
    ∃ x y : ZMod 4, 2 * x = 2 * y ∧ x ≠ y := by
  refine ⟨0, 2, ?_, ?_⟩
  · decide
  · decide

/-! ### 九、三条尺寸见证 -/

theorem slot_fails_fin_zero [Nontrivial R] (M : Matrix (Fin 0) (Fin 0) R) :
    M.charpoly.coeff (0 - 1) ≠ (-1 : R) ^ 1 * esymmSum M 1 Finset.univ := by
  refine slot_identity_fails M (k := 1) (by simp) ?_
  rw [Matrix.det_isEmpty]
  exact one_ne_zero

theorem slot_fails_fin_one [Nontrivial R] :
    (Matrix.of (fun (_ : Fin 1) (_ : Fin 1) => (1 : R))).charpoly.coeff (1 - 2)
      ≠ (-1 : R) ^ 2
          * esymmSum (Matrix.of (fun (_ : Fin 1) (_ : Fin 1) => (1 : R))) 2 Finset.univ := by
  refine slot_identity_fails _ (k := 2) (by simp) ?_
  rw [Matrix.det_fin_one]
  exact one_ne_zero

theorem slot_holds_fin_two :
    (!![1, 0; 0, 1] : Matrix (Fin 2) (Fin 2) ℚ).charpoly.coeff (2 - 2)
      = (-1 : ℚ) ^ 2 * esymmSum (!![1, 0; 0, 1] : Matrix (Fin 2) (Fin 2) ℚ) 2 Finset.univ :=
  slot_of_le _ (by simp)

/-! ### 十、两端槽与超尺寸盲性 -/

theorem esymmSum_zero (M : Matrix n n R) : esymmSum M 0 Finset.univ = 1 := by
  rw [esymmSum, Finset.powersetCard_zero, Finset.sum_singleton]
  exact Matrix.det_isEmpty

theorem esymmSum_top (M : Matrix n n R) :
    esymmSum M (Fintype.card n) Finset.univ = M.det := by
  have h1 := slot_of_le M (k := Fintype.card n) le_rfl
  rw [Nat.sub_self] at h1
  have hc := coeff_zero_eq_sign_det M
  have hkey : (-1 : R) ^ Fintype.card n * esymmSum M (Fintype.card n) Finset.univ
      = (-1 : R) ^ Fintype.card n * M.det := by rw [← h1, hc]
  have h2 := neg_one_pow_sq (R := R) (Fintype.card n)
  calc esymmSum M (Fintype.card n) Finset.univ
      = ((-1 : R) ^ Fintype.card n * (-1 : R) ^ Fintype.card n)
          * esymmSum M (Fintype.card n) Finset.univ := by rw [h2, one_mul]
    _ = (-1 : R) ^ Fintype.card n
          * ((-1 : R) ^ Fintype.card n * esymmSum M (Fintype.card n) Finset.univ) := by ring
    _ = (-1 : R) ^ Fintype.card n * ((-1 : R) ^ Fintype.card n * M.det) := by rw [hkey]
    _ = ((-1 : R) ^ Fintype.card n * (-1 : R) ^ Fintype.card n) * M.det := by ring
    _ = M.det := by rw [h2, one_mul]

theorem oversized_slots_collapse (M : Matrix n n R) {k₁ k₂ : ℕ}
    (h₁ : Fintype.card n < k₁) (h₂ : Fintype.card n < k₂) :
    M.charpoly.coeff (Fintype.card n - k₁) = M.charpoly.coeff (Fintype.card n - k₂) := by
  rw [Nat.sub_eq_zero_of_le (le_of_lt h₁), Nat.sub_eq_zero_of_le (le_of_lt h₂)]

theorem oversized_identity_iff_same (M : Matrix n n R) {k₁ k₂ : ℕ}
    (h₁ : Fintype.card n < k₁) (h₂ : Fintype.card n < k₂) :
    (M.charpoly.coeff (Fintype.card n - k₁) = (-1 : R) ^ k₁ * esymmSum M k₁ Finset.univ)
      ↔ (M.charpoly.coeff (Fintype.card n - k₂)
          = (-1 : R) ^ k₂ * esymmSum M k₂ Finset.univ) := by
  rw [slot_identity_iff, slot_identity_iff]
  constructor
  · intro h; exact Or.inr (h.resolve_left (not_le.mpr h₁))
  · intro h; exact Or.inr (h.resolve_left (not_le.mpr h₂))

/-! ### 十一、与 §221 的独立交叉验证 -/

/-- §221 的 `two_coeff_card_sub_two` 与 `slot_of_le (k = 2)` 合起来，给出 `2 e₂ = (tr)² − tr(M²)`
的**第二条独立证明**：不经支撑集归纳，只走「系数槽 → Mathlib 主子式公式 → §221 系数版」。 -/
theorem two_esymmSum_eq (M : Matrix n n R) (h2 : 2 ≤ Fintype.card n) :
    2 * esymmSum M 2 Finset.univ = M.trace ^ 2 - Matrix.trace (M * M) := by
  have h := MUFPF.NewtonTwo.two_coeff_card_sub_two M h2
  have hbr := slot_of_le M (k := 2) h2
  have hsign : (-1 : R) ^ 2 = 1 := by ring
  rw [hbr, hsign, one_mul] at h
  exact h

end MUFPF.SlotDomain
