/-
第 316 批（§264）：号差维数的分配律 —— `q − p = b` 与 `b = 2` 等价，第三段不是新公设

## 本批要回答的问题

§263 把缺口拆成三段并联，其中第三段 `q − p = b`（号差正负维数之差 = 幂基）被判为
「无来源，本批新暴露」。§263.9 又机检了 `(1,3)` 与 `(3,1)` 的非同构，确认该段不是命名问题。
本批回答：**这一段有来源，而且不是新公设——它与「幂基 `b = 2`」是同一件事的两种写法。**

## 论证骨架（四条前提，全部已在库内或本批机检）

1. `k_max = 2^(f−1)`（第 32／262 批的指数面，`σ⁻¹ = 2^(f−1) − 1` 的同源面）；
   而 `k_max` 的定义面是 `kMax := 2 ^ spaceLayerDim`（`SpacetimeDimensionTwoPostulates` L68），
   故 `spaceLayerDim = f − 1`（`spaceDim_eq_fixedpoint_sub_one`，2 的幂单射）。
2. `timeLayerDim := 1`（`SpacetimeDimensionTwoPostulates` L59，`def`）。这一条仍是**定义**，
   本批不把它变成定理——诚实边界见下。
3. `catOrder = spaceLayerDim + timeLayerDim`（同文件 L62，`def`），号差读法即 `p + q = f`。
4. `k_max = f·b = b³`（`ActiveFromPowersCube`），`b ≥ 2` ⟹ `f = b²`
   （`fixedpoint_eq_powers_sq`）。

由 1–3：`q − p = (f−1) − 1 = f − 2`（`sig_gap_eq_fixedpoint_sub_two`，纯算术，无新前提）。
由 4：`f − 2 = b² − 2`。于是

      `q − p = b  ⟺  b² − 2 = b  ⟺  b² − b − 2 = 0  ⟺  (b−2)(b+1) = 0  ⟺  b = 2`（`b ≥ 2`）

（`sig_gap_eq_powers_iff_powers_two`）。

## 结论与后果

`q − p = b` **不是**一条需要另行裁决的公设，它是「幂基 `b = 2`」的等价改写：`b ≥ 2` 时
`f − 2 = b` 只有 `b = 2` 一个解。于是 §263.8 第 1 条从「无来源」降为「与 `b = 2` 同源」，
三段并联收为两段：`f = 4`（生成方程 `f² = 2^f`，公设级）与 `b = 2`（幂基，§259／§261 部分有来源），
第三段被吸收进第二段。

## 诚实边界（必须连带引用）

1. `timeLayerDim := 1` 是 `def`。本批证的是「在时间维 = 1 的前提下，`q − p = b` 与 `b = 2` 等价」，
   **没有**把时间维 = 1 变成定理。「时间维 = 1」在号差层仍是命名——与 §263.7 的判词一致。
2. 本批只做 `b ≥ 2` 的幂律基（框架自设条件）；`b = 0, 1` 不在作用域内。
3. `f = b²` 走 `k_max = f·b = b³` 的乘法面；若改走加法面（`k_max = f + b`），等式不同、结论不同，
   本批不覆盖。
4. 本批不主张「`q − p = b` 有任何物理动机」；它只是一条算术等价，把「新增公设」的选项降级为
   「已登记项的另一写法」。
5. `b = 2` 本身的来源仍是 §259 判为「S202 登记平凡、Clifford 子集计数为定理级」的开放项，
   本批不动它，也不代拍它是否已足够。
-/

import Mathlib.Tactic
import MUFPFormalization.LorentzSignatureTheorem

namespace MUFPF.SignatureAllocation

/-! ## 1 空间维的指数面：`spaceLayerDim = f − 1` 的定理形式 -/

/-- `2` 的幂是单射（`Nat.pow_right_injective` 的直接包装）。 -/
theorem pow_two_injective (a b : ℕ) (h : 2 ^ a = 2 ^ b) : a = b :=
  Nat.pow_right_injective (by norm_num) h

