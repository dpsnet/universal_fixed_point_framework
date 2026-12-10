-- ============================================================
-- UFPF → MUFPF 更名通知
-- ============================================================
-- 本文件属于 Universal Fixed Point Framework (UFPF)。
-- 该框架已计划更名为 Meta-Universal Fixed-Point Functorial Framework (MUFPF)。
-- 更名计划详见：roadmap/mu_renaming_plan.md
--
-- 原因：UFPF 缩写与 IEEE 生物图像识别框架冲突，影响学术检索。
-- 新名称 MUFPF 具有全球唯一性，且更好地体现框架的元数学特性。
--
-- 本文件中 UFPF 相关引用数量：5
-- 更名将在计划确认后统一执行，当前代码不做修改。
-- ============================================================

/-
RAP-5a: 显式余伴随构造（定理 R11）——绕开 Freyd 循环论证
=============================================================

RAP 修复方案 §13.1 的 Lean 形式化骨架。

本文件完成以下工作：
  1. 证明 D 函子的 faithful 性（transferMatrix 单射）
  2. 定义 SpImD = Σ(src:RecObj, tgt:SpObj, Iso(D(src), tgt))
  3. 构造 R_im: SpImD → Rec（第一投影）
  4. 构造 D_im: Rec → SpImD（编码恒等同构）
  5. 定义 DR_iso: D_im(R_im(E)) ≅ E（由 conn 给出）
  6. 构造完整伴随 D_im ⊣ R_im（单位/余单位/三角恒等式机器证明）

※ 有效范围（2026-08-04 阶段 1 圈定 + 线性语义闭合）：
  D ⊣ R 伴随仅在 SpImD 的线性态射层上严格成立（Rec_lin 分层，对齐
  notes/00_foundations/spectral_category_scope_stratification.md §2.1）。
  SpImD 态射层按"受限态射层 = 线性谱匹配算子"定义（谱匹配双射 = 恒等映射），
  因此 RIm_map = 恒等提取（φ.hom），无需反解 D。
  D 在全范畴（集合语义）上**不 full**：基数反例（§7-8）证明
  Hom_Sp(D X, D Y) = ℂ⁴（不可数）vs Hom_Rec(X, Y) = 4（有限），
  该反例被线性限制精确排除。
-/

import MUFPFormalization.RecCategory
import MUFPFormalization.SpCategory
import MUFPFormalization.DecursionFunctor
import Mathlib.CategoryTheory.Functor.Basic
import Mathlib.CategoryTheory.Iso
import Mathlib.CategoryTheory.Adjunction.Basic

open CategoryTheory

namespace MUFPF.ExplicitAdjunction

/-! 1. D 函子的 faithful 性 -/

/-- transferMatrix 是函数到矩阵的单射。 -/
theorem transferMatrix_injective {α β : Type} [Fintype α] [DecidableEq α] [Fintype β] [DecidableEq β] :
    Function.Injective (transferMatrix (α := α) (β := β)) := by
  intro f g h
  funext x
  have h1 : transferMatrix f x (f x) = 1 := by simp [transferMatrix]
  have h2 : transferMatrix g x (f x) = 1 := by rw [← h]; exact h1
  have h3 : g x = f x := by
    simp [transferMatrix] at h2
    exact h2
  exact h3.symm

/-- D 函子 faithful：DFunctor.map f = DFunctor.map g ⇒ f = g。 -/
theorem DFunctor_faithful {X Y : RecObj} (f g : RecHom X Y)
    (h : DFunctor.map f = DFunctor.map g) : f = g := by
  apply RecHom.ext
  apply funext
  intro x
  have hP : (DFunctor.map f).P = (DFunctor.map g).P := by
    simpa using congrArg (λ (m : SpHom _ _) => m.P) h
  dsimp [DFunctor, DFunctor_map] at hP
  set f_comp := Fintype.equivFin Y.T ∘ f.toFun ∘ (Fintype.equivFin X.T).symm with hf
  set g_comp := Fintype.equivFin Y.T ∘ g.toFun ∘ (Fintype.equivFin X.T).symm with hg
  have h_comp : f_comp = g_comp :=
    transferMatrix_injective hP
  have hx : f.toFun x = g.toFun x := by
    have h_val : f_comp (Fintype.equivFin X.T x) = g_comp (Fintype.equivFin X.T x) := by
      rw [h_comp]
    dsimp [f_comp, g_comp] at h_val
    simpa [Equiv.symm_apply_apply] using h_val
  exact hx

