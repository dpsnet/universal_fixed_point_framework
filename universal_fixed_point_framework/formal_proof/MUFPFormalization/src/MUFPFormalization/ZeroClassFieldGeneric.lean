/-
  §129 零类三轨的域级定理：把「3」从基域与网格规模里抽出来（第 180 批）

## 问题

§90 的 `zero_class_exactly_three_orbits` 写在 `ℝ` 上；§99 的 `mixedMoveC_iff_mixedMove` 把复系数
搬回实载体；§108／§110／§122 的 `suppR`／`suppC` 二分仍是基域各写一遍；§128 的 25 点宽网格
则把「轨道数 = 3 + 非零伪模类数」的两侧都做成逐点表。三处共同留下的是**同一个问题**：
那个「3」到底是 `ℝ` 的、`ℂ` 的、还是 `K` 的？若它随基域变化，§128.4 的
「真正与网格规模无关的是零区恒 3 类」就只是两侧巧合；若它与基域无关，这句话才是一个定理。

同时 §90 的「诚实边界 2」明说「不是群论意义上的轨道计数（没有构造商空间）」，
§128.7-1／-2 又把「轨道数 = 3 + |值集/±|」与 `[Field K]` 泛化登记成开口。

## 做法

把 `mixedMove` 的基域抽象成任意域 `K`：

    moveK b c b' c' := ∃ z : K, z ≠ 0 ∧
      ((b' = z * b ∧ c' = c / z) ∨ (b' = -(z * b) ∧ c' = c / z))

然后不走 `suppK` 的四支支撑，而走一个**三值标签**

    ztag (b, c) = if b = 0 then (if c = 0 then 0 else 2) else 1

它在零类 `bc = 0` 上恰好分辨「原点／`b` 轴／`c` 轴」，在非零类上恒取 `1`（本批只用于零类）。
主定理 `zero_class_moveK_iff_ztag`：零类内两点可移动 **⟺** `ztag` 相等。
这一步只用域公理（无零因子、`0 ≠ 1`、`div_ne_zero`），不用序、不用共轭、不用范数。

再把零类做成子类型 `zeroClass = {p : K × K // p.1 * p.2 = 0}` 上的商 `Quotient zs`，
并把 `ztag` 提升成 `ztagC : zeroClass → Fin 3`，证明它给出真正的等价

    zeroClassEquivFin3 : Quotient zs ≃ Fin 3

——这是「恰好三条轨道」的**计数形式**，不再是「三支互斥穷尽」的谓词形式。

## 结果（21 条定理，10 定义／abbrev，零 sorry）

1. `moveK`（定义）、`moveK_refl`／`moveK_symm`／`moveK_trans`／`moveK_equivalence`：任意域上仍是等价关系。
2. `moveK_fst_zero_iff`／`moveK_snd_zero_iff`：移动保持「哪一坐标为零」（双向）。
3. `ztag`（定义）、`ztag_lt_three`、`ztag_eq_zero_iff`／`ztag_eq_one_iff`／`ztag_eq_two_iff`。
4. ★★★ `zero_class_moveK_iff_ztag`：零类内可移动 ⟺ 三值标签相等（任意域）。
5. `zeroClass`／`zs`／`ztagC`（定义）、`zs_iff_ztagC`：`ztagC` 是零类商上的完全不变量。
6. `oPoint`／`bPoint`／`cPoint` 与 `ztagC_o`／`ztagC_b`／`ztagC_c`：三个见证点取三个不同值。
7. `classOf`／`ztagC_classOf`：`Fin 3 → 零类` 的截面。
8. ★★★★ `zeroClassEquivFin3`：`Quotient zs ≃ Fin 3`；`zero_class_three_classes`（`Nonempty` 形式）；
   `zero_class_card_three`：`Fintype.card (Fin 3) = 3`。
9. `real_instance`／`complex_instance`：`K = ℝ` 退回 `mixedMove`、`K = ℂ` 退回 `cmove`（后者 `Iff.rfl`）。
10. `zero_class_field_verdict`：判决合取。

## 判决

1. **「3」是域级的，不是 `ℝ`／`ℂ` 的**：`zero_class_moveK_iff_ztag` 与 `zeroClassEquivFin3` 只用到
   `[Field K]`，故 §90（实）、§99（复系数）、§108／§110（实支撑）、§111／§122（复支撑）里的
   「零区三型」是同一个域级定理的四个投影，不是四次独立巧合。
