/-
# 系数盲 ⟺ 谱读数差恒为常数

## 问题

§206 证明了「前两阶系数对耦合失明」，并用一个 2×2 反例划出下界：盲只到第二阶。
但「盲」到底有多宽、以及它**等价于**什么结构条件，没有回答。§206.7 边界第 1 条把
「常数耦合 ⟹ 除零阶全盲」登记为未定理化。

本模块给出一条**充要**刻画，一次性收掉这个问题：**除零阶外全部系数相同 ⟺
`det (t • 1 - M) - det (t • 1 - M₀)` 对一切 `t` 是常数**。即「系数盲」不是一串
逐条系数等式，而是一个单一条件——谱读数只差一个常数。

## 结果

1. `charpoly_det`：`det (t • 1 - M) = charpoly M` 在 `t` 处的值（引 §206 的 `eval_charpoly_det_smul`）。
2. ★★★★★ `blind_iff_constant_offset`：`(∀ k > 0, coeff k 相等) ↔ ∃ κ, ∀ t, charpoly.eval t = charpoly.eval t' + κ`
   两个方向：正向把差多项式 `charpoly M - charpoly M₀` 用「高阶系数全零」压成常数多项式
   （`Polynomial.ext` + `coeff_C_of_ne_zero`）；反向用 `Polynomial.funext`（点值恒等 ⟹ 多项式相等）
   得到 `charpoly M = charpoly M₀ + C κ`，再取 `k > 0` 的系数。
3. ★★★★★ `blind_iff_det_offset`：同一充要条件，但整条陈述写在 §205 的 `det (t • 1 - M)` 读数上。
   这是「盲」的读数形态：**盲 ⟺ 读数差是常数**。
4. ★★★★ `offset_eq_coeff_zero`：那个常数不是新的自由度，`κ = charpoly.coeff 0 - charpoly₀.coeff 0`；
   即 `κ` 由两个零阶系数（两个行列式）唯一确定，不是待定参数。此条**不需要**盲前提，
   从点值偏移直接推出（比原来设想的更强）。

## 诚实边界

1. `[IsDomain α] [Infinite α]` 是 `Polynomial.funext` 的前提。**零因子环上不成立**：
   例如 `ℤ/4` 上两个不同多项式可在所有点上取同值（`X² - X` 型），此时「点值恒等 ⟹ 系数恒等」失效；
   本模块不对该类环作任何断言。
2. 本模块**不**判定某个具体载体的耦合项是否为常数。§206.6 的「`B`、`C` 在对角／反对角上错开」
   仍只是数值判据，其定理化需要多项式层的 `det` 展开，本模块未做（见 §207.7）。
3. `blind_iff_*` 只说「除零阶外全等」，**不**说零阶必须不同：`B = 0` 时零阶也相同，仍属盲。
4. 本模块不生产生成链，不涉及 `√3` 清偿。
5. 系数盲 ≠ 谱盲：两个多项式差一个常数，其根作为整体当然随之平移。本模块不对「根」作任何断言；
   §204／§205 的四读数表已显示谱随耦合改变，两件事不可混说。
-/

import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.Data.Matrix.Block
import Mathlib.Tactic
import MUFPFormalization.CharpolyBlindAudit

namespace MUFPF.ConstantOffsetBlindAudit

open Matrix Polynomial

variable {α : Type*} [CommRing α]

theorem charpoly_det {m : Type*} [Fintype m] [DecidableEq m]
    (M : Matrix m m α) (t : α) :
    (t • (1 : Matrix m m α) - M).det = M.charpoly.eval t :=
  MUFPF.CharpolyBlindAudit.eval_charpoly_det_smul M t

theorem blind_iff_constant_offset {m : Type*} [Fintype m] [DecidableEq m] [Infinite α]
    [IsDomain α] (M M₀ : Matrix m m α) :
    (∀ k, 0 < k → M.charpoly.coeff k = M₀.charpoly.coeff k) ↔
      ∃ κ : α, ∀ t : α, M.charpoly.eval t = M₀.charpoly.eval t + κ := by
  constructor
  · intro h
    refine ⟨(M.charpoly - M₀.charpoly).coeff 0, fun t => ?_⟩
    have hd : M.charpoly - M₀.charpoly = C ((M.charpoly - M₀.charpoly).coeff 0) := by
      ext k
      rcases Nat.eq_zero_or_pos k with hk | hk
      · subst hk; simp
      · rw [coeff_C_of_ne_zero hk.ne',
          show (M.charpoly - M₀.charpoly).coeff k = 0 by
            rw [Polynomial.coeff_sub, h k hk, sub_self]]
    have hdt : (M.charpoly - M₀.charpoly).eval t = (M.charpoly - M₀.charpoly).coeff 0 := by
      rw [hd]; simp
    rw [Polynomial.eval_sub] at hdt
    linear_combination hdt
  · rintro ⟨κ, hκ⟩
    have hpoly : M.charpoly = M₀.charpoly + C κ := by
      apply Polynomial.funext
      intro t
      simp [Polynomial.eval_add, Polynomial.eval_C, hκ t]
    intro k hk
    rw [hpoly, Polynomial.coeff_add, Polynomial.coeff_C_of_ne_zero hk.ne', add_zero]

theorem blind_iff_det_offset {m : Type*} [Fintype m] [DecidableEq m] [Infinite α]
    [IsDomain α] (M M₀ : Matrix m m α) :
    (∀ k, 0 < k → M.charpoly.coeff k = M₀.charpoly.coeff k) ↔
      ∃ κ : α, ∀ t : α,
        (t • (1 : Matrix m m α) - M).det = (t • (1 : Matrix m m α) - M₀).det + κ := by
  constructor
  · intro h
    obtain ⟨κ, hκ⟩ := (blind_iff_constant_offset M M₀).1 h
    refine ⟨κ, fun t => ?_⟩
    rw [charpoly_det M t, charpoly_det M₀ t]
    exact hκ t
  · rintro ⟨κ, hκ⟩
    apply (blind_iff_constant_offset M M₀).2
    refine ⟨κ, fun t => ?_⟩
    rw [← charpoly_det M t, ← charpoly_det M₀ t]
    exact hκ t

theorem offset_eq_coeff_zero {m : Type*} [Fintype m] [DecidableEq m] [Infinite α]
    [IsDomain α] (M M₀ : Matrix m m α)
    (κ : α) (hκ : ∀ t : α, M.charpoly.eval t = M₀.charpoly.eval t + κ) :
    κ = M.charpoly.coeff 0 - M₀.charpoly.coeff 0 := by
  have hpoly : M.charpoly = M₀.charpoly + C κ := by
    apply Polynomial.funext
    intro t
    simp [Polynomial.eval_add, Polynomial.eval_C, hκ t]
  have h0 := congr_arg (fun p : Polynomial α => p.coeff 0) hpoly
  simp [Polynomial.coeff_add, Polynomial.coeff_C_zero] at h0
  rw [h0]
  ring

end MUFPF.ConstantOffsetBlindAudit