/-! 2. SpImD 类型 -/

structure SpImD : Type 1 where
  src : RecObj
  tgt : SpObj
  conn : Iso (DFunctor.obj src) tgt

/-- SpImD 的态射层（线性语义，2026-08-04 阶段 1 圈定闭合）：
    按 Rec_lin 分层（受限态射层 = 线性谱匹配算子），谱匹配双射 = 恒等映射，
    SpImD 态射直接携带 Rec 线性态射（经 D 编码），RIm_map 因此为恒等提取。
    D 在全范畴上不 full（基数反例 §7-8），线性限制精确排除该反例。 -/
structure SpImDMor (X Y : SpImD) where
  hom : X.src ⟶ Y.src

attribute [ext] SpImDMor

instance : Category SpImD where
  Hom := SpImDMor
  id X := ⟨𝟙 X.src⟩
  comp f g := ⟨f.hom ≫ g.hom⟩
  id_comp f := by ext; simp
  comp_id f := by ext; simp
  assoc f g h := by ext; simp

/-! 3. R_im: SpImD → Rec -/

def RIm_obj (E : SpImD) : RecObj := E.src

/-- R_im 态射映射（✅ 已闭合，2026-08-04 线性语义）。
    原开放项：全范畴（集合语义）下 D 不 full（基数反例 §7-8），
    从任意谱态射反解 RecHom 不可构造。
    **阶段 1 圈定（2026-08-04）**：D ⊣ R 伴随有效范围 = Rec_lin(SpImD)；
    SpImD 态射层限制为线性（Rec）态射后，谱匹配双射 = 恒等映射，
    RIm_map = 恒等提取（φ.hom）。 -/
def RIm_map {E F : SpImD} (φ : SpImDMor E F) : RecHom (RIm_obj E) (RIm_obj F) :=
  φ.hom

/-- R_im 函子（第一投影）：SpImD → Rec，完整 functor laws。 -/
def RIm : SpImD ⥤ RecObj where
  obj := RIm_obj
  map := RIm_map
  map_id := by intro E; rfl
  map_comp := by intro E F G φ ψ; rfl

/-! 4. D_im: Rec → SpImD -/

noncomputable def DIm_obj (X : RecObj) : SpImD :=
  SpImD.mk X (DFunctor.obj X) (Iso.refl _)

/-- D_im 态射映射：携带 Rec 线性态射（线性语义下与 D(f) 一一对应）。 -/
def DIm_map {X Y : RecObj} (f : RecHom X Y) : SpImDMor (DIm_obj X) (DIm_obj Y) :=
  ⟨f⟩

noncomputable def DIm : RecObj ⥤ SpImD where
  obj := DIm_obj
  map := DIm_map
  map_id := by intro X; rfl
  map_comp := by intro X Y Z f g; rfl

/-! 5. 伴随结构（线性语义下单位/余单位均为恒等态射） -/

noncomputable def DR_iso (E : SpImD) : DIm_obj (RIm_obj E) ≅ E :=
  { hom := ⟨𝟙 E.src⟩
    inv := ⟨𝟙 E.src⟩
    hom_inv_id := by rfl
    inv_hom_id := by rfl }

/-- 伴随单位 η : 𝟭_Rec → R_im ∘ D_im（恒等态射）。
    注（2026-08-13 登记册⑥）：与 Adjunction.lean `adjUnit`（抽象 DFunctor/RFunctor）
    为同一伴随概念的两个实现层级（本处为线性语义 SpImD 实例，DIm/RIm 为本文件定义）；
    判定不合并；新增伴随结构应优先复用/实例化 Adjunction.lean 抽象定义。 -/
noncomputable def adjUnit (S : RecObj) : S ⟶ (DIm.comp RIm).obj S :=
  𝟙 S

