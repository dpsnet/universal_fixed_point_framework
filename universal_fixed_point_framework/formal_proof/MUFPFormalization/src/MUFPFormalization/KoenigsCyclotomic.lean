/-
  MUFPF · 第 368 批：`P₁₁` 的复域障碍逐因子排除（`Φ_d ∤ P₁₁`，`d = 1 … 10`）

  第 367 批把实域格彻底关掉：`X^k − 1` 在 ℝ 上的根只有 `±1`，且 `X − 1 ∣ X^k − 1`，
  故 `∀k, X^k − 1 ∤ P ⟺ P(1) ≠ 0`。剩下的障碍全在复域：`X^k − 1` 的非实单位根。

  本批做两件事。

  ① **把 §286 递推变成一条独立重算通道**：

       num_m = −Σ_{n=⌈m/2⌉}^{m−1} num_n · C(n, m−n) · a^{2n−m} · b^{m−n} · ∏_{k=n+1}^{m−1}(a^k − a)

     用整数算术从 `num_1 = 1` 起逐阶重建（`num_m = s_m · cDen a m`），`m = 7 … 13` 与已入库 Lean
     转录（`p7Poly` … `p13Poly`）**逐项全等**：`ALL_MATCH_7_13 = True`，含
     `s_m(2,1) = (−1)^{m+1}/m`（`m = 2 … 13` 十二档）的自检。据此写出 `p11Q : ℚ[X]`（非转录），
     并以 `p11Q_map` 与第 366 批的 `p11P : ℝ[X]` 对钉。

  ② **逐个排除 `d` 阶本原单位根障碍**：给出 `Φ_d` 的显式因子（`Φ_d ∣ X^d − 1` 逐档机检），
     再给每个 `d` 一条除法证书 `p11Q = Φ_d · 商_d + 余_d`（`余_d ≠ 0`、`deg 余_d < deg Φ_d`），
     从而 `¬ Φ_d ∣ p11Q`（`d = 1 … 10` 全档）。

  为什么这不是「把实域再证一遍」：`Φ_d`（`d ≥ 3`）在 ℝ 上没有实根，但在 `ℚ[X]` 上不可约，
  而 `X^k − 1 = ∏_{d ∣ k} Φ_d`。于是 `Φ_d` 就是 `P₁₁` 与 `X^k − 1`（`d ∣ k`）之间**唯一还可能存在**
  的公因子形状。本批把它们的余数全钉成非零小多项式，即把 `P₁₁` 与「一切阶数 ≤ 10 的单位根」
  的接触面清空。装配成 `IsCoprime (X^k − 1) P₁₁` 的那一半（`prod_cyclotomic_eq_X_pow_sub_one`
  ＋ `cyclotomic.isCoprime_rat` ＋ `IsCoprime.prod_left` ＋ `IsCoprime.map`）留作下一批。

  诚实边界（五条）：
  1. 只覆盖 `P₁₁` 一个多项式；`d ≤ 10` 只覆盖 `k ≤ 10`（仅当 `d ∣ k` 时 `Φ_d` 才是 `X^k − 1` 的因子，
     而 `d ∣ k` 蕴 `d ≤ k`）。`P₁₂`／`P₁₃` 的同型工作未做。
  2. `Φ_d = cyclotomic d ℚ` 的识别本批未做，模块里用的是显式多项式；识别留待下一批
     （`d = 2,3,5,7` 走 `cyclotomic_prime`，`d = 4,8,9` 走 `cyclotomic_prime_pow`，`d = 6,10` 另需技巧）。
  3. `p11Q` 与 `p11P` 的一致性只由 `p11Q_map` 一条桥保证。递推通道与转录通道的算术完全独立，
     但两条通道都源自同一套 §286 递推口径，若递推式本身有系统性错误两者会一起错——
     `s_m(2,1) = (−1)^{m+1}/m` 十二档自检是对这条口径的唯一独立外部见证。
  4. 除法证书只证明「余数非零」，不证明余数「最小」；`余_d` 的系数大小无结构意义。
  5. 复域仍未出现：本批全部在 `ℚ[X]` 上做，`a` 的取值域仍是 ℝ。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsPolyCoeffs

namespace MUFPF.KoenigsCyclotomic

open Polynomial
open MUFPF.KoenigsPolyCoeffs

set_option maxRecDepth 10000

/-! ## 一、`P₁₁` 的 `ℚ` 版本（由 §286 递推独立重算，非转录） -/

