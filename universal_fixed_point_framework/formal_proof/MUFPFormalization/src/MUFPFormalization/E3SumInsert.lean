/-
# §235 `E3SumInsert`：`e₃` 支撑集插入一个下标的递推（M2 清偿）

账本 M2 的标的物是「支撑集插一个下标的递推」，证伪条件是「递推式在 `n = 3` 上给错系数
（应出现 `3` 或 `6` 的因子失配）」。§234 已把 `e₃` 的单项写成指标三元组（`tripleOfAt`），
本批要回答的是下一个问题：**当三元组里有一个指标是「新来的」时，那个单项长什么样**。

## 1. 为什么 M1 不够

`tripleOfAt M ![x, p, q]` 的六项里，`x` 与 `p`、`q` 的地位对称。但插入递推需要把 `x`
隔离出来：`e₃(S ∪ {x}) = e₃(S) + （凡含 x 的三元组之和）`，故每一项都要按「`x` 与 `p q`」
重排，才能把求和落到 `S` 的二元对上。

## 2. 三束分解（M2 核心）

`tripleOfAt M ![x, p, q]` 恰好分成三束：

* **对角束** `M x x · twoDet M p q`——新指标的对角元乘旧二元子式（即 `d · e₂` 的单项）；
* **`X` 型束** `− (xOne p q + xOne q p)`，`xOne p q = M p p · (M x q · M q x)`——
  旧指标对角元乘两条「新指标出入」之积，**两项同号负**；
* **`Y` 型束** `+ (yOne p q + yOne q p)`，`yOne p q = M p q · (M q x · M x p)`——
  旧指标非对角元乘两条「新指标出入」之积，**两项同号正**。

同号与否不是笔误：`X` 型在 §224.7 第四式里带负号（`−X`）、`Y` 型带正号（`+Y`），
所以这一层分解已经把第四式的符号骨架锁在单项级别。

## 3. 求和级接口（直接给 M3）

`Σ_{p ∈ offDiag} xOne p = xTerm`、`Σ_{p ∈ offDiag} yOne p = yTerm` 均为 `rfl`（定义逐字相同）。
故 M3 只需对 `p` 求和并把 `offDiag` 上的 `p`／`swap p` 配对，即得 `−X + Y`。

## 4. `n = 2 → 3` 的递推

`det_aug_insert_fin_two`：3×3 增广的行列式写成「`d · e₂(A)` − `X` 型两项 + `Y` 型两项」，
并与 §226 `det_aug_fin_two_closed` 的九项式逐项一致（用 `rw` 转接后 `ring`）。
这条同时验证了「`n = 3` 上系数不误」：`e₂` 的 `1` 次、`X`／`Y` 各 `2` 项，无 `3`／`6` 因子混入。

## 5. 边界自陈（四条）

1. `x`、`p`、`q` 不假设互异；重复指标时式子仍成立，但对应行列式自动为 `0`。
2. 本模块只做**单项**与 `n = 2 → 3` 一档；一般 `n` 的求和装配留给 M3。
3. `xOne`／`yOne` 的 `b`、`c` 参数顺序是「列、行」口径（`b = M · x`、`c = M x ·`），
   与本链 §225 `cut`／`cross` 的 `b`、`c` 同序；写错顺序会让 `Y` 束的下标错位（本批实际踩过）。
4. 全模块无除法、无 `sorry`、无 `: True` 式登记收尾。
-/
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.ThreeTriple
import MUFPFormalization.AugmentTrace
import MUFPFormalization.XMinusY

open Matrix

namespace MUFPF.E3SumInsert


open Matrix

variable {n : Nat} {R : Type*} [CommRing R]

def twoDet (M : Matrix (Fin n) (Fin n) R) (p q : Fin n) : R :=
  M p p * M q q - M p q * M q p

def xOne (M : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) (p q : Fin n) : R :=
  M p p * (b q * c q)

def yOne (M : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) (p q : Fin n) : R :=
  M p q * (b q * c p)

theorem twoDet_eq_det (M : Matrix (Fin n) (Fin n) R) (p q : Fin n) :
    twoDet M p q = (M.submatrix ![p, q] ![p, q]).det := by
  rw [Matrix.det_fin_two]
  simp [twoDet, Matrix.submatrix_apply, Matrix.cons_val_zero, Matrix.cons_val_one]

theorem triple_insert_split (M : Matrix (Fin n) (Fin n) R) (x p q : Fin n) :
    MUFPF.ThreeTriple.tripleOfAt M ![x, p, q]
      = M x x * twoDet M p q
        - (xOne M (fun k => M x k) (fun k => M k x) p q
            + xOne M (fun k => M x k) (fun k => M k x) q p)
        + (yOne M (fun k => M k x) (fun k => M x k) p q
            + yOne M (fun k => M k x) (fun k => M x k) q p) := by
  simp [MUFPF.ThreeTriple.tripleOfAt, twoDet, xOne, yOne]
  ring

theorem sum_xOne_is_xTerm (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) :
    (∑ p ∈ Finset.univ.offDiag, xOne A b c p.1 p.2) = MUFPF.XMinusY.xTerm A b c := by
  rfl

theorem sum_yOne_is_yTerm (A : Matrix (Fin n) (Fin n) R) (b c : Fin n -> R) :
    (∑ p ∈ Finset.univ.offDiag, yOne A b c p.1 p.2) = MUFPF.XMinusY.yTerm A b c := by
  rfl

theorem insert_split_swap (M : Matrix (Fin n) (Fin n) R) (x p q : Fin n) :
    MUFPF.ThreeTriple.tripleOfAt M ![x, p, q]
      = MUFPF.ThreeTriple.tripleOfAt M ![x, q, p] := by
  rw [triple_insert_split, triple_insert_split]
  simp only [twoDet, xOne, yOne]
  ring

theorem det_aug_insert_fin_two (A : Matrix (Fin 2) (Fin 2) R) (b c : Fin 2 -> R) (d : R) :
    (MUFPF.AugmentTrace.aug A b c d).det
      = d * (A 0 0 * A 1 1 - A 0 1 * A 1 0)
        - (A 0 0 * (b 1 * c 1) + A 1 1 * (b 0 * c 0))
        + (A 0 1 * (b 1 * c 0) + A 1 0 * (b 0 * c 1)) := by
  rw [MUFPF.AugmentDetE3.det_aug_fin_two_closed]
  ring

end MUFPF.E3SumInsert
