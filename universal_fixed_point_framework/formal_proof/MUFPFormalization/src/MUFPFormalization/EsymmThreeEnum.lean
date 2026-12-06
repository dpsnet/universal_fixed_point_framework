import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.NewtonThree
import MUFPFormalization.ThreeTriple

/-!
# §238 `Fin 3` 上「有序三元枚举」与 `e₃` 的 6 倍关系

本模块把 `§237` 遗留的枚举问题在最不容易出错的一档上钉死：`Fin 3` 上，
\「按位置有序、三指标两两不同\」的三重求和恰为 `6 * esymmSum M 3 univ`。

为什么要证这一条：`esymmSum M k univ` 的定义求和跑在 `Finset.powersetCard k univ` 上
（子集按内部次序取子式），而 `Newton k=3` 的装配需要跑在有序指标三元组上。
两者的换算系数是 6 —— 一个无序三元组有 6 种排列，且「行与列同时按同一排列置换」
不改变行列式，故 6 项同值。本模块在 `Fin 3`（只有一个无序三元组）上把这条换算机检。

结构读法：
1. `esymmSum M 3 univ = M.det`（`§223` 的 `esymmSum_three_eq_det`，`Fin 3` 上 `e₃ = det`）；
2. 右侧每个 `M.submatrix ![i,j,k] ![i,j,k]` 的行列式经 `§234` 的 `det_submatrix_three`
   写成 `tripleOfAt M ![i,j,k]`（任意 `f : Fin 3 → ι`、不需单射）；
3. `Fin.sum_univ_three` 把六重 `if` 守卫降成字面量判定，`decide` 展开后只剩 6 个非零项，
   各自经 `tripleOfAt` 展开成同一多项式，`ring` 收尾。

注意 `Finset.sum_powersetCard` 在本 Mathlib **存在**，但签名是
`∑ t ∈ powersetCard n s, f #t = (#s).choose n • f n`，只处理「只依赖基数」的被求和项，
对本模块这种依赖具体子集的子式**无用**——这一点曾误记为「该引理不存在」，此处更正留档。
-/

namespace MUFPF.EsymmThreeEnum

open Finset

variable {R : Type*} [CommRing R]

/-- **`Fin 3` 上的有序三元枚举恒等式**：按位置有序且三指标两两不同的三重求和，
等于 `6 * e₃(M)`。对任意 `CommRing` 成立，不需要 `6` 可逆。 -/
theorem six_esymmSum_three_fin_three (M : Matrix (Fin 3) (Fin 3) R) :
    6 * MUFPF.SlotDomain.esymmSum M 3 Finset.univ
      = ∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3,
          if (j ≠ i ∧ k ≠ i ∧ k ≠ j) then
            (M.submatrix (fun t : Fin 3 => ![i, j, k] t) (fun t : Fin 3 => ![i, j, k] t)).det
          else 0 := by
  rw [MUFPF.NewtonThree.esymmSum_three_eq_det, Matrix.det_fin_three]
  simp only [Fin.sum_univ_three]
  simp only [MUFPF.ThreeTriple.det_submatrix_three]
  simp (config := { decide := true }) [MUFPF.ThreeTriple.tripleOfAt]
  ring

/-- **`Fin 2` 上的退化档**：`e₃(M) = 0`，故有序枚举的 6 倍亦为 `0`（三指标两两不同在
`Fin 2` 上无解，右侧六重 `if` 全落 `0`）。 -/
theorem six_esymmSum_three_fin_two (M : Matrix (Fin 2) (Fin 2) R) :
    6 * MUFPF.SlotDomain.esymmSum M 3 Finset.univ = 0 := by
  rw [MUFPF.SlotDomain.esymmSum_three_fin_two]
  ring

end MUFPF.EsymmThreeEnum
