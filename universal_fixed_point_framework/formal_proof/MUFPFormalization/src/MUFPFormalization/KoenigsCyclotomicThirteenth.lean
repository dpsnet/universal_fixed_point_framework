/-
  MUFPF · 第 371 批：`P₁₃` 的复域障碍逐因子排除（`Φ_d ∤ P₁₃`，`d = 1 … 12`）

  第 370 批在 `ℚ[X]` 上关掉了 `P₁₂` 的 `Φ_d`（`d ≤ 11`）障碍。本批把同一套证书推到
  `P₁₃`，并把分圆档位补到 `Φ_12`：

  ① 新建 `p13Q : ℚ[X]`（56 项、常数项 `7`、一次项 `14`、只缺 `a^55`），系数逐项转录自
     `p13P : ℝ[X]`，并以 `p13Q_map` 与 `p13P` 对钉。转录自洽性本批做了独立对照：
     `p13P` 与函数层 `p13Poly` 的 56 项系数经脚本逐项比对，差异为空。
  ② `Φ_1 … Φ_11` 复用第 368／370 批的显式因子；新增 `Φ_12 = X^4 − X^2 + 1`
     （12 阶本原单位根的极小多项式），并机检 `Φ_12 ∣ X^12 − 1`（显式余因子
     `X^8 + X^6 − X^2 − 1`）。
  ③ 逐档给除法证书 `p13Q = Φ_d · 商_d + 余_d`（`余_d ≠ 0`、`deg 余_d < deg Φ_d`），
     从而 `¬ Φ_d ∣ p13Q`，`d = 1 … 12` 全档。商/余由 sympy 在 `ℚ[X]` 上做首一除得
     （`Φ_d` 首一，故商余均为整系数），写入前已断言 `Φ_d·商 + 余 = p13Q`、余数非零、
     余数次数低于 `Φ_d`；证伪脚本 12 档 `TOTAL_BAD = 0`，且 `gcd(P₁₃, Φ_d) = 1`。

  诚实边界（五条，沿用 370 口径）：
  1. 只覆盖 `P₁₃` 一个多项式；`d ≤ 12` 只覆盖 `k ≤ 12`（仅当 `d ∣ k` 时 `Φ_d` 才是
     `X^k − 1` 的因子）。
  2. `Φ_d = cyclotomic d ℚ` 的识别本批不做，模块里用显式多项式；装配成 `IsCoprime`
     留待后续批次（`Φ_11`、`Φ_12` 均未走 `cyclotomic` 认定）。
  3. `p13Q` 与 `p13P` 的一致性由 `p13Q_map` 一条桥保证；转录自洽性已对 `p13Poly` 逐项
     比对，但仍未与独立递推通道（`§286` 递推）重算对照。
  4. 除法证书只证明「余数非零」，不证明余数「最小」的结构意义；余系数大小无结构含义。
  5. 全部在 `ℚ[X]` 上做，`a` 的取值域仍是 ℝ；复域本体尚未出现。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomicTwelfth

namespace MUFPF.KoenigsCyclotomicThirteenth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsCyclotomicTwelfth
open MUFPF.KoenigsPolyCoeffs

set_option maxRecDepth 10000

/-! ## 一、`P₁₃` 的 `ℚ` 版本 -/

/-- `P₁₃` 的 `ℚ` 版本：56 项、常数项 `7`、只缺 `a^55`。系数逐项转录自 `p13P`。 -/
noncomputable def p13Q : Polynomial ℚ :=
    52003 * X ^ 56
    + 22610 * X ^ 54
    + 61047 * X ^ 53
    + 117572 * X ^ 52
    + 192185 * X ^ 51
    + 303705 * X ^ 50
    + 426819 * X ^ 49
    + 597534 * X ^ 48
    + 761957 * X ^ 47
    + 997115 * X ^ 46
    + 1256682 * X ^ 45
    + 1680760 * X ^ 44
    + 2190768 * X ^ 43
    + 2738985 * X ^ 42
    + 3185766 * X ^ 41
    + 3658567 * X ^ 40
    + 4062803 * X ^ 39
    + 4545810 * X ^ 38
    + 4993939 * X ^ 37
    + 5509059 * X ^ 36
    + 5975337 * X ^ 35
    + 6332610 * X ^ 34
    + 6525309 * X ^ 33
    + 6489981 * X ^ 32
    + 6316444 * X ^ 31
    + 6092353 * X ^ 30
    + 5852463 * X ^ 29
    + 5580674 * X ^ 28
    + 5258474 * X ^ 27
    + 4837153 * X ^ 26
    + 4334036 * X ^ 25
    + 3753894 * X ^ 24
    + 3155913 * X ^ 23
    + 2628137 * X ^ 22
    + 2176498 * X ^ 21
    + 1776571 * X ^ 20
    + 1449677 * X ^ 19
    + 1137027 * X ^ 18
    + 860950 * X ^ 17
    + 610394 * X ^ 16
    + 427456 * X ^ 15
    + 287983 * X ^ 14
    + 199469 * X ^ 13
    + 137082 * X ^ 12
    + 88601 * X ^ 11
    + 52581 * X ^ 10
    + 29971 * X ^ 9
    + 13708 * X ^ 8
    + 7320 * X ^ 7
    + 3526 * X ^ 6
    + 1967 * X ^ 5
    + 924 * X ^ 4
    + 175 * X ^ 3
    + 35 * X ^ 2
    + 14 * X
    + 7

/-- `p13Q` 的次数：`56`。 -/
theorem p13Q_natDegree : p13Q.natDegree = 56 := by
  unfold p13Q
  compute_degree!

