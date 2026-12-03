/-
# §192：单位群上的 ℤ/2 符号作用（第 243 批）

§182 把 `Kˣ/±` 的基数算成 `(q−1)/2`，但那里只有「集合层面的 ± 配对」，
没有真正的群作用：没有 `MulAction`、没有轨道、没有稳定子、没有作用核。
本模块补上这一层，把「± 配对」升级为**类型级作用结构**：

* `toSign : Multiplicative (ZMod 2) →* Kˣ`，`1 ↦ 1`、`ofAdd 1 ↦ -1`；
* `SMul`／`MulAction` 实例：`z • u := toSign z * u`；
* `mem_orbit`／`orbit_eq_pair`：每个轨道恰是 `{u, -u}`；
* `orbit_ncard_two`：`(2:K) ≠ 0` 时轨道恰两点（用 `u ≠ -u`）；
* `stabilizer_eq_bot`：`(2:K) ≠ 0` 时每点稳定子平凡；
* `ker_eq_bot`：同一条件下作用核平凡（作用忠实）；
* `orbitRel_iff_setoid`／`orbitQuotEquivSignQuot`：轨道商 ≃ §180 的符号商；
* `orbit_quotient_ncard`：轨道商基数 `= (q−1)/2`；
* `orbitCount_eq_three_add_action_orbits`：`orbitCount K = 3 + #轨道`——把
  `3 + k` 里的 `k` 直接读成「ℤ/2 轨道数」。

由此关闭 §182.6-1（未造 `ℤ/2` 的 `MulAction`／轨道／稳定子）。

诚实边界：
* 作用群固定为 `Multiplicative (ZMod 2)`，未做「任何阶 2 群」的一般化；
* `orbit_ncard_two`／`stabilizer_eq_bot`／`ker_eq_bot` 需要 `(2:K) ≠ 0`，
  特征 2 档轨道退化为单点而不是两点（本模块未把退化档写成定理）；
* `orbitQuotEquivSignQuot` 走 `Quotient.congr`，非可计算；
* 轨道数用的是 `Nat.card`，与 `Fintype.card` 的换算仍靠既有桥梁。
-/
import MUFPFormalization.MulEquivUniqueness
import Mathlib.Tactic

open MUFPF.SquareImageCount MUFPF.SquareImageObject MUFPF.SqQuotientGroup MUFPF.SqQuotientZMod
open MUFPF.CharPBridge MUFPF.SquareSectionEquiv MUFPF.SignCosetSplit MUFPF.OrbitCountParam
open MUFPF.EulerCriterion MUFPF.SquareImageShape

namespace MUFPF.UnitSignAction

variable {K : Type*} [Field K] [Fintype K] [DecidableEq K]

/-- 符号同态：`Multiplicative (ZMod 2) →* Kˣ`，非单位元送到 `-1`。 -/
def toSign (K : Type*) [Field K] [Fintype K] [DecidableEq K] :
    Multiplicative (ZMod 2) →* Kˣ where
  toFun z := if z = 1 then 1 else -1
  map_one' := rfl
  map_mul' := by
    intro a b
    have hsq : (Multiplicative.ofAdd 1 : Multiplicative (ZMod 2)) * Multiplicative.ofAdd 1 = 1 := by
      decide
    rcases mult_zmod_two_eq_one_or a with rfl | rfl <;>
      rcases mult_zmod_two_eq_one_or b with rfl | rfl <;>
      simp [hsq]

theorem toSign_one : toSign K (1 : Multiplicative (ZMod 2)) = 1 := rfl

theorem toSign_ofAdd_one : toSign K (Multiplicative.ofAdd 1) = -1 := by
  change (if (Multiplicative.ofAdd 1 : Multiplicative (ZMod 2)) = 1 then (1 : Kˣ) else -1) = -1
  simp only [ofAdd_one_ne_one, ite_false]

instance instSMulUnitsZModTwo : SMul (Multiplicative (ZMod 2)) Kˣ :=
  ⟨fun z u => toSign K z * u⟩

instance instMulActionUnitsZModTwo : MulAction (Multiplicative (ZMod 2)) Kˣ where
  one_smul u := by show toSign K 1 * u = u; rw [toSign_one, one_mul]
  mul_smul a b u := by
    show toSign K (a * b) * u = toSign K a * (toSign K b * u)
    rw [map_mul, mul_assoc]

theorem smul_ofAdd_one (u : Kˣ) :
    (Multiplicative.ofAdd 1 : Multiplicative (ZMod 2)) • u = -u := by
  show toSign K (Multiplicative.ofAdd 1) * u = -u
  rw [toSign_ofAdd_one]
  simp

theorem mem_orbit (u v : Kˣ) :
    v ∈ MulAction.orbit (Multiplicative (ZMod 2)) u ↔ v = u ∨ v = -u := by
  rw [MulAction.mem_orbit_iff]
  constructor
  · rintro ⟨z, rfl⟩
    rcases mult_zmod_two_eq_one_or z with hz | hz
    · left; rw [hz]; show toSign K 1 * u = u
      rw [toSign_one, one_mul]
    · right; rw [hz]
      show toSign K (Multiplicative.ofAdd 1) * u = -u
      rw [toSign_ofAdd_one]; simp
  · rintro (hvu | hvu)
    · rw [hvu]
      exact ⟨1, by show toSign K 1 * u = u; rw [toSign_one, one_mul]⟩
    · rw [hvu]
      refine ⟨Multiplicative.ofAdd 1, ?_⟩
      show toSign K (Multiplicative.ofAdd 1) * u = -u
      rw [toSign_ofAdd_one]; simp