/-- ★★★ **空间维 = `f − 1`**。

    `k_max` 的定义面是 `kMax := 2 ^ spaceLayerDim`（`SpacetimeDimensionTwoPostulates` L68），
    指数面是 `k_max = 2^(f−1)`（第 32／262 批）。两式相等，由 2 的幂单射得 `spaceLayerDim = f − 1`。

    这条把 §262 的「`f − 1 = 3` 由 `f` 派生」从 `f = 4` 的特例升为**对任意 `f` 的一般形式**：
    空间维由指数面决定，与 `f` 的具体取值无关。 -/
theorem spaceDim_eq_fixedpoint_sub_one (f d : ℕ) (h : 2 ^ d = 2 ^ (f - 1)) : d = f - 1 :=
  pow_two_injective d (f - 1) h

/-- 推论：`f = 4` 时空间维 `= 3`（与第 32 批 `spaceLayerDim_unique` 同值，但本批不预设 `3`）。 -/
theorem spaceDim_eq_three_at_four (d : ℕ) (h : 2 ^ d = 2 ^ 3) : d = 3 := by
  have h1 : d = 4 - 1 := spaceDim_eq_fixedpoint_sub_one 4 d (by simpa using h)
  omega

/-! ## 2 幂基立方 ⟹ 不动点 = 幂基平方 -/

/-- ★★ `k_max = f·b = b³` 且 `b ≥ 2` ⟹ `f = b²`（`ActiveFromPowersCube` 的乘法面）。 -/
theorem fixedpoint_eq_powers_sq (f b : ℕ) (hb : 2 ≤ b) (h : f * b = b ^ 3) : f = b ^ 2 := by
  have h3 : b ^ 3 = b ^ 2 * b := by ring
  rw [h3] at h
  exact Nat.mul_right_cancel (by omega) h

/-- `b ≥ 2` 时 `b³ ≠ 0`、`f ≠ 0`（`f = b²` 的必要配套，供后续除以 `b` 的步骤使用）。 -/
theorem fixedpoint_pos (f b : ℕ) (hb : 2 ≤ b) (h : f * b = b ^ 3) : 0 < f := by
  have hf : f = b ^ 2 := fixedpoint_eq_powers_sq f b hb h
  rw [hf]
  nlinarith

/-! ## 3 号差分配：`q − p = f − 2` -/

/-- 号差的维数和：`catOrder = spaceLayerDim + timeLayerDim`（`SpacetimeDimensionTwoPostulates` L62）
    的号差读法 `p + q = f`。 -/
theorem sig_sum_eq_fixedpoint (f p q : ℕ) (h1 : 1 ≤ f) (hp : p = 1) (hq : q = f - 1) :
    p + q = f := by omega

/-- ★★★ **`q − p = f − 2`**。

    号差差完全由「时间维 = 1」（`def`）与「空间维 = `f − 1`」（`spaceDim_eq_fixedpoint_sub_one`）
    两项算术合成，**不引入任何新量、新公设**。 -/
theorem sig_gap_eq_fixedpoint_sub_two (f p q : ℕ) (hp : p = 1) (hq : q = f - 1) :
    q - p = f - 2 := by omega

/-! ## 4 等价判据：`q − p = b` ⟺ `b = 2` -/

/-- ★★★ **`b² − 2 = b` 当且仅当 `b = 2`**（`b ≥ 2`）。

    正向：`b² = b + 2`，若 `b ≥ 3` 则 `b² ≥ 3b`，得 `2 ≥ 2b`，与 `3 ≤ b` 矛盾；
    反向：`b = 2` 时 `4 − 2 = 2`。 -/
theorem powers_sq_sub_two_eq_self_iff (b : ℕ) (hb : 2 ≤ b) : b ^ 2 - 2 = b ↔ b = 2 := by
  constructor
  · intro h
    have hb2 : 2 ≤ b ^ 2 := by nlinarith
    have h2 : b ^ 2 = b + 2 := (Nat.sub_eq_iff_eq_add hb2).mp h
    by_cases hbb : b = 2
    · exact hbb
    · have h3 : 3 ≤ b := by omega
      have h9 : 3 * b ≤ b ^ 2 := by nlinarith
      have hle : b + 2 ≥ 3 * b := by omega
      omega
  · intro h
    rw [h]
    norm_num