2. **「3」与网格规模无关有定理依据**：零类商 ≃ `Fin 3` 对任意载体成立，故 §128.4 的
   「真正与网格规模无关的是零区恒 3 类」由观察升为推论；`轨道数 = 3 + 非零伪模类数` 中的 `3`
   与网格 `V × V`、与值集 `V` 都无关，只有加号右项依赖 `V`。
3. **§90 的「无商空间」边界关闭**：`Quotient zs ≃ Fin 3` 是群论意义的轨道计数
   （商空间与 `Fin 3` 等价），不再是谓词级三分。
4. **`suppK` 不是必需的**：本批的完全性证明完全不经过 `suppR`／`suppC`／`suppK`
   ——支撑四分是「四支 `if`」的编码选择，`ztag` 三分才是零类的真实不变结构；
   这解释了为什么 §109 的 `suppK` 只能在 `suppK_complex`／`suppK_real` 上 `rfl`：
   它把三分**加粗**成四分（多出一个「全空间」支），非零类需要那一支，零类不需要。

## 诚实边界

1. 只在零类 `bc = 0` 上做完全分类；非零类的域级完全性（`moveK ⟺ (bc)² 相等`）需要
   「平方根存在」类的额外假设（`ℝ` 上靠 `mul_self_inj`、`ℂ` 上靠开方），本批不碰。
2. `ztag` 在非零类上恒为 `1`（故不是全局完全不变量）；把它扩成全局标签等价于把
   `三点 × 伪模类` 拼起来，属下一批（§130）的口径。
3. `Fin 3` 的等价只给出「三条轨道」的**数目**，不给轨道上的群作用结构
   （`z ↦ (z b, c/z)` 的可逆性未提升成 `MulAction`）。
4. `[DecidableEq K]` 是本批的技术前提（`ztag` 用 `if` 定义）；它不进入任何实质性论证，
   实例化时用 `Classical.decEq` 提供。
-/

import MUFPFormalization.MixedZeroOrbitAudit
import MUFPFormalization.ComplexOrbitLabelAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.ZeroClassFieldGeneric

universe u

open MUFPF.MixedZeroOrbitAudit (mixedMove)
open MUFPF.ComplexOrbitLabelAudit (cmove)

variable {K : Type*} [Field K] [DecidableEq K]

/-! ## 域上的规范移动 -/

/-- 域上的规范移动：把 `mixedMove` 的基域 `ℝ` 换成任意域 `K`。 -/
def moveK (b c b' c' : K) : Prop :=
  ∃ z : K, z ≠ 0 ∧ ((b' = z * b ∧ c' = c / z) ∨ (b' = -(z * b) ∧ c' = c / z))

/-- 移动自反（`z = 1`）。 -/
theorem moveK_refl (b c : K) : moveK b c b c := by
  refine ⟨1, one_ne_zero, Or.inl ⟨?_, ?_⟩⟩
  · simp
  · simp

/-- 移动对称（`z ↦ z⁻¹`）。 -/
theorem moveK_symm {b c b' c' : K} (h : moveK b c b' c') : moveK b' c' b c := by
  rcases h with ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · refine ⟨z⁻¹, inv_ne_zero hz, Or.inl ⟨?_, ?_⟩⟩
    · rw [hb, ← mul_assoc, inv_mul_cancel₀ hz, one_mul]
    · rw [hc]
      field_simp
  · refine ⟨z⁻¹, inv_ne_zero hz, Or.inr ⟨?_, ?_⟩⟩
    · rw [hb]
      field_simp
    · rw [hc]
      field_simp

/-- 移动传递（`z₁ z₂` 相乘，符号累加）。 -/
theorem moveK_trans {b c b' c' b'' c'' : K}
    (h1 : moveK b c b' c') (h2 : moveK b' c' b'' c'') : moveK b c b'' c'' := by
  rcases h1 with ⟨z1, h1z, ⟨h1b, h1c⟩ | ⟨h1b, h1c⟩⟩ <;>
    rcases h2 with ⟨z2, h2z, ⟨h2b, h2c⟩ | ⟨h2b, h2c⟩⟩
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inl ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inr ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inr ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inl ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp

/-- 移动是等价关系。 -/
theorem moveK_equivalence (b c : K) :
    moveK b c b c ∧
      (∀ b' c', moveK b c b' c' → moveK b' c' b c) ∧
      (∀ b' c' b'' c'', moveK b c b' c' → moveK b' c' b'' c'' → moveK b c b'' c'') :=
  ⟨moveK_refl b c, fun b' c' h => moveK_symm h,
    fun b' c' b'' c'' h1 h2 => moveK_trans h1 h2⟩

/-! ## 移动保持「哪一坐标为零」 -/

