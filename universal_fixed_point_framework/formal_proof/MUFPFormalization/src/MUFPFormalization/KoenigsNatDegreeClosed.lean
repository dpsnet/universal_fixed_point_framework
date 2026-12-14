/-
第 362 批：把 361 只做到 `n ≤ 39` 判定表的 `Nat` 恒等式**对一切 `n` 关闭**。

第 361 批的阻塞点是 `Nat` 截断除法：`(n−1)(n−2)/2`、`(n−1)/2` 既不能 `ring`（非环运算），
也不能 `omega`（非线性被除数）。本批换一条通道：**不消去除法，而是用 `x + y * z` 的除法分配律
`Nat.add_mul_div_left` 把带除法的项整体搬走**，剩下的是纯多项式恒等（`ring`）与加法律（`ac_rfl`）。

主结果（全部无条件或仅带 `2 ≤ n` 这类必要前提）：
  `(n−1) + (n−1)n/2 = (n−1)(n+2)/2`                    —— `restGeo` / `zeroRest` 路线
  `(n−1)/2 + ((n−1)(n−2)/2 − (n−1)/2) = (n−1)(n−2)/2`  —— `X+1` 档的相消
  `(n−1) + (n−1)/2 + [(n−1) + ((n−1)(n−2)/2 − (n−1)/2)] = (n−1)(n+2)/2`  —— `fullRest` 路线
  `N/2 + (N(N−1)/2 − N/2) = N(N−1)/2`                  —— 余因子束
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsRestDegree
import MUFPFormalization.KoenigsFullRestDegree

namespace MUFPF.KoenigsNatDegreeClosed

/-! ### 一、`m` 层辅助（`m ≥ 1`，即 `n = m+1 ≥ 2`） -/

/-- `m / 2 ≤ m(m−1)/2`（`m ≥ 1`）。 -/
theorem half_le_pred_mul (m : ℕ) (hm : 1 ≤ m) : m / 2 ≤ m * (m - 1) / 2 := by
  rcases eq_or_lt_of_le hm with h | h
  · rw [← h]
  · have h1 : 1 ≤ m - 1 := by omega
    have h2 : m * 1 ≤ m * (m - 1) := Nat.mul_le_mul_left m h1
    simpa using Nat.div_le_div_right h2

/-- `X+1` 档相消：`m/2 + (m(m−1)/2 − m/2) = m(m−1)/2`。 -/
theorem cancel_half_pred (m : ℕ) (hm : 1 ≤ m) :
    m / 2 + (m * (m - 1) / 2 - m / 2) = m * (m - 1) / 2 := by
  rw [Nat.add_comm]
  exact Nat.sub_add_cancel (half_le_pred_mul m hm)

/-- `m` 层 `fullRest` 路线：`m + m/2 + (m + (m(m−1)/2 − m/2)) = m(m+3)/2`。 -/
theorem full_pred (m : ℕ) (hm : 1 ≤ m) :
    m + m / 2 + (m + (m * (m - 1) / 2 - m / 2)) = m * (m + 3) / 2 := by
  have hc := cancel_half_pred m hm
  have hshift : m + 3 = (m - 1) + 4 := by omega
  have h2 : m * (m + 3) = m * (m - 1) + 2 * (2 * m) := by
    rw [hshift]
    ring
  have hr : m * (m + 3) / 2 = m * (m - 1) / 2 + 2 * m := by
    rw [h2, Nat.add_mul_div_left (m * (m - 1)) (2 * m) (y := 2) (by norm_num)]
  calc m + m / 2 + (m + (m * (m - 1) / 2 - m / 2))
      = (m / 2 + (m * (m - 1) / 2 - m / 2)) + m + m := by ac_rfl
    _ = m * (m - 1) / 2 + m + m := by rw [hc]
    _ = m * (m - 1) / 2 + 2 * m := by rw [Nat.two_mul, Nat.add_assoc]
    _ = m * (m + 3) / 2 := hr.symm

/-! ### 二、`n` 层：`restGeo` / `zeroRest` 路线（对一切 `n`） -/

/-- `restGeo` 路线的一般 `Nat` 恒等式（无前提）。 -/
theorem restGeo_route_nat (n : ℕ) :
    (n - 1) + (n - 1) * n / 2 = (n - 1) * (n + 2) / 2 := by
  cases n with
  | zero => decide
  | succ m =>
    have h1 : (m * (m + 1) + 2 * m) / 2 = m * (m + 1) / 2 + m :=
      Nat.add_mul_div_left (m * (m + 1)) m (y := 2) (by norm_num)
    have h2 : m * (m + 3) = m * (m + 1) + 2 * m := by ring
    show m + m * (m + 1) / 2 = m * (m + 3) / 2
    rw [h2, h1, Nat.add_comm]

/-- `zeroRest` 路线与 `restGeo` 同形。 -/
theorem zeroRest_route_nat (n : ℕ) :
    (n - 1) + (n - 1) * n / 2 = (n - 1) * (n + 2) / 2 :=
  restGeo_route_nat n

/-! ### 三、`n` 层：`fullRest` 路线（`2 ≤ n`） -/