/-- `P₁₁` 的 `ℚ` 版本：37 项、常数项 `3`、只缺 `a^36`。系数由 §286 递推从 `num_1 = 1`
逐阶重建后按 `4 a⁸ b¹⁰` 归一，与第 344 批的 sympy 转录逐项一致。 -/
noncomputable def p11Q : Polynomial ℚ :=
    4199 * X ^ 37 +
    1768 * X ^ 35 +
    4641 * X ^ 34 +
    8541 * X ^ 33 +
    13000 * X ^ 32 +
    18694 * X ^ 31 +
    22893 * X ^ 30 +
    27807 * X ^ 29 +
    30251 * X ^ 28 +
    36933 * X ^ 27 +
    48347 * X ^ 26 +
    59242 * X ^ 25 +
    61330 * X ^ 24 +
    63219 * X ^ 23 +
    60319 * X ^ 22 +
    59086 * X ^ 21 +
    57890 * X ^ 20 +
    58183 * X ^ 19 +
    56495 * X ^ 18 +
    49276 * X ^ 17 +
    40485 * X ^ 16 +
    30892 * X ^ 15 +
    25295 * X ^ 14 +
    20135 * X ^ 13 +
    16285 * X ^ 12 +
    12518 * X ^ 11 +
    8238 * X ^ 10 +
    4639 * X ^ 9 +
    2839 * X ^ 8 +
    1567 * X ^ 7 +
    1257 * X ^ 6 +
    616 * X ^ 5 +
    217 * X ^ 4 +
    56 * X ^ 3 +
    35 * X ^ 2 +
    9 * X +
    3

/-- `p11Q` 的次数：`37`。 -/
theorem p11Q_natDegree : p11Q.natDegree = 37 := by
  unfold p11Q
  compute_degree!

/-- 递推通道与转录通道对钉：`p11Q` 经 `ℚ → ℝ` 映射后逐项等于 `p11P`。 -/
theorem p11Q_map : p11Q.map (algebraMap ℚ ℝ) = p11P := by
  unfold p11Q p11P
  simp only [← Polynomial.C_ofNat, Polynomial.map_add, Polynomial.map_mul,
    Polynomial.map_pow, Polynomial.map_X, Polynomial.map_C]
  norm_num

/-! ## 二、`Φ_d` 的显式因子（`d = 1 … 10`） -/

/-- `Φ_1`：`1` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi1 : Polynomial ℚ :=
    X -
    1

theorem phi1_natDegree : phi1.natDegree = 1 := by
  unfold phi1
  compute_degree!

/-- `Φ_2`：`2` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi2 : Polynomial ℚ :=
    X +
    1

theorem phi2_natDegree : phi2.natDegree = 1 := by
  unfold phi2
  compute_degree!

/-- `Φ_3`：`3` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi3 : Polynomial ℚ :=
    X ^ 2 +
    X +
    1

theorem phi3_natDegree : phi3.natDegree = 2 := by
  unfold phi3
  compute_degree!

/-- `Φ_4`：`4` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi4 : Polynomial ℚ :=
    X ^ 2 +
    1

theorem phi4_natDegree : phi4.natDegree = 2 := by
  unfold phi4
  compute_degree!

/-- `Φ_5`：`5` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi5 : Polynomial ℚ :=
    X ^ 4 +
    X ^ 3 +
    X ^ 2 +
    X +
    1

theorem phi5_natDegree : phi5.natDegree = 4 := by
  unfold phi5
  compute_degree!

/-- `Φ_6`：`6` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi6 : Polynomial ℚ :=
    X ^ 2 -
    X +
    1

theorem phi6_natDegree : phi6.natDegree = 2 := by
  unfold phi6
  compute_degree!

/-- `Φ_7`：`7` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi7 : Polynomial ℚ :=
    X ^ 6 +
    X ^ 5 +
    X ^ 4 +
    X ^ 3 +
    X ^ 2 +
    X +
    1

theorem phi7_natDegree : phi7.natDegree = 6 := by
  unfold phi7
  compute_degree!

/-- `Φ_8`：`8` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi8 : Polynomial ℚ :=
    X ^ 4 +
    1

theorem phi8_natDegree : phi8.natDegree = 4 := by
  unfold phi8
  compute_degree!

/-- `Φ_9`：`9` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi9 : Polynomial ℚ :=
    X ^ 6 +
    X ^ 3 +
    1

theorem phi9_natDegree : phi9.natDegree = 6 := by
  unfold phi9
  compute_degree!

/-- `Φ_10`：`10` 阶本原单位根的极小多项式（显式展开）。 -/
noncomputable def phi10 : Polynomial ℚ :=
    X ^ 4 -
    X ^ 3 +
    X ^ 2 -
    X +
    1

theorem phi10_natDegree : phi10.natDegree = 4 := by
  unfold phi10
  compute_degree!

/-! ## 三、`Φ_d ∣ X^d − 1` 的逐档机检 -/

/-- `Φ_1 ∣ X^1 − 1`（给出显式余因子）。 -/
theorem phi1_dvd_pow : phi1 ∣ X ^ 1 - 1 := by
  refine ⟨1, ?_⟩
  unfold phi1
  ring

/-- `Φ_2 ∣ X^2 − 1`（给出显式余因子）。 -/
theorem phi2_dvd_pow : phi2 ∣ X ^ 2 - 1 := by
  refine ⟨X - 1, ?_⟩
  unfold phi2
  ring

