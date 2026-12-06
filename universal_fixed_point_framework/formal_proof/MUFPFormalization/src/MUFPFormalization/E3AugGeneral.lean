/-
MUFPF.E3AugGeneral -- §242 / 第 294 批

`e₃` 增广阶梯的一般 `n` 增量（M3 的一般档）：

    2 · e₃(aug A b c d) = 2 · e₃(A) + 2 · (d · e₂(A) − tr(A) · cut b c + cross A b c)

在 `ℚ` 上右式可除以 2，即 M3 字面形式
    e₃(aug) − e₃(A) = d · e₂(A) − tr A · cut b c + cross A b c
（`incE₃ = M · E₂ − P · R + S`，`M = d`、`E₂ = e₂(A)`、`P = tr A`、`R = cut`、`S = cross`）。

路线（与 §241 的 `2 •` offDiag 分裂不同）：
1. §239 `esymmSum_three_insert` 的无 `2•` 插入递推，在 `univ.erase (last n)` 上展开；
2. `Finset.powersetCard_map` + `Fin.castSuccEmb` 把「`erase last` 上的 3-子集和」换成
   「`Fin n` 上的 3-子集和」（`esymmSum_aug_erase_last`）；
3. `offDiag` 换基（`sum_offDiag_erase_last`）把「含末位三元组」送到 `Fin n × Fin n`；
4. 逐项三束求值（`triple_aug_last`）：`d·twoDet − (xOne + xOne) + (yOne + yOne)`；
5. 三束分别用 §233 `xTerm`/`yTerm`/`xTerm_sub_yTerm` 收口，`offDiag` 对换由
   `sum_offDiag_swap` 处理，`twoDet` 束靠 §241 `two_nsmul_esymmSum_two_offDiag`。

全程任意 `CommRing`、任意 `n`，不除法、无占位公理。
数值先证伪：`%TEMP%\s294_num.py`（种子 2422026，`n = 1..6` 各 12 例、精确 `Fraction`）主式 72/72；
反证「`cross` 取反号」21/24 不成立、「`d·e₂` 漏 `d`」18/24 不成立。
-/
import MUFPFormalization.AugBlock
import MUFPFormalization.XMinusY
import MUFPFormalization.E3TermTriple
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic

open Matrix

namespace MUFPF.E3AugGeneral

section CastSucc
variable {n : Nat}

/-- `Fin (n+1)` 中除末位以外的指标都是某个 `castSucc`。 -/
theorem exists_castSucc_of_ne_last {i : Fin (n + 1)} (h : i ≠ Fin.last n) :
    ∃ j : Fin n, Fin.castSucc j = i := by
  have hlt := i.isLt
  have hval : i.val ≠ n := by
    intro hv
    exact h (Fin.ext (by rw [Fin.val_last]; exact hv))
  exact ⟨⟨i.val, by omega⟩, Fin.ext rfl⟩

/-- `Fin n` 在 `castSucc` 下的像是 `Fin (n+1)` 去掉末位。 -/
theorem map_univ_castSucc :
    (Finset.univ : Finset (Fin n)).map Fin.castSuccEmb
      = (Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n) := by
  ext x
  rw [Finset.mem_map, Finset.mem_erase]
  constructor
  · rintro ⟨a, -, rfl⟩
    exact ⟨Fin.castSucc_ne_last a, Finset.mem_univ _⟩
  · rintro ⟨hne, -⟩
    obtain ⟨j, rfl⟩ := exists_castSucc_of_ne_last hne
    exact ⟨j, Finset.mem_univ _, rfl⟩

