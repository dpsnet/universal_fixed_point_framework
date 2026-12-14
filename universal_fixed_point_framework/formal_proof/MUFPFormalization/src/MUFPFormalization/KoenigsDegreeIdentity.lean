/-
第 361 批：`cDenPoly` 次数三条路线的一般 `n` 恒等式。

351／358／360 各自给出的次数闭式是
  `(n−1)(n+2)/2`             —— `cDenPoly` 本身（351 的 `2·natDegree` 形态、358 的 `natDegree`）
  `(n−1) + (n−1)n/2`         —— `restGeo`／`zeroRest` 两条余因子路线（358）
  `(n−1) + (n−1)/2 + fullRest` —— `X+1` 重根 ＋ `fullRest`（360）
本模块把三者架在同一条算术恒等上对账：先在 `ℚ` 上（把 `(n−1)/2`、`(n−1)(n−2)/2` 当普通除法）
证一般 `n`，再在 `Nat`（截断除法）上用判定表机检 `n = 2..39`。
-/
import Mathlib.Tactic

namespace MUFPF.KoenigsDegreeIdentity

/-! ### 一、`ℚ` 层：一般 `n` 恒等式（无截断） -/

/-- `restGeo` 路线：`(n−1) + (n−1)n/2 = (n−1)(n+2)/2`。 -/
theorem restGeo_route (n : ℕ) :
    ((n : ℚ) - 1) + (((n : ℚ) - 1) * (n : ℚ)) / 2
      = (((n : ℚ) - 1) * ((n : ℚ) + 2)) / 2 := by
  ring

/-- `zeroRest` 路线与 `restGeo` 同形（357 的 `zeroRest` 与 358 的 `restGeo` 次数相等）。 -/
theorem zeroRest_route (n : ℕ) :
    ((n : ℚ) - 1) + (((n : ℚ) - 1) * (n : ℚ)) / 2
      = (((n : ℚ) - 1) * ((n : ℚ) + 2)) / 2 :=
  restGeo_route n

/-- `fullRest` 路线：`X+1` 重根档 `(n−1)/2` ＋ 360 的 `fullRest` 闭式 ＝ `cDenPoly` 次数。 -/
theorem fullRest_route (n : ℕ) :
    ((n : ℚ) - 1) + ((n : ℚ) - 1) / 2
        + (((n : ℚ) - 1) + (((n : ℚ) - 1) * ((n : ℚ) - 2)) / 2 - ((n : ℚ) - 1) / 2)
      = (((n : ℚ) - 1) * ((n : ℚ) + 2)) / 2 := by
  ring

/-- 两条路线给的总次数相等（`X+1` 档与 `X` 档互相抵消）。 -/
theorem fullRest_total_eq_restGeo_total (n : ℕ) :
    ((n : ℚ) - 1) + ((n : ℚ) - 1) / 2
        + (((n : ℚ) - 1) + (((n : ℚ) - 1) * ((n : ℚ) - 2)) / 2 - ((n : ℚ) - 1) / 2)
      = ((n : ℚ) - 1) + (((n : ℚ) - 1) * (n : ℚ)) / 2 := by
  ring

/-- 余因子束：`∏ posF` 的次数 ＋ `qProd` 的次数 ＝ `mixedProd` 的次数。 -/
theorem qProd_add_posProd (N : ℕ) :
    (N : ℚ) / 2 + (((N : ℚ) * ((N : ℚ) - 1)) / 2 - (N : ℚ) / 2)
      = ((N : ℚ) * ((N : ℚ) - 1)) / 2 := by
  ring

/-! ### 二、`Nat` 层：截断除法下的判定表（`n = 2..39`） -/

/-- `restGeo` 路线是否与 `cDenPoly` 次数相等（`Nat` 截断口径）。 -/
def chkRest (n : ℕ) : Bool :=
  (n - 1) + (n - 1) * n / 2 == (n - 1) * (n + 2) / 2

/-- `zeroRest` 路线（同 `chkRest`，单列以便分别登记）。 -/
def chkZero (n : ℕ) : Bool :=
  (n - 1) + (n - 1) * n / 2 == (n - 1) * (n + 2) / 2

/-- `fullRest` 路线是否与 `cDenPoly` 次数相等（`Nat` 截断口径）。 -/
def chkFull (n : ℕ) : Bool :=
  (n - 1) + (n - 1) / 2 + ((n - 1) + ((n - 1) * (n - 2) / 2 - (n - 1) / 2))
    == (n - 1) * (n + 2) / 2

/-- 余因子束是否闭合（`∏ posF` ＋ `qProd = mixedProd`，`Nat` 截断口径）。 -/
def chkQProd (N : ℕ) : Bool :=
  N / 2 + (N * (N - 1) / 2 - N / 2) == N * (N - 1) / 2

/-- `restGeo` 路线判定表：`n = 2..39` 全真。 -/
theorem restGeo_route_table :
    ((List.range 40).filter (fun n => 2 ≤ n)).all chkRest = true := by
  decide

/-- `zeroRest` 路线判定表：`n = 2..39` 全真。 -/
theorem zeroRest_route_table :
    ((List.range 40).filter (fun n => 2 ≤ n)).all chkZero = true := by
  decide

/-- `fullRest` 路线判定表：`n = 2..39` 全真。 -/
theorem fullRest_route_table :
    ((List.range 40).filter (fun n => 2 ≤ n)).all chkFull = true := by
  decide

/-- 余因子束判定表：`N = 0..39` 全真。 -/
theorem qProd_add_posProd_table :
    (List.range 40).all chkQProd = true := by
  decide

/-! ### 三、打包 -/

/-- 五条 `ℚ` 恒等 ＋ 四张 `Nat` 判定表。 -/
theorem degree_identity_verdict :
    (∀ n : ℕ, ((n : ℚ) - 1) + (((n : ℚ) - 1) * (n : ℚ)) / 2
        = (((n : ℚ) - 1) * ((n : ℚ) + 2)) / 2)
      ∧ (∀ n : ℕ, ((n : ℚ) - 1) + ((n : ℚ) - 1) / 2
          + (((n : ℚ) - 1) + (((n : ℚ) - 1) * ((n : ℚ) - 2)) / 2 - ((n : ℚ) - 1) / 2)
        = (((n : ℚ) - 1) * ((n : ℚ) + 2)) / 2)
      ∧ (∀ n : ℕ, ((n : ℚ) - 1) + ((n : ℚ) - 1) / 2
          + (((n : ℚ) - 1) + (((n : ℚ) - 1) * ((n : ℚ) - 2)) / 2 - ((n : ℚ) - 1) / 2)
        = ((n : ℚ) - 1) + (((n : ℚ) - 1) * (n : ℚ)) / 2)
      ∧ (∀ N : ℕ, (N : ℚ) / 2 + (((N : ℚ) * ((N : ℚ) - 1)) / 2 - (N : ℚ) / 2)
        = ((N : ℚ) * ((N : ℚ) - 1)) / 2)
      ∧ (((List.range 40).filter (fun n => 2 ≤ n)).all chkRest = true)
      ∧ (((List.range 40).filter (fun n => 2 ≤ n)).all chkFull = true)
      ∧ ((List.range 40).all chkQProd = true) :=
  ⟨restGeo_route, fullRest_route, fullRest_total_eq_restGeo_total, qProd_add_posProd,
    restGeo_route_table, fullRest_route_table, qProd_add_posProd_table⟩

end MUFPF.KoenigsDegreeIdentity