/-- `Φ_3 ∣ X^3 − 1`（给出显式余因子）。 -/
theorem phi3_dvd_pow : phi3 ∣ X ^ 3 - 1 := by
  refine ⟨X - 1, ?_⟩
  unfold phi3
  ring

/-- `Φ_4 ∣ X^4 − 1`（给出显式余因子）。 -/
theorem phi4_dvd_pow : phi4 ∣ X ^ 4 - 1 := by
  refine ⟨X ^ 2 - 1, ?_⟩
  unfold phi4
  ring

/-- `Φ_5 ∣ X^5 − 1`（给出显式余因子）。 -/
theorem phi5_dvd_pow : phi5 ∣ X ^ 5 - 1 := by
  refine ⟨X - 1, ?_⟩
  unfold phi5
  ring

/-- `Φ_6 ∣ X^6 − 1`（给出显式余因子）。 -/
theorem phi6_dvd_pow : phi6 ∣ X ^ 6 - 1 := by
  refine ⟨(X ^ 2 - 1) * phi3, ?_⟩
  unfold phi6 phi3
  ring

/-- `Φ_7 ∣ X^7 − 1`（给出显式余因子）。 -/
theorem phi7_dvd_pow : phi7 ∣ X ^ 7 - 1 := by
  refine ⟨X - 1, ?_⟩
  unfold phi7
  ring

/-- `Φ_8 ∣ X^8 − 1`（给出显式余因子）。 -/
theorem phi8_dvd_pow : phi8 ∣ X ^ 8 - 1 := by
  refine ⟨X ^ 4 - 1, ?_⟩
  unfold phi8
  ring

/-- `Φ_9 ∣ X^9 − 1`（给出显式余因子）。 -/
theorem phi9_dvd_pow : phi9 ∣ X ^ 9 - 1 := by
  refine ⟨X ^ 3 - 1, ?_⟩
  unfold phi9
  ring

/-- `Φ_10 ∣ X^10 − 1`（给出显式余因子）。 -/
theorem phi10_dvd_pow : phi10 ∣ X ^ 10 - 1 := by
  refine ⟨phi5 * (X ^ 2 - 1), ?_⟩
  unfold phi10 phi5
  ring

/-! ## 四、除法证书：`p11Q = Φ_d · 商_d + 余_d` -/

/-- 若 `p = q * s + r`，`q ≠ 0`，`r ≠ 0` 且 `deg r < deg q`，则 `q ∤ p`。
（`q ∣ p` 蕴 `q ∣ r`，而主机除零时 `deg q ≤ deg r`。） -/
theorem not_dvd_of_eq_mul_add {p q s r : Polynomial ℚ} (h : p = q * s + r) (_hq : q ≠ 0)
    (hr : r ≠ 0) (hdeg : r.natDegree < q.natDegree) : ¬ q ∣ p := by
  rintro ⟨c, hc⟩
  have hqr : q ∣ r := by
    have hrw : r = p - q * s := by rw [h]; ring
    rw [hrw]
    exact dvd_sub ⟨c, hc⟩ (dvd_mul_right q s)
  have hle := Polynomial.natDegree_le_of_dvd hqr hr
  omega

/-- 次数为正蕴非零。 -/
theorem ne_zero_of_natDegree_pos {p : Polynomial ℚ} (h : 0 < p.natDegree) : p ≠ 0 := by
  intro h0
  rw [h0] at h
  simp at h

/-- `p11Q / Φ_1` 的商。 -/
noncomputable def quot1 : Polynomial ℚ :=
    4199 * X ^ 36 +
    4199 * X ^ 35 +
    5967 * X ^ 34 +
    10608 * X ^ 33 +
    19149 * X ^ 32 +
    32149 * X ^ 31 +
    50843 * X ^ 30 +
    73736 * X ^ 29 +
    101543 * X ^ 28 +
    131794 * X ^ 27 +
    168727 * X ^ 26 +
    217074 * X ^ 25 +
    276316 * X ^ 24 +
    337646 * X ^ 23 +
    400865 * X ^ 22 +
    461184 * X ^ 21 +
    520270 * X ^ 20 +
    578160 * X ^ 19 +
    636343 * X ^ 18 +
    692838 * X ^ 17 +
    742114 * X ^ 16 +
    782599 * X ^ 15 +
    813491 * X ^ 14 +
    838786 * X ^ 13 +
    858921 * X ^ 12 +
    875206 * X ^ 11 +
    887724 * X ^ 10 +
    895962 * X ^ 9 +
    900601 * X ^ 8 +
    903440 * X ^ 7 +
    905007 * X ^ 6 +
    906264 * X ^ 5 +
    906880 * X ^ 4 +
    907097 * X ^ 3 +
    907153 * X ^ 2 +
    907188 * X +
    907197