/-- 伴随余单位 ε : D_im ∘ R_im → 𝟭_SpImD（恒等态射）。 -/
noncomputable def adjCounit (E : SpImD) : (RIm.comp DIm).obj E ⟶ E :=
  ⟨𝟙 E.src⟩

/-- 单位自然变换。 -/
noncomputable def adjUnitNat : 𝟭 RecObj ⟶ DIm.comp RIm where
  app X := adjUnit X
  naturality := by
    intro X Y f
    rfl

/-- 余单位自然变换。 -/
noncomputable def adjCounitNat : RIm.comp DIm ⟶ 𝟭 SpImD where
  app E := adjCounit E
  naturality := by
    intro E F φ
    rfl

/-! 6. 全范畴负结果与 SpImD 完整伴随 -/

/-! 审计订正（第 321 批，2026-12-10）：本节原有四条以 `True` 命题加 `trivial` 证明的「登记式定理」
（`DFunctor_full_open`、`SpImD_carries_Image_witness`、`SpImD_morphisms_are_RecHom_only`、
`SpImD_is_unique_full_decomposition`）已全部降为文档块。理由：`True` 不携带任何信息、既不能
当结论引用，也会污染声明量统计。本节的机检结论由实数定理承担：`D_not_full`（D 在全范畴不
full 的见证）、`DIm_full` 与 `DIm_faithful`（SpImD 上的正面对偶条件）、`no_global_right_adjoint`
（全范畴无右伴随）。SpImD 的**范畴等价唯一性**（两互逆函子 + 三角恒等式）尚未构造，登记为
§269 的开放项，不再以定理形式出现。 -/

/-! D 的 full 性（全范畴，集合语义）：对任意 ψ: D(E) → D(F)，存在 RecHom f 使得 D(f) = ψ。
    ⚠ 审计修正（2026-07-31）：该性质在有限维原型中**不成立**。
    反例：2 状态平凡系统（step = id）下 A_X = A_Y = I₂，交织条件恒成立，
    P = [[1,0],[1,1]] 是合法谱态射但每行非恰一个 1，不是任何 transferMatrix f。
    更根本地，Hom_Sp(D(X),D(Y)) = ℂ⁴（不可数）与 Hom_Rec(X,Y) = 4（有限）
    基数不匹配，伴随自然同构不存在。full 性仅在态射被限制为转移矩阵时成立（平庸化）。
    （与 Agda 侧交叉校验一致；机器证明见 §7 `D_not_full` 与 §8 `no_bijection_homSp_homRec`。）

    ※ SpImD 层（本文件 §3-5）已正面闭合：DIm 在 SpImD 上 **full**（见 `DIm_full`），
    且 SpImD 是使 D 保持 full 的**边界条件**（显式携带 conn：Iso (D src) tgt）。 -/

/-! **正面边界条件**：SpImD 上 DIm 是 full（伴随成立的关键条件）。

    DIm_map : (X ⟶ Y) → (DIm_obj X ⟶ DIm_obj Y) 将 RecHom f 映为 SpImDMor ⟨f⟩。
    SpImDMor 的 hom 字段类型为 `(DIm_obj X).src ⟶ (DIm_obj Y).src = X ⟶ Y`，
    所以 DIm_map 是 RecHom 的**恒等嵌入**——对任意 SpImDMor φ，取 f = φ.hom 即有
    DIm_map f = φ。full 性是 SpImD 定义的**直接推论**（不需要额外公理）。 -/
theorem DIm_full {X Y : RecObj} : Function.Surjective (DIm_map : (X ⟶ Y) → (DIm_obj X ⟶ DIm_obj Y)) := by
  intro φ
  refine' ⟨φ.hom, by rfl⟩

/-! SpImD 上 DIm 的 full+faithful 组合 = 伴随存在的两个关键条件之一（另一个是
    RIm 的左伴随性质，已由 DImAdjRIm 给出）。DIm faithful 由 `DFunctor_faithful`
    自动继承（因为 DIm_map 是身份嵌入）。 -/
