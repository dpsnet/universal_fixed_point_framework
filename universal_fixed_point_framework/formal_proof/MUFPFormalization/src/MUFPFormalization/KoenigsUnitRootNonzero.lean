/-
  MUFPF · 第 349 批：命题 B 的实数域机检化 —— 分子与 `∏(a^k − 1)` 在实轴上无公共零点

  第 347 批把「`cDen` 最小性」拆成两个独立命题：**命题 A**（冗余只落在 `a^{p(n)}` 上，已推到
  `n = 13`）、**命题 B**（`∏_{k=1}^{n−1}(a^k − 1)` 与各阶分子互素）。B 一直只有 sympy 证书
  （`n = 2..13`，`ALL_COPRIME = True`）。本批把 B 的**实数域投影**机检闭掉：

    unitPart a n = 0 → p_nPoly a ≠ 0          （n = 7, 8, …, 13 七阶）

  链条三步，全部机检：
  ① `unitPart a n = 0 → a = 1 ∨ a = −1`（`Finset.prod_eq_zero_iff` 拆因子 ＋ 第 330 批 `real_unitroot`）；
  ② `unitPart a n = 0 ↔ (a = 1 ∨ a = −1)`（`n ≥ 3` 档补反向，`m = 0` 给 `a − 1`、`m = 1` 给 `a² − 1`）——
     即 `∏_{k=1}^{n−1}(a^k − 1)` 在实轴上的零点集**恰是** `{±1}`；
  ③ 七个分子在 `±1` 处的取值全部非零（`norm_num` 逐阶直接算，不引用任何外部数字）。

  工程引擎一条：`ne_zero_at_unitroot`（任意 `f : ℝ → ℝ`，只要 `f 1 ≠ 0`、`f (−1) ≠ 0`，则
  `a^k = 1`（`k ≥ 1`）处 `f a ≠ 0`）——把「单位根 ⇒ ±1」这件事与「具体多项式」解耦，
  七个分子只是它的实例。

  如实标价（三条，均为**未做**）：
  · 复域 / `ℚ[a]` 上的 `IsCoprime` **未**机检，两条独立障碍：① 本库的 `p_nPoly` 是函数 `ℝ → ℝ`
    而非 `Polynomial ℚ` 元素，升级需并行构造同系数多项式（同一事实两处手写，第 344 批已为此付过一次账）；
    ② mathlib 的 `Polynomial.isCoprime_iff_aeval_ne_zero_of_isAlgClosed`
    （`Mathlib/FieldTheory/IsAlgClosed/Basic.lean` L251）等价于「对 `ℂ` 上**全部** `k` 次单位根
    验证 `P(ζ) ≠ 0`」，而本批只拿到 `±1`，故 `k ≥ 3` 的复档在本批方法内不可达。
  · 覆盖只到有命名多项式 def 的七阶（`n = 2..6` 无 `p2Poly..p6Poly`；`n = 6` 的分子以
    内联形式写在 `s6Closed` 里）。
  · 本批不涉及 `cDen` 数值，不改第 347/348 批的任何判决。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsThirteenth

namespace MUFPF.KoenigsUnitRootNonzero

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth
open MUFPF.KoenigsTenth MUFPF.KoenigsEleventh MUFPF.KoenigsTwelfth MUFPF.KoenigsThirteenth
open MUFPF.KoenigsDenomMinimal MUFPF.KoenigsRealTrichotomy

/-- **引擎**：`f` 在 `±1` 非零 ⟹ `f` 在任何实单位根上非零（`k ≥ 1`）。 -/
theorem ne_zero_at_unitroot (f : ℝ → ℝ) (h1 : f 1 ≠ 0) (hm : f (-1) ≠ 0)
    {k : ℕ} (hk : 1 ≤ k) {a : ℝ} (h : a ^ k = 1) : f a ≠ 0 := by
  rcases real_unitroot a hk h with rfl | rfl
  · exact h1
  · exact hm

/-- `unitPart` 的零点只可能在 `±1`：乘积为零 ⟹ 某个因子 `a^{m+1} − 1` 为零 ⟹ `a` 是实单位根。 -/
theorem unitPart_zero_imp_pm_one (a : ℝ) (n : ℕ) (h : unitPart a n = 0) :
    a = 1 ∨ a = -1 := by
  unfold unitPart at h
  obtain ⟨m, -, h0⟩ := Finset.prod_eq_zero_iff.mp h
  have hpow : a ^ (m + 1) = 1 := sub_eq_zero.mp h0
  exact real_unitroot a (Nat.succ_le_succ (Nat.zero_le m)) hpow

/-- **`unitPart` 的零点集恰是 `{±1}`**（`n ≥ 3` 档；`n = 2` 只有 `a = 1`）。 -/
theorem unitPart_zero_iff (a : ℝ) (n : ℕ) (hn : 3 ≤ n) :
    unitPart a n = 0 ↔ a = 1 ∨ a = -1 := by
  constructor
  · intro h
    exact unitPart_zero_imp_pm_one a n h
  · rintro (h | h)
    · subst h
      refine Finset.prod_eq_zero_iff.mpr ⟨0, ?_, ?_⟩
      · simp only [Finset.mem_range]
        omega
      · simp
    · subst h
      refine Finset.prod_eq_zero_iff.mpr ⟨1, ?_, ?_⟩
      · simp only [Finset.mem_range]
        omega
      · norm_num