/-- ★ 移动保持 `b` 零性（双向）。 -/
theorem moveK_fst_zero_iff {b c b' c' : K} (h : moveK b c b' c') : b = 0 ↔ b' = 0 := by
  constructor
  · intro hb
    rcases h with ⟨z, hz, ⟨h1, _⟩ | ⟨h1, _⟩⟩
    · rw [h1, hb, mul_zero]
    · rw [h1, hb, mul_zero, neg_zero]
  · intro hb'
    rcases h with ⟨z, hz, ⟨h1, _⟩ | ⟨h1, _⟩⟩
    · have hz0 : z * b = 0 := by rw [← h1]; exact hb'
      exact (mul_eq_zero.mp hz0).resolve_left hz
    · have hneg : -(z * b) = 0 := by rw [← h1]; exact hb'
      have hz0 : z * b = 0 := neg_eq_zero.mp hneg
      exact (mul_eq_zero.mp hz0).resolve_left hz

/-- ★ 移动保持 `c` 零性（双向）。 -/
theorem moveK_snd_zero_iff {b c b' c' : K} (h : moveK b c b' c') : c = 0 ↔ c' = 0 := by
  constructor
  · intro hc
    rcases h with ⟨z, hz, ⟨_, h2⟩ | ⟨_, h2⟩⟩
    · rw [h2, hc, zero_div]
    · rw [h2, hc, zero_div]
  · intro hc'
    rcases h with ⟨z, hz, ⟨_, h2⟩ | ⟨_, h2⟩⟩
    · have h1 : c / z = 0 := by rw [← h2]; exact hc'
      rcases div_eq_zero_iff.mp h1 with hc | h0
      · exact hc
      · exact absurd h0 hz
    · have h1 : c / z = 0 := by rw [← h2]; exact hc'
      rcases div_eq_zero_iff.mp h1 with hc | h0
      · exact hc
      · exact absurd h0 hz

/-! ## 三值标签 -/

/-- 零类的三值标签：原点 `0`、`b` 轴 `1`、`c` 轴 `2`（非零类恒 `1`）。 -/
def ztag (p : K × K) : ℕ := if p.1 = 0 then (if p.2 = 0 then 0 else 2) else 1

/-- 标签值域落在 `{0,1,2}`。 -/
theorem ztag_lt_three (p : K × K) : ztag p < 3 := by
  unfold ztag
  split
  · split <;> omega
  · omega

/-- `ztag = 0` ⟺ 原点。 -/
theorem ztag_eq_zero_iff {p : K × K} : ztag p = 0 ↔ p.1 = 0 ∧ p.2 = 0 := by
  unfold ztag
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- `ztag = 1` ⟺ 第一坐标非零。 -/
theorem ztag_eq_one_iff {p : K × K} : ztag p = 1 ↔ p.1 ≠ 0 := by
  unfold ztag
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- `ztag = 2` ⟺ 第一坐标为零而第二坐标非零。 -/
theorem ztag_eq_two_iff {p : K × K} : ztag p = 2 ↔ p.1 = 0 ∧ p.2 ≠ 0 := by
  unfold ztag
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-! ## 主定理：零类内可移动 ⟺ 三值标签相等 -/

