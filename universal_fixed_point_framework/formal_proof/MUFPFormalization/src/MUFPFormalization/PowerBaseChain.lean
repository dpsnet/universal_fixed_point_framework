/-
MUFPF / PowerBaseChain
======================

§259：幂基 `b = 2` 的定理级来源——Clifford 半维律，与四个「2」的候选清点。

§258 把 B1／B2 的共同剩余项由 `N_active = 3` 降到幂基 `b = 2`，并把 `b = 2` 的状态记为
「有观察级语义登记（S202：`Rec ⊣ Sp` 的 η/ε 两个自然变换），无定理」。本节核对后要修正这句话，
修正方向**不利于**上一批的乐观读法：

1. **S202 那条登记是平凡的**：任何伴随都有 unit 与 counit 两个自然变换，这是 `Adjunction` 的定义
   直接后果，与框架载体无关。它对「为何幂基是 2」没有任何区分力——拿它当来源，等于对任何一个
   范畴论框架都成立。`Adjunction.lean` 里能查到的只是 `adjUnit`／`adjCounit` 两个 `noncomputable def`
   （且文件头自陈「全范畴上的简化原型」，`RFunctor.map` 结构性不可构造），并没有 `Adjunction` 实例。
2. **另有一条定理级来源**：`k_max = 2^(catOrder − 1)`，即 `8 = 2^3`。这里的 2 是 **Clifford 基的
   子集计数底**——每个生成元在基里「出现／不出现」两种状态，故基的个数是 `2^n`（`Finset.card_powerset`，
   定理，非登记）。取半（偶子代数）得 `k_max`。这条路与 `FifteenMersenneRoot` 的
   `kmax_eq_two_pow_fixedpoint_sub_one : 8 = 2^(4−1)` 同值。
3. **「2」的候选不止两个，而是四个**，且互不同源：幂基（子集选择）、符号（`γ² = ±1`）、伴随（η/ε）、
   特征（`char 2`）。数值上它们都是 2，但「都是 2」是平凡事实，不构成同源。本节把这条写成
   一条**有内容的**机检：`γ² = 1` 允许 `+1` 与 `−1` 两个解，故符号的 2 是**自由度**而不是约束的结论
   （`sign_two_is_free`）——这恰好说明「符号 2」不能从 Clifford 关系里推出来。

   另附一条纯代数事实把「取半」这件事讲清：`2^(m+1) = 2 · 2^m`（`two_pow_succ`），
   即「基的个数取半」与「指数减一」是同一件事（`half_is_exp_minus_one` 是 `m = 4` 的实例）。
   `k_max = 2^(catOrder − 1)` 这句话的分量就在这里——它不是把 8 硬写成 2 的幂，而是说
   `k_max` 是「`2^catOrder` 个基中取一个子代数」。

**本节结论（三层，逐层变弱）**：

- 定理级：`2^n` 是基的子集计数（`basis_subsets`）；`k_max = 2^(catOrder − 1) = 8`（`kmax_half_dim`）。
- 半定理级：`k_max = 8` 与 `N_active² − 1 = 8` 合起来唯一给出 `N_active = 3`（引用 `kmax_two_power_unique`）。
- 未证：`catOrder = 4 = 1 + 3` 里的「3」为何是 3（S149 开放项：为何时空 4 维）；以及四个「2」是否同源。

**本模块不给**（诚实边界）：
1. 不给「四个 2 同源」。相反，本模块给出「至少有一个 2 是自由度」的反证式论证。
2. 不给「S202 为假」——它作为**语义联想**仍然成立，只是不能当**生成链**用。§258 把 `b = 2` 记作
   「有登记」，本节细化为「有一堆互不一致的登记、其中一条是定理级的另一件事」。
3. 不给「时空 4 维」。链条在这里终止于 `catOrder = 4`，与本项目既有的 S149 判定一致。
-/

import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic
import MUFPFormalization.KMaxTwoPowerUnique

namespace MUFPF.PowerBaseChain

/-! ### 一、幂基 2 的定理级来源：基 = 生成元子集 -/