/-- `offDiag` 求和换基：去掉末位后等价于在 `Fin n` 上求和。 -/
theorem sum_offDiag_erase_last {γ : Type*} [AddCommMonoid γ]
    (G : Fin (n + 1) → Fin (n + 1) → γ) :
    (∑ p ∈ ((Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n)).offDiag, G p.1 p.2)
      = ∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
          G (Fin.castSucc p.1) (Fin.castSucc p.2) := by
  symm
  refine Finset.sum_bij (fun (a : Fin n × Fin n)
    (_ : a ∈ (Finset.univ : Finset (Fin n)).offDiag) => (Fin.castSucc a.1, Fin.castSucc a.2))
    ?_ ?_ ?_ ?_
  · rintro ⟨a1, a2⟩ ha
    obtain ⟨-, -, hne⟩ := Finset.mem_offDiag.mp ha
    exact Finset.mem_offDiag.mpr
      ⟨Finset.mem_erase.mpr ⟨Fin.castSucc_ne_last a1, Finset.mem_univ _⟩,
       Finset.mem_erase.mpr ⟨Fin.castSucc_ne_last a2, Finset.mem_univ _⟩,
       fun h => hne (Fin.castSucc_inj.mp h)⟩
  · rintro ⟨a1, a2⟩ ha ⟨b1, b2⟩ hb heq
    simp only [Prod.mk.injEq] at heq
    obtain ⟨h1, h2⟩ := heq
    rw [Fin.castSucc_inj] at h1 h2
    rw [h1, h2]
  · rintro ⟨b1, b2⟩ hb
    obtain ⟨h1, h2, hne⟩ := Finset.mem_offDiag.mp hb
    obtain ⟨hb1, -⟩ := Finset.mem_erase.mp h1
    obtain ⟨hb2, -⟩ := Finset.mem_erase.mp h2
    obtain ⟨j1, rfl⟩ := exists_castSucc_of_ne_last hb1
    obtain ⟨j2, rfl⟩ := exists_castSucc_of_ne_last hb2
    refine ⟨(j1, j2), ?_, ?_⟩
    · exact Finset.mem_offDiag.mpr
        ⟨Finset.mem_univ _, Finset.mem_univ _, fun h => hne (congrArg Fin.castSucc h)⟩
    · rfl
  · rintro ⟨a1, a2⟩ ha
    rfl

end CastSucc

section Swap
variable {α : Type*} [DecidableEq α] {γ : Type*} [AddCommMonoid γ]

omit [DecidableEq α] in
/-- `offDiag` 求和在对换两个坐标下不变（`offDiag` 在换对换下对称）。 -/
theorem sum_offDiag_swap (s : Finset α) (F : α → α → γ) :
    (∑ p ∈ s.offDiag, F p.2 p.1) = ∑ p ∈ s.offDiag, F p.1 p.2 := by
  symm
  refine Finset.sum_bij (fun (a : α × α) (_ : a ∈ s.offDiag) => (a.2, a.1)) ?_ ?_ ?_ ?_
  · rintro ⟨a1, a2⟩ ha
    obtain ⟨hs1, hs2, hne⟩ := Finset.mem_offDiag.mp ha
    exact Finset.mem_offDiag.mpr ⟨hs2, hs1, fun h => hne h.symm⟩
  · rintro ⟨a1, a2⟩ ha ⟨b1, b2⟩ hb heq
    simp only [Prod.mk.injEq] at heq
    obtain ⟨h1, h2⟩ := heq
    rw [h1, h2]
  · rintro ⟨b1, b2⟩ hb
    obtain ⟨hs1, hs2, hne⟩ := Finset.mem_offDiag.mp hb
    exact ⟨(b2, b1), Finset.mem_offDiag.mpr ⟨hs2, hs1, fun h => hne h.symm⟩, rfl⟩
  · rintro ⟨a1, a2⟩ ha
    rfl

end Swap

section NsmulMul
variable {R : Type*} [CommRing R]

/-- 环上 `2 • x = 2 * x`。 -/
theorem two_nsmul_eq_two_mul (x : R) : 2 • x = 2 * x := by
  rw [two_nsmul, two_mul]

end NsmulMul

section Generic
variable {n : Nat} {R : Type*} [CommRing R]

