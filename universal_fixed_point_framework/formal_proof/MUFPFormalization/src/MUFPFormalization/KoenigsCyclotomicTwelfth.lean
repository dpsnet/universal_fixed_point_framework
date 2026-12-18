/-
  MUFPF · 第 370 批：`P₁₂` 的复域障碍逐因子排除（`Φ_d ∤ P₁₂`，`d = 1 … 11`）

  第 368 批在 `ℚ[X]` 上关掉了 `P₁₁` 的 `Φ_d`（`d ≤ 10`）障碍，第 369 批把它装配成
  `IsCoprime (X^k − 1) P₁₁`（`k ≤ 10`）。本批把同一套证书搬到 `P₁₂`：

  ① 新建 `p12Q : ℚ[X]`（47 项、常数项 `1`、只缺 `a^46`），系数逐项转录自第 366 批的
     `p12P : ℝ[X]`，并以 `p12Q_map` 与 `p12P` 对钉。
  ② `Φ_1 … Φ_10` 复用第 368 批的显式因子；新增 `Φ_11 = 1 + X + … + X^10`
     （11 为素数，本原 11 次单位根的极小多项式，几何和），并机检 `Φ_11 ∣ X^11 − 1`。
  ③ 逐档给除法证书 `p12Q = Φ_d · 商_d + 余_d`（`余_d ≠ 0`、`deg 余_d < deg Φ_d`），
     从而 `¬ Φ_d ∣ p12Q`，`d = 1 … 11` 全档。商/余由 sympy 在 `ℚ[X]` 上做首一除得
     （`Φ_d` 首一，故商余均为整系数），写入前已断言 `Φ_d·商 + 余 = p12Q`、余数非零、
     余数次数低于 `Φ_d`。

  诚实边界（五条，沿用 368 口径）：
  1. 只覆盖 `P₁₂` 一个多项式；`d ≤ 11` 只覆盖 `k ≤ 11`（仅当 `d ∣ k` 时 `Φ_d` 才是
     `X^k − 1` 的因子）。`P₁₃` 的同型工作顺延下一批。
  2. `Φ_d = cyclotomic d ℚ` 的识别本批不做，模块里用显式多项式；装配成 `IsCoprime`
     留待后续批次。
  3. `p12Q` 与 `p12P` 的一致性只由 `p12Q_map` 一条桥保证；系数为转录值，未与独立递推通道
     逐项重算对照（`P₁₁` 的独立通道见 368 批）。
  4. 除法证书只证明「余数非零」，不证明余数「最小」；余系数大小无结构意义。
  5. 全部在 `ℚ[X]` 上做，`a` 的取值域仍是 ℝ；复域本体尚未出现。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomic

namespace MUFPF.KoenigsCyclotomicTwelfth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsPolyCoeffs

set_option maxRecDepth 10000

/-! ## 一、`P₁₂` 的 `ℚ` 版本 -/

/-- `P₁₂` 的 `ℚ` 版本：47 项、常数项 `1`、只缺 `a^46`。系数逐项转录自 `p12P`。 -/
noncomputable def p12Q : Polynomial ℚ :=
    29393 * X ^ 47
    + 12597 * X ^ 45
    + 33592 * X ^ 44
    + 63427 * X ^ 43
    + 100555 * X ^ 42
    + 152698 * X ^ 41
    + 202709 * X ^ 40
    + 267397 * X ^ 39
    + 318305 * X ^ 38
    + 400179 * X ^ 37
    + 490165 * X ^ 36
    + 673985 * X ^ 35
    + 795600 * X ^ 34
    + 914277 * X ^ 33
    + 975468 * X ^ 32
    + 1042223 * X ^ 31
    + 1079494 * X ^ 30
    + 1150747 * X ^ 29
    + 1195779 * X ^ 28
    + 1246128 * X ^ 27
    + 1238900 * X ^ 26
    + 1166330 * X ^ 25
    + 1046763 * X ^ 24
    + 945490 * X ^ 23
    + 827610 * X ^ 22
    + 746807 * X ^ 21
    + 652180 * X ^ 20
    + 562725 * X ^ 19
    + 449760 * X ^ 18
    + 343722 * X ^ 17
    + 250290 * X ^ 16
    + 181672 * X ^ 15
    + 136447 * X ^ 14
    + 99679 * X ^ 13
    + 68383 * X ^ 12
    + 45023 * X ^ 11
    + 24144 * X ^ 10
    + 12969 * X ^ 9
    + 7026 * X ^ 8
    + 4028 * X ^ 7
    + 2603 * X ^ 6
    + 812 * X ^ 5
    + 224 * X ^ 4
    + 49 * X ^ 3
    + 42 * X ^ 2
    + 3 * X
    + 1