/-- `p11Q` 模 `Φ_1` 的余。 -/
noncomputable def rem1 : Polynomial ℚ :=
    907200

/-- 除法证书：`p11Q = Φ_1 · 商_1 + 余_1`。 -/
theorem div_cert_1 : p11Q = phi1 * quot1 + rem1 := by
  unfold p11Q phi1 quot1 rem1
  ring

theorem rem1_natDegree : rem1.natDegree = 0 := by
  unfold rem1
  compute_degree!

/-- `p11Q / Φ_2` 的商。 -/
noncomputable def quot2 : Polynomial ℚ :=
    4199 * X ^ 36 -
    4199 * X ^ 35 +
    5967 * X ^ 34 -
    1326 * X ^ 33 +
    9867 * X ^ 32 +
    3133 * X ^ 31 +
    15561 * X ^ 30 +
    7332 * X ^ 29 +
    20475 * X ^ 28 +
    9776 * X ^ 27 +
    27157 * X ^ 26 +
    21190 * X ^ 25 +
    38052 * X ^ 24 +
    23278 * X ^ 23 +
    39941 * X ^ 22 +
    20378 * X ^ 21 +
    38708 * X ^ 20 +
    19182 * X ^ 19 +
    39001 * X ^ 18 +
    17494 * X ^ 17 +
    31782 * X ^ 16 +
    8703 * X ^ 15 +
    22189 * X ^ 14 +
    3106 * X ^ 13 +
    17029 * X ^ 12 -
    744 * X ^ 11 +
    13262 * X ^ 10 -
    5024 * X ^ 9 +
    9663 * X ^ 8 -
    6824 * X ^ 7 +
    8391 * X ^ 6 -
    7134 * X ^ 5 +
    7750 * X ^ 4 -
    7533 * X ^ 3 +
    7589 * X ^ 2 -
    7554 * X +
    7563

/-- `p11Q` 模 `Φ_2` 的余。 -/
noncomputable def rem2 : Polynomial ℚ :=
    -7560

/-- 除法证书：`p11Q = Φ_2 · 商_2 + 余_2`。 -/
theorem div_cert_2 : p11Q = phi2 * quot2 + rem2 := by
  unfold p11Q phi2 quot2 rem2
  ring

theorem rem2_natDegree : rem2.natDegree = 0 := by
  unfold rem2
  compute_degree!

/-- `p11Q / Φ_3` 的商。 -/
noncomputable def quot3 : Polynomial ℚ :=
    4199 * X ^ 35 -
    4199 * X ^ 34 +
    1768 * X ^ 33 +
    7072 * X ^ 32 -
    299 * X ^ 31 +
    6227 * X ^ 30 +
    12766 * X ^ 29 +
    3900 * X ^ 28 +
    11141 * X ^ 27 +
    15210 * X ^ 26 +
    10582 * X ^ 25 +
    22555 * X ^ 24 +
    26105 * X ^ 23 +
    12670 * X ^ 22 +
    24444 * X ^ 21 +
    23205 * X ^ 20 +
    11437 * X ^ 19 +
    23248 * X ^ 18 +
    23498 * X ^ 17 +
    9749 * X ^ 16 +
    16029 * X ^ 15 +
    14707 * X ^ 14 +
    156 * X ^ 13 +
    10432 * X ^ 12 +
    9547 * X ^ 11 -
    3694 * X ^ 10 +
    6665 * X ^ 9 +
    5267 * X ^ 8 -
    7293 * X ^ 7 +
    4865 * X ^ 6 +
    3995 * X ^ 5 -
    7603 * X ^ 4 +
    4224 * X ^ 3 +
    3596 * X ^ 2 -
    7764 * X +
    4203

/-- `p11Q` 模 `Φ_3` 的余。 -/
noncomputable def rem3 : Polynomial ℚ :=
    3570 * X -
    4200

/-- 除法证书：`p11Q = Φ_3 · 商_3 + 余_3`。 -/
theorem div_cert_3 : p11Q = phi3 * quot3 + rem3 := by
  unfold p11Q phi3 quot3 rem3
  ring

theorem rem3_natDegree : rem3.natDegree = 1 := by
  unfold rem3
  compute_degree!

/-- `p11Q / Φ_4` 的商。 -/
noncomputable def quot4 : Polynomial ℚ :=
    4199 * X ^ 35 -
    2431 * X ^ 33 +
    4641 * X ^ 32 +
    10972 * X ^ 31 +
    8359 * X ^ 30 +
    7722 * X ^ 29 +
    14534 * X ^ 28 +
    20085 * X ^ 27 +
    15717 * X ^ 26 +
    16848 * X ^ 25 +
    32630 * X ^ 24 +
    42394 * X ^ 23 +
    28700 * X ^ 22 +
    20825 * X ^ 21 +
    31619 * X ^ 20 +
    38261 * X ^ 19 +
    26271 * X ^ 18 +
    19922 * X ^ 17 +
    30224 * X ^ 16 +
    29354 * X ^ 15 +
    10261 * X ^ 14 +
    1538 * X ^ 13 +
    15034 * X ^ 12 +
    18597 * X ^ 11 +
    1251 * X ^ 10 -
    6079 * X ^ 9 +
    6987 * X ^ 8 +
    10718 * X ^ 7 -
    4148 * X ^ 6 -
    9151 * X ^ 5 +
    5405 * X ^ 4 +
    9767 * X ^ 3 -
    5188 * X ^ 2 -
    9711 * X +
    5223