/-- 转录通道与实域对象对钉：`p13Q` 经 `ℚ → ℝ` 映射后逐项等于 `p13P`。 -/
theorem p13Q_map : p13Q.map (algebraMap ℚ ℝ) = p13P := by
  unfold p13Q p13P
  simp only [← Polynomial.C_ofNat, Polynomial.map_add, Polynomial.map_mul,
    Polynomial.map_pow, Polynomial.map_X, Polynomial.map_C]
  norm_num

/-! ## 二、`Φ_12` 的显式因子（`Φ_1 … Φ_11` 复用第 368／370 批） -/

/-- `Φ_12`：`12` 阶本原单位根的极小多项式 `X^4 − X^2 + 1`。 -/
noncomputable def phi12 : Polynomial ℚ :=
    X ^ 4
      - X ^ 2
      + 1

theorem phi12_natDegree : phi12.natDegree = 4 := by
  unfold phi12
  compute_degree!

/-- `Φ_12 ∣ X^12 − 1`（显式余因子 `X^8 + X^6 − X^2 − 1`）。 -/
theorem phi12_dvd_pow : phi12 ∣ X ^ 12 - 1 := by
  refine ⟨X ^ 8 + X ^ 6 - X ^ 2 - 1, ?_⟩
  unfold phi12
  ring

/-! ## 三、除法证书：`p13Q = Φ_d · 商_d + 余_d`（`d = 1 … 12`） -/

/-- `p13Q / Φ_1` 的商。 -/
noncomputable def quot1_13 : Polynomial ℚ :=
    52003 * X ^ 55
    + 52003 * X ^ 54
    + 74613 * X ^ 53
    + 135660 * X ^ 52
    + 253232 * X ^ 51
    + 445417 * X ^ 50
    + 749122 * X ^ 49
    + 1175941 * X ^ 48
    + 1773475 * X ^ 47
    + 2535432 * X ^ 46
    + 3532547 * X ^ 45
    + 4789229 * X ^ 44
    + 6469989 * X ^ 43
    + 8660757 * X ^ 42
    + 11399742 * X ^ 41
    + 14585508 * X ^ 40
    + 18244075 * X ^ 39
    + 22306878 * X ^ 38
    + 26852688 * X ^ 37
    + 31846627 * X ^ 36
    + 37355686 * X ^ 35
    + 43331023 * X ^ 34
    + 49663633 * X ^ 33
    + 56188942 * X ^ 32
    + 62678923 * X ^ 31
    + 68995367 * X ^ 30
    + 75087720 * X ^ 29
    + 80940183 * X ^ 28
    + 86520857 * X ^ 27
    + 91779331 * X ^ 26
    + 96616484 * X ^ 25
    + 100950520 * X ^ 24
    + 104704414 * X ^ 23
    + 107860327 * X ^ 22
    + 110488464 * X ^ 21
    + 112664962 * X ^ 20
    + 114441533 * X ^ 19
    + 115891210 * X ^ 18
    + 117028237 * X ^ 17
    + 117889187 * X ^ 16
    + 118499581 * X ^ 15
    + 118927037 * X ^ 14
    + 119215020 * X ^ 13
    + 119414489 * X ^ 12
    + 119551571 * X ^ 11
    + 119640172 * X ^ 10
    + 119692753 * X ^ 9
    + 119722724 * X ^ 8
    + 119736432 * X ^ 7
    + 119743752 * X ^ 6
    + 119747278 * X ^ 5
    + 119749245 * X ^ 4
    + 119750169 * X ^ 3
    + 119750344 * X ^ 2
    + 119750379 * X
    + 119750393

/-- `p13Q` 模 `Φ_1` 的余。 -/
noncomputable def rem1_13 : Polynomial ℚ :=
    119750400 * X ^ 0

/-- 除法证书：`p13Q = Φ_1 · 商_1 + 余_1`。 -/
theorem div_cert1_13 : p13Q = phi1 * quot1_13 + rem1_13 := by
  unfold p13Q phi1 quot1_13 rem1_13
  ring

theorem rem1_13_natDegree : rem1_13.natDegree = 0 := by
  unfold rem1_13
  compute_degree!

/-- `p13Q / Φ_2` 的商。 -/
noncomputable def quot2_13 : Polynomial ℚ :=
    52003 * X ^ 55
    - 52003 * X ^ 54
    + 74613 * X ^ 53
    - 13566 * X ^ 52
    + 131138 * X ^ 51
    + 61047 * X ^ 50
    + 242658 * X ^ 49
    + 184161 * X ^ 48
    + 413373 * X ^ 47
    + 348584 * X ^ 46
    + 648531 * X ^ 45
    + 608151 * X ^ 44
    + 1072609 * X ^ 43
    + 1118159 * X ^ 42
    + 1620826 * X ^ 41
    + 1564940 * X ^ 40
    + 2093627 * X ^ 39
    + 1969176 * X ^ 38
    + 2576634 * X ^ 37
    + 2417305 * X ^ 36
    + 3091754 * X ^ 35
    + 2883583 * X ^ 34
    + 3449027 * X ^ 33
    + 3076282 * X ^ 32
    + 3413699 * X ^ 31
    + 2902745 * X ^ 30
    + 3189608 * X ^ 29
    + 2662855 * X ^ 28
    + 2917819 * X ^ 27
    + 2340655 * X ^ 26
    + 2496498 * X ^ 25
    + 1837538 * X ^ 24
    + 1916356 * X ^ 23
    + 1239557 * X ^ 22
    + 1388580 * X ^ 21
    + 787918 * X ^ 20
    + 988653 * X ^ 19
    + 461024 * X ^ 18
    + 676003 * X ^ 17
    + 184947 * X ^ 16
    + 425447 * X ^ 15
    + 2009 * X ^ 14
    + 285974 * X ^ 13
    - 86505 * X ^ 12
    + 223587 * X ^ 11
    - 134986 * X ^ 10
    + 187567 * X ^ 9
    - 157596 * X ^ 8
    + 171304 * X ^ 7
    - 163984 * X ^ 6
    + 167510 * X ^ 5
    - 165543 * X ^ 4
    + 166467 * X ^ 3
    - 166292 * X ^ 2
    + 166327 * X
    - 166313