/-- `p12Q` 的次数：`47`。 -/
theorem p12Q_natDegree : p12Q.natDegree = 47 := by
  unfold p12Q
  compute_degree!

/-- 转录通道与实域对象对钉：`p12Q` 经 `ℚ → ℝ` 映射后逐项等于 `p12P`。 -/
theorem p12Q_map : p12Q.map (algebraMap ℚ ℝ) = p12P := by
  unfold p12Q p12P
  simp only [← Polynomial.C_ofNat, Polynomial.map_add, Polynomial.map_mul,
    Polynomial.map_pow, Polynomial.map_X, Polynomial.map_C]
  norm_num

/-! ## 二、`Φ_11` 的显式因子（`Φ_1 … Φ_10` 复用第 368 批） -/

/-- `Φ_11`：11 为素数，本原 11 次单位根的极小多项式（几何和 `1 + X + … + X^10`）。 -/
noncomputable def phi11 : Polynomial ℚ :=
    X ^ 10
      + X ^ 9
      + X ^ 8
      + X ^ 7
      + X ^ 6
      + X ^ 5
      + X ^ 4
      + X ^ 3
      + X ^ 2
      + X
      + 1

theorem phi11_natDegree : phi11.natDegree = 10 := by
  unfold phi11
  compute_degree!

/-- `Φ_11 ∣ X^11 − 1`（给出显式余因子 `X − 1`）。 -/
theorem phi11_dvd_pow : phi11 ∣ X ^ 11 - 1 := by
  refine ⟨X - 1, ?_⟩
  unfold phi11
  ring

/-! ## 三、除法证书：`p12Q = Φ_d · 商_d + 余_d`（`d = 1 … 11`） -/

/-- `p12Q / Φ_1` 的商。 -/
noncomputable def quot1_12 : Polynomial ℚ :=
    29393 * X ^ 46
    + 29393 * X ^ 45
    + 41990 * X ^ 44
    + 75582 * X ^ 43
    + 139009 * X ^ 42
    + 239564 * X ^ 41
    + 392262 * X ^ 40
    + 594971 * X ^ 39
    + 862368 * X ^ 38
    + 1180673 * X ^ 37
    + 1580852 * X ^ 36
    + 2071017 * X ^ 35
    + 2745002 * X ^ 34
    + 3540602 * X ^ 33
    + 4454879 * X ^ 32
    + 5430347 * X ^ 31
    + 6472570 * X ^ 30
    + 7552064 * X ^ 29
    + 8702811 * X ^ 28
    + 9898590 * X ^ 27
    + 11144718 * X ^ 26
    + 12383618 * X ^ 25
    + 13549948 * X ^ 24
    + 14596711 * X ^ 23
    + 15542201 * X ^ 22
    + 16369811 * X ^ 21
    + 17116618 * X ^ 20
    + 17768798 * X ^ 19
    + 18331523 * X ^ 18
    + 18781283 * X ^ 17
    + 19125005 * X ^ 16
    + 19375295 * X ^ 15
    + 19556967 * X ^ 14
    + 19693414 * X ^ 13
    + 19793093 * X ^ 12
    + 19861476 * X ^ 11
    + 19906499 * X ^ 10
    + 19930643 * X ^ 9
    + 19943612 * X ^ 8
    + 19950638 * X ^ 7
    + 19954666 * X ^ 6
    + 19957269 * X ^ 5
    + 19958081 * X ^ 4
    + 19958305 * X ^ 3
    + 19958354 * X ^ 2
    + 19958396 * X
    + 19958399

/-- `p12Q` 模 `Φ_1` 的余。 -/
noncomputable def rem1_12 : Polynomial ℚ :=
    19958400

/-- 除法证书：`p12Q = Φ_1 · 商_1 + 余_1`。 -/
theorem div_cert1_12 : p12Q = phi1 * quot1_12 + rem1_12 := by
  unfold p12Q phi1 quot1_12 rem1_12
  ring

theorem rem1_12_natDegree : rem1_12.natDegree = 0 := by
  unfold rem1_12
  compute_degree!

