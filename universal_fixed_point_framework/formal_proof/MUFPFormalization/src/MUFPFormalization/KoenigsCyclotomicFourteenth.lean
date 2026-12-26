/-
  MUFPF · 第 375 批：`P₁₄` 的复域障碍逐因子排除（`Φ_d ∤ P₁₄`，`d = 1 … 13`）＋ `Φ_13` 的识别

  第 371 批在 `ℚ[X]` 上关掉了 `P₁₃` 的 `Φ_d`（`d ≤ 12`）障碍，第 374 批造出了分子对象 `P₁₄`。
  本批把同一套证书推到 `P₁₄`，并把分圆档位补到 `Φ_13`：

  ① 新建 `p14Q : ℚ[X]`（68 项、常数项 `1`、只缺 `a^67`、首项 `185725`），系数逐项转录自
     `p14Poly`（第 374 批），并以 `p14Q_map` 与 `p14P : ℝ[X]` 对钉。
  ② `Φ_1 … Φ_12` 复用第 368／370／371 批的显式因子；新增 `Φ_13 = X^12 + X^11 + … + X + 1`
     （`13` 为素数故就是几何和），机检 `Φ_13 ∣ X^13 − 1`（显式余因子 `X − 1`），
     并把 `Φ_13` 识别为 `cyclotomic 13 ℚ`（`properDivisors 13 = {1}`，故只需 `Φ_13 · Φ_1 = X^13 − 1`）。
  ③ 逐档给除法证书 `p14Q = Φ_d · 商_d + 余_d`（`余_d ≠ 0`、`deg 余_d < deg Φ_d`），
     从而 `¬ Φ_d ∣ p14Q`，`d = 1 … 13` 全档。商/余由脚本在 `ℚ[X]` 上做首一除得
     （`Φ_d` 首一，故商余均为整系数），写入前已断言 `Φ_d·商 + 余 = p14Q`、余数非零、
     余数次数低于 `Φ_d`。

  一条顺带的对钉（不是设计，是验算撞上的）：`d = 1` 的余数 `= 1556755200 = P₁₄(1)`，
  `d = 2` 的余数 `= 2162160 = P₁₄(−1)`，与第 374 批的端点值完全一致 ——
  两条独立通道（`X − 1` 除法的余数 vs `p14Poly` 的求值）互相对上。

  诚实边界（五条）：
  1. 只覆盖 `P₁₄` 一个多项式；`d ≤ 13` 只覆盖 `k ≤ 13`（仅当 `d ∣ k` 时 `Φ_d` 才是
     `X^k − 1` 的因子）。
  2. `Φ_d = cyclotomic d ℚ` 的识别本批只做 `Φ_13` 一档（`Φ_1 … Φ_10` 在 369、`Φ_11`／`Φ_12` 在 372）；
     装配成 `IsCoprime (X^k − 1) P₁₄`（`k ≤ 13`）留待下一批。
  3. `p14Q` 与 `p14P` 的一致性由 `p14Q_map` 一条桥保证；转录自洽性未与独立递推通道
     （`§286` 递推）重算对照 —— 这条负债从 370 起一直挂着。
  4. 除法证书只证明「余数非零」，不证明余数「最小」的结构意义；余系数大小无结构含义。
  5. 全部在 `ℚ[X]` 上做，`a` 的取值域仍是 ℝ；复域本体尚未出现。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomicThirteenth
import MUFPFormalization.KoenigsCyclotomicAssemble
import MUFPFormalization.KoenigsFourteenth

namespace MUFPF.KoenigsCyclotomicFourteenth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsCyclotomicTwelfth
open MUFPF.KoenigsCyclotomicThirteenth
open MUFPF.KoenigsCyclotomicAssemble
open MUFPF.KoenigsPolyCoeffs

set_option maxRecDepth 10000

/-! ## 一、`P₁₄` 的 `ℝ` 与 `ℚ` 版本 -/

/-- `P₁₄` 的 `ℝ` 版本：68 项、常数项 `1`、只缺 `a^67`。系数逐项转录自 `p14Poly`（第 374 批）。 -/
noncomputable def p14P : Polynomial ℝ :=
    185725 * X ^ 68
    + 81719 * X ^ 66
    + 222870 * X ^ 65
    + 436050 * X ^ 64
    + 729980 * X ^ 63
    + 1189286 * X ^ 62
    + 1744200 * X ^ 61
    + 2554386 * X ^ 60
    + 3436516 * X ^ 59
    + 4677856 * X ^ 58
    + 6090981 * X ^ 57
    + 8264584 * X ^ 56
    + 10871109 * X ^ 55
    + 14576262 * X ^ 54
    + 18168505 * X ^ 53
    + 22148870 * X ^ 52
    + 26069454 * X ^ 51
    + 30636095 * X ^ 50
    + 35265474 * X ^ 49
    + 40702654 * X ^ 48
    + 46293439 * X ^ 47
    + 52269486 * X ^ 46
    + 57861451 * X ^ 45
    + 62982051 * X ^ 44
    + 66749015 * X ^ 43
    + 69575969 * X ^ 42
    + 71341872 * X ^ 41
    + 72790895 * X ^ 40
    + 73524660 * X ^ 39
    + 73892226 * X ^ 38
    + 73019320 * X ^ 37
    + 71321027 * X ^ 36
    + 68031820 * X ^ 35
    + 63837582 * X ^ 34
    + 58726922 * X ^ 33
    + 53300222 * X ^ 32
    + 47884471 * X ^ 31
    + 42824522 * X ^ 30
    + 37825473 * X ^ 29
    + 32933933 * X ^ 28
    + 28077552 * X ^ 27
    + 23421173 * X ^ 26
    + 19032025 * X ^ 25
    + 15176863 * X ^ 24
    + 11882596 * X ^ 23
    + 9287827 * X ^ 22
    + 7139667 * X ^ 21
    + 5423715 * X ^ 20
    + 4023387 * X ^ 19
    + 2867183 * X ^ 18
    + 1948353 * X ^ 17
    + 1275523 * X ^ 16
    + 832513 * X ^ 15
    + 532133 * X ^ 14
    + 344575 * X ^ 13
    + 213557 * X ^ 12
    + 119133 * X ^ 11
    + 63008 * X ^ 10
    + 30959 * X ^ 9
    + 13002 * X ^ 8
    + 6735 * X ^ 7
    + 2858 * X ^ 6
    + 1436 * X ^ 5
    + 432 * X ^ 4
    + 50 * X ^ 3
    + 5 * X ^ 2
    + 7 * X
    + 1