/-- `p13Q` 模 `Φ_2` 的余。 -/
noncomputable def rem2_13 : Polynomial ℚ :=
    166320 * X ^ 0

/-- 除法证书：`p13Q = Φ_2 · 商_2 + 余_2`。 -/
theorem div_cert2_13 : p13Q = phi2 * quot2_13 + rem2_13 := by
  unfold p13Q phi2 quot2_13 rem2_13
  ring

theorem rem2_13_natDegree : rem2_13.natDegree = 0 := by
  unfold rem2_13
  compute_degree!

/-- `p13Q / Φ_3` 的商。 -/
noncomputable def quot3_13 : Polynomial ℚ :=
    52003 * X ^ 54
    - 52003 * X ^ 53
    + 22610 * X ^ 52
    + 90440 * X ^ 51
    + 4522 * X ^ 50
    + 97223 * X ^ 49
    + 201960 * X ^ 48
    + 127636 * X ^ 47
    + 267938 * X ^ 46
    + 366383 * X ^ 45
    + 362794 * X ^ 44
    + 527505 * X ^ 43
    + 790461 * X ^ 42
    + 872802 * X ^ 41
    + 1075722 * X ^ 40
    + 1237242 * X ^ 39
    + 1345603 * X ^ 38
    + 1479958 * X ^ 37
    + 1720249 * X ^ 36
    + 1793732 * X ^ 35
    + 1995078 * X ^ 34
    + 2186527 * X ^ 33
    + 2151005 * X ^ 32
    + 2187777 * X ^ 31
    + 2151199 * X ^ 30
    + 1977468 * X ^ 29
    + 1963686 * X ^ 28
    + 1911309 * X ^ 27
    + 1705679 * X ^ 26
    + 1641486 * X ^ 25
    + 1489988 * X ^ 24
    + 1202562 * X ^ 23
    + 1061344 * X ^ 22
    + 892007 * X ^ 21
    + 674786 * X ^ 20
    + 609705 * X ^ 19
    + 492080 * X ^ 18
    + 347892 * X ^ 17
    + 297055 * X ^ 16
    + 216003 * X ^ 15
    + 97336 * X ^ 14
    + 114117 * X ^ 13
    + 76530 * X ^ 12
    + 8822 * X ^ 11
    + 51730 * X ^ 10
    + 28049 * X ^ 9
    - 27198 * X ^ 8
    + 29120 * X ^ 7
    + 11786 * X ^ 6
    - 33586 * X ^ 5
    + 25326 * X ^ 4
    + 10227 * X ^ 3
    - 34629 * X ^ 2
    + 24577 * X
    + 10087

/-- `p13Q` 模 `Φ_3` 的余。 -/
noncomputable def rem3_13 : Polynomial ℚ :=
    - 34650 * X ^ 1
    - 10080 * X ^ 0

/-- 除法证书：`p13Q = Φ_3 · 商_3 + 余_3`。 -/
theorem div_cert3_13 : p13Q = phi3 * quot3_13 + rem3_13 := by
  unfold p13Q phi3 quot3_13 rem3_13
  ring

theorem rem3_13_natDegree : rem3_13.natDegree = 1 := by
  unfold rem3_13
  compute_degree!

/-- `p13Q / Φ_4` 的商。 -/
noncomputable def quot4_13 : Polynomial ℚ :=
    52003 * X ^ 54
    - 29393 * X ^ 52
    + 61047 * X ^ 51
    + 146965 * X ^ 50
    + 131138 * X ^ 49
    + 156740 * X ^ 48
    + 295681 * X ^ 47
    + 440794 * X ^ 46
    + 466276 * X ^ 45
    + 556321 * X ^ 44
    + 790406 * X ^ 43
    + 1124439 * X ^ 42
    + 1400362 * X ^ 41
    + 1614546 * X ^ 40
    + 1785404 * X ^ 39
    + 2044021 * X ^ 38
    + 2277399 * X ^ 37
    + 2501789 * X ^ 36
    + 2716540 * X ^ 35
    + 3007270 * X ^ 34
    + 3258797 * X ^ 33
    + 3325340 * X ^ 32
    + 3266512 * X ^ 31
    + 3164641 * X ^ 30
    + 3049932 * X ^ 29
    + 2927712 * X ^ 28
    + 2802531 * X ^ 27
    + 2652962 * X ^ 26
    + 2455943 * X ^ 25
    + 2184191 * X ^ 24
    + 1878093 * X ^ 23
    + 1569703 * X ^ 22
    + 1277820 * X ^ 21
    + 1058434 * X ^ 20
    + 898678 * X ^ 19
    + 718137 * X ^ 18
    + 550999 * X ^ 17
    + 418890 * X ^ 16
    + 309951 * X ^ 15
    + 191504 * X ^ 14
    + 117505 * X ^ 13
    + 96479 * X ^ 12
    + 81964 * X ^ 11
    + 40603 * X ^ 10
    + 6637 * X ^ 9
    + 11978 * X ^ 8
    + 23334 * X ^ 7
    + 1730 * X ^ 6
    - 16014 * X ^ 5
    + 1796 * X ^ 4
    + 17981 * X ^ 3
    - 872 * X ^ 2
    - 17806 * X
    + 907

/-- `p13Q` 模 `Φ_4` 的余。 -/
noncomputable def rem4_13 : Polynomial ℚ :=
    17820 * X ^ 1
    - 900 * X ^ 0

