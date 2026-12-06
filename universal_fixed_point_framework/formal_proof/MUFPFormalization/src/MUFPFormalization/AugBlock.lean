import MUFPFormalization.AugmentTrace
import MUFPFormalization.PowersetPair
import MUFPFormalization.E3SumInsert
import MUFPFormalization.E3TermTriple
import MUFPFormalization.NewtonTwo
import Mathlib.Tactic

/-!
# §241 增广矩阵的分块求值、配平的落地、子集桥（第 293 批）

§240 把 `e₃` 的插入增量配平成「有序对」侧，本模块处理三件：

1. **`aug` 的四格求值**：`aug A b c d` 的体是三层 `if`（`hi : i.val < n`、`hj : j.val < n`），
   在 `castSucc` / `last` 两个入口上的值分别是 `A`、`b`、`c`、`d`。四条都只需 `simp`：
   `Fin.castSucc` 与 `Fin.last` 的 `val` 化简后，`dif_pos`/`dif_neg` 自动判定，`Fin.eta` 收掉
   子类型的证明项。四条定理**不需要 `CommRing`**，故均带 `omit [CommRing R] in`。
2. **配平的落地**：`esymmSum M 2 s` 展开成 `∑ u ∈ s.powersetCard 2, e2term M u`（`esymmSum_two_eq`），
   再套 §240 `sum_powersetCard_two_nsmul` 得
   `2 • esymmSum M 2 s = ∑ p ∈ s.offDiag, twoDet M p.1 p.2`（`e2term_pair` 逐项换算）。
   同一套 §240 第 4 条套到 `aug` 与 `x := Fin.last n`、`s := univ.erase (last n)` 上，
   得 `two_nsmul_esymmSum_three_aug_univ`：把 `2 • e₃(aug)` 拆成「去掉末槽的子阵」加「含末槽的有序增量」。
3. **子集桥 `e3term_aug_image`**：`e3term (aug) (u.image castSucc) = e3term A u`。
   这是把「`Fin (n+1)` 上避开末位的 3-子集」与「`Fin n` 上 3-子集」对上的唯一硬骨头。
   证法不用「构造子集对应 + 逐项行列式展开」，而走**索引类型换基**：
   `↥u` 与 `↥(u.image castSucc)` 之间建 `Equiv`（正向 `castSucc`、反向由 `mem_image` 取原像），
   再用 `Matrix.submatrix_submatrix` + `Matrix.det_submatrix_equiv_self` 把
   `↥(image)` 侧的行列式换成 `↥u` 侧，最后一步 `aug` 的 `castSucc` 求值（第 1 组）把矩阵换成 `A`。

本 Mathlib 实测：`Finset.not_mem_erase` **不存在**（用 `Finset.mem_erase` + `simp`）；
`Fin.castSucc_injective` 需要显式参数 `(n)`；`Matrix.det_submatrix_equiv_self e A` 的 `A` 在
`↥(image)` 侧、`e : ↥u ≃ ↥(image)`，方向是 `(A.submatrix e e).det = A.det`。
-/

open Matrix

namespace MUFPF.AugBlock
variable {n : Nat} {R : Type*} [CommRing R]

omit [CommRing R] in
theorem aug_castSucc_castSucc (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) (d : R)
    (i j : Fin n) :
    MUFPF.AugmentTrace.aug A b c d (Fin.castSucc i) (Fin.castSucc j) = A i j := by
  simp [MUFPF.AugmentTrace.aug, Fin.castSucc]

omit [CommRing R] in
theorem aug_castSucc_last (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) (d : R)
    (i : Fin n) :
    MUFPF.AugmentTrace.aug A b c d (Fin.castSucc i) (Fin.last n) = b i := by
  simp [MUFPF.AugmentTrace.aug, Fin.castSucc, Fin.last]

omit [CommRing R] in
theorem aug_last_castSucc (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) (d : R)
    (j : Fin n) :
    MUFPF.AugmentTrace.aug A b c d (Fin.last n) (Fin.castSucc j) = c j := by
  simp [MUFPF.AugmentTrace.aug, Fin.castSucc, Fin.last]

omit [CommRing R] in
theorem aug_last_last (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) (d : R) :
    MUFPF.AugmentTrace.aug A b c d (Fin.last n) (Fin.last n) = d := by
  simp [MUFPF.AugmentTrace.aug, Fin.last]

theorem esymmSum_two_eq (M : Matrix (Fin n) (Fin n) R) (s : Finset (Fin n)) :
    MUFPF.SlotDomain.esymmSum M 2 s = ∑ u ∈ s.powersetCard 2, MUFPF.NewtonTwo.e2term M u := by
  simp [MUFPF.SlotDomain.esymmSum, MUFPF.NewtonTwo.e2term]

theorem two_nsmul_esymmSum_two_offDiag (M : Matrix (Fin n) (Fin n) R) (s : Finset (Fin n)) :
    2 • MUFPF.SlotDomain.esymmSum M 2 s
      = ∑ p ∈ s.offDiag, MUFPF.E3SumInsert.twoDet M p.1 p.2 := by
  rw [esymmSum_two_eq M s]
  rw [MUFPF.PowersetPair.sum_powersetCard_two_nsmul (s := s)
    (G := MUFPF.NewtonTwo.e2term M)]
  refine Finset.sum_congr rfl ?_
  intro p hp
  have hne : p.1 ≠ p.2 := (Finset.mem_offDiag.mp hp).2.2
  rw [MUFPF.NewtonTwo.e2term_pair M hne]
  simp [MUFPF.E3SumInsert.twoDet]