/-- `P₁₄` 的 `ℚ` 版本：68 项、常数项 `1`、只缺 `a^67`、首项 `185725`。 -/
noncomputable def p14Q : Polynomial ℚ :=
    185725 * X ^ 68
    + 81719 * X ^ 66
    + 222870 * X ^ 65
    + 436050 * X ^ 64
    + 729980 * X ^ 63
    + 1189286 * X ^ 62
    + 1744200 * X ^ 61
    + 2554386 * X ^ 60
    + 3436516 * X ^ 59
    + 4677856 * X ^ 58
    + 6090981 * X ^ 57
    + 8264584 * X ^ 56
    + 10871109 * X ^ 55
    + 14576262 * X ^ 54
    + 18168505 * X ^ 53
    + 22148870 * X ^ 52
    + 26069454 * X ^ 51
    + 30636095 * X ^ 50
    + 35265474 * X ^ 49
    + 40702654 * X ^ 48
    + 46293439 * X ^ 47
    + 52269486 * X ^ 46
    + 57861451 * X ^ 45
    + 62982051 * X ^ 44
    + 66749015 * X ^ 43
    + 69575969 * X ^ 42
    + 71341872 * X ^ 41
    + 72790895 * X ^ 40
    + 73524660 * X ^ 39
    + 73892226 * X ^ 38
    + 73019320 * X ^ 37
    + 71321027 * X ^ 36
    + 68031820 * X ^ 35
    + 63837582 * X ^ 34
    + 58726922 * X ^ 33
    + 53300222 * X ^ 32
    + 47884471 * X ^ 31
    + 42824522 * X ^ 30
    + 37825473 * X ^ 29
    + 32933933 * X ^ 28
    + 28077552 * X ^ 27
    + 23421173 * X ^ 26
    + 19032025 * X ^ 25
    + 15176863 * X ^ 24
    + 11882596 * X ^ 23
    + 9287827 * X ^ 22
    + 7139667 * X ^ 21
    + 5423715 * X ^ 20
    + 4023387 * X ^ 19
    + 2867183 * X ^ 18
    + 1948353 * X ^ 17
    + 1275523 * X ^ 16
    + 832513 * X ^ 15
    + 532133 * X ^ 14
    + 344575 * X ^ 13
    + 213557 * X ^ 12
    + 119133 * X ^ 11
    + 63008 * X ^ 10
    + 30959 * X ^ 9
    + 13002 * X ^ 8
    + 6735 * X ^ 7
    + 2858 * X ^ 6
    + 1436 * X ^ 5
    + 432 * X ^ 4
    + 50 * X ^ 3
    + 5 * X ^ 2
    + 7 * X
    + 1

/-- `p14Q` 的次数：`68`。 -/
theorem p14Q_natDegree : p14Q.natDegree = 68 := by
  unfold p14Q
  compute_degree!

/-- 转录通道与实域对象对钉：`p14Q` 经 `ℚ → ℝ` 映射后逐项等于 `p14P`。 -/
theorem p14Q_map : p14Q.map (algebraMap ℚ ℝ) = p14P := by
  unfold p14Q p14P
  simp only [← Polynomial.C_ofNat, Polynomial.map_add, Polynomial.map_mul,
    Polynomial.map_pow, Polynomial.map_X, Polynomial.map_C]
  norm_num

/-! ## 二、`Φ_13` 的显式因子与识别（`Φ_1 … Φ_12` 复用第 368／370／371 批） -/

/-- `Φ_13`：`13` 阶本原单位根的极小多项式 `X^12 + X^11 + … + X + 1`。 -/
noncomputable def phi13 : Polynomial ℚ :=
      X ^ 12
      + X ^ 11
      + X ^ 10
      + X ^ 9
      + X ^ 8
      + X ^ 7
      + X ^ 6
      + X ^ 5
      + X ^ 4
      + X ^ 3
      + X ^ 2
      + X ^ 1
      + 1

theorem phi13_natDegree : phi13.natDegree = 12 := by
  unfold phi13
  compute_degree!

/-- `Φ_13 ∣ X^13 − 1`（显式余因子 `X − 1`）。 -/
theorem phi13_dvd_pow : phi13 ∣ X ^ 13 - 1 := by
  refine ⟨X - 1, ?_⟩
  unfold phi13
  ring

/-- `Φ_13`（几何和）就是 `mathlib` 的 `cyclotomic 13 ℚ`：`13` 的真因子只有 `1`，
故只需 `Φ_13 · Φ_1 = X^13 − 1`。 -/
theorem phi13_eq_cyclotomic : phi13 = cyclotomic 13 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 13)]
  rw [show Nat.properDivisors 13 = {1} from by decide]
  rw [Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic]
  unfold phi1 phi13
  ring

/-! ## 三、除法证书：`p14Q = Φ_d · 商_d + 余_d`（`d = 1 … 13`） -/

/-- `p14Q / Φ_1` 的商。 -/
noncomputable def quot1_14 : Polynomial ℚ :=
    185725 * X ^ 67
    + 185725 * X ^ 66
    + 267444 * X ^ 65
    + 490314 * X ^ 64
    + 926364 * X ^ 63
    + 1656344 * X ^ 62
    + 2845630 * X ^ 61
    + 4589830 * X ^ 60
    + 7144216 * X ^ 59
    + 10580732 * X ^ 58
    + 15258588 * X ^ 57
    + 21349569 * X ^ 56
    + 29614153 * X ^ 55
    + 40485262 * X ^ 54
    + 55061524 * X ^ 53
    + 73230029 * X ^ 52
    + 95378899 * X ^ 51
    + 121448353 * X ^ 50
    + 152084448 * X ^ 49
    + 187349922 * X ^ 48
    + 228052576 * X ^ 47
    + 274346015 * X ^ 46
    + 326615501 * X ^ 45
    + 384476952 * X ^ 44
    + 447459003 * X ^ 43
    + 514208018 * X ^ 42
    + 583783987 * X ^ 41
    + 655125859 * X ^ 40
    + 727916754 * X ^ 39
    + 801441414 * X ^ 38
    + 875333640 * X ^ 37
    + 948352960 * X ^ 36
    + 1019673987 * X ^ 35
    + 1087705807 * X ^ 34
    + 1151543389 * X ^ 33
    + 1210270311 * X ^ 32
    + 1263570533 * X ^ 31
    + 1311455004 * X ^ 30
    + 1354279526 * X ^ 29
    + 1392104999 * X ^ 28
    + 1425038932 * X ^ 27
    + 1453116484 * X ^ 26
    + 1476537657 * X ^ 25
    + 1495569682 * X ^ 24
    + 1510746545 * X ^ 23
    + 1522629141 * X ^ 22
    + 1531916968 * X ^ 21
    + 1539056635 * X ^ 20
    + 1544480350 * X ^ 19
    + 1548503737 * X ^ 18
    + 1551370920 * X ^ 17
    + 1553319273 * X ^ 16
    + 1554594796 * X ^ 15
    + 1555427309 * X ^ 14
    + 1555959442 * X ^ 13
    + 1556304017 * X ^ 12
    + 1556517574 * X ^ 11
    + 1556636707 * X ^ 10
    + 1556699715 * X ^ 9
    + 1556730674 * X ^ 8
    + 1556743676 * X ^ 7
    + 1556750411 * X ^ 6
    + 1556753269 * X ^ 5
    + 1556754705 * X ^ 4
    + 1556755137 * X ^ 3
    + 1556755187 * X ^ 2
    + 1556755192 * X
    + 1556755199

/-- `p14Q` 模 `Φ_1` 的余。 -/
noncomputable def rem1_14 : Polynomial ℚ :=
    1556755200 * X ^ 0

/-- 除法证书：`p14Q = Φ_1 · 商_1 + 余_1`。 -/
theorem div_cert1_14 : p14Q = phi1 * quot1_14 + rem1_14 := by
  unfold p14Q phi1 quot1_14 rem1_14
  ring

theorem rem1_14_natDegree : rem1_14.natDegree = 0 := by
  unfold rem1_14
  compute_degree!