/-- 第七阶分子在 `±1` 处非零。 -/
theorem p7Poly_ne_zero_at_pm_one : p7Poly 1 ≠ 0 ∧ p7Poly (-1) ≠ 0 := by
  constructor <;> · unfold p7Poly; norm_num

/-- 第八阶分子在 `±1` 处非零。 -/
theorem p8Poly_ne_zero_at_pm_one : p8Poly 1 ≠ 0 ∧ p8Poly (-1) ≠ 0 := by
  constructor <;> · unfold p8Poly; norm_num

/-- 第九阶分子在 `±1` 处非零。 -/
theorem p9Poly_ne_zero_at_pm_one : p9Poly 1 ≠ 0 ∧ p9Poly (-1) ≠ 0 := by
  constructor <;> · unfold p9Poly; norm_num

/-- 第十阶分子在 `±1` 处非零。 -/
theorem p10Poly_ne_zero_at_pm_one : p10Poly 1 ≠ 0 ∧ p10Poly (-1) ≠ 0 := by
  constructor <;> · unfold p10Poly; norm_num

/-- 第十一阶分子在 `±1` 处非零。 -/
theorem p11Poly_ne_zero_at_pm_one : p11Poly 1 ≠ 0 ∧ p11Poly (-1) ≠ 0 := by
  constructor <;> · unfold p11Poly; norm_num

/-- 第十二阶分子在 `±1` 处非零。 -/
theorem p12Poly_ne_zero_at_pm_one : p12Poly 1 ≠ 0 ∧ p12Poly (-1) ≠ 0 := by
  constructor <;> · unfold p12Poly; norm_num

/-- 第十三阶分子在 `±1` 处非零。 -/
theorem p13Poly_ne_zero_at_pm_one : p13Poly 1 ≠ 0 ∧ p13Poly (-1) ≠ 0 := by
  constructor <;> · unfold p13Poly; norm_num

/-- 第七阶：分子在任意实单位根上非零。 -/
theorem p7Poly_ne_zero_at_unitroot (a : ℝ) {k : ℕ} (hk : 1 ≤ k) (h : a ^ k = 1) :
    p7Poly a ≠ 0 :=
  ne_zero_at_unitroot p7Poly p7Poly_ne_zero_at_pm_one.1 p7Poly_ne_zero_at_pm_one.2 hk h

/-- 第八阶：分子在任意实单位根上非零。 -/
theorem p8Poly_ne_zero_at_unitroot (a : ℝ) {k : ℕ} (hk : 1 ≤ k) (h : a ^ k = 1) :
    p8Poly a ≠ 0 :=
  ne_zero_at_unitroot p8Poly p8Poly_ne_zero_at_pm_one.1 p8Poly_ne_zero_at_pm_one.2 hk h

/-- 第九阶：分子在任意实单位根上非零。 -/
theorem p9Poly_ne_zero_at_unitroot (a : ℝ) {k : ℕ} (hk : 1 ≤ k) (h : a ^ k = 1) :
    p9Poly a ≠ 0 :=
  ne_zero_at_unitroot p9Poly p9Poly_ne_zero_at_pm_one.1 p9Poly_ne_zero_at_pm_one.2 hk h

/-- 第十阶：分子在任意实单位根上非零。 -/
theorem p10Poly_ne_zero_at_unitroot (a : ℝ) {k : ℕ} (hk : 1 ≤ k) (h : a ^ k = 1) :
    p10Poly a ≠ 0 :=
  ne_zero_at_unitroot p10Poly p10Poly_ne_zero_at_pm_one.1 p10Poly_ne_zero_at_pm_one.2 hk h

/-- 第十一阶：分子在任意实单位根上非零。 -/
theorem p11Poly_ne_zero_at_unitroot (a : ℝ) {k : ℕ} (hk : 1 ≤ k) (h : a ^ k = 1) :
    p11Poly a ≠ 0 :=
  ne_zero_at_unitroot p11Poly p11Poly_ne_zero_at_pm_one.1 p11Poly_ne_zero_at_pm_one.2 hk h

/-- 第十二阶：分子在任意实单位根上非零。 -/
theorem p12Poly_ne_zero_at_unitroot (a : ℝ) {k : ℕ} (hk : 1 ≤ k) (h : a ^ k = 1) :
    p12Poly a ≠ 0 :=
  ne_zero_at_unitroot p12Poly p12Poly_ne_zero_at_pm_one.1 p12Poly_ne_zero_at_pm_one.2 hk h

