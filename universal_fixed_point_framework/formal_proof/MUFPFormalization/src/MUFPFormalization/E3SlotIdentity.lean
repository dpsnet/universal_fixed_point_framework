/-
  E3SlotIdentity.lean —— `N = 4` 上 `e_3` 的两个定义同一（§230，第 282 批）

  问题：`e_3` 在库里有两套写法。
    · `SlotDomain.esymmSum M k s`（§222，L63）＝ `sum t in s.powersetCard k, (M.submatrix ↑ ↑).det`，
      下标走子类型 `↑t : Fin 4 → Fin 4`；
    · `NewtonFour.esymm3FinFour M`（§224，L78）＝ 四个 `succAbove j` 主子式之和，
      项序 3, 2, 1, 0。
  §224 的模块头明写两者「同一性未机检」，本模块清偿这一条（账本 M7）。

  证明路线（`Finset.sum_bij` 在本 Mathlib 不存在，全局 0 命中）：
    1. `powersetCard_three_eq_image_erase`：`Fin 4` 上的三元子集恰是「删去一个点」，
       `univ.powersetCard 3 = univ.image (fun j => univ.erase j)`；
    2. `erase_inj_on_univ`：`univ.erase` 在 `univ` 上单射；
    3. `Finset.sum_image` 把 `sum t in image g` 换成 `sum j in univ, f (g j)`；
    4. `det_submatrix_erase_eq`：`univ.erase j` 上的主子式 ＝ `succAbove j` 主子式
       （`Equiv.ofBijective` 造 `univ.erase j ≃ Fin 3`，再 `Matrix.det_submatrix_equiv_self`）；
    5. 右侧用 `Fin.sum_univ_four` 展开四项，`ring` 收口。

  三条工具事实（本 toolchain 实测，均为踩过的坑）：
    · `Finset.sum_image` 的注入性参数要求 `Set.InjOn g ↑Finset.univ`；
      写成 `Set.univ` 会因 `↑Finset.univ` 与 `Set.univ` 不按 defeq 匹配而报类型不符；
    · `Finset.sum_univ` 不存在；`sum x in univ` 与 `sum x` 在 `simp` 下本就是同一个，无需桥；
    · `(Finset.univ.erase j : Finset (Fin 4)) -> Fin 4` 会被 Lean 解析成 binder 名
      （`invalid binder name`），必须写 `(↥(Finset.univ.erase j) → Fin 4)`。

  边界：
    · 本模块只给 `N = 4`、`k = 3`。一般 `N` 的 `e_3` 同一性、一般 `k` 的
      `esymmSum` 与迹多项式系数对应，均不在本模块内；
    · `n >= 5` 的显式 `e_3` 展开没有对象：`esymm3FinFour` 只吃 4×4；
    · 本模块不含任何数值断言，数值锚在 `scripts/s260_num.py`。
-/

import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic
import MUFPFormalization.NewtonFour
import MUFPFormalization.SlotDomain

namespace MUFPF.E3SlotIdentity

open Matrix

variable {R : Type*} [CommRing R]

/-- `Fin 4` 上的三元子集恰是「删去一个点」：`univ.powersetCard 3 = univ.image (erase ·)`。 -/
theorem powersetCard_three_eq_image_erase :
    (Finset.univ : Finset (Fin 4)).powersetCard 3
      = Finset.univ.image (fun j : Fin 4 => Finset.univ.erase j) := by
  ext t
  simp only [Finset.mem_powersetCard, Finset.mem_image, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨-, hcard⟩
    have hcomp : (Finset.univ \ t).card = 1 := by
      rw [Finset.card_sdiff_of_subset (Finset.subset_univ t), Finset.card_univ, hcard]
      norm_num
    obtain ⟨a, ha⟩ := Finset.card_eq_one.mp hcomp
    have ha_not : a ∉ t := by
      have h : a ∈ Finset.univ \ t := by rw [ha]; simp
      simpa using h
    have ht : t = Finset.univ.erase a := by
      ext x
      simp only [Finset.mem_erase, Finset.mem_univ, and_true]
      constructor
      · intro hx
        rintro rfl
        exact ha_not hx
      · intro hx
        by_contra hxt
        have h : x ∈ Finset.univ \ t := by simp [hxt]
        rw [ha] at h
        simp at h
        exact hx h
    exact ⟨a, ht.symm⟩
  · rintro ⟨j, rfl⟩
    refine ⟨by simp, ?_⟩
    rw [Finset.card_erase_of_mem (Finset.mem_univ j), Finset.card_univ]
    norm_num

/-- `univ.erase` 在 `univ` 上单射：删去同一点当且仅当原点相同。 -/
theorem erase_inj_on_univ :
    Set.InjOn (fun j : Fin 4 => Finset.univ.erase j)
      (↑(Finset.univ : Finset (Fin 4))) := by
  intro x _ y _ h
  by_contra hne
  have h' : Finset.univ.erase x = Finset.univ.erase y := h
  have hx : x ∈ Finset.univ.erase y := by simp [Finset.mem_erase, hne]
  rw [← h'] at hx
  simp at hx

/-- `univ.erase j` 上的主子式 ＝ `succAbove j` 主子式（重标 `↥(univ.erase j) ≃ Fin 3`）。 -/
theorem det_submatrix_erase_eq (M : Matrix (Fin 4) (Fin 4) R) (j : Fin 4) :
    (M.submatrix (Subtype.val : (↥(Finset.univ.erase j) → Fin 4)) Subtype.val).det
      = (M.submatrix (Fin.succAbove j) (Fin.succAbove j)).det := by
  let tau : Fin 3 → ↥(Finset.univ.erase j) := fun i =>
    ⟨Fin.succAbove j i, by simp [Finset.mem_erase, Fin.succAbove_ne]⟩
  have htau : Function.Injective tau := by
    intro a b hab
    exact Fin.succAbove_right_injective (congrArg Subtype.val hab)
  have hbij : Function.Bijective tau := by
    rw [Fintype.bijective_iff_injective_and_card]
    exact ⟨htau, by simp⟩
  let e : ↥(Finset.univ.erase j) ≃ Fin 3 := (Equiv.ofBijective tau hbij).symm
  have hkey : forall x : ↥(Finset.univ.erase j), Fin.succAbove j (e x) = (x : Fin 4) := by
    intro x
    have h : tau (e x) = x := Equiv.apply_symm_apply (Equiv.ofBijective tau hbij) x
    simpa [tau] using congrArg Subtype.val h
  have hsub : M.submatrix (Subtype.val : (↥(Finset.univ.erase j) → Fin 4)) Subtype.val
      = (M.submatrix (Fin.succAbove j) (Fin.succAbove j)).submatrix (⇑e) (⇑e) := by
    ext x y
    simp only [Matrix.submatrix_apply]
    rw [← hkey x, ← hkey y]
  rw [hsub, Matrix.det_submatrix_equiv_self e]

/-- **账本 M7 清偿**：`N = 4` 上 `e_3` 的两个定义同一。 -/
theorem esymm3FinFour_eq_esymmSum (M : Matrix (Fin 4) (Fin 4) R) :
    MUFPF.NewtonFour.esymm3FinFour M = MUFPF.SlotDomain.esymmSum M 3 Finset.univ := by
  rw [MUFPF.SlotDomain.esymmSum, powersetCard_three_eq_image_erase,
    Finset.sum_image erase_inj_on_univ]
  simp only [det_submatrix_erase_eq, MUFPF.NewtonFour.esymm3FinFour, Fin.sum_univ_four]
  ring

end MUFPF.E3SlotIdentity