/-- 去掉末位后 `e₃` 不变：`aug` 在 `castSucc` 子矩阵上的 3-子式即 `A` 的 3-子式。 -/
theorem esymmSum_aug_erase_last (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3
        ((Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n))
      = MUFPF.SlotDomain.esymmSum A 3 (Finset.univ : Finset (Fin n)) := by
  change (∑ t ∈ ((Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n)).powersetCard 3,
      MUFPF.E3TermTriple.e3term (MUFPF.AugmentTrace.aug A b c d) t)
    = ∑ t ∈ (Finset.univ : Finset (Fin n)).powersetCard 3, MUFPF.E3TermTriple.e3term A t
  rw [← map_univ_castSucc]
  rw [Finset.powersetCard_map]
  rw [Finset.sum_map]
  refine Finset.sum_congr rfl ?_
  intro u hu
  have he : (Finset.mapEmbedding Fin.castSuccEmb).toEmbedding u = u.image Fin.castSucc := by
    change Finset.map Fin.castSuccEmb u = u.image Fin.castSucc
    rw [Finset.map_eq_image]
    rfl
  rw [he]
  exact MUFPF.AugBlock.e3term_aug_image A b c d u

/-- 含末位的三元子式按三束分解后的逐项求值。 -/
theorem triple_aug_last (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R)
    (i j : Fin n) :
    MUFPF.ThreeTriple.tripleOfAt (MUFPF.AugmentTrace.aug A b c d)
        ![Fin.last n, Fin.castSucc i, Fin.castSucc j]
      = d * MUFPF.E3SumInsert.twoDet A i j
        - (MUFPF.E3SumInsert.xOne A b c i j + MUFPF.E3SumInsert.xOne A b c j i)
        + (MUFPF.E3SumInsert.yOne A b c i j + MUFPF.E3SumInsert.yOne A b c j i) := by
  rw [MUFPF.E3SumInsert.triple_insert_split]
  simp only [MUFPF.E3SumInsert.twoDet, MUFPF.E3SumInsert.xOne, MUFPF.E3SumInsert.yOne]
  simp
  ring

/-- 含末位的增量求和：`Σ_offDiag triple = 2·(d·e₂(A) − tr·cut + cross)`。 -/
theorem sum_offDiag_aug_last (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (∑ p ∈ ((Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n)).offDiag,
        MUFPF.ThreeTriple.tripleOfAt (MUFPF.AugmentTrace.aug A b c d) ![Fin.last n, p.1, p.2])
      = 2 * (d * MUFPF.SlotDomain.esymmSum A 2 (Finset.univ : Finset (Fin n))
          - A.trace * MUFPF.AugmentTrace.cut b c + MUFPF.AugmentTrace.cross A b c) := by
  rw [sum_offDiag_erase_last (G := fun p q =>
    MUFPF.ThreeTriple.tripleOfAt (MUFPF.AugmentTrace.aug A b c d) ![Fin.last n, p, q])]
  have h1 : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
        MUFPF.ThreeTriple.tripleOfAt (MUFPF.AugmentTrace.aug A b c d)
          ![Fin.last n, Fin.castSucc p.1, Fin.castSucc p.2])
      = ∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
          (d * MUFPF.E3SumInsert.twoDet A p.1 p.2
            - (MUFPF.E3SumInsert.xOne A b c p.1 p.2 + MUFPF.E3SumInsert.xOne A b c p.2 p.1)
            + (MUFPF.E3SumInsert.yOne A b c p.1 p.2
              + MUFPF.E3SumInsert.yOne A b c p.2 p.1)) :=
    Finset.sum_congr rfl (fun p _ => triple_aug_last A b c d p.1 p.2)
  rw [h1]
  simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib]
  have ha : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
        d * MUFPF.E3SumInsert.twoDet A p.1 p.2)
      = d * (2 * MUFPF.SlotDomain.esymmSum A 2 (Finset.univ : Finset (Fin n))) := by
    rw [← Finset.mul_sum, ← MUFPF.AugBlock.two_nsmul_esymmSum_two_offDiag (M := A)
      (s := Finset.univ)]
    rw [two_nsmul_eq_two_mul]
  have hx : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
        MUFPF.E3SumInsert.xOne A b c p.1 p.2) = MUFPF.XMinusY.xTerm A b c :=
    MUFPF.E3SumInsert.sum_xOne_is_xTerm A b c
  have hx' : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
        MUFPF.E3SumInsert.xOne A b c p.2 p.1) = MUFPF.XMinusY.xTerm A b c := by
    have hswap : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
          MUFPF.E3SumInsert.xOne A b c p.2 p.1)
        = ∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
          MUFPF.E3SumInsert.xOne A b c p.1 p.2 :=
      sum_offDiag_swap (s := (Finset.univ : Finset (Fin n)))
        (F := fun i j => MUFPF.E3SumInsert.xOne A b c i j)
    rw [hswap, hx]
  have hy : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
        MUFPF.E3SumInsert.yOne A b c p.1 p.2) = MUFPF.XMinusY.yTerm A b c :=
    MUFPF.E3SumInsert.sum_yOne_is_yTerm A b c
  have hy' : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
        MUFPF.E3SumInsert.yOne A b c p.2 p.1) = MUFPF.XMinusY.yTerm A b c := by
    have hswap : (∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
          MUFPF.E3SumInsert.yOne A b c p.2 p.1)
        = ∑ p ∈ (Finset.univ : Finset (Fin n)).offDiag,
          MUFPF.E3SumInsert.yOne A b c p.1 p.2 :=
      sum_offDiag_swap (s := (Finset.univ : Finset (Fin n)))
        (F := fun i j => MUFPF.E3SumInsert.yOne A b c i j)
    rw [hswap, hy]
  rw [ha, hx, hx', hy, hy']
  have htr : A.trace = ∑ i, A i i := by simp [Matrix.trace, Matrix.diag_apply]
  rw [htr]
  linear_combination (-2 : R) * MUFPF.XMinusY.xTerm_sub_yTerm A b c

