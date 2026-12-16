/-
MUFPF · 第 366 批：`p_n` 的多项式化（`n = 11, 12, 13`）—— `KoenigsPolyCoeffs`

§303.8 命题 B（`gcd(P_n, a^k − 1) = 1`）的阻碍是结构性的：`p11Poly`／`p12Poly`／`p13Poly` 是 `ℝ → ℝ` 的函数
（`KoenigsEleventh` L38、`KoenigsTwelfth` L36、`KoenigsThirteenth` L39），不是 `Polynomial ℝ` 对象，`IsCoprime`、结果式、
欧氏算法都无处落脚。本批把三档升成多项式对象（系数逐项从既有 `def` 机械转录），并给四组接口：
求值桥、次数、次高次似零、三点取值。

本批只造对象与接口：`IsCoprime` 本身仍未证；系数转录的正确性靠「求值桥 ＋ 次数 ＋ 三点取值」三道截面互校
（错一位就会当场失配），但**逐项系数未与 sympy 重算对照**。先证俚：`tmp_gen_poly.py` 从既有 `def` 抽出
`(系数, 幂)` 列表，与注释里的项数（37／47／56）、最高幂、缺项位置（36／46／55）、常数项（3／1／7）逐条对上，
再在 `a = 0, 1, −1` 三点用 python 独立求和核对注释数据。
-/
import Mathlib.Tactic
import Mathlib.Tactic.ComputeDegree
import MUFPFormalization.KoenigsEleventh
import MUFPFormalization.KoenigsTwelfth
import MUFPFormalization.KoenigsThirteenth

namespace MUFPF.KoenigsPolyCoeffs

open Polynomial MUFPF.KoenigsEleventh MUFPF.KoenigsTwelfth MUFPF.KoenigsThirteenth

set_option maxRecDepth 10000


/-- `p11P` —— `p11Poly` 的多项式化（37 项，最高次 37，缺 `a^36`，常数项 `3`）。
    系数逐项转录自 `p11Poly`，未重算。 -/
noncomputable def p11P : Polynomial ℝ :=
  C 4199 * X ^ 37 +
    C 1768 * X ^ 35 +
    C 4641 * X ^ 34 +
    C 8541 * X ^ 33 +
    C 13000 * X ^ 32 +
    C 18694 * X ^ 31 +
    C 22893 * X ^ 30 +
    C 27807 * X ^ 29 +
    C 30251 * X ^ 28 +
    C 36933 * X ^ 27 +
    C 48347 * X ^ 26 +
    C 59242 * X ^ 25 +
    C 61330 * X ^ 24 +
    C 63219 * X ^ 23 +
    C 60319 * X ^ 22 +
    C 59086 * X ^ 21 +
    C 57890 * X ^ 20 +
    C 58183 * X ^ 19 +
    C 56495 * X ^ 18 +
    C 49276 * X ^ 17 +
    C 40485 * X ^ 16 +
    C 30892 * X ^ 15 +
    C 25295 * X ^ 14 +
    C 20135 * X ^ 13 +
    C 16285 * X ^ 12 +
    C 12518 * X ^ 11 +
    C 8238 * X ^ 10 +
    C 4639 * X ^ 9 +
    C 2839 * X ^ 8 +
    C 1567 * X ^ 7 +
    C 1257 * X ^ 6 +
    C 616 * X ^ 5 +
    C 217 * X ^ 4 +
    C 56 * X ^ 3 +
    C 35 * X ^ 2 +
    C 9 * X +
    C 3

/-- 求值桥：`p11P.eval a = p11Poly a`（函数层既有结论全部可平移）。 -/
theorem eval_p11P (a : ℝ) : p11P.eval a = p11Poly a := by
  simp [p11P, p11Poly]

/-- 次数：`37`（此前只写在注释里）。 -/
theorem natDegree_p11P : natDegree p11P = 37 := by
  unfold p11P
  compute_degree!

/-- 次高次系数为零：「只缺 `a^{d−1}`」从观察升为定理。 -/
theorem coeff_p11P_36 : p11P.coeff 36 = 0 := by
  simp [p11P]

/-- `p11P(0) = 3`。 -/
theorem p11P_eval_zero : p11P.eval 0 = 3 := by
  rw [eval_p11P]
  norm_num [p11Poly]