/-- `p11Q` 模 `Φ_4` 的余。 -/
noncomputable def rem4 : Polynomial ℚ :=
    9720 * X -
    5220

/-- 除法证书：`p11Q = Φ_4 · 商_4 + 余_4`。 -/
theorem div_cert_4 : p11Q = phi4 * quot4 + rem4 := by
  unfold p11Q phi4 quot4 rem4
  ring

theorem rem4_natDegree : rem4.natDegree = 1 := by
  unfold rem4
  compute_degree!

/-- `p11Q / Φ_5` 的商。 -/
noncomputable def quot5 : Polynomial ℚ :=
    4199 * X ^ 33 -
    4199 * X ^ 32 +
    1768 * X ^ 31 +
    2873 * X ^ 30 +
    3900 * X ^ 29 +
    8658 * X ^ 28 +
    1495 * X ^ 27 +
    5967 * X ^ 26 +
    7787 * X ^ 25 +
    6344 * X ^ 24 +
    15340 * X ^ 23 +
    12909 * X ^ 22 +
    16862 * X ^ 21 +
    9875 * X ^ 20 +
    8233 * X ^ 19 +
    12440 * X ^ 18 +
    11676 * X ^ 17 +
    15666 * X ^ 16 +
    10168 * X ^ 15 +
    6545 * X ^ 14 +
    5221 * X ^ 13 +
    2885 * X ^ 12 +
    6073 * X ^ 11 +
    4571 * X ^ 10 +
    1385 * X ^ 9 +
    1371 * X ^ 8 -
    882 * X ^ 7 +
    1793 * X ^ 6 +
    972 * X ^ 5 -
    415 * X ^ 4 +
    99 * X ^ 3 -
    1192 * X ^ 2 +
    1152 * X +
    573

/-- `p11Q` 模 `Φ_5` 的余。 -/
noncomputable def rem5 : Polynomial ℚ :=
    -576 * X ^ 3 -
    498 * X ^ 2 -
    1716 * X -
    570

/-- 除法证书：`p11Q = Φ_5 · 商_5 + 余_5`。 -/
theorem div_cert_5 : p11Q = phi5 * quot5 + rem5 := by
  unfold p11Q phi5 quot5 rem5
  ring

theorem rem5_natDegree : rem5.natDegree = 3 := by
  unfold rem5
  compute_degree!

/-- `p11Q / Φ_6` 的商。 -/
noncomputable def quot6 : Polynomial ℚ :=
    4199 * X ^ 35 +
    4199 * X ^ 34 +
    1768 * X ^ 33 +
    2210 * X ^ 32 +
    8983 * X ^ 31 +
    19773 * X ^ 30 +
    29484 * X ^ 29 +
    32604 * X ^ 28 +
    30927 * X ^ 27 +
    28574 * X ^ 26 +
    34580 * X ^ 25 +
    54353 * X ^ 24 +
    79015 * X ^ 23 +
    85992 * X ^ 22 +
    70196 * X ^ 21 +
    44523 * X ^ 20 +
    33413 * X ^ 19 +
    46780 * X ^ 18 +
    71550 * X ^ 17 +
    81265 * X ^ 16 +
    58991 * X ^ 15 +
    18211 * X ^ 14 -
    9888 * X ^ 13 -
    2804 * X ^ 12 +
    27219 * X ^ 11 +
    46308 * X ^ 10 +
    31607 * X ^ 9 -
    6463 * X ^ 8 -
    33431 * X ^ 7 -
    24129 * X ^ 6 +
    10869 * X ^ 5 +
    36255 * X ^ 4 +
    26002 * X ^ 3 -
    10036 * X ^ 2 -
    35982 * X -
    25911

/-- `p11Q` 模 `Φ_6` 的余。 -/
noncomputable def rem6 : Polynomial ℚ :=
    10080 * X +
    25914

/-- 除法证书：`p11Q = Φ_6 · 商_6 + 余_6`。 -/
theorem div_cert_6 : p11Q = phi6 * quot6 + rem6 := by
  unfold p11Q phi6 quot6 rem6
  ring

theorem rem6_natDegree : rem6.natDegree = 1 := by
  unfold rem6
  compute_degree!