/-- 除法证书：`p13Q = Φ_4 · 商_4 + 余_4`。 -/
theorem div_cert4_13 : p13Q = phi4 * quot4_13 + rem4_13 := by
  unfold p13Q phi4 quot4_13 rem4_13
  ring

theorem rem4_13_natDegree : rem4_13.natDegree = 1 := by
  unfold rem4_13
  compute_degree!

/-- `p13Q / Φ_5` 的商。 -/
noncomputable def quot5_13 : Polynomial ℚ :=
    52003 * X ^ 52
    - 52003 * X ^ 51
    + 22610 * X ^ 50
    + 38437 * X ^ 49
    + 56525 * X ^ 48
    + 126616 * X ^ 47
    + 59517 * X ^ 46
    + 145724 * X ^ 45
    + 209152 * X ^ 44
    + 220948 * X ^ 43
    + 361774 * X ^ 42
    + 319084 * X ^ 41
    + 569802 * X ^ 40
    + 719160 * X ^ 39
    + 769165 * X ^ 38
    + 808555 * X ^ 37
    + 791885 * X ^ 36
    + 974038 * X ^ 35
    + 1202167 * X ^ 34
    + 1217294 * X ^ 33
    + 1323675 * X ^ 32
    + 1258163 * X ^ 31
    + 1331311 * X ^ 30
    + 1394866 * X ^ 29
    + 1181966 * X ^ 28
    + 1150138 * X ^ 27
    + 1034072 * X ^ 26
    + 1091421 * X ^ 25
    + 1123077 * X ^ 24
    + 859766 * X ^ 23
    + 728817 * X ^ 22
    + 530955 * X ^ 21
    + 511279 * X ^ 20
    + 525096 * X ^ 19
    + 331990 * X ^ 18
    + 277178 * X ^ 17
    + 131028 * X ^ 16
    + 184385 * X ^ 15
    + 212446 * X ^ 14
    + 55913 * X ^ 13
    + 26622 * X ^ 12
    - 51910 * X ^ 11
    + 44912 * X ^ 10
    + 123932 * X ^ 9
    - 6474 * X ^ 8
    - 21859 * X ^ 7
    - 87930 * X ^ 6
    + 22302 * X ^ 5
    + 107669 * X ^ 4
    - 12862 * X ^ 3
    - 25653 * X ^ 2
    - 89489 * X
    + 21259

/-- `p13Q` 模 `Φ_5` 的余。 -/
noncomputable def rem5_13 : Polynomial ℚ :=
    106920 * X ^ 3
    + 93918 * X ^ 2
    + 68244 * X ^ 1
    - 21252 * X ^ 0

/-- 除法证书：`p13Q = Φ_5 · 商_5 + 余_5`。 -/
theorem div_cert5_13 : p13Q = phi5 * quot5_13 + rem5_13 := by
  unfold p13Q phi5 quot5_13 rem5_13
  ring

theorem rem5_13_natDegree : rem5_13.natDegree = 3 := by
  unfold rem5_13
  compute_degree!

/-- `p13Q / Φ_6` 的商。 -/
noncomputable def quot6_13 : Polynomial ℚ :=
    52003 * X ^ 54
    + 52003 * X ^ 53
    + 22610 * X ^ 52
    + 31654 * X ^ 51
    + 126616 * X ^ 50
    + 287147 * X ^ 49
    + 464236 * X ^ 48
    + 603908 * X ^ 47
    + 737206 * X ^ 46
    + 895255 * X ^ 45
    + 1155164 * X ^ 44
    + 1516591 * X ^ 43
    + 2042187 * X ^ 42
    + 2716364 * X ^ 41
    + 3413162 * X ^ 40
    + 3882564 * X ^ 39
    + 4127969 * X ^ 38
    + 4308208 * X ^ 37
    + 4726049 * X ^ 36
    + 5411780 * X ^ 35
    + 6194790 * X ^ 34
    + 6758347 * X ^ 33
    + 6896167 * X ^ 32
    + 6663129 * X ^ 31
    + 6256943 * X ^ 30
    + 5910258 * X ^ 29
    + 5745668 * X ^ 28
    + 5687873 * X ^ 27
    + 5522879 * X ^ 26
    + 5093480 * X ^ 25
    + 4407754 * X ^ 24
    + 3648310 * X ^ 23
    + 2994450 * X ^ 22
    + 2502053 * X ^ 21
    + 2135740 * X ^ 20
    + 1810185 * X ^ 19
    + 1451016 * X ^ 18
    + 1090508 * X ^ 17
    + 776519 * X ^ 16
    + 546961 * X ^ 15
    + 380836 * X ^ 14
    + 261331 * X ^ 13
    + 168478 * X ^ 12
    + 106616 * X ^ 11
    + 75220 * X ^ 10
    + 57205 * X ^ 9
    + 34566 * X ^ 8
    + 7332 * X ^ 7
    - 13526 * X ^ 6
    - 13538 * X ^ 5
    + 3514 * X ^ 4
    + 19019 * X ^ 3
    + 16429 * X ^ 2
    - 2415 * X
    - 18809

/-- `p13Q` 模 `Φ_6` 的余。 -/
noncomputable def rem6_13 : Polynomial ℚ :=
    - 16380 * X ^ 1
    + 18816 * X ^ 0

/-- 除法证书：`p13Q = Φ_6 · 商_6 + 余_6`。 -/
theorem div_cert6_13 : p13Q = phi6 * quot6_13 + rem6_13 := by
  unfold p13Q phi6 quot6_13 rem6_13
  ring

theorem rem6_13_natDegree : rem6_13.natDegree = 1 := by
  unfold rem6_13
  compute_degree!