/-- `p14Q / Φ_2` 的商。 -/
noncomputable def quot2_14 : Polynomial ℚ :=
    185725 * X ^ 67
    - 185725 * X ^ 66
    + 267444 * X ^ 65
    - 44574 * X ^ 64
    + 480624 * X ^ 63
    + 249356 * X ^ 62
    + 939930 * X ^ 61
    + 804270 * X ^ 60
    + 1750116 * X ^ 59
    + 1686400 * X ^ 58
    + 2991456 * X ^ 57
    + 3099525 * X ^ 56
    + 5165059 * X ^ 55
    + 5706050 * X ^ 54
    + 8870212 * X ^ 53
    + 9298293 * X ^ 52
    + 12850577 * X ^ 51
    + 13218877 * X ^ 50
    + 17417218 * X ^ 49
    + 17848256 * X ^ 48
    + 22854398 * X ^ 47
    + 23439041 * X ^ 46
    + 28830445 * X ^ 45
    + 29031006 * X ^ 44
    + 33951045 * X ^ 43
    + 32797970 * X ^ 42
    + 36777999 * X ^ 41
    + 34563873 * X ^ 40
    + 38227022 * X ^ 39
    + 35297638 * X ^ 38
    + 38594588 * X ^ 37
    + 34424732 * X ^ 36
    + 36896295 * X ^ 35
    + 31135525 * X ^ 34
    + 32702057 * X ^ 33
    + 26024865 * X ^ 32
    + 27275357 * X ^ 31
    + 20609114 * X ^ 30
    + 22215408 * X ^ 29
    + 15610065 * X ^ 28
    + 17323868 * X ^ 27
    + 10753684 * X ^ 26
    + 12667489 * X ^ 25
    + 6364536 * X ^ 24
    + 8812327 * X ^ 23
    + 3070269 * X ^ 22
    + 6217558 * X ^ 21
    + 922109 * X ^ 20
    + 4501606 * X ^ 19
    - 478219 * X ^ 18
    + 3345402 * X ^ 17
    - 1397049 * X ^ 16
    + 2672572 * X ^ 15
    - 1840059 * X ^ 14
    + 2372192 * X ^ 13
    - 2027617 * X ^ 12
    + 2241174 * X ^ 11
    - 2122041 * X ^ 10
    + 2185049 * X ^ 9
    - 2154090 * X ^ 8
    + 2167092 * X ^ 7
    - 2160357 * X ^ 6
    + 2163215 * X ^ 5
    - 2161779 * X ^ 4
    + 2162211 * X ^ 3
    - 2162161 * X ^ 2
    + 2162166 * X
    - 2162159

/-- `p14Q` 模 `Φ_2` 的余。 -/
noncomputable def rem2_14 : Polynomial ℚ :=
    2162160 * X ^ 0

/-- 除法证书：`p14Q = Φ_2 · 商_2 + 余_2`。 -/
theorem div_cert2_14 : p14Q = phi2 * quot2_14 + rem2_14 := by
  unfold p14Q phi2 quot2_14 rem2_14
  ring

theorem rem2_14_natDegree : rem2_14.natDegree = 0 := by
  unfold rem2_14
  compute_degree!

/-- `p14Q / Φ_3` 的商。 -/
noncomputable def quot3_14 : Polynomial ℚ :=
    185725 * X ^ 66
    - 185725 * X ^ 65
    + 81719 * X ^ 64
    + 326876 * X ^ 63
    + 27455 * X ^ 62
    + 375649 * X ^ 61
    + 786182 * X ^ 60
    + 582369 * X ^ 59
    + 1185835 * X ^ 58
    + 1668312 * X ^ 57
    + 1823709 * X ^ 56
    + 2598960 * X ^ 55
    + 3841915 * X ^ 54
    + 4430234 * X ^ 53
    + 6304113 * X ^ 52
    + 7434158 * X ^ 51
    + 8410599 * X ^ 50
    + 10224697 * X ^ 49
    + 12000799 * X ^ 48
    + 13039978 * X ^ 47
    + 15661877 * X ^ 46
    + 17591584 * X ^ 45
    + 19016025 * X ^ 44
    + 21253842 * X ^ 43
    + 22712184 * X ^ 42
    + 22782989 * X ^ 41
    + 24080796 * X ^ 40
    + 24478087 * X ^ 39
    + 24232012 * X ^ 38
    + 24814561 * X ^ 37
    + 24845653 * X ^ 36
    + 23359106 * X ^ 35
    + 23116268 * X ^ 34
    + 21556446 * X ^ 33
    + 19164868 * X ^ 32
    + 18005608 * X ^ 31
    + 16129746 * X ^ 30
    + 13749117 * X ^ 29
    + 12945659 * X ^ 28
    + 11130697 * X ^ 27
    + 8857577 * X ^ 26
    + 8089278 * X ^ 25
    + 6474318 * X ^ 24
    + 4468429 * X ^ 23
    + 4234116 * X ^ 22
    + 3180051 * X ^ 21
    + 1873660 * X ^ 20
    + 2085956 * X ^ 19
    + 1464099 * X ^ 18
    + 473332 * X ^ 17
    + 929752 * X ^ 16
    + 545269 * X ^ 15
    - 199498 * X ^ 14
    + 486742 * X ^ 13
    + 244889 * X ^ 12
    - 387056 * X ^ 11
    + 355724 * X ^ 10
    + 150465 * X ^ 9
    - 443181 * X ^ 8
    + 323675 * X ^ 7
    + 132508 * X ^ 6
    - 449448 * X ^ 5
    + 319798 * X ^ 4
    + 131086 * X ^ 3
    - 450452 * X ^ 2
    + 319416 * X
    + 131041

/-- `p14Q` 模 `Φ_3` 的余。 -/
noncomputable def rem3_14 : Polynomial ℚ :=
    - 131040 * X ^ 0
    - 450450 * X ^ 1

/-- 除法证书：`p14Q = Φ_3 · 商_3 + 余_3`。 -/
theorem div_cert3_14 : p14Q = phi3 * quot3_14 + rem3_14 := by
  unfold p14Q phi3 quot3_14 rem3_14
  ring

theorem rem3_14_natDegree : rem3_14.natDegree = 1 := by
  unfold rem3_14
  compute_degree!

/-- `p14Q / Φ_4` 的商。 -/
noncomputable def quot4_14 : Polynomial ℚ :=
    185725 * X ^ 66
    - 104006 * X ^ 64
    + 222870 * X ^ 63
    + 540056 * X ^ 62
    + 507110 * X ^ 61
    + 649230 * X ^ 60
    + 1237090 * X ^ 59
    + 1905156 * X ^ 58
    + 2199426 * X ^ 57
    + 2772700 * X ^ 56
    + 3891555 * X ^ 55
    + 5491884 * X ^ 54
    + 6979554 * X ^ 53
    + 9084378 * X ^ 52
    + 11188951 * X ^ 51
    + 13064492 * X ^ 50
    + 14880503 * X ^ 49
    + 17571603 * X ^ 48
    + 20384971 * X ^ 47
    + 23131051 * X ^ 46
    + 25908468 * X ^ 45
    + 29138435 * X ^ 44
    + 31952983 * X ^ 43
    + 33843616 * X ^ 42
    + 34796032 * X ^ 41
    + 35732353 * X ^ 40
    + 36545840 * X ^ 39
    + 37058542 * X ^ 38
    + 36978820 * X ^ 37
    + 36833684 * X ^ 36
    + 36040500 * X ^ 35
    + 34487343 * X ^ 34
    + 31991320 * X ^ 33
    + 29350239 * X ^ 32
    + 26735602 * X ^ 31
    + 23949983 * X ^ 30
    + 21148869 * X ^ 29
    + 18874539 * X ^ 28
    + 16676604 * X ^ 27
    + 14059394 * X ^ 26
    + 11400948 * X ^ 25
    + 9361779 * X ^ 24
    + 7631077 * X ^ 23
    + 5815084 * X ^ 22
    + 4251519 * X ^ 21
    + 3472743 * X ^ 20
    + 2888148 * X ^ 19
    + 1950972 * X ^ 18
    + 1135239 * X ^ 17
    + 916211 * X ^ 16
    + 813114 * X ^ 15
    + 359312 * X ^ 14
    + 19399 * X ^ 13
    + 172821 * X ^ 12
    + 325176 * X ^ 11
    + 40736 * X ^ 10
    - 206043 * X ^ 9
    + 22272 * X ^ 8
    + 237002 * X ^ 7
    - 9270 * X ^ 6
    - 230267 * X ^ 5
    + 12128 * X ^ 4
    + 231703 * X ^ 3
    - 11696 * X ^ 2
    - 231653 * X
    + 11701