/-- `p12Q / Φ_2` 的商。 -/
noncomputable def quot2_12 : Polynomial ℚ :=
    29393 * X ^ 46
    - 29393 * X ^ 45
    + 41990 * X ^ 44
    - 8398 * X ^ 43
    + 71825 * X ^ 42
    + 28730 * X ^ 41
    + 123968 * X ^ 40
    + 78741 * X ^ 39
    + 188656 * X ^ 38
    + 129649 * X ^ 37
    + 270530 * X ^ 36
    + 219635 * X ^ 35
    + 454350 * X ^ 34
    + 341250 * X ^ 33
    + 573027 * X ^ 32
    + 402441 * X ^ 31
    + 639782 * X ^ 30
    + 439712 * X ^ 29
    + 711035 * X ^ 28
    + 484744 * X ^ 27
    + 761384 * X ^ 26
    + 477516 * X ^ 25
    + 688814 * X ^ 24
    + 357949 * X ^ 23
    + 587541 * X ^ 22
    + 240069 * X ^ 21
    + 506738 * X ^ 20
    + 145442 * X ^ 19
    + 417283 * X ^ 18
    + 32477 * X ^ 17
    + 311245 * X ^ 16
    - 60955 * X ^ 15
    + 242627 * X ^ 14
    - 106180 * X ^ 13
    + 205859 * X ^ 12
    - 137476 * X ^ 11
    + 182499 * X ^ 10
    - 158355 * X ^ 9
    + 171324 * X ^ 8
    - 164298 * X ^ 7
    + 168326 * X ^ 6
    - 165723 * X ^ 5
    + 166535 * X ^ 4
    - 166311 * X ^ 3
    + 166360 * X ^ 2
    - 166318 * X
    + 166321

/-- `p12Q` 模 `Φ_2` 的余。 -/
noncomputable def rem2_12 : Polynomial ℚ :=
    - 166320

/-- 除法证书：`p12Q = Φ_2 · 商_2 + 余_2`。 -/
theorem div_cert2_12 : p12Q = phi2 * quot2_12 + rem2_12 := by
  unfold p12Q phi2 quot2_12 rem2_12
  ring

theorem rem2_12_natDegree : rem2_12.natDegree = 0 := by
  unfold rem2_12
  compute_degree!

/-- `p12Q / Φ_3` 的商。 -/
noncomputable def quot3_12 : Polynomial ℚ :=
    29393 * X ^ 45
    - 29393 * X ^ 44
    + 12597 * X ^ 43
    + 50388 * X ^ 42
    + 442 * X ^ 41
    + 49725 * X ^ 40
    + 102531 * X ^ 39
    + 50453 * X ^ 38
    + 114413 * X ^ 37
    + 153439 * X ^ 36
    + 132327 * X ^ 35
    + 204399 * X ^ 34
    + 337259 * X ^ 33
    + 253942 * X ^ 32
    + 323076 * X ^ 31
    + 398450 * X ^ 30
    + 320697 * X ^ 29
    + 360347 * X ^ 28
    + 469703 * X ^ 27
    + 365729 * X ^ 26
    + 410696 * X ^ 25
    + 462475 * X ^ 24
    + 293159 * X ^ 23
    + 291129 * X ^ 22
    + 361202 * X ^ 21
    + 175279 * X ^ 20
    + 210326 * X ^ 19
    + 266575 * X ^ 18
    + 85824 * X ^ 17
    + 97361 * X ^ 16
    + 160537 * X ^ 15
    - 7608 * X ^ 14
    + 28743 * X ^ 13
    + 115312 * X ^ 12
    - 44376 * X ^ 11
    - 2553 * X ^ 10
    + 91952 * X ^ 9
    - 65255 * X ^ 8
    - 13728 * X ^ 7
    + 86009 * X ^ 6
    - 68253 * X ^ 5
    - 15153 * X ^ 4
    + 84218 * X ^ 3
    - 68841 * X ^ 2
    - 15328 * X
    + 84211

/-- `p12Q` 模 `Φ_3` 的余。 -/
noncomputable def rem3_12 : Polynomial ℚ :=
    - 68880 * X
    - 84210

/-- 除法证书：`p12Q = Φ_3 · 商_3 + 余_3`。 -/
theorem div_cert3_12 : p12Q = phi3 * quot3_12 + rem3_12 := by
  unfold p12Q phi3 quot3_12 rem3_12
  ring

theorem rem3_12_natDegree : rem3_12.natDegree = 1 := by
  unfold rem3_12
  compute_degree!

/-- `p12Q / Φ_4` 的商。 -/
noncomputable def quot4_12 : Polynomial ℚ :=
    29393 * X ^ 45
    - 16796 * X ^ 43
    + 33592 * X ^ 42
    + 80223 * X ^ 41
    + 66963 * X ^ 40
    + 72475 * X ^ 39
    + 135746 * X ^ 38
    + 194922 * X ^ 37
    + 182559 * X ^ 36
    + 205257 * X ^ 35
    + 307606 * X ^ 34
    + 468728 * X ^ 33
    + 487994 * X ^ 32
    + 445549 * X ^ 31
    + 487474 * X ^ 30
    + 596674 * X ^ 29
    + 592020 * X ^ 28
    + 554073 * X ^ 27
    + 603759 * X ^ 26
    + 692055 * X ^ 25
    + 635141 * X ^ 24
    + 474275 * X ^ 23
    + 411622 * X ^ 22
    + 471215 * X ^ 21
    + 415988 * X ^ 20
    + 275592 * X ^ 19
    + 236192 * X ^ 18
    + 287133 * X ^ 17
    + 213568 * X ^ 16
    + 56589 * X ^ 15
    + 36722 * X ^ 14
    + 125083 * X ^ 13
    + 99725 * X ^ 12
    - 25404 * X ^ 11
    - 31342 * X ^ 10
    + 70427 * X ^ 9
    + 55486 * X ^ 8
    - 57458 * X ^ 7
    - 48460 * X ^ 6
    + 61486 * X ^ 5
    + 51063 * X ^ 4
    - 60674 * X ^ 3
    - 50839 * X ^ 2
    + 60723 * X
    + 50881