/-- `p13Q / Φ_7` 的商。 -/
noncomputable def quot7_13 : Polynomial ℚ :=
    52003 * X ^ 50
    - 52003 * X ^ 49
    + 22610 * X ^ 48
    + 38437 * X ^ 47
    + 56525 * X ^ 46
    + 74613 * X ^ 45
    + 111520 * X ^ 44
    + 175117 * X ^ 43
    + 118712 * X ^ 42
    + 187033 * X ^ 41
    + 273595 * X ^ 40
    + 316092 * X ^ 39
    + 498691 * X ^ 38
    + 621528 * X ^ 37
    + 723334 * X ^ 36
    + 565493 * X ^ 35
    + 659834 * X ^ 34
    + 677831 * X ^ 33
    + 799099 * X ^ 32
    + 946820 * X ^ 31
    + 1136648 * X ^ 30
    + 1189612 * X ^ 29
    + 922766 * X ^ 28
    + 852533 * X ^ 27
    + 642503 * X ^ 26
    + 625562 * X ^ 25
    + 722729 * X ^ 24
    + 896758 * X ^ 23
    + 917823 * X ^ 22
    + 600566 * X ^ 21
    + 431212 * X ^ 20
    + 139386 * X ^ 19
    + 45420 * X ^ 18
    + 124748 * X ^ 17
    + 368982 * X ^ 16
    + 466184 * X ^ 15
    + 200639 * X ^ 14
    + 104318 * X ^ 13
    - 173264 * X ^ 12
    - 230657 * X ^ 11
    - 125808 * X ^ 10
    + 186044 * X ^ 9
    + 326711 * X ^ 8
    + 112125 * X ^ 7
    + 41931 * X ^ 6
    - 221745 * X ^ 5
    - 266677 * X ^ 4
    - 148418 * X ^ 3
    + 169781 * X ^ 2
    + 320323 * X
    + 108331

/-- `p13Q` 模 `Φ_7` 的余。 -/
noncomputable def rem7_13 : Polynomial ℚ :=
    40372 * X ^ 5
    - 182416 * X ^ 4
    - 449842 * X ^ 3
    - 598400 * X ^ 2
    - 428640 * X ^ 1
    - 108324 * X ^ 0

/-- 除法证书：`p13Q = Φ_7 · 商_7 + 余_7`。 -/
theorem div_cert7_13 : p13Q = phi7 * quot7_13 + rem7_13 := by
  unfold p13Q phi7 quot7_13 rem7_13
  ring

theorem rem7_13_natDegree : rem7_13.natDegree = 5 := by
  unfold rem7_13
  compute_degree!

/-- `p13Q / Φ_8` 的商。 -/
noncomputable def quot8_13 : Polynomial ℚ :=
    52003 * X ^ 52
    + 22610 * X ^ 50
    + 61047 * X ^ 49
    + 65569 * X ^ 48
    + 192185 * X ^ 47
    + 281095 * X ^ 46
    + 365772 * X ^ 45
    + 531965 * X ^ 44
    + 569772 * X ^ 43
    + 716020 * X ^ 42
    + 890910 * X ^ 41
    + 1148795 * X ^ 40
    + 1620996 * X ^ 39
    + 2022965 * X ^ 38
    + 2294856 * X ^ 37
    + 2509772 * X ^ 36
    + 2441807 * X ^ 35
    + 2522845 * X ^ 34
    + 2699083 * X ^ 33
    + 2999287 * X ^ 32
    + 3533530 * X ^ 31
    + 3809765 * X ^ 30
    + 3826226 * X ^ 29
    + 3490694 * X ^ 28
    + 2782914 * X ^ 27
    + 2282588 * X ^ 26
    + 2026237 * X ^ 25
    + 2089980 * X ^ 24
    + 2475560 * X ^ 23
    + 2554565 * X ^ 22
    + 2307799 * X ^ 21
    + 1663914 * X ^ 20
    + 680353 * X ^ 19
    + 73572 * X ^ 18
    - 131301 * X ^ 17
    + 112657 * X ^ 16
    + 769324 * X ^ 15
    + 1063455 * X ^ 14
    + 992251 * X ^ 13
    + 497737 * X ^ 12
    - 341868 * X ^ 11
    - 775472 * X ^ 10
    - 792782 * X ^ 9
    - 360655 * X ^ 8
    + 430469 * X ^ 7
    + 828053 * X ^ 6
    + 822753 * X ^ 5
    + 374363 * X ^ 4
    - 423149 * X ^ 3
    - 824527 * X ^ 2
    - 820786 * X
    - 373439

/-- `p13Q` 模 `Φ_8` 的余。 -/
noncomputable def rem8_13 : Polynomial ℚ :=
    423324 * X ^ 3
    + 824562 * X ^ 2
    + 820800 * X ^ 1
    + 373446 * X ^ 0

/-- 除法证书：`p13Q = Φ_8 · 商_8 + 余_8`。 -/
theorem div_cert8_13 : p13Q = phi8 * quot8_13 + rem8_13 := by
  unfold p13Q phi8 quot8_13 rem8_13
  ring

theorem rem8_13_natDegree : rem8_13.natDegree = 3 := by
  unfold rem8_13
  compute_degree!