/-- `p11Q / Φ_7` 的商。 -/
noncomputable def quot7 : Polynomial ℚ :=
    4199 * X ^ 31 -
    4199 * X ^ 30 +
    1768 * X ^ 29 +
    2873 * X ^ 28 +
    3900 * X ^ 27 +
    4459 * X ^ 26 +
    5694 * X ^ 25 +
    8398 * X ^ 24 +
    715 * X ^ 23 +
    4212 * X ^ 22 +
    9555 * X ^ 21 +
    15314 * X ^ 20 +
    15354 * X ^ 19 +
    7782 * X ^ 18 +
    10287 * X ^ 17 -
    2185 * X ^ 16 +
    2979 * X ^ 15 +
    8359 * X ^ 14 +
    15607 * X ^ 13 +
    13666 * X ^ 12 +
    563 * X ^ 11 +
    1496 * X ^ 10 -
    11778 * X ^ 9 -
    2618 * X ^ 8 +
    3199 * X ^ 7 +
    11757 * X ^ 6 +
    9899 * X ^ 5 -
    3717 * X ^ 4 -
    2103 * X ^ 3 -
    13578 * X ^ 2 -
    3890 * X +
    2889

/-- `p11Q` 模 `Φ_7` 的余。 -/
noncomputable def rem7 : Polynomial ℚ :=
    11116 * X ^ 5 +
    20616 * X ^ 4 +
    16738 * X ^ 3 +
    14614 * X ^ 2 +
    1010 * X -
    2886

/-- 除法证书：`p11Q = Φ_7 · 商_7 + 余_7`。 -/
theorem div_cert_7 : p11Q = phi7 * quot7 + rem7 := by
  unfold p11Q phi7 quot7 rem7
  ring

theorem rem7_natDegree : rem7.natDegree = 5 := by
  unfold rem7
  compute_degree!

/-- `p11Q / Φ_8` 的商。 -/
noncomputable def quot8 : Polynomial ℚ :=
    4199 * X ^ 33 +
    1768 * X ^ 31 +
    4641 * X ^ 30 +
    4342 * X ^ 29 +
    13000 * X ^ 28 +
    16926 * X ^ 27 +
    18252 * X ^ 26 +
    23465 * X ^ 25 +
    17251 * X ^ 24 +
    20007 * X ^ 23 +
    30095 * X ^ 22 +
    35777 * X ^ 21 +
    44079 * X ^ 20 +
    43212 * X ^ 19 +
    30224 * X ^ 18 +
    23309 * X ^ 17 +
    13811 * X ^ 16 +
    14971 * X ^ 15 +
    26271 * X ^ 14 +
    25967 * X ^ 13 +
    26674 * X ^ 12 +
    15921 * X ^ 11 -
    976 * X ^ 10 -
    5832 * X ^ 9 -
    10389 * X ^ 8 -
    3403 * X ^ 7 +
    9214 * X ^ 6 +
    10471 * X ^ 5 +
    13228 * X ^ 4 +
    4970 * X ^ 3 -
    7957 * X ^ 2 -
    9855 * X -
    13011

/-- `p11Q` 模 `Φ_8` 的余。 -/
noncomputable def rem8 : Polynomial ℚ :=
    -4914 * X ^ 3 +
    7992 * X ^ 2 +
    9864 * X +
    13014

/-- 除法证书：`p11Q = Φ_8 · 商_8 + 余_8`。 -/
theorem div_cert_8 : p11Q = phi8 * quot8 + rem8 := by
  unfold p11Q phi8 quot8 rem8
  ring

theorem rem8_natDegree : rem8.natDegree = 3 := by
  unfold rem8
  compute_degree!

/-- `p11Q / Φ_9` 的商。 -/
noncomputable def quot9 : Polynomial ℚ :=
    4199 * X ^ 31 +
    1768 * X ^ 29 +
    442 * X ^ 28 +
    8541 * X ^ 27 +
    11232 * X ^ 26 +
    14053 * X ^ 25 +
    14352 * X ^ 24 +
    14807 * X ^ 23 +
    15756 * X ^ 22 +
    14040 * X ^ 21 +
    22308 * X ^ 20 +
    29433 * X ^ 19 +
    32938 * X ^ 18 +
    26104 * X ^ 17 +
    15130 * X ^ 16 +
    12108 * X ^ 15 +
    9478 * X ^ 14 +
    13620 * X ^ 13 +
    11449 * X ^ 12 +
    13694 * X ^ 11 +
    11735 * X ^ 10 +
    7335 * X ^ 9 +
    2123 * X ^ 8 -
    5220 * X ^ 7 -
    2499 * X ^ 6 -
    3299 * X ^ 5 +
    1723 * X ^ 4 -
    197 * X ^ 3 +
    4015 * X ^ 2 +
    5064 * X +
    3953

/-- `p11Q` 模 `Φ_9` 的余。 -/
noncomputable def rem9 : Polynomial ℚ :=
    -100 * X ^ 5 -
    6570 * X ^ 4 -
    3700 * X ^ 3 -
    3980 * X ^ 2 -
    5055 * X -
    3950