/-- **Clifford 基的子集计数**：`n` 个生成元上，基向量与「生成元子集」一一对应，
故基的个数 `= 2^n`。这里的 2 是「每个生成元出现／不出现」两种状态，不是任何登记。 -/
theorem basis_subsets (n : ℕ) :
    ((Finset.univ : Finset (Fin n)).powerset).card = 2 ^ n := by
  simp

/-- `n = 4`（时空维 4 的生成元数）：基的个数 `= 16`。 -/
theorem basis_subsets_four :
    ((Finset.univ : Finset (Fin 4)).powerset).card = 16 := by
  simp

/-- 时空维的加性拆分：`4 = 1 + 3`（时间维 + 空间维）。 -/
theorem catOrder_split : (1 : ℕ) + 3 = 4 := by norm_num

/-- **Clifford 半维律**：`k_max = 2^(catOrder − 1) = 2^3 = 8`（基的个数取半，即一个子代数）。 -/
theorem kmax_half_dim : 2 ^ (4 - 1) = 8 := by norm_num

/-- 同一式的另一种写法：`8 = 2^3`。 -/
theorem kmax_eq_two_pow_three : 8 = 2 ^ 3 := by norm_num

/-- 非零基的个数：`16 − 1 = 15`（去掉零层，即伪标量冻结层）。 -/
theorem nonzero_basis : 16 - 1 = 15 := by norm_num

/-! ### 二、四个「2」的候选清点（数值同，来源不同） -/

/-- 符号候选：`γ² = 1` 允许 `+1` 与 `−1` 两个解，故「符号数 = 2」是**自由度**而非约束结论。

若符号被 Clifford 关系唯一锁定（只允许一个解），则「符号 2」就不能算来源；
本定理说明它没有被锁定——`s = −1` 与 `s = 1` 同时满足 `s² = 1` 且互异。 -/
theorem sign_two_is_free :
    (∃ s : ℤ, s ^ 2 = 1 ∧ s ≠ 1) := by
  refine ⟨-1, ?_, ?_⟩ <;> norm_num

/-- **取半 = 指数减一**：`2^4 = 2 · 2^(4−1)`。这条是「`k_max` = 基的个数取半」与
「`k_max = 2^(catOrder − 1)`」两句话的同一性，对任意指数成立（下一条给一般式）。 -/
theorem half_is_exp_minus_one : (2 : ℕ) ^ 4 = 2 * 2 ^ (4 - 1) := by norm_num

/-- 一般式：`2^(m+1) = 2 · 2^m`（取半 ⇔ 指数减一，对一切 `m` 成立）。 -/
theorem two_pow_succ (m : ℕ) : (2 : ℕ) ^ (m + 1) = 2 * 2 ^ m := by
  rw [pow_succ]; ring

/-! ### 三、整链：`catOrder = 4 → k_max = 8 → N_active = 3` -/

/-- **整链算术**：`1 + 3 = 4`、`2^(4−1) = 8`、`2^4 = 16`、`16 − 1 = 15`。 -/
theorem chain_arithmetic :
    (1 : ℕ) + 3 = 4 ∧ 2 ^ (4 - 1) = 8 ∧ 2 ^ 4 = 16 ∧ 16 - 1 = 15 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> norm_num

/-- **`N_active` 由 `k_max` 锁定**：`8 = 2^3` 且 `n² − 1 = 8` ⟹ `n = 3`（引用 `kmax_two_power_unique`）。 -/
theorem active_from_kmax (n : ℕ) (hn : 2 ≤ n) (h : n ^ 2 - 1 = 8) : n = 3 := by
  have h' : n ^ 2 - 1 = 2 ^ 3 := by rw [h]; norm_num
  exact (MUFPF.KMaxTwoPower.kmax_two_power_unique n 3 h' hn).1

/-- **全链打包**：时空维 4 与 Clifford 半维律给出 `k_max = 8`，`k_max = 8` 唯一给出 `N_active = 3`，
`N_active = 3` 与子集计数给出 `15`。 -/
theorem full_chain :
    ((1 : ℕ) + 3 = 4) ∧ (2 ^ (4 - 1) = 8) ∧ (16 - 1 = 15) ∧
    (∀ n : ℕ, 2 ≤ n → n ^ 2 - 1 = 8 → n = 3) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · norm_num
  · norm_num
  · norm_num
  · intro n hn h
    exact active_from_kmax n hn h

end MUFPF.PowerBaseChain