/-- `p13Q / Φ_9` 的商。 -/
noncomputable def quot9_13 : Polynomial ℚ :=
    52003 * X ^ 50
    + 22610 * X ^ 48
    + 9044 * X ^ 47
    + 117572 * X ^ 46
    + 169575 * X ^ 45
    + 242658 * X ^ 44
    + 309247 * X ^ 43
    + 405349 * X ^ 42
    + 510255 * X ^ 41
    + 570296 * X ^ 40
    + 681758 * X ^ 39
    + 927847 * X ^ 38
    + 1311225 * X ^ 37
    + 1651878 * X ^ 36
    + 1747664 * X ^ 35
    + 1777046 * X ^ 34
    + 1729167 * X ^ 33
    + 1870299 * X ^ 32
    + 1905668 * X ^ 31
    + 2128014 * X ^ 30
    + 2357374 * X ^ 29
    + 2649896 * X ^ 28
    + 2668128 * X ^ 27
    + 2262308 * X ^ 26
    + 1760880 * X ^ 25
    + 1296211 * X ^ 24
    + 1232781 * X ^ 23
    + 1169898 * X ^ 22
    + 1294135 * X ^ 21
    + 1342064 * X ^ 20
    + 1403258 * X ^ 19
    + 1163548 * X ^ 18
    + 581068 * X ^ 17
    + 54981 * X ^ 16
    - 281185 * X ^ 15
    - 146561 * X ^ 14
    - 8562 * X ^ 13
    + 254664 * X ^ 12
    + 426443 * X ^ 11
    + 563975 * X ^ 10
    + 453977 * X ^ 9
    + 8101 * X ^ 8
    - 355944 * X ^ 7
    - 571559 * X ^ 6
    - 345943 * X ^ 5
    - 155450 * X ^ 4
    + 147553 * X ^ 3
    + 351550 * X ^ 2
    + 518714 * X
    + 427532

/-- `p13Q` 模 `Φ_9` 的余。 -/
noncomputable def rem9_13 : Polynomial ℚ :=
    - 3640 * X ^ 5
    - 362340 * X ^ 4
    - 574910 * X ^ 3
    - 351515 * X ^ 2
    - 518700 * X ^ 1
    - 427525 * X ^ 0

/-- 除法证书：`p13Q = Φ_9 · 商_9 + 余_9`。 -/
theorem div_cert9_13 : p13Q = phi9 * quot9_13 + rem9_13 := by
  unfold p13Q phi9 quot9_13 rem9_13
  ring

theorem rem9_13_natDegree : rem9_13.natDegree = 5 := by
  unfold rem9_13
  compute_degree!

/-- `p13Q / Φ_10` 的商。 -/
noncomputable def quot10_13 : Polynomial ℚ :=
    52003 * X ^ 52
    + 52003 * X ^ 51
    + 22610 * X ^ 50
    + 83657 * X ^ 49
    + 178619 * X ^ 48
    + 257754 * X ^ 47
    + 443887 * X ^ 46
    + 707914 * X ^ 45
    + 940696 * X ^ 44
    + 1180872 * X ^ 43
    + 1501318 * X ^ 42
    + 1809910 * X ^ 41
    + 2229528 * X ^ 40
    + 2930832 * X ^ 39
    + 3748881 * X ^ 38
    + 4423433 * X ^ 37
    + 5034423 * X ^ 36
    + 5491842 * X ^ 35
    + 5677781 * X ^ 34
    + 5790868 * X ^ 33
    + 6079565 * X ^ 32
    + 6449973 * X ^ 31
    + 6816105 * X ^ 30
    + 7180138 * X ^ 29
    + 7224422 * X ^ 28
    + 6726860 * X ^ 27
    + 5958824 * X ^ 26
    + 5128711 * X ^ 25
    + 4252999 * X ^ 24
    + 3614726 * X ^ 23
    + 3368767 * X ^ 22
    + 3212365 * X ^ 21
    + 2959219 * X ^ 20
    + 2656808 * X ^ 19
    + 2169324 * X ^ 18
    + 1435868 * X ^ 17
    + 740704 * X ^ 16
    + 267029 * X ^ 15
    - 70104 * X ^ 14
    - 171347 * X ^ 13
    + 35476 * X ^ 12
    + 297146 * X ^ 11
    + 448410 * X ^ 10
    + 557556 * X ^ 9
    + 507898 * X ^ 8
    + 190207 * X ^ 7
    - 155964 * X ^ 6
    - 365858 * X ^ 5
    - 513877 * X ^ 4
    - 486870 * X ^ 3
    - 179361 * X ^ 2
    + 161457 * X
    + 368749

/-- `p13Q` 模 `Φ_10` 的余。 -/
noncomputable def rem10_13 : Polynomial ℚ :=
    514976 * X ^ 3
    - 27896 * X ^ 2
    + 207306 * X ^ 1
    - 368742 * X ^ 0

/-- 除法证书：`p13Q = Φ_10 · 商_10 + 余_10`。 -/
theorem div_cert10_13 : p13Q = phi10 * quot10_13 + rem10_13 := by
  unfold p13Q phi10 quot10_13 rem10_13
  ring

theorem rem10_13_natDegree : rem10_13.natDegree = 3 := by
  unfold rem10_13
  compute_degree!

/-- `p13Q / Φ_11` 的商。 -/
noncomputable def quot11_13 : Polynomial ℚ :=
    52003 * X ^ 46
    - 52003 * X ^ 45
    + 22610 * X ^ 44
    + 38437 * X ^ 43
    + 56525 * X ^ 42
    + 74613 * X ^ 41
    + 111520 * X ^ 40
    + 123114 * X ^ 39
    + 170715 * X ^ 38
    + 164423 * X ^ 37
    + 235158 * X ^ 36
    + 311570 * X ^ 35
    + 372075 * X ^ 34
    + 532618 * X ^ 33
    + 586654 * X ^ 32
    + 503306 * X ^ 31
    + 547414 * X ^ 30
    + 515756 * X ^ 29
    + 606121 * X ^ 28
    + 618844 * X ^ 27
    + 679543 * X ^ 26
    + 701436 * X ^ 25
    + 668843 * X ^ 24
    + 564774 * X ^ 23
    + 497290 * X ^ 22
    + 413117 * X ^ 21
    + 279215 * X ^ 20
    + 307524 * X ^ 19
    + 243967 * X ^ 18
    + 283921 * X ^ 17
    + 197523 * X ^ 16
    + 176426 * X ^ 15
    + 121294 * X ^ 14
    + 70862 * X ^ 13
    + 36998 * X ^ 12
    + 45651 * X ^ 11
    + 13190 * X ^ 10
    - 47679 * X ^ 9
    - 5126 * X ^ 8
    - 32110 * X ^ 7
    + 33365 * X ^ 6
    + 14585 * X ^ 5
    + 36953 * X ^ 4
    + 32780 * X ^ 3
    + 8475 * X ^ 2
    - 11483 * X
    + 9631