/-- 除法证书：`p11Q = Φ_9 · 商_9 + 余_9`。 -/
theorem div_cert_9 : p11Q = phi9 * quot9 + rem9 := by
  unfold p11Q phi9 quot9 rem9
  ring

theorem rem9_natDegree : rem9.natDegree = 5 := by
  unfold rem9
  compute_degree!

/-- `p11Q / Φ_10` 的商。 -/
noncomputable def quot10 : Polynomial ℚ :=
    4199 * X ^ 33 +
    4199 * X ^ 32 +
    1768 * X ^ 31 +
    6409 * X ^ 30 +
    13182 * X ^ 29 +
    17342 * X ^ 28 +
    27495 * X ^ 27 +
    39819 * X ^ 26 +
    44291 * X ^ 25 +
    44876 * X ^ 24 +
    49842 * X ^ 23 +
    57785 * X ^ 22 +
    67770 * X ^ 21 +
    76281 * X ^ 20 +
    79673 * X ^ 19 +
    73696 * X ^ 18 +
    61620 * X ^ 17 +
    49206 * X ^ 16 +
    39792 * X ^ 15 +
    35005 * X ^ 14 +
    32075 * X ^ 13 +
    28141 * X ^ 12 +
    22171 * X ^ 11 +
    16395 * X ^ 10 +
    10425 * X ^ 9 +
    4345 * X ^ 8 +
    662 * X ^ 7 -
    1415 * X ^ 6 -
    3518 * X ^ 5 -
    2947 * X ^ 4 +
    61 * X ^ 3 +
    2162 * X ^ 2 +
    3288 * X +
    4351

/-- `p11Q` 模 `Φ_10` 的余。 -/
noncomputable def rem10 : Polynomial ℚ :=
    3220 * X ^ 3 -
    3190 * X ^ 2 +
    1072 * X -
    4348

/-- 除法证书：`p11Q = Φ_10 · 商_10 + 余_10`。 -/
theorem div_cert_10 : p11Q = phi10 * quot10 + rem10 := by
  unfold p11Q phi10 quot10 rem10
  ring

theorem rem10_natDegree : rem10.natDegree = 3 := by
  unfold rem10
  compute_degree!

/-! ## 五、逐档不可整除：`¬ Φ_d ∣ p11Q` -/