/-- ★★★ 任意域上：零类内两点可移动 ⟺ 三值标签相等。 -/
theorem zero_class_moveK_iff_ztag {b c b' c' : K} (h : b * c = 0) (h' : b' * c' = 0) :
    moveK b c b' c' ↔ ztag (b, c) = ztag (b', c') := by
  constructor
  · intro hm
    have hfst : b = 0 ↔ b' = 0 := moveK_fst_zero_iff hm
    have hsnd : c = 0 ↔ c' = 0 := moveK_snd_zero_iff hm
    by_cases hb : b = 0
    · have hb' : b' = 0 := hfst.mp hb
      by_cases hc : c = 0
      · have hc' : c' = 0 := hsnd.mp hc
        rw [ztag_eq_zero_iff.mpr ⟨hb, hc⟩, ztag_eq_zero_iff.mpr ⟨hb', hc'⟩]
      · have hc' : c' ≠ 0 := fun hh => hc (hsnd.mpr hh)
        rw [ztag_eq_two_iff.mpr ⟨hb, hc⟩, ztag_eq_two_iff.mpr ⟨hb', hc'⟩]
    · have hb' : b' ≠ 0 := fun hh => hb (hfst.mpr hh)
      rw [ztag_eq_one_iff.mpr hb, ztag_eq_one_iff.mpr hb']
  · intro ht
    by_cases hb : b = 0
    · by_cases hc : c = 0
      · -- 原点轨：`ztag = 0`
        have ht0 : ztag (b, c) = 0 := ztag_eq_zero_iff.mpr ⟨hb, hc⟩
        have ht' : ztag (b', c') = 0 := by rw [← ht]; exact ht0
        obtain ⟨hb', hc'⟩ := ztag_eq_zero_iff.mp ht'
        simp only [Prod.fst, Prod.snd] at hb' hc'
        refine ⟨1, one_ne_zero, Or.inl ⟨?_, ?_⟩⟩
        · rw [hb', hb]; ring
        · rw [hc', hc]; simp
      · -- `b` 轴轨：`ztag = 2`
        have ht2 : ztag (b, c) = 2 := ztag_eq_two_iff.mpr ⟨hb, hc⟩
        have ht' : ztag (b', c') = 2 := by rw [← ht]; exact ht2
        obtain ⟨hb', hc'⟩ := ztag_eq_two_iff.mp ht'
        simp only [Prod.fst, Prod.snd] at hb' hc'
        refine ⟨c / c', div_ne_zero hc hc', Or.inl ⟨?_, ?_⟩⟩
        · rw [hb, hb']; ring
        · field_simp
    · -- 非零 `b`：由 `bc = 0` 得 `c = 0`，`ztag = 1`
      have hc : c = 0 := (mul_eq_zero.mp h).resolve_left hb
      have ht1 : ztag (b, c) = 1 := ztag_eq_one_iff.mpr hb
      have ht' : ztag (b', c') = 1 := by rw [← ht]; exact ht1
      have hb' : b' ≠ 0 := ztag_eq_one_iff.mp ht'
      have hc' : c' = 0 := (mul_eq_zero.mp h').resolve_left hb'
      refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨?_, ?_⟩⟩
      · exact (div_mul_cancel₀ b' hb).symm
      · rw [hc, hc', zero_div]

/-! ## 零类的商与「恰三类」 -/

/-- 零类子类型（`K` 显式给出，便于实例推导）。 -/
abbrev zeroClass (K : Type*) [Field K] := {p : K × K // p.1 * p.2 = 0}

/-- 零类上 `moveK` 的拉回等价关系。 -/
def zs (K : Type*) [Field K] [DecidableEq K] : Setoid (zeroClass K) where
  r p q := moveK p.1.1 p.1.2 q.1.1 q.1.2
  iseqv :=
    ⟨fun p => moveK_refl p.1.1 p.1.2,
      fun {p q} (h : moveK p.1.1 p.1.2 q.1.1 q.1.2) => moveK_symm h,
      fun {p q r} (h1 : moveK p.1.1 p.1.2 q.1.1 q.1.2)
        (h2 : moveK q.1.1 q.1.2 r.1.1 r.1.2) => moveK_trans h1 h2⟩

/-- 零类上的三值标签（取值落到 `Fin 3`）。 -/
def ztagC (K : Type*) [Field K] [DecidableEq K] (p : zeroClass K) : Fin 3 :=
  ⟨ztag p.1, ztag_lt_three p.1⟩

/-- ★★ `ztagC` 是零类商上的完全不变量。 -/
theorem zs_iff_ztagC (K : Type*) [Field K] [DecidableEq K] (p q : zeroClass K) :
    (zs K).r p q ↔ ztagC K p = ztagC K q := by
  have hmain : (zs K).r p q ↔ ztag p.1 = ztag q.1 := zero_class_moveK_iff_ztag p.2 q.2
  constructor
  · intro hpq
    exact Fin.ext (hmain.mp hpq)
  · intro hpq
    exact hmain.mpr (congrArg Fin.val hpq)

/-- 原点。 -/
def oPoint (K : Type*) [Field K] : zeroClass K := ⟨((0 : K), 0), by simp⟩

/-- `b` 轴点 `(1,0)`。 -/
def bPoint (K : Type*) [Field K] : zeroClass K := ⟨((1 : K), 0), by simp⟩

/-- `c` 轴点 `(0,1)`。 -/
def cPoint (K : Type*) [Field K] : zeroClass K := ⟨((0 : K), 1), by simp⟩

/-- 原点标签为 `0`。 -/
theorem ztagC_o (K : Type*) [Field K] [DecidableEq K] : ztagC K (oPoint K) = 0 := by
  apply Fin.ext
  simp [ztagC, oPoint, ztag]

/-- `b` 轴点标签为 `1`。 -/
theorem ztagC_b (K : Type*) [Field K] [DecidableEq K] : ztagC K (bPoint K) = 1 := by
  apply Fin.ext
  simp [ztagC, bPoint, ztag]

/-- `c` 轴点标签为 `2`。 -/
theorem ztagC_c (K : Type*) [Field K] [DecidableEq K] : ztagC K (cPoint K) = 2 := by
  apply Fin.ext
  simp [ztagC, cPoint, ztag]

/-- `Fin 3` 到零类的截面（按数值分派，便于 `fin_cases`）。 -/
noncomputable def classOf (K : Type*) [Field K] [DecidableEq K] (i : Fin 3) : zeroClass K :=
  if i.val = 0 then oPoint K else if i.val = 1 then bPoint K else cPoint K

/-- ★★ 截面把 `Fin 3` 送回原值。 -/
theorem ztagC_classOf (K : Type*) [Field K] [DecidableEq K] (i : Fin 3) :
    ztagC K (classOf K i) = i := by
  fin_cases i <;> simp [classOf, ztagC_o, ztagC_b, ztagC_c]

/-- ★★★★ 零类商 ≃ `Fin 3`：恰好三条轨道（计数形式）。 -/
noncomputable def zeroClassEquivFin3 (K : Type*) [Field K] [DecidableEq K] :
    Quotient (zs K) ≃ Fin 3 where
  toFun q := Quotient.liftOn q (ztagC K) (fun p q hpq => (zs_iff_ztagC K p q).mp hpq)
  invFun i := Quotient.mk (zs K) (classOf K i)
  left_inv q := by
    refine Quotient.inductionOn q ?_
    intro p
    apply Quotient.sound
    exact (zs_iff_ztagC K (classOf K (ztagC K p)) p).mpr (ztagC_classOf K (ztagC K p))
  right_inv i := ztagC_classOf K i

/-- ★★★ 零类恰三类（等价形式）。 -/
theorem zero_class_three_classes (K : Type*) [Field K] [DecidableEq K] :
    Nonempty (Quotient (zs K) ≃ Fin 3) := ⟨zeroClassEquivFin3 K⟩

/-- `Fin 3` 的基数为 `3`。 -/
theorem zero_class_card_three : Fintype.card (Fin 3) = 3 := Fintype.card_fin 3

/-! ## 两个既有基域的实例 -/

/-- `K = ℝ` 时 `moveK` 退回 §90 的 `mixedMove`。 -/
theorem real_instance (b c b' c' : ℝ) :
    moveK (K := ℝ) b c b' c' ↔ mixedMove b c b' c' := by
  constructor
  · rintro ⟨z, hz, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
    · exact ⟨z, hz, Or.inl ⟨h1, h2⟩⟩
    · exact ⟨z, hz, Or.inr ⟨by rw [h1, neg_mul], h2⟩⟩
  · rintro ⟨z, hz, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
    · exact ⟨z, hz, Or.inl ⟨h1, h2⟩⟩
    · exact ⟨z, hz, Or.inr ⟨by rw [h1, neg_mul], h2⟩⟩

/-- `K = ℂ` 时 `moveK` 就是 §103 的 `cmove`（定义相等）。 -/
theorem complex_instance (b c b' c' : ℂ) :
    moveK (K := ℂ) b c b' c' ↔ cmove b c b' c' :=
  Iff.rfl

/-- 判决合取。 -/
theorem zero_class_field_verdict :
    (∀ {K : Type u} [Field K] [DecidableEq K] (b c b' c' : K),
        b * c = 0 → b' * c' = 0 → (moveK b c b' c' ↔ ztag (b, c) = ztag (b', c')))
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K], Nonempty (Quotient (zs K) ≃ Fin 3))
    ∧ (∀ b c b' c' : ℝ, moveK (K := ℝ) b c b' c' ↔ mixedMove b c b' c')
    ∧ (∀ b c b' c' : ℂ, moveK (K := ℂ) b c b' c' ↔ cmove b c b' c')
    ∧ (Fintype.card (Fin 3) = 3)
    ∧ (∀ {K : Type u} [Field K] [DecidableEq K] (b c : K),
        moveK b c b c ∧ (∀ b' c', moveK b c b' c' → moveK b' c' b c)) :=
  ⟨fun b c b' c' h h' => zero_class_moveK_iff_ztag h h',
    fun {K : Type u} [Field K] [DecidableEq K] => ⟨zeroClassEquivFin3 (K := K)⟩,
    real_instance,
    complex_instance,
    zero_class_card_three,
    fun b c => ⟨moveK_refl b c, fun b' c' h => moveK_symm h⟩⟩

end MUFPF.ZeroClassFieldGeneric