theorem orbit_eq_pair (u : Kˣ) :
    MulAction.orbit (Multiplicative (ZMod 2)) u = {u, -u} :=
  Set.ext (fun v => mem_orbit u v)

theorem unit_ne_neg_self (h2 : (2 : K) ≠ 0) (u : Kˣ) : u ≠ -u := by
  intro h
  have hv : (u : K) = -(u : K) := by
    have hv' := congrArg (fun w : Kˣ => (w : K)) h
    rwa [val_neg_unit] at hv'
  have hzero : (u : K) + (u : K) = 0 := by
    nth_rewrite 2 [hv]
    exact add_neg_cancel _
  have h2u : (2 : K) * (u : K) = 0 := by simpa [two_mul] using hzero
  rcases mul_eq_zero.1 h2u with hz | hz
  · exact h2 hz
  · exact u.ne_zero hz

theorem orbit_ncard_two (h2 : (2 : K) ≠ 0) (u : Kˣ) :
    (MulAction.orbit (Multiplicative (ZMod 2)) u).ncard = 2 := by
  rw [orbit_eq_pair]
  exact Set.ncard_pair (unit_ne_neg_self h2 u)

theorem stabilizer_eq_bot (h2 : (2 : K) ≠ 0) (u : Kˣ) :
    MulAction.stabilizer (Multiplicative (ZMod 2)) u = ⊥ := by
  ext z
  rw [Subgroup.mem_bot, MulAction.mem_stabilizer_iff]
  constructor
  · intro hz
    have hz' : toSign K z * u = u := hz
    have h1 : toSign K z = 1 :=
      mul_right_cancel (show toSign K z * u = 1 * u by rw [hz', one_mul])
    rcases mult_zmod_two_eq_one_or z with hzz | hzz
    · exact hzz
    · rw [hzz, toSign_ofAdd_one] at h1
      exact absurd (by simpa using congrArg (fun w : Kˣ => (w : K)) h1)
        (neg_one_ne_one_of_two_ne_zero h2)
  · intro hz
    rw [hz]
    show toSign K 1 * u = u
    rw [toSign_one, one_mul]

theorem ker_eq_bot (h2 : (2 : K) ≠ 0) : (toSign K).ker = ⊥ := by
  ext z
  rw [MonoidHom.mem_ker, Subgroup.mem_bot]
  constructor
  · intro hz
    rcases mult_zmod_two_eq_one_or z with hzz | hzz
    · exact hzz
    · rw [hzz, toSign_ofAdd_one] at hz
      exact absurd (by simpa using congrArg (fun w : Kˣ => (w : K)) hz)
        (neg_one_ne_one_of_two_ne_zero h2)
  · intro hz; rw [hz]; rfl

theorem orbitRel_iff_setoid (a b : Kˣ) :
    (MulAction.orbitRel (Multiplicative (ZMod 2)) Kˣ) a b ↔ (unitSqSetoid K).r a b := by
  rw [MulAction.orbitRel_apply, mem_orbit, unitSqSetoid_r]
  constructor
  · rintro (h | h)
    · left; exact h
    · right; rw [h, val_neg_unit]
  · rintro (h | h)
    · left; exact h
    · right; rw [Units.ext_iff, val_neg_unit, h]

/-- 轨道商与 §180 符号商的类型级等价。 -/
noncomputable def orbitQuotEquivSignQuot :
    Quotient (MulAction.orbitRel (Multiplicative (ZMod 2)) Kˣ) ≃ Quotient (unitSqSetoid K) :=
  Quotient.congr (Equiv.refl Kˣ) (fun a b => orbitRel_iff_setoid a b)

theorem orbit_quotient_ncard (h2 : (2 : K) ≠ 0) :
    Nat.card (Quotient (MulAction.orbitRel (Multiplicative (ZMod 2)) Kˣ))
      = (Fintype.card K - 1) / 2 := by
  rw [Nat.card_congr (orbitQuotEquivSignQuot (K := K))]
  exact signQuotient_ncard_eq_half_of_ne_two h2

/-- `3 + k` 中 `k` 的作用论读法：`orbitCount` 恰为 3 加 「ℤ/2 轨道数」。 -/
theorem orbitCount_eq_three_add_action_orbits :
    orbitCount K = 3 + Nat.card (Quotient (MulAction.orbitRel (Multiplicative (ZMod 2)) Kˣ)) := by
  show 3 + Nat.card (Quotient (unitSqSetoid K))
      = 3 + Nat.card (Quotient (MulAction.orbitRel (Multiplicative (ZMod 2)) Kˣ))
  rw [Nat.card_congr (orbitQuotEquivSignQuot (K := K)).symm]

theorem unit_sign_action_verdict :
    (Nonempty ((Multiplicative (ZMod 2) →* Kˣ))) ∧
    (∀ u : Kˣ, MulAction.orbit (Multiplicative (ZMod 2)) u = {u, -u}) ∧
    (orbitCount K
      = 3 + Nat.card (Quotient (MulAction.orbitRel (Multiplicative (ZMod 2)) Kˣ))) :=
  ⟨⟨toSign K⟩, orbit_eq_pair, orbitCount_eq_three_add_action_orbits⟩

end MUFPF.UnitSignAction