/-- `p12Q` 模 `Φ_4` 的余。 -/
noncomputable def rem4_12 : Polynomial ℚ :=
    - 60720 * X
    - 50880

/-- 除法证书：`p12Q = Φ_4 · 商_4 + 余_4`。 -/
theorem div_cert4_12 : p12Q = phi4 * quot4_12 + rem4_12 := by
  unfold p12Q phi4 quot4_12 rem4_12
  ring

theorem rem4_12_natDegree : rem4_12.natDegree = 1 := by
  unfold rem4_12
  compute_degree!

/-- `p12Q / Φ_5` 的商。 -/
noncomputable def quot5_12 : Polynomial ℚ :=
    29393 * X ^ 43
    - 29393 * X ^ 42
    + 12597 * X ^ 41
    + 20995 * X ^ 40
    + 29835 * X ^ 39
    + 66521 * X ^ 38
    + 22750 * X ^ 37
    + 62608 * X ^ 36
    + 85683 * X ^ 35
    + 80743 * X ^ 34
    + 148395 * X ^ 33
    + 112736 * X ^ 32
    + 246428 * X ^ 31
    + 207298 * X ^ 30
    + 199420 * X ^ 29
    + 209586 * X ^ 28
    + 179491 * X ^ 27
    + 283699 * X ^ 26
    + 278551 * X ^ 25
    + 244452 * X ^ 24
    + 259935 * X ^ 23
    + 172263 * X ^ 22
    + 211129 * X ^ 21
    + 158984 * X ^ 20
    + 143179 * X ^ 19
    + 142055 * X ^ 18
    + 91460 * X ^ 17
    + 116502 * X ^ 16
    + 69529 * X ^ 15
    + 30214 * X ^ 14
    + 36017 * X ^ 13
    - 1972 * X ^ 12
    + 47884 * X ^ 11
    + 24304 * X ^ 10
    - 6554 * X ^ 9
    + 4721 * X ^ 8
    - 25332 * X ^ 7
    + 27005 * X ^ 6
    + 13129 * X ^ 5
    - 12497 * X ^ 4
    + 1723 * X ^ 3
    - 26757 * X ^ 2
    + 25214 * X
    + 12541

/-- `p12Q` 模 `Φ_5` 的余。 -/
noncomputable def rem5_12 : Polynomial ℚ :=
    - 12672 * X ^ 3
    - 10956 * X ^ 2
    - 37752 * X
    - 12540

/-- 除法证书：`p12Q = Φ_5 · 商_5 + 余_5`。 -/
theorem div_cert5_12 : p12Q = phi5 * quot5_12 + rem5_12 := by
  unfold p12Q phi5 quot5_12 rem5_12
  ring

theorem rem5_12_natDegree : rem5_12.natDegree = 3 := by
  unfold rem5_12
  compute_degree!

/-- `p12Q / Φ_6` 的商。 -/
noncomputable def quot6_12 : Polynomial ℚ :=
    29393 * X ^ 45
    + 29393 * X ^ 44
    + 12597 * X ^ 43
    + 16796 * X ^ 42
    + 67626 * X ^ 41
    + 151385 * X ^ 40
    + 236457 * X ^ 39
    + 287781 * X ^ 38
    + 318721 * X ^ 37
    + 349245 * X ^ 36
    + 430703 * X ^ 35
    + 571623 * X ^ 34
    + 814905 * X ^ 33
    + 1038882 * X ^ 32
    + 1138254 * X ^ 31
    + 1074840 * X ^ 30
    + 978809 * X ^ 29
    + 983463 * X ^ 28
    + 1155401 * X ^ 27
    + 1367717 * X ^ 26
    + 1458444 * X ^ 25
    + 1329627 * X ^ 24
    + 1037513 * X ^ 23
    + 754649 * X ^ 22
    + 662626 * X ^ 21
    + 735587 * X ^ 20
    + 819768 * X ^ 19
    + 736361 * X ^ 18
    + 479318 * X ^ 17
    + 192717 * X ^ 16
    + 57121 * X ^ 15
    + 114694 * X ^ 14
    + 239245 * X ^ 13
    + 260998 * X ^ 12
    + 121432 * X ^ 11
    - 71183 * X ^ 10
    - 147592 * X ^ 9
    - 52265 * X ^ 8
    + 108296 * X ^ 7
    + 167587 * X ^ 6
    + 63319 * X ^ 5
    - 101665 * X ^ 4
    - 164172 * X ^ 3
    - 62283 * X ^ 2
    + 101938 * X
    + 164263