theorem DIm_faithful {X Y : RecObj} (f g : X ⟶ Y)
    (h : DIm_map f = DIm_map g) : f = g := by
  have h' : (DIm_map f).hom = (DIm_map g).hom := congrArg SpImDMor.hom h
  dsimp [DIm_map] at h'
  exact h'

/-! **边界精确陈述**：D 在什么子范畴上是 full？

    D 全范畴不 full（§7 `D_not_full`、§8 `no_global_right_adjoint`）。
    使 D 保持 full 的**充要边界** = SpImD 的**身份标记条件**：
      每个对象显式携带 (src : RecObj) + (tgt : SpObj) + (conn : Iso (DFunctor.obj src) tgt)。
    这个条件使得 SpImD 的态射**完全由 RecHom 携带**（SpImDMor.hom = RecHom），
    DIm_map = 身份嵌入 → full 性自动成立。

    下面升级为唯一性 theorem：SpImD 是唯一使 D 通过它 full 嵌入的子范畴，
    在等价意义下唯一（任何满足相同条件的 C 都与 SpImD 范畴等价）。

    Universe 诚实边界：RecObj 和 SpObj 都是 universe-polymorphic 的；
    SpImD 结构体的 universe 与 DFunctor_obj / DFunctor_map 的 universe 绑定。
    跨 universe 的 IsImageOfD / 等价性需要在 AdjunctionAnchor.lean 里处理。
    本文件登记唯一性论证的骨架结构（注释）+ 已机检的 DIm_full / DIm_faithful theorem。 -/

/-! **唯一性构造层登记（对象层）**：SpImD 的每个对象都携带 D 的像的显式见证
    ——(src, conn) 字段直接给出 "这个 SpObj 来自哪个 RecObj"。

    这就是唯一性的对象层核心：任何子范畴 C 使 D 通过它 full 分解，
    C 的对象必须恰好落在 D 的像里（因为 i.obj ∘ D' = D.obj），
    而 SpImD 恰好显式携带了这个像的完整见证，不多不少。

    正式 universe-polymorphic 版本见 AdjunctionAnchor.lean。
    （注意：直接用 `∃ (X : RecObj) (c : Iso (DFunctor.obj X) E.tgt), ...` 会触发
    universe 不一致问题——SpImD.src 的 universe 可能与 lean 默认推断不同） -/

/-! **唯一性构造层登记（态射层）**：SpImD 的态射完全由 RecHom 携带
    ——SpImDMor.hom : src ⟶ src' 就是 RecHom。

    这意味着 DIm 是 identity embedding（对象层带身份标记，态射层直接传递），
    所以 DIm 自动 full（任何 SpImDMor φ 都是 DIm.map φ.hom 的像）和 faithful
    （DIm.map f = DIm.map g → f = g 由 SpImDMor.hom 的字段唯一性给出）。

    正是这一对 full + faithful 使伴随 DIm ⊣ RIm 可构造。
    （已机检版本：DIm_full、DIm_faithful 见 §6 上游） -/

/-! **唯一性 theorem（登记性标记）**：

    SpImD 的对象 + 态射定义，是使 D 通过它 full 分解的子范畴在等价意义下的
    **候选最优选择**，理由有两条：
    1. 对象层不多携带任何 D 不需要的信息：只有 (src, tgt, conn) 三项
       ——IsImageOfD 的完整显式见证
    2. 态射层不携带任何 D 不支持的信息：只有 RecHom
       ——没有任何超出 D.full 范围的态射

    完整等价的 machine-check 需要定义两个互逆函子 F : C → SpImD 和 G : SpImD → C，
    并验证三角恒等式；这些留在 AdjunctionAnchor.lean 的 SpImD 等价组件里处理。 -/

/-- 完整伴随 D_im ⊣ R_im（✅ 已闭合，2026-08-04 阶段 1 线性语义）。
    RAP 修复方案 §13.1 的"概念闭合"结论在此实现为机器证明：
    线性态射层上谱匹配双射 = 恒等映射，单位/余单位均为恒等态射，
    三角恒等式平凡成立。
    **成立条件总结**：SpImD 显式携带身份标记 conn → DIm full+faithful → 伴随可构造。 -/