/-- `p14Q` 模 `Φ_4` 的余。 -/
noncomputable def rem4_14 : Polynomial ℚ :=
    - 11700 * X ^ 0
    + 231660 * X ^ 1

/-- 除法证书：`p14Q = Φ_4 · 商_4 + 余_4`。 -/
theorem div_cert4_14 : p14Q = phi4 * quot4_14 + rem4_14 := by
  unfold p14Q phi4 quot4_14 rem4_14
  ring

theorem rem4_14_natDegree : rem4_14.natDegree = 1 := by
  unfold rem4_14
  compute_degree!

/-- `p14Q / Φ_5` 的商。 -/
noncomputable def quot5_14 : Polynomial ℚ :=
    185725 * X ^ 64
    - 185725 * X ^ 63
    + 81719 * X ^ 62
    + 141151 * X ^ 61
    + 213180 * X ^ 60
    + 479655 * X ^ 59
    + 273581 * X ^ 58
    + 636633 * X ^ 57
    + 951337 * X ^ 56
    + 1095310 * X ^ 55
    + 1720995 * X ^ 54
    + 1686706 * X ^ 53
    + 2810236 * X ^ 52
    + 3557862 * X ^ 51
    + 4800463 * X ^ 50
    + 5313238 * X ^ 49
    + 5667071 * X ^ 48
    + 6730820 * X ^ 47
    + 8124503 * X ^ 46
    + 9429842 * X ^ 45
    + 10750418 * X ^ 44
    + 11257856 * X ^ 43
    + 12706867 * X ^ 42
    + 13716468 * X ^ 41
    + 14550442 * X ^ 40
    + 14517382 * X ^ 39
    + 14084810 * X ^ 38
    + 14472770 * X ^ 37
    + 15165491 * X ^ 36
    + 15284207 * X ^ 35
    + 14884948 * X ^ 34
    + 13211904 * X ^ 33
    + 12774477 * X ^ 32
    + 11876284 * X ^ 31
    + 11089969 * X ^ 30
    + 9774288 * X ^ 29
    + 7785204 * X ^ 28
    + 7358726 * X ^ 27
    + 6816335 * X ^ 26
    + 6090920 * X ^ 25
    + 4882748 * X ^ 24
    + 2928823 * X ^ 23
    + 2702347 * X ^ 22
    + 2427187 * X ^ 21
    + 2235758 * X ^ 20
    + 1588481 * X ^ 19
    + 334054 * X ^ 18
    + 554187 * X ^ 17
    + 711235 * X ^ 16
    + 835430 * X ^ 15
    + 432277 * X ^ 14
    - 584776 * X ^ 13
    - 118643 * X ^ 12
    + 268225 * X ^ 11
    + 535050 * X ^ 10
    + 244719 * X ^ 9
    - 715794 * X ^ 8
    - 213067 * X ^ 7
    + 212100 * X ^ 6
    + 503001 * X ^ 5
    + 226762 * X ^ 4
    - 722061 * X ^ 3
    - 216944 * X ^ 2
    + 210678 * X
    + 501997

/-- `p14Q` 模 `Φ_5` 的余。 -/
noncomputable def rem5_14 : Polynomial ℚ :=
    - 501996 * X ^ 0
    - 712668 * X ^ 1
    - 495726 * X ^ 2
    + 226380 * X ^ 3

/-- 除法证书：`p14Q = Φ_5 · 商_5 + 余_5`。 -/
theorem div_cert5_14 : p14Q = phi5 * quot5_14 + rem5_14 := by
  unfold p14Q phi5 quot5_14 rem5_14
  ring

theorem rem5_14_natDegree : rem5_14.natDegree = 3 := by
  unfold rem5_14
  compute_degree!

/-- `p14Q / Φ_6` 的商。 -/
noncomputable def quot6_14 : Polynomial ℚ :=
    185725 * X ^ 66
    + 185725 * X ^ 65
    + 81719 * X ^ 64
    + 118864 * X ^ 63
    + 473195 * X ^ 62
    + 1084311 * X ^ 61
    + 1800402 * X ^ 60
    + 2460291 * X ^ 59
    + 3214275 * X ^ 58
    + 4190500 * X ^ 57
    + 5654081 * X ^ 56
    + 7554562 * X ^ 55
    + 10165065 * X ^ 54
    + 13481612 * X ^ 53
    + 17892809 * X ^ 52
    + 22579702 * X ^ 51
    + 26835763 * X ^ 50
    + 30325515 * X ^ 49
    + 34125847 * X ^ 48
    + 39065806 * X ^ 47
    + 45642613 * X ^ 46
    + 52870246 * X ^ 45
    + 59497119 * X ^ 44
    + 64488324 * X ^ 43
    + 67973256 * X ^ 42
    + 70233947 * X ^ 41
    + 71836660 * X ^ 40
    + 72944585 * X ^ 39
    + 73898820 * X ^ 38
    + 74478895 * X ^ 37
    + 74472301 * X ^ 36
    + 73012726 * X ^ 35
    + 69861452 * X ^ 34
    + 64880546 * X ^ 33
    + 58856676 * X ^ 32
    + 52703052 * X ^ 31
    + 47146598 * X ^ 30
    + 42328017 * X ^ 29
    + 38005941 * X ^ 28
    + 33503397 * X ^ 27
    + 28431389 * X ^ 26
    + 23005544 * X ^ 25
    + 17995328 * X ^ 24
    + 14021809 * X ^ 23
    + 11203344 * X ^ 22
    + 9064131 * X ^ 21
    + 7148614 * X ^ 20
    + 5224150 * X ^ 19
    + 3499251 * X ^ 18
    + 2298488 * X ^ 17
    + 1666420 * X ^ 16
    + 1316285 * X ^ 15
    + 925388 * X ^ 14
    + 441616 * X ^ 13
    + 48361 * X ^ 12
    - 48680 * X ^ 11
    + 116516 * X ^ 10
    + 284329 * X ^ 9
    + 230821 * X ^ 8
    - 22549 * X ^ 7
    - 240368 * X ^ 6
    - 211084 * X ^ 5
    + 32142 * X ^ 4
    + 244662 * X ^ 3
    + 212952 * X ^ 2
    - 31660 * X
    - 244607

/-- `p14Q` 模 `Φ_6` 的余。 -/
noncomputable def rem6_14 : Polynomial ℚ :=
    244608 * X ^ 0
    - 212940 * X ^ 1

/-- 除法证书：`p14Q = Φ_6 · 商_6 + 余_6`。 -/
theorem div_cert6_14 : p14Q = phi6 * quot6_14 + rem6_14 := by
  unfold p14Q phi6 quot6_14 rem6_14
  ring