/-- `Φ_1 ∤ P₁₁`（余数 `907200` 非零，且次数低于 `Φ_1`）。 -/
theorem not_dvd_phi1 : ¬ phi1 ∣ p11Q := by
  have hq : phi1 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi1_natDegree]
    norm_num)
  have hr : rem1 ≠ 0 := by
    unfold rem1
    norm_num
  have hd : rem1.natDegree < phi1.natDegree := by
    rw [rem1_natDegree, phi1_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_1 hq hr hd

/-- `Φ_2 ∤ P₁₁`（余数 `-7560` 非零，且次数低于 `Φ_2`）。 -/
theorem not_dvd_phi2 : ¬ phi2 ∣ p11Q := by
  have hq : phi2 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi2_natDegree]
    norm_num)
  have hr : rem2 ≠ 0 := by
    unfold rem2
    norm_num
  have hd : rem2.natDegree < phi2.natDegree := by
    rw [rem2_natDegree, phi2_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_2 hq hr hd

/-- `Φ_3 ∤ P₁₁`（余数 `3570 * X - 4200` 非零，且次数低于 `Φ_3`）。 -/
theorem not_dvd_phi3 : ¬ phi3 ∣ p11Q := by
  have hq : phi3 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi3_natDegree]
    norm_num)
  have hr : rem3 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem3_natDegree]
    norm_num)
  have hd : rem3.natDegree < phi3.natDegree := by
    rw [rem3_natDegree, phi3_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_3 hq hr hd

/-- `Φ_4 ∤ P₁₁`（余数 `9720 * X - 5220` 非零，且次数低于 `Φ_4`）。 -/
theorem not_dvd_phi4 : ¬ phi4 ∣ p11Q := by
  have hq : phi4 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi4_natDegree]
    norm_num)
  have hr : rem4 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem4_natDegree]
    norm_num)
  have hd : rem4.natDegree < phi4.natDegree := by
    rw [rem4_natDegree, phi4_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_4 hq hr hd

/-- `Φ_5 ∤ P₁₁`（余数 `-576 * X ^ 3 - 498 * X ^ 2 - 1716 * X - 570` 非零，且次数低于 `Φ_5`）。 -/
theorem not_dvd_phi5 : ¬ phi5 ∣ p11Q := by
  have hq : phi5 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi5_natDegree]
    norm_num)
  have hr : rem5 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem5_natDegree]
    norm_num)
  have hd : rem5.natDegree < phi5.natDegree := by
    rw [rem5_natDegree, phi5_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_5 hq hr hd

/-- `Φ_6 ∤ P₁₁`（余数 `10080 * X + 25914` 非零，且次数低于 `Φ_6`）。 -/
theorem not_dvd_phi6 : ¬ phi6 ∣ p11Q := by
  have hq : phi6 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi6_natDegree]
    norm_num)
  have hr : rem6 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem6_natDegree]
    norm_num)
  have hd : rem6.natDegree < phi6.natDegree := by
    rw [rem6_natDegree, phi6_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_6 hq hr hd

/-- `Φ_7 ∤ P₁₁`（余数 `11116 * X ^ 5 + 20616 * X ^ 4 + 16738 * X ^ 3 + 14614 * X ^ 2 + 1010 * X - 2886` 非零，且次数低于 `Φ_7`）。 -/
theorem not_dvd_phi7 : ¬ phi7 ∣ p11Q := by
  have hq : phi7 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi7_natDegree]
    norm_num)
  have hr : rem7 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem7_natDegree]
    norm_num)
  have hd : rem7.natDegree < phi7.natDegree := by
    rw [rem7_natDegree, phi7_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_7 hq hr hd

/-- `Φ_8 ∤ P₁₁`（余数 `-4914 * X ^ 3 + 7992 * X ^ 2 + 9864 * X + 13014` 非零，且次数低于 `Φ_8`）。 -/
theorem not_dvd_phi8 : ¬ phi8 ∣ p11Q := by
  have hq : phi8 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi8_natDegree]
    norm_num)
  have hr : rem8 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem8_natDegree]
    norm_num)
  have hd : rem8.natDegree < phi8.natDegree := by
    rw [rem8_natDegree, phi8_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_8 hq hr hd

/-- `Φ_9 ∤ P₁₁`（余数 `-100 * X ^ 5 - 6570 * X ^ 4 - 3700 * X ^ 3 - 3980 * X ^ 2 - 5055 * X - 3950` 非零，且次数低于 `Φ_9`）。 -/
theorem not_dvd_phi9 : ¬ phi9 ∣ p11Q := by
  have hq : phi9 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi9_natDegree]
    norm_num)
  have hr : rem9 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem9_natDegree]
    norm_num)
  have hd : rem9.natDegree < phi9.natDegree := by
    rw [rem9_natDegree, phi9_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_9 hq hr hd

/-- `Φ_10 ∤ P₁₁`（余数 `3220 * X ^ 3 - 3190 * X ^ 2 + 1072 * X - 4348` 非零，且次数低于 `Φ_10`）。 -/
theorem not_dvd_phi10 : ¬ phi10 ∣ p11Q := by
  have hq : phi10 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi10_natDegree]
    norm_num)
  have hr : rem10 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem10_natDegree]
    norm_num)
  have hd : rem10.natDegree < phi10.natDegree := by
    rw [rem10_natDegree, phi10_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert_10 hq hr hd

/-! ## 六、打包 -/

/-- 本批判决：`P₁₁` 不被任何 `Φ_d`（`d = 1 … 10`）整除，且每个 `Φ_d` 确实是 `X^d − 1` 的因子。 -/
theorem cyclotomic_verdict :
    (¬ phi1 ∣ p11Q) ∧ (¬ phi2 ∣ p11Q) ∧ (¬ phi3 ∣ p11Q) ∧ (¬ phi4 ∣ p11Q) ∧
    (¬ phi5 ∣ p11Q) ∧ (¬ phi6 ∣ p11Q) ∧ (¬ phi7 ∣ p11Q) ∧ (¬ phi8 ∣ p11Q) ∧
    (¬ phi9 ∣ p11Q) ∧ (¬ phi10 ∣ p11Q) ∧
    (phi1 ∣ X ^ 1 - 1) ∧ (phi2 ∣ X ^ 2 - 1) ∧ (phi3 ∣ X ^ 3 - 1) ∧ (phi4 ∣ X ^ 4 - 1) ∧
    (phi5 ∣ X ^ 5 - 1) ∧ (phi6 ∣ X ^ 6 - 1) ∧ (phi7 ∣ X ^ 7 - 1) ∧ (phi8 ∣ X ^ 8 - 1) ∧
    (phi9 ∣ X ^ 9 - 1) ∧ (phi10 ∣ X ^ 10 - 1) ∧ p11Q.natDegree = 37 := by
  refine ⟨not_dvd_phi1, not_dvd_phi2, not_dvd_phi3, not_dvd_phi4, not_dvd_phi5,
    not_dvd_phi6, not_dvd_phi7, not_dvd_phi8, not_dvd_phi9, not_dvd_phi10,
    phi1_dvd_pow, phi2_dvd_pow, phi3_dvd_pow, phi4_dvd_pow, phi5_dvd_pow,
    phi6_dvd_pow, phi7_dvd_pow, phi8_dvd_pow, phi9_dvd_pow, phi10_dvd_pow,
    p11Q_natDegree⟩

end MUFPF.KoenigsCyclotomic