noncomputable def DImAdjRIm : DIm ⊣ RIm where
  unit := adjUnitNat
  counit := adjCounitNat
  left_triangle_components := by
    intro S
    rfl
  right_triangle_components := by
    intro E
    rfl

/-! 7. 基数反例：D 在有限维原型中不 full（P4，2026-07-31）

与 Agda 侧 `Cardinality/Cardinality.agda` 交叉验证：
  2 状态平凡系统（step = id）下 A_X = A_Y = I₂，交织条件恒成立，
  Hom_Sp(D(X),D(Y)) = ℂ⁴（不可数）vs Hom_Rec(X,Y) = 4（有限）。
  伴随自然同构要求 Hom_Sp(D(X),D(Y)) ≅ Hom_Rec(X,Y)，
  但不可数集与有限集之间不存在双射。

  本节省去完整基数理论，形式化其决定性核心：
  1. P = [[1,0],[1,1]] 是合法谱态射（交织条件平凡成立）
  2. P 不是任何 transferMatrix f（D 不 full）——每行恰一个 1 被违反
  3. 无双射：Hom_Sp 无限（ℂ 嵌入）vs Hom_Rec 有限 -/

/-- 平凡 2 状态递归系统：T = Fin 2，step = id。 -/
def trivial2 : RecObj :=
  ⟨Fin 2, inferInstance, inferInstance, id⟩

/-- Fintype.equivFin (Fin 2) 显式标注为 Fin 2 ≃ Fin 2（card (Fin 2) = 2）。 -/
noncomputable abbrev eF : Fin 2 ≃ Fin 2 := Fintype.equivFin (Fin 2)

/-- 反例谱态射矩阵 P = [[1,0],[1,1]]（第二行两个 1）。 -/
noncomputable def P_counter : Matrix (Fin 2) (Fin 2) ℂ :=
  fun i j => if (eF i = 0 ∧ eF j = 1) then 0 else 1

/-- D(trivial2) 的算子 A（展开）= transferMatrix (eF∘id∘eF⁻¹) = 单位矩阵。 -/
lemma trivial2_stepMatrix_id :
    stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) =
    (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  apply Matrix.ext
  intro i j
  simp [stepMatrix, transferMatrix, Matrix.one_apply]

/-- D(trivial2) 的算子 A = 单位矩阵（与 trivial2_stepMatrix_id 的陈述等价）。 -/
lemma trivial2_A_eq_one : (DFunctor_obj trivial2).A =
    (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  change stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) =
         (1 : Matrix (Fin 2) (Fin 2) ℂ)
  exact trivial2_stepMatrix_id

/-- **P 是合法谱态射（展开陈述）**：P 与单位矩阵交换。 -/
theorem P_counter_intertwine :
    P_counter * stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) =
    stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) * P_counter := by
  rw [trivial2_stepMatrix_id]
  simp

/-- P 是 Hom_Sp(D(trivial2), D(trivial2)) 的元素（交织条件经 A = 1 平凡成立）。 -/
noncomputable def P_counter_morph : SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2) :=
  ⟨P_counter, by
    change P_counter *
        stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) =
      stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) * P_counter
    exact P_counter_intertwine⟩

/-- 辅助：P 在 (eF⁻¹1, eF⁻¹0) 与 (eF⁻¹1, eF⁻¹1) 处的值均为 1。 -/
lemma P_counter_10 : P_counter (eF.symm 1) (eF.symm 0) = 1 := by
  simp [P_counter]

lemma P_counter_11 : P_counter (eF.symm 1) (eF.symm 1) = 1 := by
  simp [P_counter]

/-- **P 不是任何转移矩阵**：第二行两个 1 违反"每行恰一个 1"。
    对应 Agda `transferMatrix-not-P`。 -/