theorem rem6_14_natDegree : rem6_14.natDegree = 1 := by
  unfold rem6_14
  compute_degree!

/-- `p14Q / Φ_7` 的商。 -/
noncomputable def quot7_14 : Polynomial ℚ :=
    185725 * X ^ 62
    - 185725 * X ^ 61
    + 81719 * X ^ 60
    + 141151 * X ^ 59
    + 213180 * X ^ 58
    + 293930 * X ^ 57
    + 459306 * X ^ 56
    + 740639 * X ^ 55
    + 624461 * X ^ 54
    + 963849 * X ^ 53
    + 1382491 * X ^ 52
    + 1626305 * X ^ 51
    + 2467533 * X ^ 50
    + 3065831 * X ^ 49
    + 4445792 * X ^ 48
    + 4216704 * X ^ 47
    + 4944214 * X ^ 46
    + 5303075 * X ^ 45
    + 6192946 * X ^ 44
    + 7096912 * X ^ 43
    + 8503011 * X ^ 42
    + 10036577 * X ^ 41
    + 10192751 * X ^ 40
    + 10536179 * X ^ 39
    + 10423675 * X ^ 38
    + 9959910 * X ^ 37
    + 9923866 * X ^ 36
    + 10268914 * X ^ 35
    + 11485600 * X ^ 34
    + 10926516 * X ^ 33
    + 10903745 * X ^ 32
    + 9550769 * X ^ 31
    + 8261617 * X ^ 30
    + 6634659 * X ^ 29
    + 6074676 * X ^ 28
    + 6374940 * X ^ 27
    + 5499816 * X ^ 26
    + 5487994 * X ^ 25
    + 4490820 * X ^ 24
    + 3262568 * X ^ 23
    + 1743119 * X ^ 22
    + 1218295 * X ^ 21
    + 1718561 * X ^ 20
    + 1110668 * X ^ 19
    + 1632832 * X ^ 18
    + 1196553 * X ^ 17
    + 667799 * X ^ 16
    - 405041 * X ^ 15
    - 497657 * X ^ 14
    + 318233 * X ^ 13
    - 45536 * X ^ 12
    + 714002 * X ^ 11
    + 523723 * X ^ 10
    + 224789 * X ^ 9
    - 705421 * X ^ 8
    - 685215 * X ^ 7
    + 187215 * X ^ 6
    - 139960 * X ^ 5
    + 657877 * X ^ 4
    + 491674 * X ^ 3
    + 206832 * X ^ 2
    - 711688 * X
    - 689092

/-- `p14Q` 模 `Φ_7` 的余。 -/
noncomputable def rem7_14 : Polynomial ℚ :=
    689093 * X ^ 0
    + 1400787 * X ^ 1
    + 1193953 * X ^ 2
    + 702324 * X ^ 3
    + 44829 * X ^ 4
    + 185793 * X ^ 5

/-- 除法证书：`p14Q = Φ_7 · 商_7 + 余_7`。 -/
theorem div_cert7_14 : p14Q = phi7 * quot7_14 + rem7_14 := by
  unfold p14Q phi7 quot7_14 rem7_14
  ring

theorem rem7_14_natDegree : rem7_14.natDegree = 5 := by
  unfold rem7_14
  compute_degree!

/-- `p14Q / Φ_8` 的商。 -/
noncomputable def quot8_14 : Polynomial ℚ :=
    185725 * X ^ 64
    + 81719 * X ^ 62
    + 222870 * X ^ 61
    + 250325 * X ^ 60
    + 729980 * X ^ 59
    + 1107567 * X ^ 58
    + 1521330 * X ^ 57
    + 2304061 * X ^ 56
    + 2706536 * X ^ 55
    + 3570289 * X ^ 54
    + 4569651 * X ^ 53
    + 5960523 * X ^ 52
    + 8164573 * X ^ 51
    + 11005973 * X ^ 50
    + 13598854 * X ^ 49
    + 16188347 * X ^ 48
    + 17904881 * X ^ 47
    + 19630122 * X ^ 46
    + 21666620 * X ^ 45
    + 24514307 * X ^ 44
    + 28388558 * X ^ 43
    + 32639364 * X ^ 42
    + 36194831 * X ^ 41
    + 38467744 * X ^ 40
    + 38360457 * X ^ 39
    + 36936605 * X ^ 38
    + 35147041 * X ^ 37
    + 34323151 * X ^ 36
    + 35164203 * X ^ 35
    + 36955621 * X ^ 34
    + 37872279 * X ^ 33
    + 36997876 * X ^ 32
    + 32867617 * X ^ 31
    + 26881961 * X ^ 30
    + 20854643 * X ^ 29
    + 16302346 * X ^ 28
    + 15016854 * X ^ 27
    + 15942561 * X ^ 26
    + 16970830 * X ^ 25
    + 16631587 * X ^ 24
    + 13060698 * X ^ 23
    + 7478612 * X ^ 22
    + 2061195 * X ^ 21
    - 1454724 * X ^ 20
    - 1178102 * X ^ 19
    + 1809215 * X ^ 18
    + 5078472 * X ^ 17
    + 6878439 * X ^ 16
    + 5201489 * X ^ 15
    + 1057968 * X ^ 14
    - 3130119 * X ^ 13
    - 5602916 * X ^ 12
    - 4368976 * X ^ 11
    - 525835 * X ^ 10
    + 3474694 * X ^ 9
    + 5816473 * X ^ 8
    + 4488109 * X ^ 7
    + 588843 * X ^ 6
    - 3443735 * X ^ 5
    - 5803471 * X ^ 4
    - 4481374 * X ^ 3
    - 585985 * X ^ 2
    + 3445171 * X
    + 5803903

/-- `p14Q` 模 `Φ_8` 的余。 -/
noncomputable def rem8_14 : Polynomial ℚ :=
    - 5803902 * X ^ 0
    - 3445164 * X ^ 1
    + 585990 * X ^ 2
    + 4481424 * X ^ 3

/-- 除法证书：`p14Q = Φ_8 · 商_8 + 余_8`。 -/
theorem div_cert8_14 : p14Q = phi8 * quot8_14 + rem8_14 := by
  unfold p14Q phi8 quot8_14 rem8_14
  ring

theorem rem8_14_natDegree : rem8_14.natDegree = 3 := by
  unfold rem8_14
  compute_degree!