/-- **M3 一般档（无除法形式）**：`2·e₃(aug) = 2·e₃(A) + 2·(d·e₂(A) − tr·cut + cross)`。 -/
theorem two_mul_esymmSum_three_aug (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R)
    (d : R) :
    2 * MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3
        (Finset.univ : Finset (Fin (n + 1)))
      = 2 * MUFPF.SlotDomain.esymmSum A 3 (Finset.univ : Finset (Fin n))
        + 2 * (d * MUFPF.SlotDomain.esymmSum A 2 (Finset.univ : Finset (Fin n))
            - A.trace * MUFPF.AugmentTrace.cut b c + MUFPF.AugmentTrace.cross A b c) := by
  have h := MUFPF.AugBlock.two_nsmul_esymmSum_three_aug_univ A b c d
  have hb := esymmSum_aug_erase_last A b c d
  have hy := sum_offDiag_aug_last A b c d
  rw [hb, hy, two_nsmul_eq_two_mul, two_nsmul_eq_two_mul] at h
  exact h

end Generic

section Rat
variable {n : Nat}

/-- **M3 字面形式（`ℚ` 上可除）**：`e₃(aug) − e₃(A) = d·e₂(A) − tr·cut + cross`。 -/
theorem esymmSum_three_aug_increment_rat (A : Matrix (Fin n) (Fin n) ℚ) (b c : Fin n → ℚ)
    (d : ℚ) :
    MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3
        (Finset.univ : Finset (Fin (n + 1)))
      = MUFPF.SlotDomain.esymmSum A 3 (Finset.univ : Finset (Fin n))
        + (d * MUFPF.SlotDomain.esymmSum A 2 (Finset.univ : Finset (Fin n))
            - A.trace * MUFPF.AugmentTrace.cut b c + MUFPF.AugmentTrace.cross A b c) := by
  have h := two_mul_esymmSum_three_aug A b c d
  linear_combination (1 / 2 : ℚ) * h

end Rat

end MUFPF.E3AugGeneral