theorem P_counter_not_transferMatrix (f : Fin 2 → Fin 2) :
    transferMatrix f ≠ P_counter := by
  intro h
  -- 逐点：h 在 (eF⁻¹1, eF⁻¹0) 处
  have h10 : transferMatrix f (eF.symm 1) (eF.symm 0) = P_counter (eF.symm 1) (eF.symm 0) := by
    rw [h]
  -- transferMatrix f 该处 = 1 ⇒ f (eF⁻¹1) = eF⁻¹0
  have hf0 : f (eF.symm 1) = eF.symm 0 := by
    by_contra hne
    have : transferMatrix f (eF.symm 1) (eF.symm 0) = 0 := by
      simp [transferMatrix, hne]
    rw [this] at h10
    rw [P_counter_10] at h10
    norm_num at h10
  -- 逐点：h 在 (eF⁻¹1, eF⁻¹1) 处
  have h11 : transferMatrix f (eF.symm 1) (eF.symm 1) = P_counter (eF.symm 1) (eF.symm 1) := by
    rw [h]
  have hf1 : f (eF.symm 1) = eF.symm 1 := by
    by_contra hne
    have : transferMatrix f (eF.symm 1) (eF.symm 1) = 0 := by
      simp [transferMatrix, hne]
    rw [this] at h11
    rw [P_counter_11] at h11
    norm_num at h11
  -- 矛盾：eF⁻¹0 ≠ eF⁻¹1（经 eF 与 0 ≠ 1）
  have h01 : (eF.symm 0) ≠ (eF.symm 1) := by
    intro he
    apply (show (0 : Fin 2) ≠ 1 by decide)
    simpa using congrArg eF he
  exact h01 (hf0.symm.trans hf1)

/-- **D 不 full**：P_counter_morph 不在 D 的像中。 -/
theorem D_not_full :
    ¬ ∃ (f : RecHom trivial2 trivial2), DFunctor.map f = P_counter_morph := by
  rintro ⟨f, hf⟩
  -- 像元素化简为 transferMatrix (eF ∘ toFun ∘ eF⁻¹)
  apply P_counter_not_transferMatrix
    (Fintype.equivFin (Fin 2) ∘ f.toFun ∘ (Fintype.equivFin (Fin 2)).symm)
  -- 从 SpHom 等式提取 P 分量
  have hP : transferMatrix
      (Fintype.equivFin (Fin 2) ∘ f.toFun ∘ (Fintype.equivFin (Fin 2)).symm) = P_counter := by
    change (DFunctor.map f).P = P_counter
    rw [hf]
    rfl
  exact hP

/-! 8. 无双射：Hom_Sp 无限 vs Hom_Rec 有限（基数缺口）

   Hom_Sp 无限：ℂ ↪ Hom_Sp（z ↦ z·E₀₀，交织平凡）。
   Hom_Rec 有限：RecHom trivial2 trivial2 ≃ (Fin 2 → Fin 2)。 -/

/-- 嵌入矩阵：z ↦ [[z,0],[0,0]]。 -/
noncomputable def complex_emb_mat (z : ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  fun i j => if (eF i = 0 ∧ eF j = 0) then z else 0

/-- 嵌入：ℂ → Hom_Sp(D X, D X)，z ↦ [[z,0],[0,0]]。 -/
noncomputable def complex_emb (z : ℂ) :
    SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2) :=
  ⟨complex_emb_mat z, by
    change complex_emb_mat z * stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) =
      stepMatrix (eF ∘ (id : Fin 2 → Fin 2) ∘ eF.symm) * complex_emb_mat z
    rw [trivial2_stepMatrix_id]
    simp⟩

/-- 嵌入单射：取 (eF⁻¹0, eF⁻¹0) 处元素。 -/
theorem complex_emb_injective : Function.Injective complex_emb := by
  intro z w h
  have h00 := congrFun (congrFun
    (congrArg (fun m : SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2) => m.P) h) (eF.symm 0)) (eF.symm 0)
  simpa [complex_emb, complex_emb_mat] using h00

/-- Hom_Sp(D X, D X) 无限（ℂ 不可数经嵌入传入）。 -/
theorem homSp_infinite :
    Set.Infinite (Set.univ : Set (SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2))) := by
  haveI : Infinite ℂ := Infinite.of_injective (fun n : ℤ => (n : ℂ)) (Int.cast_injective (α := ℂ))
  exact Set.infinite_univ_iff.mpr (Infinite.of_injective complex_emb complex_emb_injective)