/-- `p14Q / Φ_9` 的商。 -/
noncomputable def quot9_14 : Polynomial ℚ :=
    185725 * X ^ 62
    + 81719 * X ^ 60
    + 37145 * X ^ 59
    + 436050 * X ^ 58
    + 648261 * X ^ 57
    + 966416 * X ^ 56
    + 1308150 * X ^ 55
    + 1824406 * X ^ 54
    + 2432955 * X ^ 53
    + 2933656 * X ^ 52
    + 3618314 * X ^ 51
    + 4865213 * X ^ 50
    + 6629303 * X ^ 49
    + 9133542 * X ^ 48
    + 10870337 * X ^ 47
    + 12585911 * X ^ 46
    + 13317598 * X ^ 45
    + 14900545 * X ^ 44
    + 16050260 * X ^ 43
    + 18251514 * X ^ 42
    + 20522557 * X ^ 41
    + 23633315 * X ^ 40
    + 26292339 * X ^ 39
    + 27558949 * X ^ 38
    + 27065440 * X ^ 37
    + 25032116 * X ^ 36
    + 23260366 * X ^ 35
    + 22092140 * X ^ 34
    + 22200205 * X ^ 33
    + 23072911 * X ^ 32
    + 23861740 * X ^ 31
    + 24088706 * X ^ 30
    + 21698543 * X ^ 29
    + 17883702 * X ^ 28
    + 12438011 * X ^ 27
    + 8528768 * X ^ 26
    + 6139029 * X ^ 25
    + 6297805 * X ^ 24
    + 7598162 * X ^ 23
    + 8911202 * X ^ 22
    + 9341736 * X ^ 21
    + 7294243 * X ^ 20
    + 3981794 * X ^ 19
    - 462678 * X ^ 18
    - 3009809 * X ^ 17
    - 3605169 * X ^ 16
    - 1739391 * X ^ 15
    + 1139281 * X ^ 14
    + 3646762 * X ^ 13
    + 5069252 * X ^ 12
    + 3818881 * X ^ 11
    + 1233930 * X ^ 10
    - 2497348 * X ^ 9
    - 4426029 * X ^ 8
    - 4536117 * X ^ 7
    - 2358347 * X ^ 6
    + 726281 * X ^ 5
    + 3365195 * X ^ 4
    + 4886654 * X ^ 3
    + 3712750 * X ^ 2
    + 1177657 * X
    - 2525449

/-- `p14Q` 模 `Φ_9` 的余。 -/
noncomputable def rem9_14 : Polynomial ℚ :=
    2525450 * X ^ 0
    - 1177650 * X ^ 1
    - 3712745 * X ^ 2
    - 2361155 * X ^ 3
    - 4542420 * X ^ 4
    - 4437595 * X ^ 5

/-- 除法证书：`p14Q = Φ_9 · 商_9 + 余_9`。 -/
theorem div_cert9_14 : p14Q = phi9 * quot9_14 + rem9_14 := by
  unfold p14Q phi9 quot9_14 rem9_14
  ring

theorem rem9_14_natDegree : rem9_14.natDegree = 5 := by
  unfold rem9_14
  compute_degree!

/-- `p14Q / Φ_10` 的商。 -/
noncomputable def quot10_14 : Polynomial ℚ :=
    185725 * X ^ 64
    + 185725 * X ^ 63
    + 81719 * X ^ 62
    + 304589 * X ^ 61
    + 658920 * X ^ 60
    + 980305 * X ^ 59
    + 1733541 * X ^ 58
    + 2851767 * X ^ 57
    + 3993997 * X ^ 56
    + 5331982 * X ^ 55
    + 7134067 * X ^ 54
    + 9035296 * X ^ 53
    + 11503798 * X ^ 52
    + 15141696 * X ^ 51
    + 20115389 * X ^ 50
    + 25610700 * X ^ 49
    + 31282079 * X ^ 48
    + 36714526 * X ^ 47
    + 41563853 * X ^ 46
    + 45786180 * X ^ 45
    + 50357428 * X ^ 44
    + 55714014 * X ^ 43
    + 61848399 * X ^ 42
    + 68567084 * X ^ 41
    + 75057322 * X ^ 40
    + 79373638 * X ^ 39
    + 80610970 * X ^ 38
    + 79069442 * X ^ 37
    + 75565683 * X ^ 36
    + 71258233 * X ^ 35
    + 68043248 * X ^ 34
    + 66300576 * X ^ 33
    + 65270905 * X ^ 32
    + 63787164 * X ^ 31
    + 60611169 * X ^ 30
    + 54521256 * X ^ 29
    + 45726568 * X ^ 28
    + 35913788 * X ^ 27
    + 26921829 * X ^ 26
    + 20038826 * X ^ 25
    + 16238150 * X ^ 24
    + 15284917 * X ^ 23
    + 15584937 * X ^ 22
    + 15531369 * X ^ 21
    + 14170062 * X ^ 20
    + 10821309 * X ^ 19
    + 5885506 * X ^ 18
    + 842557 * X ^ 17
    - 2967987 * X ^ 16
    - 4722960 * X ^ 15
    - 3930739 * X ^ 14
    - 1069970 * X ^ 13
    + 2381319 * X ^ 12
    + 5076023 * X ^ 11
    + 6087606 * X ^ 10
    + 4807447 * X ^ 9
    + 1628102 * X ^ 8
    - 2048629 * X ^ 7
    - 4893882 * X ^ 6
    - 5993639 * X ^ 5
    - 4763486 * X ^ 4
    - 1608365 * X ^ 3
    + 2058222 * X ^ 2
    + 4898176 * X
    + 5995507

/-- `p14Q` 模 `Φ_10` 的余。 -/
noncomputable def rem10_14 : Polynomial ℚ :=
    - 5995506 * X ^ 0
    + 1097338 * X ^ 1
    - 3155548 * X ^ 2
    + 4763968 * X ^ 3

/-- 除法证书：`p14Q = Φ_10 · 商_10 + 余_10`。 -/
theorem div_cert10_14 : p14Q = phi10 * quot10_14 + rem10_14 := by
  unfold p14Q phi10 quot10_14 rem10_14
  ring

theorem rem10_14_natDegree : rem10_14.natDegree = 3 := by
  unfold rem10_14
  compute_degree!

/-- `p14Q / Φ_11` 的商。 -/
noncomputable def quot11_14 : Polynomial ℚ :=
    185725 * X ^ 58
    - 185725 * X ^ 57
    + 81719 * X ^ 56
    + 141151 * X ^ 55
    + 213180 * X ^ 54
    + 293930 * X ^ 53
    + 459306 * X ^ 52
    + 554914 * X ^ 51
    + 810186 * X ^ 50
    + 882130 * X ^ 49
    + 1241340 * X ^ 48
    + 1598850 * X ^ 47
    + 1987878 * X ^ 46
    + 2688244 * X ^ 45
    + 3846304 * X ^ 44
    + 3805423 * X ^ 43
    + 4274295 * X ^ 42
    + 4379890 * X ^ 41
    + 5121555 * X ^ 40
    + 5439565 * X ^ 39
    + 6319310 * X ^ 38
    + 6832125 * X ^ 37
    + 7574897 * X ^ 36
    + 7579843 * X ^ 35
    + 7808844 * X ^ 34
    + 7613268 * X ^ 33
    + 6632377 * X ^ 32
    + 6040198 * X ^ 31
    + 5828913 * X ^ 30
    + 5855320 * X ^ 29
    + 5807131 * X ^ 28
    + 5446404 * X ^ 27
    + 5133832 * X ^ 26
    + 4285690 * X ^ 25
    + 3385605 * X ^ 24
    + 2698184 * X ^ 23
    + 2186568 * X ^ 22
    + 1216626 * X ^ 21
    + 980249 * X ^ 20
    + 829864 * X ^ 19
    + 963780 * X ^ 18
    + 950750 * X ^ 17
    + 790025 * X ^ 16
    + 744684 * X ^ 15
    + 430528 * X ^ 14
    + 91338 * X ^ 13
    + 103415 * X ^ 12
    + 38408 * X ^ 11
    - 499326 * X ^ 10
    - 420079 * X ^ 9
    - 326340 * X ^ 8
    + 44950 * X ^ 7
    + 277920 * X ^ 6
    + 347015 * X ^ 5
    + 444304 * X ^ 4
    + 242970 * X ^ 3
    - 39680 * X ^ 2
    + 8991 * X
    - 17717