/-- `p11P(1) = 907200`。 -/
theorem p11P_eval_one : p11P.eval 1 = 907200 := by
  rw [eval_p11P]
  norm_num [p11Poly]

/-- `p11P(−1) = -7560`。 -/
theorem p11P_eval_neg_one : p11P.eval (-1) = -7560 := by
  rw [eval_p11P]
  norm_num [p11Poly]

/-- `p12P` —— `p12Poly` 的多项式化（47 项，最高次 47，缺 `a^46`，常数项 `1`）。
    系数逐项转录自 `p12Poly`，未重算。 -/
noncomputable def p12P : Polynomial ℝ :=
  C 29393 * X ^ 47 +
    C 12597 * X ^ 45 +
    C 33592 * X ^ 44 +
    C 63427 * X ^ 43 +
    C 100555 * X ^ 42 +
    C 152698 * X ^ 41 +
    C 202709 * X ^ 40 +
    C 267397 * X ^ 39 +
    C 318305 * X ^ 38 +
    C 400179 * X ^ 37 +
    C 490165 * X ^ 36 +
    C 673985 * X ^ 35 +
    C 795600 * X ^ 34 +
    C 914277 * X ^ 33 +
    C 975468 * X ^ 32 +
    C 1042223 * X ^ 31 +
    C 1079494 * X ^ 30 +
    C 1150747 * X ^ 29 +
    C 1195779 * X ^ 28 +
    C 1246128 * X ^ 27 +
    C 1238900 * X ^ 26 +
    C 1166330 * X ^ 25 +
    C 1046763 * X ^ 24 +
    C 945490 * X ^ 23 +
    C 827610 * X ^ 22 +
    C 746807 * X ^ 21 +
    C 652180 * X ^ 20 +
    C 562725 * X ^ 19 +
    C 449760 * X ^ 18 +
    C 343722 * X ^ 17 +
    C 250290 * X ^ 16 +
    C 181672 * X ^ 15 +
    C 136447 * X ^ 14 +
    C 99679 * X ^ 13 +
    C 68383 * X ^ 12 +
    C 45023 * X ^ 11 +
    C 24144 * X ^ 10 +
    C 12969 * X ^ 9 +
    C 7026 * X ^ 8 +
    C 4028 * X ^ 7 +
    C 2603 * X ^ 6 +
    C 812 * X ^ 5 +
    C 224 * X ^ 4 +
    C 49 * X ^ 3 +
    C 42 * X ^ 2 +
    C 3 * X +
    C 1

/-- 求值桥：`p12P.eval a = p12Poly a`（函数层既有结论全部可平移）。 -/
theorem eval_p12P (a : ℝ) : p12P.eval a = p12Poly a := by
  simp [p12P, p12Poly]

/-- 次数：`47`（此前只写在注释里）。 -/
theorem natDegree_p12P : natDegree p12P = 47 := by
  unfold p12P
  compute_degree!

/-- 次高次系数为零：「只缺 `a^{d−1}`」从观察升为定理。 -/
theorem coeff_p12P_46 : p12P.coeff 46 = 0 := by
  simp [p12P, Polynomial.coeff_one]

/-- `p12P(0) = 1`。 -/
theorem p12P_eval_zero : p12P.eval 0 = 1 := by
  rw [eval_p12P]
  norm_num [p12Poly]

/-- `p12P(1) = 19958400`。 -/
theorem p12P_eval_one : p12P.eval 1 = 19958400 := by
  rw [eval_p12P]
  norm_num [p12Poly]

/-- `p12P(−1) = -166320`。 -/
theorem p12P_eval_neg_one : p12P.eval (-1) = -166320 := by
  rw [eval_p12P]
  norm_num [p12Poly]

/-- `p13P` —— `p13Poly` 的多项式化（56 项，最高次 56，缺 `a^55`，常数项 `7`）。
    系数逐项转录自 `p13Poly`，未重算。 -/