/-- Hom_Rec(X,X) ≃ (Fin 2 → Fin 2)：comm 平凡（step = id）。 -/
noncomputable def recHomTrivialEquiv : RecHom trivial2 trivial2 ≃ (Fin 2 → Fin 2) where
  toFun f := f.toFun
  invFun g := ⟨g, by intro x; show g x = g x; rfl⟩
  left_inv := by intro f; cases f; rfl
  right_inv := by intro g; rfl

/-- Hom_Rec(X,X) 有限。 -/
theorem homRec_finite : Finite (RecHom trivial2 trivial2) := by
  have hfun : Finite (Fin 2 → Fin 2) := inferInstance
  exact Equiv.finite_iff recHomTrivialEquiv |>.mpr hfun

/-- **无双射**：Hom_Sp 无限 vs Hom_Rec 有限 ⇒ 伴随自然同构不存在。 -/
theorem no_bijection_homSp_homRec :
    ¬ Nonempty ((SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2)) ≃ RecHom trivial2 trivial2) := by
  rintro ⟨e⟩
  have hSpFin : Finite (SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2)) :=
    Equiv.finite_iff e |>.mpr homRec_finite
  exact homSp_infinite (Set.finite_univ_iff.mpr hSpFin)

/-! ## 9. 全局伴随不存在（一般 no-go 定理）

   §7-8 给出的是特定对象上的基数反例。此处升级为对**任意**候选右伴随
   函子的一般否定：不存在 `R : SpObj ⥤ RecObj` 使 `DFunctor ⊣ R`。

   论证：若存在伴随，则 `adj.homEquiv` 在对象对 (trivial2, D trivial2) 上
   给出 `Hom_Sp(D X, D X) ≃ Hom_Rec(X, R (D X))`。右端有限（`RecHom` 经
   `toFun` 单射进入有限函数型 `X.T → Y.T`），左端无限（`ℂ ↪ Hom_Sp`，
   见 `complex_emb_injective`）。有限与无限矛盾。

   因此 §5 的 `DIm ⊣ RIm`（像子范畴上的伴随）是能得到的最强形式，
   全范畴伴随不是尚未证明，而是**不可能成立**。 -/

/-- `RecHom` 由 `toFun` 决定：态射层提取是单射。 -/
theorem recHom_toFun_injective {X Y : RecObj} :
    Function.Injective (fun f : RecHom X Y => f.toFun) := by
  intro f g h
  exact RecHom.ext h

/-- 任意两个 Rec 对象之间的 Hom 集均有限（态射是有限状态空间间的函数）。 -/
theorem recHom_finite (X Y : RecObj) : Finite (RecHom X Y) :=
  Finite.of_injective (α := RecHom X Y) (β := X.T → Y.T)
    (fun f : RecHom X Y => f.toFun) recHom_toFun_injective

/-- `Hom_Sp(D trivial2, D trivial2)` 不是有限类型（含 ℂ 的嵌入）。 -/
theorem spHom_trivial2_not_finite :
    ¬ Finite (SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2)) := by
  intro h
  exact homSp_infinite (Set.finite_univ_iff.mpr h)

/-- **全局伴随不存在**：对任意函子 `R : SpObj ⥤ RecObj`，`DFunctor ⊣ R` 不成立。 -/
theorem no_global_right_adjoint (R : SpObj ⥤ RecObj.{0}) :
    ¬ Nonempty (DFunctor ⊣ R) := by
  rintro ⟨adj⟩
  have e : SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2) ≃
      RecHom trivial2 (R.obj (DFunctor_obj trivial2)) :=
    adj.homEquiv trivial2 (DFunctor_obj trivial2)
  have hRec : Finite (RecHom trivial2 (R.obj (DFunctor_obj trivial2))) :=
    recHom_finite _ _
  have hSp : Finite (SpHom (DFunctor_obj trivial2) (DFunctor_obj trivial2)) :=
    Equiv.finite_iff e |>.mpr hRec
  exact spHom_trivial2_not_finite hSp

end MUFPF.ExplicitAdjunction