/-- `X+1` 档相消（`n` 层，`2 ≤ n`）。 -/
theorem fullRest_cancel_nat (n : ℕ) (hn : 2 ≤ n) :
    (n - 1) / 2 + ((n - 1) * (n - 2) / 2 - (n - 1) / 2) = (n - 1) * (n - 2) / 2 := by
  obtain ⟨m, hm⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  rw [hm]
  have hm1 : 1 ≤ m := by omega
  show m / 2 + (m * (m - 1) / 2 - m / 2) = m * (m - 1) / 2
  exact cancel_half_pred m hm1

/-- `fullRest` 路线的一般 `Nat` 恒等式（`2 ≤ n`）。 -/
theorem fullRest_route_nat (n : ℕ) (hn : 2 ≤ n) :
    (n - 1) + (n - 1) / 2 + ((n - 1) + ((n - 1) * (n - 2) / 2 - (n - 1) / 2))
      = (n - 1) * (n + 2) / 2 := by
  obtain ⟨m, hm⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  rw [hm]
  have hm1 : 1 ≤ m := by omega
  show m + m / 2 + (m + (m * (m - 1) / 2 - m / 2)) = m * (m + 3) / 2
  exact full_pred m hm1

/-- 两路线总数相等（`Nat` 层，`2 ≤ n`）：这就是 361 的抵消律在 `Nat` 上的版本。 -/
theorem fullRest_eq_restGeo_nat (n : ℕ) (hn : 2 ≤ n) :
    (n - 1) + (n - 1) / 2 + ((n - 1) + ((n - 1) * (n - 2) / 2 - (n - 1) / 2))
      = (n - 1) + (n - 1) * n / 2 :=
  (fullRest_route_nat n hn).trans (restGeo_route_nat n).symm

/-! ### 四、`Nat` 层：余因子束 -/

/-- 余因子束（对一切 `N`）：`N/2 + (N(N−1)/2 − N/2) = N(N−1)/2`。 -/
theorem qProd_add_posProd_nat (N : ℕ) :
    N / 2 + (N * (N - 1) / 2 - N / 2) = N * (N - 1) / 2 := by
  have hle : N / 2 ≤ N * (N - 1) / 2 := by
    rcases Nat.lt_or_ge N 2 with h | h
    · interval_cases N <;> decide
    · have h1 : 1 ≤ N - 1 := by omega
      have h2 : N * 1 ≤ N * (N - 1) := Nat.mul_le_mul_left N h1
      simpa using Nat.div_le_div_right h2
  rw [Nat.add_comm]
  exact Nat.sub_add_cancel hle

/-! ### 六、落到 `natDegree` 上：一般 `n` 的双路线一致性 -/

open Polynomial MUFPF.KoenigsDenomPoly MUFPF.KoenigsDenomFullFactor MUFPF.KoenigsRestDegree MUFPF.KoenigsFullRestDegree

/-- `restGeo` 路线与 `cDenPoly` 次数的 `natDegree` 级一致性（`2 ≤ n`）。 -/
theorem natDegree_restGeo_split (n : ℕ) (hn : 2 ≤ n) :
    (n - 1) + (restGeo n).natDegree = (cDenPoly n).natDegree := by
  rw [natDegree_restGeo n hn, natDegree_cDenPoly n hn]
  exact restGeo_route_nat n

/-- `fullRest` 路线与 `cDenPoly` 次数的 `natDegree` 级一致性（`2 ≤ n`，对一切 `n` 成立）。 -/
theorem natDegree_fullRest_split (n : ℕ) (hn : 2 ≤ n) :
    (n - 1) + (n - 1) / 2 + (fullRest n).natDegree = (cDenPoly n).natDegree := by
  rw [natDegree_fullRest n hn, natDegree_cDenPoly n hn]
  exact fullRest_route_nat n hn

/-- 两条路线的 `natDegree` 级一致性：`(n−1) + restGeo 次数 = (n−1) + (n−1)/2 + fullRest 次数`。 -/
theorem natDegree_route_agreement (n : ℕ) (hn : 2 ≤ n) :
    (n - 1) + (restGeo n).natDegree
      = (n - 1) + (n - 1) / 2 + (fullRest n).natDegree :=
  (natDegree_restGeo_split n hn).trans (natDegree_fullRest_split n hn).symm

/-! ### 五、打包 -/

/-- 四条 `Nat` 恒等式（361 判定表的解析版）。 -/
theorem degree_identity_nat_verdict :
    (∀ n : ℕ, (n - 1) + (n - 1) * n / 2 = (n - 1) * (n + 2) / 2)
      ∧ (∀ n : ℕ, 2 ≤ n →
          (n - 1) / 2 + ((n - 1) * (n - 2) / 2 - (n - 1) / 2) = (n - 1) * (n - 2) / 2)
      ∧ (∀ n : ℕ, 2 ≤ n →
          (n - 1) + (n - 1) / 2 + ((n - 1) + ((n - 1) * (n - 2) / 2 - (n - 1) / 2))
            = (n - 1) * (n + 2) / 2)
      ∧ (∀ N : ℕ, N / 2 + (N * (N - 1) / 2 - N / 2) = N * (N - 1) / 2)
      ∧ (∀ n : ℕ, 2 ≤ n →
          (n - 1) + (n - 1) / 2 + (fullRest n).natDegree = (cDenPoly n).natDegree) :=
  ⟨restGeo_route_nat, fullRest_cancel_nat, fullRest_route_nat, qProd_add_posProd_nat,
    natDegree_fullRest_split⟩

end MUFPF.KoenigsNatDegreeClosed