theorem two_nsmul_esymmSum_three_aug_univ (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R)
    (d : R) :
    2 • MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3
        (Finset.univ : Finset (Fin (n + 1)))
      = 2 • MUFPF.SlotDomain.esymmSum (MUFPF.AugmentTrace.aug A b c d) 3
          ((Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n))
        + ∑ p ∈ ((Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n)).offDiag,
            MUFPF.ThreeTriple.tripleOfAt (MUFPF.AugmentTrace.aug A b c d) ![Fin.last n, p.1, p.2] := by
  have hx : Fin.last n ∉ (Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n) := by
    simp [Finset.mem_erase]
  have hs : insert (Fin.last n) ((Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n))
      = (Finset.univ : Finset (Fin (n + 1))) :=
    Finset.insert_erase (Finset.mem_univ _)
  have h := MUFPF.PowersetPair.two_nsmul_esymmSum_three_insert
    (M := MUFPF.AugmentTrace.aug A b c d) (x := Fin.last n)
    (s := (Finset.univ : Finset (Fin (n + 1))).erase (Fin.last n)) hx
  simpa [hs] using h

theorem e3term_aug_image (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) (d : R)
    (u : Finset (Fin n)) :
    MUFPF.E3TermTriple.e3term (MUFPF.AugmentTrace.aug A b c d) (u.image Fin.castSucc)
      = MUFPF.E3TermTriple.e3term A u := by
  set psi : ↥u -> ↥(u.image Fin.castSucc) :=
    fun x => ⟨Fin.castSucc (x : Fin n), Finset.mem_image_of_mem Fin.castSucc x.2⟩ with hpsi
  have hpsi_val : ∀ x : ↥u, ((psi x : ↥(u.image Fin.castSucc)) : Fin (n + 1))
      = Fin.castSucc (x : Fin n) := fun x => rfl
  have hinj : Function.Injective psi := by
    intro x y hxy
    have h1 : Fin.castSucc (x : Fin n) = Fin.castSucc (y : Fin n) := by
      have hh := congrArg (fun z : ↥(u.image Fin.castSucc) => (z : Fin (n + 1))) hxy
      simpa [hpsi_val] using hh
    exact Subtype.ext (Fin.castSucc_inj.mp h1)
  have hsurj : Function.Surjective psi := by
    intro y
    obtain ⟨a, ha, hae⟩ := Finset.mem_image.mp y.2
    exact ⟨⟨a, ha⟩, Subtype.ext hae⟩
  let e : ↥u ≃ ↥(u.image Fin.castSucc) := Equiv.ofBijective psi ⟨hinj, hsurj⟩
  have hev : ∀ x : ↥u, ((e x : ↥(u.image Fin.castSucc)) : Fin (n + 1))
      = Fin.castSucc (x : Fin n) := fun x => hpsi_val x
  have hmat : (MUFPF.AugmentTrace.aug A b c d).submatrix
        (fun x : ↥u => ((e x : ↥(u.image Fin.castSucc)) : Fin (n + 1)))
        (fun x : ↥u => ((e x : ↥(u.image Fin.castSucc)) : Fin (n + 1)))
      = A.submatrix (fun x : ↥u => (x : Fin n)) (fun x : ↥u => (x : Fin n)) := by
    ext x y
    simp only [Matrix.submatrix_apply]
    rw [hev x, hev y]
    exact aug_castSucc_castSucc A b c d _ _
  have hsub : ((MUFPF.AugmentTrace.aug A b c d).submatrix
        (fun y : ↥(u.image Fin.castSucc) => (y : Fin (n + 1)))
        (fun y : ↥(u.image Fin.castSucc) => (y : Fin (n + 1)))).submatrix (⇑e) (⇑e)
      = (MUFPF.AugmentTrace.aug A b c d).submatrix
        (fun x : ↥u => ((e x : ↥(u.image Fin.castSucc)) : Fin (n + 1)))
        (fun x : ↥u => ((e x : ↥(u.image Fin.castSucc)) : Fin (n + 1))) := by
    ext x y
    simp only [Matrix.submatrix_apply]
  calc MUFPF.E3TermTriple.e3term (MUFPF.AugmentTrace.aug A b c d) (u.image Fin.castSucc)
      = ((MUFPF.AugmentTrace.aug A b c d).submatrix
          (fun y : ↥(u.image Fin.castSucc) => (y : Fin (n + 1)))
          (fun y : ↥(u.image Fin.castSucc) => (y : Fin (n + 1)))).det := rfl
    _ = (((MUFPF.AugmentTrace.aug A b c d).submatrix
          (fun y : ↥(u.image Fin.castSucc) => (y : Fin (n + 1)))
          (fun y : ↥(u.image Fin.castSucc) => (y : Fin (n + 1)))).submatrix (⇑e) (⇑e)).det :=
        (Matrix.det_submatrix_equiv_self e _).symm
    _ = ((MUFPF.AugmentTrace.aug A b c d).submatrix
          (fun x : ↥u => ((e x : ↥(u.image Fin.castSucc)) : Fin (n + 1)))
          (fun x : ↥u => ((e x : ↥(u.image Fin.castSucc)) : Fin (n + 1)))).det := by rw [hsub]
    _ = (A.submatrix (fun x : ↥u => (x : Fin n)) (fun x : ↥u => (x : Fin n))).det := by rw [hmat]
    _ = MUFPF.E3TermTriple.e3term A u := rfl

end MUFPF.AugBlock