/-- `p12Q` 模 `Φ_6` 的余。 -/
noncomputable def rem6_12 : Polynomial ℚ :=
    62328 * X
    - 164262

/-- 除法证书：`p12Q = Φ_6 · 商_6 + 余_6`。 -/
theorem div_cert6_12 : p12Q = phi6 * quot6_12 + rem6_12 := by
  unfold p12Q phi6 quot6_12 rem6_12
  ring

theorem rem6_12_natDegree : rem6_12.natDegree = 1 := by
  unfold rem6_12
  compute_degree!

/-- `p12Q / Φ_7` 的商。 -/
noncomputable def quot7_12 : Polynomial ℚ :=
    29393 * X ^ 41
    - 29393 * X ^ 40
    + 12597 * X ^ 39
    + 20995 * X ^ 38
    + 29835 * X ^ 37
    + 37128 * X ^ 36
    + 52143 * X ^ 35
    + 79404 * X ^ 34
    + 35295 * X ^ 33
    + 63505 * X ^ 32
    + 102869 * X ^ 31
    + 119821 * X ^ 30
    + 220948 * X ^ 29
    + 173758 * X ^ 28
    + 198081 * X ^ 27
    + 96486 * X ^ 26
    + 130260 * X ^ 25
    + 140140 * X ^ 24
    + 191074 * X ^ 23
    + 265980 * X ^ 22
    + 224107 * X ^ 21
    + 190853 * X ^ 20
    + 23916 * X ^ 19
    + 10693 * X ^ 18
    + 38867 * X ^ 17
    + 73194 * X ^ 16
    + 185177 * X ^ 15
    + 129480 * X ^ 14
    + 101398 * X ^ 13
    - 89049 * X ^ 12
    - 95345 * X ^ 11
    - 54565 * X ^ 10
    + 4576 * X ^ 9
    + 139952 * X ^ 8
    + 92712 * X ^ 7
    + 70102 * X ^ 6
    - 112409 * X ^ 5
    - 116224 * X ^ 4
    - 65740 * X ^ 3
    - 1367 * X ^ 2
    + 136954 * X
    + 91287

/-- `p12Q` 模 `Φ_7` 的余。 -/
noncomputable def rem7_12 : Polynomial ℚ :=
    68311 * X ^ 5
    - 44686 * X ^ 4
    - 161085 * X ^ 3
    - 226832 * X ^ 2
    - 228238 * X
    - 91286

/-- 除法证书：`p12Q = Φ_7 · 商_7 + 余_7`。 -/
theorem div_cert7_12 : p12Q = phi7 * quot7_12 + rem7_12 := by
  unfold p12Q phi7 quot7_12 rem7_12
  ring

theorem rem7_12_natDegree : rem7_12.natDegree = 5 := by
  unfold rem7_12
  compute_degree!

/-- `p12Q / Φ_8` 的商。 -/
noncomputable def quot8_12 : Polynomial ℚ :=
    29393 * X ^ 43
    + 12597 * X ^ 41
    + 33592 * X ^ 40
    + 34034 * X ^ 39
    + 100555 * X ^ 38
    + 140101 * X ^ 37
    + 169117 * X ^ 36
    + 233363 * X ^ 35
    + 217750 * X ^ 34
    + 260078 * X ^ 33
    + 321048 * X ^ 32
    + 440622 * X ^ 31
    + 577850 * X ^ 30
    + 654199 * X ^ 29
    + 654420 * X ^ 28
    + 601601 * X ^ 27
    + 501644 * X ^ 26
    + 496548 * X ^ 25
    + 541359 * X ^ 24
    + 644527 * X ^ 23
    + 737256 * X ^ 22
    + 669782 * X ^ 21
    + 505404 * X ^ 20
    + 300963 * X ^ 19
    + 90354 * X ^ 18
    + 77025 * X ^ 17
    + 146776 * X ^ 16
    + 261762 * X ^ 15
    + 359406 * X ^ 14
    + 266697 * X ^ 13
    + 103514 * X ^ 12
    - 80090 * X ^ 11
    - 222959 * X ^ 10
    - 167018 * X ^ 9
    - 35131 * X ^ 8
    + 125113 * X ^ 7
    + 247103 * X ^ 6
    + 179987 * X ^ 5
    + 42157 * X ^ 4
    - 121085 * X ^ 3
    - 244500 * X ^ 2
    - 179175 * X
    - 41933