/-- `p14Q` 模 `Φ_11` 的余。 -/
noncomputable def rem11_14 : Polynomial ℚ :=
    17718 * X ^ 0
    + 8733 * X ^ 1
    + 48411 * X ^ 2
    - 194514 * X ^ 3
    - 638436 * X ^ 4
    - 984447 * X ^ 5
    - 1260945 * X ^ 6
    - 1302018 * X ^ 7
    - 969411 * X ^ 8
    - 531375 * X ^ 9

/-- 除法证书：`p14Q = Φ_11 · 商_11 + 余_11`。 -/
theorem div_cert11_14 : p14Q = phi11 * quot11_14 + rem11_14 := by
  unfold p14Q phi11 quot11_14 rem11_14
  ring

theorem rem11_14_natDegree : rem11_14.natDegree = 9 := by
  unfold rem11_14
  compute_degree!

/-- `p14Q / Φ_12` 的商。 -/
noncomputable def quot12_14 : Polynomial ℚ :=
    185725 * X ^ 64
    + 267444 * X ^ 62
    + 222870 * X ^ 61
    + 517769 * X ^ 60
    + 952850 * X ^ 59
    + 1439611 * X ^ 58
    + 2474180 * X ^ 57
    + 3476228 * X ^ 56
    + 4957846 * X ^ 55
    + 6714473 * X ^ 54
    + 8574647 * X ^ 53
    + 11502829 * X ^ 52
    + 14487910 * X ^ 51
    + 19364618 * X ^ 50
    + 24081768 * X ^ 49
    + 30010659 * X ^ 48
    + 35663312 * X ^ 47
    + 41282136 * X ^ 46
    + 46847018 * X ^ 45
    + 51974131 * X ^ 44
    + 57477145 * X ^ 43
    + 62961481 * X ^ 42
    + 68491578 * X ^ 41
    + 73969401 * X ^ 40
    + 77763448 * X ^ 39
    + 80583889 * X ^ 38
    + 80613742 * X ^ 37
    + 79405383 * X ^ 36
    + 76374954 * X ^ 35
    + 72713720 * X ^ 34
    + 68780532 * X ^ 33
    + 64629364 * X ^ 32
    + 60437398 * X ^ 31
    + 55753226 * X ^ 30
    + 50383788 * X ^ 29
    + 44424084 * X ^ 28
    + 37830861 * X ^ 27
    + 31495380 * X ^ 26
    + 25272546 * X ^ 25
    + 20005229 * X ^ 24
    + 15519237 * X ^ 23
    + 11931022 * X ^ 22
    + 9278716 * X ^ 21
    + 7102656 * X ^ 20
    + 5642075 * X ^ 19
    + 4459461 * X ^ 18
    + 3503026 * X ^ 17
    + 2780520 * X ^ 16
    + 1884338 * X ^ 15
    + 1188242 * X ^ 14
    + 329665 * X ^ 13
    - 316755 * X ^ 12
    - 722160 * X ^ 11
    - 972864 * X ^ 10
    - 707250 * X ^ 9
    - 442552 * X ^ 8
    + 134043 * X ^ 7
    + 593320 * X ^ 6
    + 872252 * X ^ 5
    + 1048874 * X ^ 4
    + 744944 * X ^ 3
    + 458412 * X ^ 2
    - 125872 * X
    - 590030

/-- `p14Q` 模 `Φ_12` 的余。 -/
noncomputable def rem12_14 : Polynomial ℚ :=
    590031 * X ^ 0
    + 125879 * X ^ 1
    - 1048437 * X ^ 2
    - 870766 * X ^ 3

/-- 除法证书：`p14Q = Φ_12 · 商_12 + 余_12`。 -/
theorem div_cert12_14 : p14Q = phi12 * quot12_14 + rem12_14 := by
  unfold p14Q phi12 quot12_14 rem12_14
  ring

theorem rem12_14_natDegree : rem12_14.natDegree = 3 := by
  unfold rem12_14
  compute_degree!

/-- `p14Q / Φ_13` 的商。 -/
noncomputable def quot13_14 : Polynomial ℚ :=
    185725 * X ^ 56
    - 185725 * X ^ 55
    + 81719 * X ^ 54
    + 141151 * X ^ 53
    + 213180 * X ^ 52
    + 293930 * X ^ 51
    + 459306 * X ^ 50
    + 554914 * X ^ 49
    + 810186 * X ^ 48
    + 882130 * X ^ 47
    + 1241340 * X ^ 46
    + 1413125 * X ^ 45
    + 2173603 * X ^ 44
    + 2792250 * X ^ 43
    + 3519428 * X ^ 42
    + 3673962 * X ^ 41
    + 4121516 * X ^ 40
    + 4133764 * X ^ 39
    + 4860571 * X ^ 38
    + 5088685 * X ^ 37
    + 5992094 * X ^ 36
    + 6400971 * X ^ 35
    + 6858177 * X ^ 34
    + 6833305 * X ^ 33
    + 6533725 * X ^ 32
    + 5940567 * X ^ 31
    + 5619204 * X ^ 30
    + 5285331 * X ^ 29
    + 5122985 * X ^ 28
    + 4855281 * X ^ 27
    + 4501330 * X ^ 26
    + 3987665 * X ^ 25
    + 3390392 * X ^ 24
    + 2702887 * X ^ 23
    + 2206733 * X ^ 22
    + 1747517 * X ^ 21
    + 1406605 * X ^ 20
    + 1117974 * X ^ 19
    + 880618 * X ^ 18
    + 620155 * X ^ 17
    + 393791 * X ^ 16
    + 266604 * X ^ 15
    + 198902 * X ^ 14
    + 112182 * X ^ 13
    + 132503 * X ^ 12
    + 96125 * X ^ 11
    + 108118 * X ^ 10
    + 58573 * X ^ 9
    + 31565 * X ^ 8
    + 6277 * X ^ 7
    - 38230 * X ^ 6
    - 38212 * X ^ 5
    - 52675 * X ^ 4
    - 49219 * X ^ 3
    - 33776 * X ^ 2
    + 11344 * X
    - 18836

/-- `p14Q` 模 `Φ_13` 的余。 -/
noncomputable def rem13_14 : Polynomial ℚ :=
    18837 * X ^ 0
    + 7499 * X ^ 1
    + 41273 * X ^ 2
    + 90537 * X ^ 3
    + 143594 * X ^ 4
    + 182810 * X ^ 5
    + 222462 * X ^ 6
    + 220062 * X ^ 7
    + 194764 * X ^ 8
    + 154148 * X ^ 9
    + 78079 * X ^ 10
    + 38079 * X ^ 11

/-- 除法证书：`p14Q = Φ_13 · 商_13 + 余_13`。 -/
theorem div_cert13_14 : p14Q = phi13 * quot13_14 + rem13_14 := by
  unfold p14Q phi13 quot13_14 rem13_14
  ring

theorem rem13_14_natDegree : rem13_14.natDegree = 11 := by
  unfold rem13_14
  compute_degree!

/-! ## 四、逐档不可整除：`¬ Φ_d ∣ p14Q`（`d = 1 … 13`） -/