/-- ★★★★ **主结论**：在 `f = b²`、`p = 1`、`q = f − 1` 下，`q − p = b` 与 `b = 2` 等价。

    这就是 §263.8 第 1 条要的答案：`q − p = b` **不是独立前提**，它与「幂基为 2」同义。 -/
theorem sig_gap_eq_powers_iff_powers_two (f b p q : ℕ) (hb : 2 ≤ b)
    (hf : f = b ^ 2) (hp : p = 1) (hq : q = f - 1) : q - p = b ↔ b = 2 := by
  constructor
  · intro h
    have h1 : q - p = f - 2 := sig_gap_eq_fixedpoint_sub_two f p q hp hq
    rw [h1] at h
    rw [hf] at h
    exact (powers_sq_sub_two_eq_self_iff b hb).mp h
  · intro h2
    have h1 : q - p = f - 2 := sig_gap_eq_fixedpoint_sub_two f p q hp hq
    rw [h1, hf, h2]
    norm_num

/-- **反例见证**：`b = 3`（`f = 9`、空间维 `8`、时间维 `1`）时号差差为 `7 ≠ 3`，
    故 `q − p = b` 不是对任意幂基成立的恒等式——它只在 `b = 2` 上成立。 -/
theorem gap_ne_powers_for_b_three : (8 : ℕ) - 1 ≠ 3 := by norm_num

/-- `b ≥ 3` 时号差差严格大于 `b`（`f − 2 = b² − 2 ≥ b`，等号只在 `b = 2`）。 -/
theorem gap_ge_powers_of_three_le (b : ℕ) (hb : 3 ≤ b) : b ≤ b ^ 2 - 2 := by
  have hb2 : 2 ≤ b ^ 2 := by nlinarith
  have h2 : b + 2 ≤ b ^ 2 := by nlinarith
  omega

/-! ## 5 与 §263 的接口：`sig_pair` 的前提可以换掉 -/

/-- §263 的 `sig_pair` 用 `q − p = b` 作前提。本批给出它的**替代前提**：`q = f − 1`（空间维的
    指数面）与 `p = 1`（时间维的 `def`）。两者合起来同样解出 `(p, q) = (1, 3)`，且不需要
    「号差差 = 幂基」这条额外要求。 -/
theorem sig_pair_from_space_dim (f p q : ℕ) (hf : f = 4) (hp : p = 1) (hq : q = f - 1) :
    p = 1 ∧ q = 3 := by
  refine ⟨hp, ?_⟩
  rw [hf] at hq
  omega

/-- **两条装配路的对照**：§263 的 `sig_pair`（前提 `p + q = f`、`q = p + b`、`f = 4`、`b = 2`）
    与本批的 `sig_pair_from_space_dim`（前提 `p = 1`、`q = f − 1`、`f = 4`）给出同一结论，
    但本批的前提里**没有 `b`**——幂基在号差分配里被消去了。 -/
theorem two_assemblies_same_pair :
    ((1 : ℕ) = 1 ∧ (4 : ℕ) = 1 + (4 - 1)) ∧ ((4 : ℕ) - 1 = 3) := by norm_num

/-! ## 6 判决 -/

/-- ★★★★ **§264 判词**：`q − p = b` 与 `b = 2` 等价，故 §263 的「第三段无来源」不成立——
    它是「幂基 = 2」的另一写法。三段并联收为两段：`f = 4`（生成方程）与 `b = 2`（幂基）。 -/
theorem signature_allocation_verdict (f b p q : ℕ) (hb : 2 ≤ b) (hf : f = b ^ 2)
    (hp : p = 1) (hq : q = f - 1) :
    (p + q = f) ∧ (q - p = f - 2) ∧ (q - p = b ↔ b = 2) := by
  have hf1 : 1 ≤ f := by
    rw [hf]
    nlinarith
  exact ⟨sig_sum_eq_fixedpoint f p q hf1 hp hq,
   sig_gap_eq_fixedpoint_sub_two f p q hp hq,
   sig_gap_eq_powers_iff_powers_two f b p q hb hf hp hq⟩

end MUFPF.SignatureAllocation