/-- `p12Q` 模 `Φ_8` 的余。 -/
noncomputable def rem8_12 : Polynomial ℚ :=
    121134 * X ^ 3
    + 244542 * X ^ 2
    + 179178 * X
    + 41934

/-- 除法证书：`p12Q = Φ_8 · 商_8 + 余_8`。 -/
theorem div_cert8_12 : p12Q = phi8 * quot8_12 + rem8_12 := by
  unfold p12Q phi8 quot8_12 rem8_12
  ring

theorem rem8_12_natDegree : rem8_12.natDegree = 3 := by
  unfold rem8_12
  compute_degree!

/-- `p12Q / Φ_9` 的商。 -/
noncomputable def quot9_12 : Polynomial ℚ :=
    29393 * X ^ 41
    + 12597 * X ^ 39
    + 4199 * X ^ 38
    + 63427 * X ^ 37
    + 87958 * X ^ 36
    + 119106 * X ^ 35
    + 139282 * X ^ 34
    + 166842 * X ^ 33
    + 195000 * X ^ 32
    + 197470 * X ^ 31
    + 235365 * X ^ 30
    + 359879 * X ^ 29
    + 458848 * X ^ 28
    + 512070 * X ^ 27
    + 420589 * X ^ 26
    + 385905 * X ^ 25
    + 332059 * X ^ 24
    + 370279 * X ^ 23
    + 351026 * X ^ 22
    + 401999 * X ^ 21
    + 448032 * X ^ 20
    + 429399 * X ^ 19
    + 312705 * X ^ 18
    + 127179 * X ^ 17
    + 47185 * X ^ 16
    + 32103 * X ^ 15
    + 76969 * X ^ 14
    + 86141 * X ^ 13
    + 104952 * X ^ 12
    + 139574 * X ^ 11
    + 116964 * X ^ 10
    + 44617 * X ^ 9
    - 80096 * X ^ 8
    - 103426 * X ^ 7
    - 81186 * X ^ 6
    - 14455 * X ^ 5
    + 10606 * X ^ 4
    + 49538 * X ^ 3
    + 101577 * X ^ 2
    + 96848 * X
    + 34251

/-- `p12Q` 模 `Φ_9` 的余。 -/
noncomputable def rem9_12 : Polynomial ℚ :=
    - 86310 * X ^ 5
    - 107230 * X ^ 4
    - 83740 * X ^ 3
    - 101535 * X ^ 2
    - 96845 * X
    - 34250

/-- 除法证书：`p12Q = Φ_9 · 商_9 + 余_9`。 -/
theorem div_cert9_12 : p12Q = phi9 * quot9_12 + rem9_12 := by
  unfold p12Q phi9 quot9_12 rem9_12
  ring

theorem rem9_12_natDegree : rem9_12.natDegree = 5 := by
  unfold rem9_12
  compute_degree!

/-- `p12Q / Φ_10` 的商。 -/
noncomputable def quot10_12 : Polynomial ℚ :=
    29393 * X ^ 43
    + 29393 * X ^ 42
    + 12597 * X ^ 41
    + 46189 * X ^ 40
    + 97019 * X ^ 39
    + 134589 * X ^ 38
    + 223860 * X ^ 37
    + 342810 * X ^ 36
    + 423917 * X ^ 35
    + 488683 * X ^ 34
    + 583895 * X ^ 33
    + 666484 * X ^ 32
    + 821340 * X ^ 31
    + 1045668 * X ^ 30
    + 1221194 * X ^ 29
    + 1305850 * X ^ 28
    + 1351207 * X ^ 27
    + 1300377 * X ^ 26
    + 1184573 * X ^ 25
    + 1125332 * X ^ 24
    + 1136057 * X ^ 23
    + 1133821 * X ^ 22
    + 1104853 * X ^ 21
    + 1028520 * X ^ 20
    + 866921 * X ^ 19
    + 637043 * X ^ 18
    + 440596 * X ^ 17
    + 294134 * X ^ 16
    + 186385 * X ^ 15
    + 145564 * X ^ 14
    + 156439 * X ^ 13
    + 153416 * X ^ 12
    + 137828 * X ^ 11
    + 131734 * X ^ 10
    + 90562 * X ^ 9
    + 11623 * X ^ 8
    - 40010 * X ^ 7
    - 68661 * X ^ 6
    - 94621 * X ^ 5
    - 70567 * X ^ 4
    - 569 * X ^ 3
    + 46641 * X ^ 2
    + 72076 * X
    + 95657

/-- `p12Q` 模 `Φ_10` 的余。 -/
noncomputable def rem10_12 : Polynomial ℚ :=
    70840 * X ^ 3
    - 70180 * X ^ 2
    + 23584 * X
    - 95656