/-- 第十三阶：分子在任意实单位根上非零。 -/
theorem p13Poly_ne_zero_at_unitroot (a : ℝ) {k : ℕ} (hk : 1 ≤ k) (h : a ^ k = 1) :
    p13Poly a ≠ 0 :=
  ne_zero_at_unitroot p13Poly p13Poly_ne_zero_at_pm_one.1 p13Poly_ne_zero_at_pm_one.2 hk h

/-- **命题 B（实数域，第七阶）**：`∏(a^k − 1)` 的零点不是分子的零点。 -/
theorem propB_real_seven (a : ℝ) (h : unitPart a 7 = 0) : p7Poly a ≠ 0 := by
  rcases unitPart_zero_imp_pm_one a 7 h with rfl | rfl
  · exact p7Poly_ne_zero_at_pm_one.1
  · exact p7Poly_ne_zero_at_pm_one.2

/-- **命题 B（实数域，第八阶）**。 -/
theorem propB_real_eight (a : ℝ) (h : unitPart a 8 = 0) : p8Poly a ≠ 0 := by
  rcases unitPart_zero_imp_pm_one a 8 h with rfl | rfl
  · exact p8Poly_ne_zero_at_pm_one.1
  · exact p8Poly_ne_zero_at_pm_one.2

/-- **命题 B（实数域，第九阶）**。 -/
theorem propB_real_nine (a : ℝ) (h : unitPart a 9 = 0) : p9Poly a ≠ 0 := by
  rcases unitPart_zero_imp_pm_one a 9 h with rfl | rfl
  · exact p9Poly_ne_zero_at_pm_one.1
  · exact p9Poly_ne_zero_at_pm_one.2

/-- **命题 B（实数域，第十阶）**。 -/
theorem propB_real_ten (a : ℝ) (h : unitPart a 10 = 0) : p10Poly a ≠ 0 := by
  rcases unitPart_zero_imp_pm_one a 10 h with rfl | rfl
  · exact p10Poly_ne_zero_at_pm_one.1
  · exact p10Poly_ne_zero_at_pm_one.2

/-- **命题 B（实数域，第十一阶）**。 -/
theorem propB_real_eleven (a : ℝ) (h : unitPart a 11 = 0) : p11Poly a ≠ 0 := by
  rcases unitPart_zero_imp_pm_one a 11 h with rfl | rfl
  · exact p11Poly_ne_zero_at_pm_one.1
  · exact p11Poly_ne_zero_at_pm_one.2

/-- **命题 B（实数域，第十二阶）**。 -/
theorem propB_real_twelve (a : ℝ) (h : unitPart a 12 = 0) : p12Poly a ≠ 0 := by
  rcases unitPart_zero_imp_pm_one a 12 h with rfl | rfl
  · exact p12Poly_ne_zero_at_pm_one.1
  · exact p12Poly_ne_zero_at_pm_one.2

/-- **命题 B（实数域，第十三阶）**。 -/
theorem propB_real_thirteen (a : ℝ) (h : unitPart a 13 = 0) : p13Poly a ≠ 0 := by
  rcases unitPart_zero_imp_pm_one a 13 h with rfl | rfl
  · exact p13Poly_ne_zero_at_pm_one.1
  · exact p13Poly_ne_zero_at_pm_one.2

/-- 打包判决：零点集恰为 `{±1}` ＋ 七阶命题 B ＋ 单位根引擎的七阶实例。 -/
theorem propB_real_verdict :
    (∀ a : ℝ, ∀ n : ℕ, unitPart a n = 0 → a = 1 ∨ a = -1) ∧
      (∀ a : ℝ, ∀ n : ℕ, 3 ≤ n → (unitPart a n = 0 ↔ a = 1 ∨ a = -1)) ∧
      (∀ a : ℝ, unitPart a 7 = 0 → p7Poly a ≠ 0) ∧
      (∀ a : ℝ, unitPart a 8 = 0 → p8Poly a ≠ 0) ∧
      (∀ a : ℝ, unitPart a 9 = 0 → p9Poly a ≠ 0) ∧
      (∀ a : ℝ, unitPart a 10 = 0 → p10Poly a ≠ 0) ∧
      (∀ a : ℝ, unitPart a 11 = 0 → p11Poly a ≠ 0) ∧
      (∀ a : ℝ, unitPart a 12 = 0 → p12Poly a ≠ 0) ∧
      (∀ a : ℝ, unitPart a 13 = 0 → p13Poly a ≠ 0) ∧
      (∀ a : ℝ, ∀ k : ℕ, 1 ≤ k → a ^ k = 1 → p13Poly a ≠ 0) :=
  ⟨fun a n h => unitPart_zero_imp_pm_one a n h,
    fun a n hn => unitPart_zero_iff a n hn,
    fun a h => propB_real_seven a h,
    fun a h => propB_real_eight a h,
    fun a h => propB_real_nine a h,
    fun a h => propB_real_ten a h,
    fun a h => propB_real_eleven a h,
    fun a h => propB_real_twelve a h,
    fun a h => propB_real_thirteen a h,
    fun a _k hk h => p13Poly_ne_zero_at_unitroot a hk h⟩

end MUFPF.KoenigsUnitRootNonzero