/-- `p13Q` 模 `Φ_11` 的余。 -/
noncomputable def rem11_13 : Polynomial ℚ :=
    - 9420 * X ^ 9
    - 73362 * X ^ 8
    - 84876 * X ^ 7
    - 120780 * X ^ 6
    - 88974 * X ^ 5
    - 75432 * X ^ 4
    - 39228 * X ^ 3
    - 6588 * X ^ 2
    + 1866 * X ^ 1
    - 9624 * X ^ 0

/-- 除法证书：`p13Q = Φ_11 · 商_11 + 余_11`。 -/
theorem div_cert11_13 : p13Q = phi11 * quot11_13 + rem11_13 := by
  unfold p13Q phi11 quot11_13 rem11_13
  ring

theorem rem11_13_natDegree : rem11_13.natDegree = 9 := by
  unfold rem11_13
  compute_degree!

/-- `p13Q / Φ_12` 的商。 -/
noncomputable def quot12_13 : Polynomial ℚ :=
    52003 * X ^ 52
    + 74613 * X ^ 50
    + 61047 * X ^ 49
    + 140182 * X ^ 48
    + 253232 * X ^ 47
    + 369274 * X ^ 46
    + 619004 * X ^ 45
    + 826626 * X ^ 44
    + 1127729 * X ^ 43
    + 1454467 * X ^ 42
    + 1765407 * X ^ 41
    + 2308601 * X ^ 40
    + 2828446 * X ^ 39
    + 3593119 * X ^ 38
    + 4248805 * X ^ 37
    + 4943085 * X ^ 36
    + 5483162 * X ^ 35
    + 5895776 * X ^ 34
    + 6228296 * X ^ 33
    + 6461750 * X ^ 32
    + 6720471 * X ^ 31
    + 6898584 * X ^ 30
    + 7017484 * X ^ 29
    + 6926815 * X ^ 28
    + 6613457 * X ^ 27
    + 6120584 * X ^ 26
    + 5448436 * X ^ 25
    + 4774443 * X ^ 24
    + 4093453 * X ^ 23
    + 3491012 * X ^ 22
    + 2979053 * X ^ 21
    + 2470463 * X ^ 20
    + 2041513 * X ^ 19
    + 1607588 * X ^ 18
    + 1238958 * X ^ 17
    + 913696 * X ^ 16
    + 647122 * X ^ 15
    + 443135 * X ^ 14
    + 269114 * X ^ 13
    + 139833 * X ^ 12
    + 49448 * X ^ 11
    - 15319 * X ^ 10
    - 20197 * X ^ 9
    - 18070 * X ^ 8
    + 18956 * X ^ 7
    + 49830 * X ^ 6
    + 69124 * X ^ 5
    + 81608 * X ^ 4
    + 57488 * X ^ 3
    + 35304 * X ^ 2
    - 9669 * X
    - 45380

/-- `p13Q` 模 `Φ_12` 的余。 -/
noncomputable def rem12_13 : Polynomial ℚ :=
    - 66982 * X ^ 3
    - 80649 * X ^ 2
    + 9683 * X ^ 1
    + 45387 * X ^ 0

/-- 除法证书：`p13Q = Φ_12 · 商_12 + 余_12`。 -/
theorem div_cert12_13 : p13Q = phi12 * quot12_13 + rem12_13 := by
  unfold p13Q phi12 quot12_13 rem12_13
  ring

theorem rem12_13_natDegree : rem12_13.natDegree = 3 := by
  unfold rem12_13
  compute_degree!

/-! ## 四、逐档不可整除：`¬ Φ_d ∣ p13Q` -/