/-- 除法证书：`p12Q = Φ_10 · 商_10 + 余_10`。 -/
theorem div_cert10_12 : p12Q = phi10 * quot10_12 + rem10_12 := by
  unfold p12Q phi10 quot10_12 rem10_12
  ring

theorem rem10_12_natDegree : rem10_12.natDegree = 3 := by
  unfold rem10_12
  compute_degree!

/-- `p12Q / Φ_11` 的商。 -/
noncomputable def quot11_12 : Polynomial ℚ :=
    29393 * X ^ 37
    - 29393 * X ^ 36
    + 12597 * X ^ 35
    + 20995 * X ^ 34
    + 29835 * X ^ 33
    + 37128 * X ^ 32
    + 52143 * X ^ 31
    + 50011 * X ^ 30
    + 64688 * X ^ 29
    + 50908 * X ^ 28
    + 81874 * X ^ 27
    + 119379 * X ^ 26
    + 154427 * X ^ 25
    + 134212 * X ^ 24
    + 139672 * X ^ 23
    + 91026 * X ^ 22
    + 103883 * X ^ 21
    + 89414 * X ^ 20
    + 121264 * X ^ 19
    + 109720 * X ^ 18
    + 101257 * X ^ 17
    + 74646 * X ^ 16
    + 46809 * X ^ 15
    + 34860 * X ^ 14
    + 32939 * X ^ 13
    + 21792 * X ^ 12
    + 10223 * X ^ 11
    + 9256 * X ^ 10
    - 41 * X ^ 9
    + 8299 * X ^ 8
    + 3682 * X ^ 7
    + 7825 * X ^ 6
    + 6028 * X ^ 5
    + 1584 * X ^ 4
    - 1908 * X ^ 3
    + 1643 * X ^ 2
    - 1568 * X
    - 10656

/-- `p12Q` 模 `Φ_11` 的余。 -/
noncomputable def rem11_12 : Polynomial ℚ :=
    - 1919 * X ^ 9
    - 7903 * X ^ 8
    - 2602 * X ^ 7
    - 345 * X ^ 6
    + 5689 * X ^ 5
    + 11129 * X ^ 4
    + 12538 * X ^ 3
    + 10623 * X ^ 2
    + 12227 * X
    + 10657

/-- 除法证书：`p12Q = Φ_11 · 商_11 + 余_11`。 -/
theorem div_cert11_12 : p12Q = phi11 * quot11_12 + rem11_12 := by
  unfold p12Q phi11 quot11_12 rem11_12
  ring

theorem rem11_12_natDegree : rem11_12.natDegree = 9 := by
  unfold rem11_12
  compute_degree!

/-! ## 四、逐档不可整除：`¬ Φ_d ∣ p12Q` -/