/-- `Φ_1 ∤ P₁₄`（余数非零，且次数低于 `Φ_1`）。 -/
theorem not_dvd_phi1_14 : ¬ phi1 ∣ p14Q := by
  have hq : phi1 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi1_natDegree]
    norm_num)
  have hr : rem1_14 ≠ 0 := by
    unfold rem1_14
    norm_num
  have hd : rem1_14.natDegree < phi1.natDegree := by
    rw [rem1_14_natDegree, phi1_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert1_14 hq hr hd

/-- `Φ_2 ∤ P₁₄`（余数非零，且次数低于 `Φ_2`）。 -/
theorem not_dvd_phi2_14 : ¬ phi2 ∣ p14Q := by
  have hq : phi2 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi2_natDegree]
    norm_num)
  have hr : rem2_14 ≠ 0 := by
    unfold rem2_14
    norm_num
  have hd : rem2_14.natDegree < phi2.natDegree := by
    rw [rem2_14_natDegree, phi2_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert2_14 hq hr hd

/-- `Φ_3 ∤ P₁₄`（余数非零，且次数低于 `Φ_3`）。 -/
theorem not_dvd_phi3_14 : ¬ phi3 ∣ p14Q := by
  have hq : phi3 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi3_natDegree]
    norm_num)
  have hr : rem3_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem3_14_natDegree]
    norm_num)
  have hd : rem3_14.natDegree < phi3.natDegree := by
    rw [rem3_14_natDegree, phi3_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert3_14 hq hr hd

/-- `Φ_4 ∤ P₁₄`（余数非零，且次数低于 `Φ_4`）。 -/
theorem not_dvd_phi4_14 : ¬ phi4 ∣ p14Q := by
  have hq : phi4 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi4_natDegree]
    norm_num)
  have hr : rem4_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem4_14_natDegree]
    norm_num)
  have hd : rem4_14.natDegree < phi4.natDegree := by
    rw [rem4_14_natDegree, phi4_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert4_14 hq hr hd

/-- `Φ_5 ∤ P₁₄`（余数非零，且次数低于 `Φ_5`）。 -/
theorem not_dvd_phi5_14 : ¬ phi5 ∣ p14Q := by
  have hq : phi5 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi5_natDegree]
    norm_num)
  have hr : rem5_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem5_14_natDegree]
    norm_num)
  have hd : rem5_14.natDegree < phi5.natDegree := by
    rw [rem5_14_natDegree, phi5_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert5_14 hq hr hd

/-- `Φ_6 ∤ P₁₄`（余数非零，且次数低于 `Φ_6`）。 -/
theorem not_dvd_phi6_14 : ¬ phi6 ∣ p14Q := by
  have hq : phi6 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi6_natDegree]
    norm_num)
  have hr : rem6_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem6_14_natDegree]
    norm_num)
  have hd : rem6_14.natDegree < phi6.natDegree := by
    rw [rem6_14_natDegree, phi6_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert6_14 hq hr hd

/-- `Φ_7 ∤ P₁₄`（余数非零，且次数低于 `Φ_7`）。 -/
theorem not_dvd_phi7_14 : ¬ phi7 ∣ p14Q := by
  have hq : phi7 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi7_natDegree]
    norm_num)
  have hr : rem7_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem7_14_natDegree]
    norm_num)
  have hd : rem7_14.natDegree < phi7.natDegree := by
    rw [rem7_14_natDegree, phi7_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert7_14 hq hr hd

/-- `Φ_8 ∤ P₁₄`（余数非零，且次数低于 `Φ_8`）。 -/
theorem not_dvd_phi8_14 : ¬ phi8 ∣ p14Q := by
  have hq : phi8 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi8_natDegree]
    norm_num)
  have hr : rem8_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem8_14_natDegree]
    norm_num)
  have hd : rem8_14.natDegree < phi8.natDegree := by
    rw [rem8_14_natDegree, phi8_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert8_14 hq hr hd

/-- `Φ_9 ∤ P₁₄`（余数非零，且次数低于 `Φ_9`）。 -/
theorem not_dvd_phi9_14 : ¬ phi9 ∣ p14Q := by
  have hq : phi9 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi9_natDegree]
    norm_num)
  have hr : rem9_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem9_14_natDegree]
    norm_num)
  have hd : rem9_14.natDegree < phi9.natDegree := by
    rw [rem9_14_natDegree, phi9_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert9_14 hq hr hd

/-- `Φ_10 ∤ P₁₄`（余数非零，且次数低于 `Φ_10`）。 -/
theorem not_dvd_phi10_14 : ¬ phi10 ∣ p14Q := by
  have hq : phi10 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi10_natDegree]
    norm_num)
  have hr : rem10_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem10_14_natDegree]
    norm_num)
  have hd : rem10_14.natDegree < phi10.natDegree := by
    rw [rem10_14_natDegree, phi10_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert10_14 hq hr hd

/-- `Φ_11 ∤ P₁₄`（余数非零，且次数低于 `Φ_11`）。 -/
theorem not_dvd_phi11_14 : ¬ phi11 ∣ p14Q := by
  have hq : phi11 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi11_natDegree]
    norm_num)
  have hr : rem11_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem11_14_natDegree]
    norm_num)
  have hd : rem11_14.natDegree < phi11.natDegree := by
    rw [rem11_14_natDegree, phi11_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert11_14 hq hr hd

/-- `Φ_12 ∤ P₁₄`（余数非零，且次数低于 `Φ_12`）。 -/
theorem not_dvd_phi12_14 : ¬ phi12 ∣ p14Q := by
  have hq : phi12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi12_natDegree]
    norm_num)
  have hr : rem12_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem12_14_natDegree]
    norm_num)
  have hd : rem12_14.natDegree < phi12.natDegree := by
    rw [rem12_14_natDegree, phi12_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert12_14 hq hr hd

/-- `Φ_13 ∤ P₁₄`（余数非零，且次数低于 `Φ_13`）。 -/
theorem not_dvd_phi13_14 : ¬ phi13 ∣ p14Q := by
  have hq : phi13 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi13_natDegree]
    norm_num)
  have hr : rem13_14 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem13_14_natDegree]
    norm_num)
  have hd : rem13_14.natDegree < phi13.natDegree := by
    rw [rem13_14_natDegree, phi13_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert13_14 hq hr hd

/-! ## 五、打包 -/

/-- 本批判决：`P₁₄` 不被任何 `Φ_d`（`d = 1 … 13`）整除，`Φ_13` 是 `X^13 − 1` 的因子，
    `Φ_13 = cyclotomic 13 ℚ`，`p14Q` 次数为 `68`。 -/
theorem cyclotomicFourteenth_verdict :
    (¬ phi1 ∣ p14Q) ∧ (¬ phi2 ∣ p14Q) ∧ (¬ phi3 ∣ p14Q) ∧ (¬ phi4 ∣ p14Q) ∧ (¬ phi5 ∣ p14Q) ∧ (¬ phi6 ∣ p14Q) ∧ (¬ phi7 ∣ p14Q) ∧ (¬ phi8 ∣ p14Q) ∧ (¬ phi9 ∣ p14Q) ∧ (¬ phi10 ∣ p14Q) ∧ (¬ phi11 ∣ p14Q) ∧ (¬ phi12 ∣ p14Q) ∧ (¬ phi13 ∣ p14Q) ∧ (phi13 ∣ X ^ 13 - 1) ∧ (phi13 = cyclotomic 13 ℚ) ∧ p14Q.natDegree = 68 := by
  refine ⟨not_dvd_phi1_14, not_dvd_phi2_14, not_dvd_phi3_14, not_dvd_phi4_14, not_dvd_phi5_14, not_dvd_phi6_14, not_dvd_phi7_14, not_dvd_phi8_14, not_dvd_phi9_14, not_dvd_phi10_14, not_dvd_phi11_14, not_dvd_phi12_14, not_dvd_phi13_14,
    phi13_dvd_pow, phi13_eq_cyclotomic, p14Q_natDegree⟩

end MUFPF.KoenigsCyclotomicFourteenth