/-- `Φ_1 ∤ P₁₃`（余数非零，且次数低于 `Φ_1`）。 -/
theorem not_dvd_phi1_13 : ¬ phi1 ∣ p13Q := by
  have hq : phi1 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi1_natDegree]
    norm_num)
  have hr : rem1_13 ≠ 0 := by
    unfold rem1_13
    norm_num
  have hd : rem1_13.natDegree < phi1.natDegree := by
    rw [rem1_13_natDegree, phi1_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert1_13 hq hr hd

/-- `Φ_2 ∤ P₁₃`（余数非零，且次数低于 `Φ_2`）。 -/
theorem not_dvd_phi2_13 : ¬ phi2 ∣ p13Q := by
  have hq : phi2 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi2_natDegree]
    norm_num)
  have hr : rem2_13 ≠ 0 := by
    unfold rem2_13
    norm_num
  have hd : rem2_13.natDegree < phi2.natDegree := by
    rw [rem2_13_natDegree, phi2_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert2_13 hq hr hd

/-- `Φ_3 ∤ P₁₃`（余数非零，且次数低于 `Φ_3`）。 -/
theorem not_dvd_phi3_13 : ¬ phi3 ∣ p13Q := by
  have hq : phi3 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi3_natDegree]
    norm_num)
  have hr : rem3_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem3_13_natDegree]
    norm_num)
  have hd : rem3_13.natDegree < phi3.natDegree := by
    rw [rem3_13_natDegree, phi3_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert3_13 hq hr hd

/-- `Φ_4 ∤ P₁₃`（余数非零，且次数低于 `Φ_4`）。 -/
theorem not_dvd_phi4_13 : ¬ phi4 ∣ p13Q := by
  have hq : phi4 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi4_natDegree]
    norm_num)
  have hr : rem4_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem4_13_natDegree]
    norm_num)
  have hd : rem4_13.natDegree < phi4.natDegree := by
    rw [rem4_13_natDegree, phi4_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert4_13 hq hr hd

/-- `Φ_5 ∤ P₁₃`（余数非零，且次数低于 `Φ_5`）。 -/
theorem not_dvd_phi5_13 : ¬ phi5 ∣ p13Q := by
  have hq : phi5 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi5_natDegree]
    norm_num)
  have hr : rem5_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem5_13_natDegree]
    norm_num)
  have hd : rem5_13.natDegree < phi5.natDegree := by
    rw [rem5_13_natDegree, phi5_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert5_13 hq hr hd

/-- `Φ_6 ∤ P₁₃`（余数非零，且次数低于 `Φ_6`）。 -/
theorem not_dvd_phi6_13 : ¬ phi6 ∣ p13Q := by
  have hq : phi6 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi6_natDegree]
    norm_num)
  have hr : rem6_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem6_13_natDegree]
    norm_num)
  have hd : rem6_13.natDegree < phi6.natDegree := by
    rw [rem6_13_natDegree, phi6_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert6_13 hq hr hd

/-- `Φ_7 ∤ P₁₃`（余数非零，且次数低于 `Φ_7`）。 -/
theorem not_dvd_phi7_13 : ¬ phi7 ∣ p13Q := by
  have hq : phi7 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi7_natDegree]
    norm_num)
  have hr : rem7_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem7_13_natDegree]
    norm_num)
  have hd : rem7_13.natDegree < phi7.natDegree := by
    rw [rem7_13_natDegree, phi7_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert7_13 hq hr hd

/-- `Φ_8 ∤ P₁₃`（余数非零，且次数低于 `Φ_8`）。 -/
theorem not_dvd_phi8_13 : ¬ phi8 ∣ p13Q := by
  have hq : phi8 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi8_natDegree]
    norm_num)
  have hr : rem8_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem8_13_natDegree]
    norm_num)
  have hd : rem8_13.natDegree < phi8.natDegree := by
    rw [rem8_13_natDegree, phi8_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert8_13 hq hr hd

/-- `Φ_9 ∤ P₁₃`（余数非零，且次数低于 `Φ_9`）。 -/
theorem not_dvd_phi9_13 : ¬ phi9 ∣ p13Q := by
  have hq : phi9 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi9_natDegree]
    norm_num)
  have hr : rem9_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem9_13_natDegree]
    norm_num)
  have hd : rem9_13.natDegree < phi9.natDegree := by
    rw [rem9_13_natDegree, phi9_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert9_13 hq hr hd

/-- `Φ_10 ∤ P₁₃`（余数非零，且次数低于 `Φ_10`）。 -/
theorem not_dvd_phi10_13 : ¬ phi10 ∣ p13Q := by
  have hq : phi10 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi10_natDegree]
    norm_num)
  have hr : rem10_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem10_13_natDegree]
    norm_num)
  have hd : rem10_13.natDegree < phi10.natDegree := by
    rw [rem10_13_natDegree, phi10_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert10_13 hq hr hd

/-- `Φ_11 ∤ P₁₃`（余数非零，且次数低于 `Φ_11`）。 -/
theorem not_dvd_phi11_13 : ¬ phi11 ∣ p13Q := by
  have hq : phi11 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi11_natDegree]
    norm_num)
  have hr : rem11_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem11_13_natDegree]
    norm_num)
  have hd : rem11_13.natDegree < phi11.natDegree := by
    rw [rem11_13_natDegree, phi11_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert11_13 hq hr hd

/-- `Φ_12 ∤ P₁₃`（余数非零，且次数低于 `Φ_12`）。 -/
theorem not_dvd_phi12_13 : ¬ phi12 ∣ p13Q := by
  have hq : phi12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi12_natDegree]
    norm_num)
  have hr : rem12_13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem12_13_natDegree]
    norm_num)
  have hd : rem12_13.natDegree < phi12.natDegree := by
    rw [rem12_13_natDegree, phi12_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert12_13 hq hr hd

/-! ## 五、打包 -/

/-- 本批判决：`P₁₃` 不被任何 `Φ_d`（`d = 1 … 12`）整除，`Φ_12` 确实是 `X^12 − 1` 的因子，
    `p13Q` 次数为 `56`。 -/
theorem cyclotomicThirteenth_verdict :
    (¬ phi1 ∣ p13Q) ∧ (¬ phi2 ∣ p13Q) ∧ (¬ phi3 ∣ p13Q) ∧ (¬ phi4 ∣ p13Q) ∧ (¬ phi5 ∣ p13Q) ∧ (¬ phi6 ∣ p13Q) ∧ (¬ phi7 ∣ p13Q) ∧ (¬ phi8 ∣ p13Q) ∧ (¬ phi9 ∣ p13Q) ∧ (¬ phi10 ∣ p13Q) ∧ (¬ phi11 ∣ p13Q) ∧ (¬ phi12 ∣ p13Q) ∧ (phi12 ∣ X ^ 12 - 1) ∧ p13Q.natDegree = 56 := by
  refine ⟨not_dvd_phi1_13, not_dvd_phi2_13, not_dvd_phi3_13, not_dvd_phi4_13, not_dvd_phi5_13, not_dvd_phi6_13, not_dvd_phi7_13, not_dvd_phi8_13, not_dvd_phi9_13, not_dvd_phi10_13, not_dvd_phi11_13, not_dvd_phi12_13,
    phi12_dvd_pow, p13Q_natDegree⟩

end MUFPF.KoenigsCyclotomicThirteenth