/-- `Φ_1 ∤ P₁₂`（余数非零，且次数低于 `Φ_1`）。 -/
theorem not_dvd_phi1_12 : ¬ phi1 ∣ p12Q := by
  have hq : phi1 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi1_natDegree]
    norm_num)
  have hr : rem1_12 ≠ 0 := by
    unfold rem1_12
    norm_num
  have hd : rem1_12.natDegree < phi1.natDegree := by
    rw [rem1_12_natDegree, phi1_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert1_12 hq hr hd

/-- `Φ_2 ∤ P₁₂`（余数非零，且次数低于 `Φ_2`）。 -/
theorem not_dvd_phi2_12 : ¬ phi2 ∣ p12Q := by
  have hq : phi2 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi2_natDegree]
    norm_num)
  have hr : rem2_12 ≠ 0 := by
    unfold rem2_12
    norm_num
  have hd : rem2_12.natDegree < phi2.natDegree := by
    rw [rem2_12_natDegree, phi2_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert2_12 hq hr hd

/-- `Φ_3 ∤ P₁₂`（余数非零，且次数低于 `Φ_3`）。 -/
theorem not_dvd_phi3_12 : ¬ phi3 ∣ p12Q := by
  have hq : phi3 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi3_natDegree]
    norm_num)
  have hr : rem3_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem3_12_natDegree]
    norm_num)
  have hd : rem3_12.natDegree < phi3.natDegree := by
    rw [rem3_12_natDegree, phi3_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert3_12 hq hr hd

/-- `Φ_4 ∤ P₁₂`（余数非零，且次数低于 `Φ_4`）。 -/
theorem not_dvd_phi4_12 : ¬ phi4 ∣ p12Q := by
  have hq : phi4 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi4_natDegree]
    norm_num)
  have hr : rem4_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem4_12_natDegree]
    norm_num)
  have hd : rem4_12.natDegree < phi4.natDegree := by
    rw [rem4_12_natDegree, phi4_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert4_12 hq hr hd

/-- `Φ_5 ∤ P₁₂`（余数非零，且次数低于 `Φ_5`）。 -/
theorem not_dvd_phi5_12 : ¬ phi5 ∣ p12Q := by
  have hq : phi5 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi5_natDegree]
    norm_num)
  have hr : rem5_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem5_12_natDegree]
    norm_num)
  have hd : rem5_12.natDegree < phi5.natDegree := by
    rw [rem5_12_natDegree, phi5_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert5_12 hq hr hd

/-- `Φ_6 ∤ P₁₂`（余数非零，且次数低于 `Φ_6`）。 -/
theorem not_dvd_phi6_12 : ¬ phi6 ∣ p12Q := by
  have hq : phi6 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi6_natDegree]
    norm_num)
  have hr : rem6_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem6_12_natDegree]
    norm_num)
  have hd : rem6_12.natDegree < phi6.natDegree := by
    rw [rem6_12_natDegree, phi6_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert6_12 hq hr hd

/-- `Φ_7 ∤ P₁₂`（余数非零，且次数低于 `Φ_7`）。 -/
theorem not_dvd_phi7_12 : ¬ phi7 ∣ p12Q := by
  have hq : phi7 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi7_natDegree]
    norm_num)
  have hr : rem7_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem7_12_natDegree]
    norm_num)
  have hd : rem7_12.natDegree < phi7.natDegree := by
    rw [rem7_12_natDegree, phi7_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert7_12 hq hr hd

/-- `Φ_8 ∤ P₁₂`（余数非零，且次数低于 `Φ_8`）。 -/
theorem not_dvd_phi8_12 : ¬ phi8 ∣ p12Q := by
  have hq : phi8 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi8_natDegree]
    norm_num)
  have hr : rem8_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem8_12_natDegree]
    norm_num)
  have hd : rem8_12.natDegree < phi8.natDegree := by
    rw [rem8_12_natDegree, phi8_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert8_12 hq hr hd

/-- `Φ_9 ∤ P₁₂`（余数非零，且次数低于 `Φ_9`）。 -/
theorem not_dvd_phi9_12 : ¬ phi9 ∣ p12Q := by
  have hq : phi9 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi9_natDegree]
    norm_num)
  have hr : rem9_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem9_12_natDegree]
    norm_num)
  have hd : rem9_12.natDegree < phi9.natDegree := by
    rw [rem9_12_natDegree, phi9_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert9_12 hq hr hd

/-- `Φ_10 ∤ P₁₂`（余数非零，且次数低于 `Φ_10`）。 -/
theorem not_dvd_phi10_12 : ¬ phi10 ∣ p12Q := by
  have hq : phi10 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi10_natDegree]
    norm_num)
  have hr : rem10_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem10_12_natDegree]
    norm_num)
  have hd : rem10_12.natDegree < phi10.natDegree := by
    rw [rem10_12_natDegree, phi10_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert10_12 hq hr hd

/-- `Φ_11 ∤ P₁₂`（余数非零，且次数低于 `Φ_11`）。 -/
theorem not_dvd_phi11_12 : ¬ phi11 ∣ p12Q := by
  have hq : phi11 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi11_natDegree]
    norm_num)
  have hr : rem11_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem11_12_natDegree]
    norm_num)
  have hd : rem11_12.natDegree < phi11.natDegree := by
    rw [rem11_12_natDegree, phi11_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert11_12 hq hr hd

/-! ## 五、打包 -/

/-- 本批判决：`P₁₂` 不被任何 `Φ_d`（`d = 1 … 11`）整除，`Φ_11` 确实是 `X^11 − 1` 的因子，
    `p12Q` 次数为 `47`。 -/
theorem cyclotomicTwelfth_verdict :
    (¬ phi1 ∣ p12Q) ∧ (¬ phi2 ∣ p12Q) ∧ (¬ phi3 ∣ p12Q) ∧ (¬ phi4 ∣ p12Q) ∧ (¬ phi5 ∣ p12Q) ∧ (¬ phi6 ∣ p12Q) ∧ (¬ phi7 ∣ p12Q) ∧ (¬ phi8 ∣ p12Q) ∧ (¬ phi9 ∣ p12Q) ∧ (¬ phi10 ∣ p12Q) ∧ (¬ phi11 ∣ p12Q) ∧ (phi11 ∣ X ^ 11 - 1) ∧ p12Q.natDegree = 47 := by
  refine ⟨not_dvd_phi1_12, not_dvd_phi2_12, not_dvd_phi3_12, not_dvd_phi4_12, not_dvd_phi5_12, not_dvd_phi6_12, not_dvd_phi7_12, not_dvd_phi8_12, not_dvd_phi9_12, not_dvd_phi10_12, not_dvd_phi11_12,
    phi11_dvd_pow, p12Q_natDegree⟩

end MUFPF.KoenigsCyclotomicTwelfth