noncomputable def p13P : Polynomial ℝ :=
  C 52003 * X ^ 56 +
    C 22610 * X ^ 54 +
    C 61047 * X ^ 53 +
    C 117572 * X ^ 52 +
    C 192185 * X ^ 51 +
    C 303705 * X ^ 50 +
    C 426819 * X ^ 49 +
    C 597534 * X ^ 48 +
    C 761957 * X ^ 47 +
    C 997115 * X ^ 46 +
    C 1256682 * X ^ 45 +
    C 1680760 * X ^ 44 +
    C 2190768 * X ^ 43 +
    C 2738985 * X ^ 42 +
    C 3185766 * X ^ 41 +
    C 3658567 * X ^ 40 +
    C 4062803 * X ^ 39 +
    C 4545810 * X ^ 38 +
    C 4993939 * X ^ 37 +
    C 5509059 * X ^ 36 +
    C 5975337 * X ^ 35 +
    C 6332610 * X ^ 34 +
    C 6525309 * X ^ 33 +
    C 6489981 * X ^ 32 +
    C 6316444 * X ^ 31 +
    C 6092353 * X ^ 30 +
    C 5852463 * X ^ 29 +
    C 5580674 * X ^ 28 +
    C 5258474 * X ^ 27 +
    C 4837153 * X ^ 26 +
    C 4334036 * X ^ 25 +
    C 3753894 * X ^ 24 +
    C 3155913 * X ^ 23 +
    C 2628137 * X ^ 22 +
    C 2176498 * X ^ 21 +
    C 1776571 * X ^ 20 +
    C 1449677 * X ^ 19 +
    C 1137027 * X ^ 18 +
    C 860950 * X ^ 17 +
    C 610394 * X ^ 16 +
    C 427456 * X ^ 15 +
    C 287983 * X ^ 14 +
    C 199469 * X ^ 13 +
    C 137082 * X ^ 12 +
    C 88601 * X ^ 11 +
    C 52581 * X ^ 10 +
    C 29971 * X ^ 9 +
    C 13708 * X ^ 8 +
    C 7320 * X ^ 7 +
    C 3526 * X ^ 6 +
    C 1967 * X ^ 5 +
    C 924 * X ^ 4 +
    C 175 * X ^ 3 +
    C 35 * X ^ 2 +
    C 14 * X +
    C 7

/-- 求值桥：`p13P.eval a = p13Poly a`（函数层既有结论全部可平移）。 -/
theorem eval_p13P (a : ℝ) : p13P.eval a = p13Poly a := by
  simp [p13P, p13Poly]

/-- 次数：`56`（此前只写在注释里）。 -/
theorem natDegree_p13P : natDegree p13P = 56 := by
  unfold p13P
  compute_degree!

/-- 次高次系数为零：「只缺 `a^{d−1}`」从观察升为定理。 -/
theorem coeff_p13P_55 : p13P.coeff 55 = 0 := by
  simp [p13P]

/-- `p13P(0) = 7`。 -/
theorem p13P_eval_zero : p13P.eval 0 = 7 := by
  rw [eval_p13P]
  norm_num [p13Poly]

/-- `p13P(1) = 119750400`。 -/
theorem p13P_eval_one : p13P.eval 1 = 119750400 := by
  rw [eval_p13P]
  norm_num [p13Poly]

/-- `p13P(−1) = 166320`。 -/
theorem p13P_eval_neg_one : p13P.eval (-1) = 166320 := by
  rw [eval_p13P]
  norm_num [p13Poly]

/-- 本批打包：三档对象、三条求值桥、三条次数、三条缺项、九条取值。 -/
theorem polyCoeffs_verdict :
    natDegree p11P = 37 ∧ natDegree p12P = 47 ∧ natDegree p13P = 56 ∧
      p11P.coeff 36 = 0 ∧ p12P.coeff 46 = 0 ∧ p13P.coeff 55 = 0 ∧
      p11P.eval 1 = 907200 ∧ p12P.eval 1 = 19958400 ∧ p13P.eval 1 = 119750400 ∧
      (∀ a : ℝ, p11P.eval a = p11Poly a) ∧
      (∀ a : ℝ, p12P.eval a = p12Poly a) ∧
      (∀ a : ℝ, p13P.eval a = p13Poly a) :=
  ⟨natDegree_p11P, natDegree_p12P, natDegree_p13P,
    coeff_p11P_36, coeff_p12P_46, coeff_p13P_55,
    p11P_eval_one, p12P_eval_one, p13P_eval_one,
    eval_p11P, eval_p12P, eval_p13P⟩

end MUFPF.KoenigsPolyCoeffs
