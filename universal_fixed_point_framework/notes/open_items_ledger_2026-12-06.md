# 开口清单账本（2026-12-06，第 281 批）

## 0. 为什么要有这份文件

第 280 批（§228）闭账后清点：`notes/inverse_constraint_audit.md` 的开口清单共 19 条编号项，
分散在 §223.8、§224.8、§225.9、§226.9／.10、§227.5／.6、§228.5／.6 六处，从未独立成表。
本轮把它整体重排为三栏账本，目的只有一个：让「哪条做完会改变结论」可判。

判据取外部对照审计的口径（`notes/external_check_feasibility_2026-12-04.md`）：本链 σ_score 可算性为 0/8。
即 §198–§228 的机检定理没有一条产生可算的物理预测值。因此**机检条数不能当进展**，
只能当「这个结论是否被钉死」的证据。本文件按后者分类。

本批无 Lean 改动、无新模块、不改任何已提交定理。

## 1. 口径与三栏定义

| 栏 | 定义 | 填不出的后果 |
| --- | --- | --- |
| 标的物 | 这条定理完成后承接哪个数、哪一步生成、或哪条既有手算 | 填不出 → 不得进主干档 |
| 证伪条件 | 什么具体结果会让它作废（必须是可判定的命题，不能是「感觉不对」） | 填不出 → 不是可判定命题，直接列入冻结 |
| 不做的后果 | 不做会阻塞谁；写「无」的条目本身即为冻结候选 | 写「无」→ 冻结 |

分档只有三档，不设第四档：

| 档 | 判据 | 条数 |
| --- | --- | --- |
| 主干 | 做完后「框架内哪些数是定死的」这句话变强 | 8（**全部清偿**：M1、M2、M4、M5、M6、M7、M8，M3 于第 295 批清偿并带限定语；余 0） |
| 支撑 | 做完后物理读数变清楚，但框架常数不变 | 7（S4 第 295 批、S1n 与 S1 第 297 批、S1c 与 S1d 第 298–299 批清偿；余 2：S2 待裁决改写、S3 受阻于 T1 剩余件（T1 第一、二件已于第 302–303 批机检，§250／§251；第 304 批把 4 档升为精确判定、2／0 档改「待三次根定位」，§252）） |
| 冻结 | 做完后不改变任何判定 | 16 |

30 条之外另有：本体缺口 2 条（Lean 承接不住）、待裁决 8 组（须用户拍板）、记账 4 条（不需证明）、技术缺口 1 条（T1，第 300 批新登记；第一、二件已于第 302–303 批机检，§250／§251；第 304 批订正「无 Rolle」误判，4 档升为精确，2／0 档待三次根定位，§252）。

## 2. 总表

| 类 | 条数 | 处理 |
| --- | --- | --- |
| Lean 可承接 | 30 | 主干 8 → **全部清偿**（M1 §234、M2 §235、M3 §236／§237／§242／§243、M4 §232、M5 §232、M6 §233、M7 §230、M8 §231）；支撑 7 → 已清偿 5（S4 §243；S1n 与 S1 均于第 297 批清偿，§245；S1c 与 S1d 于第 298–299 批清偿——rank-one 闭式 §246、三束等价 §247）、余 2（S2 待裁决改写、S3 受阻于 T1 剩余件——第 304 批已把四档升为精确判定，§252）；冻结 16 挂起 |
| 本体缺口 | 2 | 与 Lean 线并行，见 §6 |
| 待裁决 | 8 组 | 不推进，等裁决，见 §7 |
| 记账 | 4 | 每批顺手做，见 §8 |

## 3. 主干八条（M1、M2、M4–M8 与 M3 **全部清偿**；M3 的清偿带限定语，见其行末）

| 编号 | 条目 | 标的物 | 证伪条件 | 不做的后果 | 来源 |
| --- | --- | --- | --- | --- | --- |
| M1 | `e3term_triple`：`e₃` 单项写成三元组形式 | 一般 `n` 的 `e₃` 恒等式的地基；§224.7 手算第四式的 Lean 化入口 | 在 `n = 4` 上与 `esymm3FinFour` 逐项不等 | 阻塞 M2、M3，进而阻塞 S1、S2 | §225.9⑥、§226.10.1；**已清偿 2026-12-06（§234，`MUFPF.ThreeTriple`：`tripleOf_eq_det`、`tripleOf_eq_at_id`、`det_submatrix_three`、`esymm3FinFour_triple`、`triple_perm_classes` 共 5 theorem ＋ `badTriple_not_det` 1 条证伪 ＋ 五通道数值）；证伪条件未触发：`n = 4` 上四个主子式与四个 `tripleOf` 逐项相等（120/120），且 `det_submatrix_three` 对非单射 `f` 同样成立** |
| M2 | `e3sum_insert`：支撑集插一个下标的递推 | 同上；把 `aug` 的单指标插入语义接到 `e₃` 上 | 递推式在 `n = 3` 上给错系数（应出现 `3` 或 `6` 的因子失配） | 同上 | §225.9⑥；**已清偿 §235（第 287 批）**：`E3SumInsert.lean` 6 定理，三束分解 `d·e₂(A) − X + Y`，证伪未触发（`n = 3` 无 `3`/`6` 因子），数值 48/48、250/250、200/200、125/125 |
| M3 | `incE3`：`incE₃ = M·E₂ − P·R + S` | §224.7 四式中唯一未机检的一条；手算已在 §226 骨架闭合 | 机检值与手算式在框架载体上不等（载体读数 `−6`） | §226 的 `e₃` 侧永远停在 `n ≤ 3` | §225.9⑥、§228.6③。**部分清偿（第 288 批，§236）**：`n = 2` 档已机检（`E3AugIncrement` 的 `e3_aug_fin_two`、`e3_aug_fin_two_slope`、`carrier_e3_minus_six`，载体读数 `−6`，数值 300/300 + 200/200）；**一般 `n` 的配平层已完成（第 292 批，§240）**：`PowersetPair.lean` 4 theorem 给出 `2 • ∑ u ∈ s.powersetCard 2, e3term M (insert x u) = ∑ p ∈ s.offDiag, e3term M (insert x {p.1,p.2})`，并装成 `2 • esymmSum M 3 (insert x s) = 2 • esymmSum M 3 s + ∑ p ∈ s.offDiag, tripleOfAt M ![x,p.1,p.2]`（`x ∉ s`；任意 `n`、任意 `CommRing`、不作除法），数值 2000/2000、反证 1488/2000 不成立。三束装配（套 §235 `triple_insert_split`）留 §241，故 M3 仍不划掉。一般 `n` 的分块桥与配平落地（第 293 批，§241）：`AugBlock.lean` 8 theorem —— `aug` 四格求值、`2 • esymmSum M 2 s = ∑ p ∈ s.offDiag, twoDet M p.1 p.2`、`2 • esymmSum (aug) 3 univ = 2 • esymmSum (aug) 3 (univ.erase last) + ∑ offDiag tripleOfAt ![last,…]`、子集桥 `e3term (aug) (u.image castSucc) = e3term A u`（索引类型换基）。剩三束装配（§242），M3 仍不划掉。；`n = 3` 档卡在 `Fin.succAbove` 乘 `dite` 的展开，一般 `n` 的三条归约引理未机检，M3 **不划掉**；**`n = 3` 档已机检（第 289 批，§237）**：`E3AugFinThree.lean` 的 `e3_aug_fin_three`、`e3_aug_fin_three_slope` 与两条载体定理（`A = diag(0,2,1)`、`b = (3,1,0)`、`c = (1,1,1)`，`d = 1` 给 `e₃ = −8`，分量 `e₂ = 2`／`tr = 3`／`cut = 4`／`cross = 2`），数值 300/300 + 200/200；两档闭式逐字同形（`n=2` 读数 `−6`、`n=3` 读数 `−8`），M3 **仍不划掉**（一般 `n` 缺三条归约引理）；**第 291 批（§239）**：一般 `n` 的支撑集归纳步已机检两件——`e3term_triple`（无序三元组 ↔ `tripleOfAt`）与 `esymmSum_three_insert`（`e₃` 插入一个下标的精确增量），模块 `MUFPF.E3TermTriple` 1 def / 3 theorem / 0 warning；剩「无序 2-子集 ↔ 有序对」的 2:1 配平与三阶 Newton（`newton3Form = 6·esymmSum`），M3 **仍不划掉**；**一般 `n` 的增量已机检（第 294 批，§242）**：`E3AugGeneral.lean` 10 theorem —— `esymmSum_aug_erase_last`（子集桥：`erase last` 上的 `e₃` = `A` 的 `e₃`）、`sum_offDiag_erase_last` 与 `sum_offDiag_swap`（`offDiag` 换基与换对称）、`triple_aug_last`（含末位三元子式的三束逐项求值）、`sum_offDiag_aug_last`（`∑ offDiag = 2·(d·e₂(A) − tr A·cut + cross)`）、`two_mul_esymmSum_three_aug`（`2·e₃(aug) = 2·e₃(A) + 2·(d·e₂ − tr·cut + cross)`，任意 `n`、任意 `CommRing`、不除法）、`esymmSum_three_aug_increment_rat`（`ℚ` 上 M3 字面形式 `e₃(aug) − e₃(A) = d·e₂(A) − tr A·cut + cross`）；数值 `s294_num.py` 主式 72/72、两条反证（`cross` 取反号 3/24、`d·e₂` 漏 `d` 6/24）均不成立。**剩下的只是载体读数的 Lean 内交叉校验（转入 S4），M3 的机检条件本身已满足，是否划掉按 §7 第 ⑩ 类挂起**。**已清偿（第 295 批，§243）**：S4 的载体读数复算已在 Lean 内完成——`MUFPF.DiagCarrier` 补出 `diagonal` 载体的 `e_k` 求值族（`diagonal_submatrix_inj`、`det_diagonal_submatrix_inj`、`esymmSum_diagonal`，后者对任意 `n`／`k`／`s` 成立），再用 §242 的 `esymmSum_three_aug_increment_rat` 在 §236／§237 的两档载体上复算：`n = 2`、`d = 1` 给 `−6`，`n = 3`、`d = 1` 给 `−8`，且 `esymm3FinFour` 形经 §230 的 M7 桥给出与 §237 逐字同形的第二条证明；证伪条件未触发。**限定语（必须与「已清偿」同读）**：机检到的是两倍形式 `2·e₃(aug) = 2·e₃(A) + 2·(d·e₂ − tr·cut + cross)`，对任意 `CommRing`、任意 `n` 成立；字面增量式只在 2 可逆的环上成立（`ℚ` 已证）；特征 2 上退化为 `0 = 0`（并入 F2）；`ZMod 6` 这类 2 为零因子的环未进机检领地。另：§243.5 的初稿曾把 `n = 2`／`n = 3` 两档读数误读成「`e₃` 冻结 ⟺ `e₂` 为零」的反例，同批自查已订正——§231 判的是 `e₃(aug)` 对 `d` 的斜率（`= e₂(A)`），不是 `e₃(A)` 的零性，而 `n = 3` 档 `e₂(A) = 2 ≠ 0` 恰是该判据的正面实例（`detA = 0` 未带来冻结，与载体 P 同构）。|
| M4 | `pair_offdiag`：无序二元子集和 = 有序非对角对和 | M1／M2 的**唯一**工具缺口 | 在 `ℤ/4` 上取反例（该环上 `2x = 2y ⇏ x = y`，§222 已机检） | M1 无法证；除 2 路线被自己堵死 | §223.8③、§225.9④；**已清偿 2026-12-06（§232，`MUFPF.PairOffDiag`：`offDiag_eq_product_filter`、`pair_offdiag`、`pair_offdiag_erase`、`diag_offdiag_split` 共 4 theorem）；证伪条件未触发，且原因是结构性的：该定理只用 `AddCommGroup`，全程不出现乘法，故 `ZMod 4` 上同样成立——原证伪设计假定了「除 2 路线」，而本定理不除 2** |
| M5 | `pair_prod`：乘积型化简 | 同上 | 同上 | 同上 | 同上；**已清偿 2026-12-06（§232，`MUFPF.PairOffDiag.pair_prod`、`pair_prod_erase` 共 2 theorem）；`CommRing` 下成立，`ZMod 4` 亦在其内；证伪条件未触发** |
| M6 | `X − Y = tr(A)·cut − cross`（消去形态；原「`X`、`Y` 各自分拆」目标已撤销） | §224.7 四式第三、四项的整体恒等；装配 `e₃` 只用到其差，故整体形式即够用 | 在框架载体上 `X − Y ≠ trA·cut − cross`（2+2 载体应给 6） | §224.7 保持「手算恒等式」而非「定理的推论」 | §225.9③、§226.10.3、§232.5；**已清偿 2026-12-06（§233，`MUFPF.XMinusY`：`xTerm_eq`、`cross_eq`、`xTerm_sub_yTerm`、`six_e3_aug_xy` ＋ 三条载体读数，共 7 theorem ＋ 四通道数值）；用户 2026-12-06 裁决「M6 可消去，就改变消去等级做必要调整」，标的物由分拆降为整体恒等，档位仍在主干（判据改为整体可计算且装配式闭合），证伪条件未触发（2+2 载体 6 = 2·6 − 6）** |
| M7 | `esymm3FinFour` ↔ `SlotDomain.esymmSum M 3 univ` 的同一性 | 两个同名对象的统一，避免「同名不同物」在跨批引用中埋错 | 在 `n+1 = 4` 上两边数值不等 | 每次跨批引用都要重述尺寸，§228.6⑥ 那类返工必然再犯 | §224.8①、§228.5；**已清偿 2026-12-06（§230，`MUFPF.E3SlotIdentity`，4 theorem ＋ 三通道数值）** |
| M8 | 载体两零条件的独立性（`detA = 0` 与 `e₂(A) = 0`） | 判定 §228 的「载体冻结」是两个条件同时成立的巧合、还是结构 | 找到 `detA = 0 ∧ e₂(A) ≠ 0` 的载体使 4×4 上 `e₃` 仍冻结 | 「`√3` 进不了 det」无法区分是载体特性还是 `e₃` 斜率特性 | §228.6⑤；**已清偿 2026-12-06（§231，`MUFPF.ZeroConditionSplit`，14 theorem ＋ 四通道数值）；证伪条件未触发：载体 P（`det = 0`、`e₂ = 1`）上 `e₃` 随末槽移动，故 `e₃` 冻结归因于 `e₂(A) = 0` 而非 `detA = 0`** |

M1–M3 是同一台引擎的三件，M4–M6 是它的工具与分拆，M7–M8 是跨批引用的卫生。八条之间无循环依赖。
M1 已于 §234（第 286 批）、M2 已于 §235（第 287 批）、M7 已于 §230（第 282 批）、M8 已于 §231（第 283 批）、M4 与 M5 已于 §232（第 284 批）、M6 已于 §233（第 285 批）清偿，剩余一条 M3；推进次序相应改为 M3 → （主干清空后）支撑三条。 M3 的 `n = 2` 档已于 §236（第 288 批）机检，`n = 3` 档与一般 `n` 未机检，故 M3 保持未划；第 289 批已用 `simp (config := { decide := true })` 解开 `castSucc ↔ succAbove` 的两层条件式，`n = 3` 档于 §237 机检闭环；下一批（第 290 批）走 §236.5 的三条归约引理（`e3_sum_split_last`、`aug_submatrix_block`、`triple_cycle`），目标是一般 `n`。第 290 批路线判断（**待机检验证**，已基于现有定理签名读出）：§228 的 `e2sum_aug_closed`（**任意 `n`**：`e₂(aug) = e₂(A) + d·trA − cut`）与 `e2sum_slope`（任意 `n`）已就位，§225 的 `newton3_increment`（`newton3Form` 的增广增量）也是一般 `n`；故一般 `n` 的 `e₃` 增量式可只经 `newton_three_trace_form`（`Fin (n+1)` 与 `Fin n` 各一次）＋ `newton3_increment` 相减得到，**不必**做 `esymmSum` 的 `Finset.powersetCard` 三路拆分；故 `e3_sum_split_last` 可从「必做」降为「可选复核」。第 290 批探针判定（**已机检**，`n290a.lean` 24 行 `#check` 全过）：此前记录的「`Finset.sum_powersetCard` 不存在」**是错的**——它存在，但签名是 `∑ t ∈ powersetCard n s, f #t = (#s).choose n • f n`，只处理「只依赖基数」的被求和项，**对 `esymmSum`（依赖具体 `t` 的子式行列式）无用**。一般 `n` 的 Newton k=3 仍需自造三元素枚举工具：路径是 `powersetCard_succ_insert`（存在）递推两次 → `Finset.sum_union` → `Finset.sum_image`（需 `Set.InjOn`），并配 `mem_powersetCard`、`card_powersetCard` 作去重与计数；已确认 `sum_powerset`、`sum_biUnion`、`sum_sigma'`、`sum_filter`、`sum_attach`、`sum_subtype` 均存在可作备用。故此前对「三条归约引理」的风险估估偏低：真正的阻力是 `esymmSum` 的三元素枚举，而不是 `newton3_increment`（后者已是任意 `n`）。第 290 批系数校验（**已数值确认**，`s290coef.py`，`n = 3,4,5` 各 60 例）：按位置有序且三指标两两不同的求和 `∑_i ∑_{j≠i} ∑_{k≠i,j} det(M|[i,j,k])` 与 `esymmSum M 3 univ` 的比值**恰为 6**（全部 180 例无偏差）。故枚举引理的正确陈述是：`6 * esymmSum M 3 univ = ∑_i ∑_{j ∈ univ.erase i} ∑_{k ∈ (univ.erase i).erase j} (M.submatrix ![i,j,k] ![i,j,k]).det`。**路线修正**：该形式只需 `Finset.erase` 与 `Finset.sum_erase_eq_sub` / `sum_erase`，**不需** `powersetCard_succ_insert` 递推、`Finset.sum_image` 及 `Set.InjOn` 去重——上一段估算的路线比实际需要的复杂。下一批直接从这条陈述起手（左右两边各一次 `Finset.sum_congr` + `Matrix.det_fin_three` 参数化）。
 第 290 批锚点机检（**已机检**，§238，`MUFPF.EsymmThreeEnum`）：`Fin 3` 上 `6 * esymmSum M 3 univ = ∑ i ∑ j ∑ k, if (j ≠ i ∧ k ≠ i ∧ k ≠ j) then (M.submatrix ![i,j,k] ![i,j,k]).det else 0`（任意 `CommRing`），另附 `Fin 2` 退化档（左侧 6 倍为 0）；模块 56 行 / 2 theorem / 0 warning，模块构建 3057 jobs、库根 4138 jobs，审计 `MODULES=624 / ROOT_IMPORTS=420 / CLOSURE=459 / SORRY_LINES=0`。第 290 批路线再修正（**依据源码实读**）：重读 §221 `NewtonTwo.lean` 的 `two_e2sum` 归纳步（`e2sum_insert` + `sqsum_insert` + `sum_pair_diff` + `linear_combination ih`）后判定，一般 `n` 的正确骨架是**支撑集归纳**而非 `Finset.erase` 三重和；其 k=3 三束工具已全部就位（`triple_insert_split`、`twoDet_eq_det`、`pair_offdiag`/`pair_prod`、`sum_xOne_is_xTerm`/`sum_yOne_is_yTerm`、`xTerm_sub_yTerm`），只差 `e3sum_insert` 一条递推及其三元增量对偶。故上一段「直接从不含 `erase` 的有序陈述起手」仍是本轮落盘的形式（`if` 守卫版），但一般 `n` 走归纳、不走 `sum_erase` 改写。技术教训一并留档：子式行列式必须先用 §234 `det_submatrix_three` 换成 `tripleOfAt`，再让 `simp` 正规化；若先 `simp`，`Matrix.etaExpand_eq` 会把 `det` 藏进 `vecCons` 形，`ring` 直接失败。
另有一条由 §231.5 登记的副作用读数（`det(aug)` 的冻结性是否受 `detA` 控制）尚未取得判据，
不作新编号，挂在本行下待后续批次处理。

第 291 批地基机检（**已机检**，§239，`MUFPF.E3TermTriple`）：`e3term`（def，`esymmSum` 的被求和项单独命名）、`e3term_triple :: e3term M {a,b,c} = tripleOfAt M ![a,b,c]`（三下标互异，任意 `CommRing`、任意指标类型）、`esymmSum_three_insert_raw` 与 `esymmSum_three_insert :: esymmSum M 3 (insert x s) = esymmSum M 3 s + ∑ u ∈ s.powersetCard 2, e3term M (insert x u)`（`x ∉ s`）。模块 127 行 / 6184 字节 / 1 def / 3 theorem / 0 sorry / 0 warning；模块构建 3056 jobs、库根 4139 jobs / 0 error / 10 warning；审计 `MODULES=625 / CLOSURE=460 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`，声明量 theorem 7549 / lemma 618 / def 915。路线判断：§238.4 的支撑集归纳已开工，归纳步的「无序侧」闭合；下一步的 2:1 配平引理已把目标形态定死为纯集合口径 `2 • ∑ u ∈ s.powersetCard 2, G u = ∑ p ∈ s.offDiag, G {p.1, p.2}`，取 `G u := e3term M (insert x u)` 时右端即 `triple_insert_split` 要的显式下标形态，故**无需**证 `det(M|![x,j,k])` 在 `j,k` 互换下不变。
本批三条项形/字符教训已写入 §239.4：`Function.LeftInverse.injective`（非 `hgf.injective`）、`simpa only [esymmSum, e3term]` 必须两 def 同时展开、`↥` 的码位是 U+21A5（误写 U+329D 会炸出一串假目标）。

第 292 批配平机检（**已机检**，§240，`MUFPF.PowersetPair`）：`sum_powersetCard_two_nsmul :: 2 • ∑ u ∈ s.powersetCard 2, G u = ∑ p ∈ s.offDiag, G {p.1,p.2}`（`G : Finset n → γ` 任意，`γ` 只需 `AddCommMonoid`，**无 `x ∉ s` 前提**）、`two_nsmul_powersetCard_two_e3term`（取 `G u := e3term M (insert x u)`）、`offDiag_e3term_insert_triple`（`x ∉ s`，逐项换 `tripleOfAt M ![x,p.1,p.2]`）、`two_nsmul_esymmSum_three_insert`（`2 • esymmSum M 3 (insert x s) = 2 • esymmSum M 3 s + ∑ p ∈ s.offDiag, tripleOfAt M ![x,p.1,p.2]`）。模块 131 行 / 7019 字节 / 4 theorem / 0 def / 0 sorry / 0 warning；模块构建 3057 jobs、库根 4140 jobs / 0 error / 10 warning（基线原样）；库根 445 行 / 422 imports；审计 `MODULES=626 / ROOT_IMPORTS=422 / CLOSURE=461 / SORRY_LINES=0`、声明量 7553 theorem / 618 lemma / 915 def。数值 `s292_num.py`：配平 2000/2000、反证（去 2 倍）1488/2000 不成立、增广 `e₃` 增量复算 90/90。
本批一条方法学结论已写入 §240.3：把 `2 •` 显式放在无序侧、右端保留有序对，可整块免去「行列式在 `j ↔ k` 下不变」的证明；`triple_insert_split` 对 `p, q` 不对称，任何「取平均」走法都要额外对称化。

第 293 批分块与子集桥机检（**已机检**，§241，`MUFPF.AugBlock`）：
`aug` 四格求值（`aug_castSucc_castSucc`、`aug_castSucc_last`、`aug_last_castSucc`、`aug_last_last`，四条均 `omit [CommRing R] in`）、
`esymmSum_two_eq`、`two_nsmul_esymmSum_two_offDiag :: 2 • esymmSum M 2 s = ∑ p ∈ s.offDiag, twoDet M p.1 p.2`、
`two_nsmul_esymmSum_three_aug_univ :: 2 • esymmSum (aug) 3 univ = 2 • esymmSum (aug) 3 (univ.erase (last n)) + ∑ p ∈ (univ.erase (last n)).offDiag, tripleOfAt (aug) ![last n, p.1, p.2]`、
`e3term_aug_image :: e3term (aug) (u.image castSucc) = e3term A u`。
模块 147 行 / 8163 字节 / 8 theorem / 0 def / 0 sorry / 0 warning；模块构建 3064 jobs、库根 4141 jobs / 0 error / 10 warning（基线原样）；库根 446 行 / 423 imports；
审计 `MODULES=627 / ROOT_IMPORTS=423 / CLOSURE=462 / SORRY_LINES=0`、声明量 7561 theorem / 618 lemma / 915 def。
数值 `s293_num.py`：子集桥 180/180、`e₃(aug|erase last) = e₃(A)` 48/48、`aug` 上配平 48/48、`2 • e₂ = ∑ twoDet` 48/48。
方法学结论已写入 §241.4：本机无 `Matrix.det_submatrix_equiv`，但 `det_submatrix_equiv_self` + `submatrix_submatrix` 足以跨索引类型搬运 `det`。

第 294 批一般 n 增量机检（**已机检**，§242，`MUFPF.E3AugGeneral`）：
`exists_castSucc_of_ne_last`、`map_univ_castSucc`、`esymmSum_aug_erase_last`（子集桥，`Finset.powersetCard_map` + `Finset.sum_map` + §241 `e3term_aug_image`）、`two_nsmul_eq_two_mul`、`sum_offDiag_erase_last`（`sum_bij` 四义务）、`sum_offDiag_swap`、`triple_aug_last`（套 §235 `triple_insert_split` 后 `simp` + `ring`）、`sum_offDiag_aug_last`（三束分别接 §241 `two_nsmul_esymmSum_two_offDiag`、§235 `sum_xOne_is_xTerm`／`sum_yOne_is_yTerm`，末步靠 §233 `xTerm_sub_yTerm` 的 `linear_combination`）、`two_mul_esymmSum_three_aug`（主定理）、`esymmSum_three_aug_increment_rat`（`ℚ` 上除以 2 的字面形式）。
模块 251 行 / 11782 字节 / 10 theorem / 0 def / 0 sorry / 0 warning；模块构建 3065 jobs、库根 4142 jobs / 0 error / 10 warning（基线原样）；库根 447 行 / 424 imports。
数值 `s294_num.py`（种子 2422026，`n = 1..6` 各 12 例、精确 `Fraction`）：主式 72/72；反证「`cross` 取反号」成立 3 / 不成立 21（3 例为巧合零）、反证「`d·e₂` 漏 `d`」成立 6 / 不成立 18（6 例为 `d = 1` 或 `e₂ = 0` 的退化）。
路线裁决（不代拍）：本批**放弃** §241.6 原定的「三束 + `2 •` offDiag 搬运」，改走 §239 无 `2 •` 的插入递推 + `powersetCard_map` 子集桥 + §233 收口，理由是 §241 的分裂式在有序对上会带来 2:1 双计数，搬运面比插入递推大一档；此改动是执行路线选择（用户已授权依次处理），不是理论裁决。
方法学三条已写入 §242.3：`rw` 用带高阶模式的引理会错误地 lambda 抽象（把矩阵／向量当成被抽象变量，出现 `↑↑p.1`），须先实例化成显式 `have` 再 `rw`；`F := fun i j => …` 的内层形参不得与外层 `b` 同名（否则被捕获成 `xOne A (↑↑b) c`）；`omit … in` 必须写在文档注释之前。
新入账 S4（载体读数复算）：`Matrix.det_diagonal` 存在、`Matrix.diagonal_submatrix` 不存在（`#check` 实测），故一般式在 §236／§237 载体上的 Lean 内复算需自建这一族求值引理，目标第 295 批（§243）。

第 295 批载体读数复算与求值族（**已机检**，§243，`MUFPF.DiagCarrier`）：
`diagonal_submatrix_inj :: (diagonal v).submatrix f f = diagonal (fun i => v (f i))`（`f` 单射；补库内缺失的 `Matrix.diagonal_submatrix`）、`det_diagonal_submatrix_inj :: ((diagonal v).submatrix f f).det = ∏ i, v (f i)`、`esymmSum_diagonal :: esymmSum (diagonal v) k s = ∑ t ∈ s.powersetCard k, t.prod v`（任意 `n`／`k`／`s`）。
载体分量（经求值族取，非黑箱）：`n = 2` 档 `e₂ = 0`／`e₃ = 0`／`tr = 2`／`cut = 6`／`cross = 6`；`n = 3` 档 `e₂ = 2`／`e₃ = 0`／`tr = 3`／`cut = 4`／`cross = 2`（与 §237 `carrier_fin_three_components` 逐项一致）。
载荷复算三条：`carrier_e3_minus_six_via_general`（`−6`）、`carrier_e3_minus_eight_via_general`（`−8`）、`carrier_e3_fin_three_minus_eight_via_general`（经 §230 M7 桥给出 §237 的字面形，`−8`）。
模块 184 行 / 8137 字节 / 12 theorem / 0 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3069 jobs、库根 4143 jobs / 0 error / 10 warning（本批模块零 warning，10 条为 `HallEmergence`／`ICVerification`／`RAP4_silence_strictification`／`RAP5a_explicit_adjunction`／`SignatureFiber`／`SpectralBundle` 旧模块基线）；库根 448 行 / 425 imports。
审计 `MODULES=629 / CLOSURE=464 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7583 theorem / 618 lemma / 915 def。
结算动作：S4 清偿；M3 按 N2 判据划掉，并同读限定语（一般环只到两倍形式、字面式限 2 可逆环、char 2 退化并入 F2、`ZMod 6` 未测）。本批**不代拍**新裁决；§243.5 的初稿误读（把灵敏度判据当零性判据）已同批订正，两档读数只作取值；§231.5 的 `det(aug)` 冻结性、S1、S2 改写、S3 升定理均未动。
方法学三条写入 §243.9：`omit … in` 必须在文档注释之前（写在文档注释与 `theorem` 之间报 `unexpected token 'omit'`；若被引用的实例真出现在定理体，则报 `cannot omit referenced section variable`）；`rw` 带一阶以上模式的引理须先 `have` 成显式类型再重写（否则静默不闭合）；载体求和的 `Finset.univ` 类型须写全（`Fin 2` 与 `Fin (2 + 1)` 不 defeq）。

第 296 批 `k = 4` 增广增量（**部分机检**，§244，`MUFPF.E4AugIncrement`）：
结构式 `e₄(aug) = e₄(A) + d·e₃(A) − W + V − U`（`W = Σ_{|T|=3} c_Tᵀ A_TT² b_T`、`V = Σ tr(A_TT)·c_Tᵀ A_TT b_T`、`U = Σ e₂(A_TT)·c_Tᵀ b_T`），由 3×3 块的 Cayley–Hamilton `adj(P) = P² − tr(P)·P + e₂(P)·I` 给出，是 §242 `k = 3` 式（2×2 的 `adj = tr·I − A`）的直接升阶。
`n = 3` 档退化干净：只有一个 4-子集，`e₄(aug) = det(aug) = d·e₃(A) − W + V − U`，`d`-系数恰为 `e₃(A) = det A`。
机检 14 theorem：`det_aug_fin_three_closed`（主式，任意 `CommRing`，`det_fin_four` 24 项 + `simp (config := { decide := true }) [aug]` + `Fin.sum_univ_three` + `ring`）、`e2poly_eq_esymmSum_two`、`e2poly_eq_e2Fin3`、`e4_aug_fin_three_rat`、`e3_fin_three_eq_det`、`e4_aug_fin_three_slope_rat`、`e4_aug_fin_three_increment_rat`、`phi4_aug_fin_three`、`slope_ladder_k3_k4_fin_three`、`carrier_det_fin_three`（`−6`）、`carrier_e4_fin_three`（`−6`）、`carrier_components_fin_three`（`0/3/2/4/2/4`）、`carrier_phi4_fin_three`（`−144`）、`not_e4_slope_eq_e2`。
模块 234 行 / 10318 字节 / 14 theorem / 7 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3063 jobs、库根 4144 jobs / 0 error；库根 449 行 / 426 imports。
审计 `MODULES=630 / ROOT_IMPORTS=426 / CLOSURE=465 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7597 theorem / 618 lemma / 922 def（对第 295 批 Δ = +1 模块、+1 闭包、+14 theorem、+7 def）。
数值 `s296_num.py`（种子 2962026，`n = 3..6` 各 60 例、精确 `Fraction`）：主式 240/240、斜率 240/240；反证 `U`→全局 `e₂` 240/240 不等、`V`→`tr A·W` 240/240 不等、漏 `d·e₃(A)` 223/240 不等（17 例巧合相等，故样本量不能小）。
`n = 4` 的结构判据（未机检）：五个 4×4 主子式中含末位的四个都是 `n = 3` 实例，`d`-系数 `det(A_TT)` 之和 `= e₃(A)`；不含末位的那个给 `e₄(A)`、与 `d` 无关。
结算：S1 → 部分清偿（`n = 3` 档机检）＋ 新开口 S1n（一般 `n` 的三束与指标搬运）；本批**不代拍**任何理论裁决。

第 297 批一般 n 增量机检（**已机检**，§245，`MUFPF.E4AugSlopeGeneral`）：
换载体路线——不在 `Fin (n+1)` 的 `if` 编码上做，改在 `Option ι` 上定义 `bordered`（`none` 为新末位），并**只证斜率不证闭式**，从而整块绕开 `W`／`V`／`U` 三束与 `Fin n \ {i} ≃ Fin 3` 搬运；依据是「三角块 `[[A,b],[0,1]]` 的 `det = det A`」这一尺寸无关引理。
定理 19 条：单矩阵层 `det_bordered_triangular`、`det_bordered_slope`（`det(bordered (d+t)) = det(bordered d) + t·A.det`）；子集层 `submatrix_slope_off`（`none ∉ s` 两子矩阵相等）、`submatrix_slope_on`（`none ∈ s` 斜率 `= t·D s`）、`submatrix_apart`（`D s = det A_TT`，唯一的指标搬运，`insertNoneEquiv`）；主定理 `esymmSum_bordered_increment :: e₄(bordered (d+t)) = e₄(bordered d) + t·e₃(A)`；桥 `optionFinEquiv`、`bordered_eq_aug_submatrix`、`esymmSum_submatrix_equiv`、`esymmSum_aug_increment :: e₄(aug, d+t) = e₄(aug, d) + t·e₃(A)`（任意 `n`）。
模块 462 行 / 20935 字节 / 19 theorem / 7 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3055 jobs、库根 4145 jobs / 0 error / 10 warning（旧模块基线）；库根 450 行 / 427 imports。
审计 `MODULES=631 / ROOT_IMPORTS=427 / CLOSURE=466 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7609 theorem / 622 lemma / 927 def（Δ = +1 模块、+1 闭包、+12 theorem、+4 lemma、+5 def）。
数值 `s297_num.py`（种子 2972026，`n = 2..6` 各 60 例、精确 `Fraction`，`bordered` 口径）主式 300/300；反证 `t·det(A)` 在 `n = 3` 上 0/60 不等（该档 `e₃ = det`，设计上分不开）、`n ≥ 4` 55/60 不等，反证 `t·e₂(A)` 多数不等；结构核验 `none ∉ s` 子矩阵逐项相等 1260/1260（`n = 4..6`）。`s297b_num.py` 直接用 `aug` 的 `if` 编码（不经 `bordered`）300/300，兼作桥的正确性检验；`n = 3` 载体给 `e₄ = −6`，与 §244 的 `carrier_e4_fin_three` 对齐。
结算：S1n 清偿、S1 连带清偿；闭式作为更强目标新入账 **S1c**（N1 为否、N2 为半，入支撑档，不阻塞主干）。本批**不代拍**任何理论裁决。

第 298 批一般 n 的 k = 4 闭式（**部分机检**，§246，`MUFPF.E4AugClosedGeneral`）：
单块闭式三条 `det_bordered_one`（`det [[P,u],[v,1]] = det(P − u vᵀ)`，经 `fromBlocks_multiply` 拆成三角 × 分块，`det_fromBlocks_zero₂₁`／`zero₁₂` 读值）、`det_bordered_zero`（`d = 0` 档，由 §245 `det_bordered_slope` 取 `d = 0`、`t = 1`）、`det_bordered_closed`（任意 `d`）。
子集层 `submatrix_bordered_equiv`（任意 `c`／`d`，§245 `submatrix_apart` 是其特例）、`res`（`det(A_TT − b_T c_Tᵀ) − det A_TT`）、`det_bordered_on_insert`（`d·det A_TT + res`）、`embEquiv`、`det_bordered_off`（`none ∉ s` 支子矩阵逐项等于 `A` 在 `T` 上的子矩阵）。
求和与主定理 `sum_none_free`、`sum_none_mem`、`esymmSum_bordered_zero`、`esymmSum_bordered_closed`、`esymmSum_aug_closed`（任意 `n`）：`e₄(bordered A b c d) = e₄(A) + d·e₃(A) + Σ_{|T|=3} [det(A_TT − b_T c_Tᵀ) − det A_TT]`。
模块 353 行 / 14973 字节 / 17 theorem / 3 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3056 jobs、库根 4146 jobs / 0 error / 10 warning（旧模块基线，本批零 warning）；库根 451 行 / 428 imports。
审计 `MODULES=632 / ROOT_IMPORTS=428 / CLOSURE=467 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7626 theorem / 622 lemma / 928 def（Δ = +1 模块、+1 闭包、+17 theorem、+0 lemma、+1 def——`def` 只 +1 是脚本按行首计数的口径：两个 `noncomputable def` 不计入）。
数值 `s298_num.py`（种子 `2980026×10+n`，`n = 2..6` 各 60 例、精确 `Fraction`）：主式 300/300；三束残差与 rank-one 残差逐例相等 300/300（S1d 的数值证据）；反证「漏 `−det P_T`」236/300 不等。载体 `A = diag(0,2,1)`、`b = (3,1,0)`、`c = (1,1,1)` 上 `d = 0,1,2` 同给 `e₄ = −6`。
结算：S1c → 部分清偿（rank-one 闭式机检）、新入账 S1d（三束等价）；支撑 6 → 7、Lean 可承接 29 → 30。本批**不代拍**任何理论裁决。
第 299 批一般 n 的三束等价（**已机检**，§247，`MUFPF.E4AugThreeBundle`）：

逐块恒等 `det(P − u vᵀ) − det P = − vᵀP²u + tr(P)·vᵀPu − e₂(P)·vᵀu`（`P` 为 `3×3`、`u = b_T` 列、`v = c_T` 行，`e₂` 取 `esymmSum P 2 univ` 口径），由 `det(P − u vᵀ) = det P − vᵀ adj(P) u` 与 `3×3` 的 Cayley–Hamilton 合成；本批不用 adjugate 机器（探针实测库内无 `det_sub_rankOne`／`det_eq_of_adjugate`／`det_add_rankOne`），改走「`Fin 3` 基例 `ring` ＋ 桥 ＋ 换标号搬运」三段。
模块内容：三束标量 `dotG`（`cᵀb`）／`quadG`（`cᵀAb`）／`cubeG`（`cᵀA²b`）；换标号五条（`trace_submatrix_equiv_self`、`vecMulVec_submatrix`、`dotG`／`quadG`／`cubeG` 等变，均取 `e : n ≃ m`、`A : Matrix m m R` 口径，`esymmSum` 侧复用 §245 `esymmSum_submatrix_equiv`）；桥 `esymmSum_two_univ_fin_three`（`esymmSum A 2 univ = e2poly A`，任意 `CommRing`，经 §241 `esymmSum_two_eq` ＋ `decide` 显式化 `powersetCard 2` ＋ 三次 `e2term_pair` ＋ `ring`）；`Fin 3` 单块 `res_eq_three_bundle_fin_three`；一般单块 `res_eq_three_bundle`（`T.card = 3`，`Fintype.equivFinOfCardEq` ＋ `Matrix.det_submatrix_equiv_self`）；块级 `WF`（`cubeG`）／`VF`（`tr × quadG`）／`UF`（`esymmSum 2 × dotG`）与 `sum_res_eq_three_bundle`（`Σ res = −ΣW + ΣV − ΣU`）；合流 `esymmSum_aug_closed_three_bundle`（`e₄(aug) = e₄(A) + d·e₃(A) − ΣW + ΣV − ΣU`，任意 `n`）；载体复算 `carrier_W_general`（`4`）／`carrier_V_general`（`6`）／`carrier_U_general`（`8`）／`carrier_bundle_recombination`（`−6`）。
模块 234 行 / 10580 字符 / 11558 字节 / 14 theorem / 6 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3069 jobs、库根 4147 jobs / 0 error / 10 warning（与第 298 批逐字同一基线，本批零 warning）；库根 452 行 / 429 imports。全库日志 `PANIC` 540 条与第 298 批同数，属 `SpLayerSeparability` 既有 `info` 噪声。
审计 `MODULES=633 / ROOT_IMPORTS=429 / CLOSURE=468 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7640 theorem / 622 lemma / 934 def（Δ = +1 模块、+1 闭包、+14 theorem、+6 def，与模块内计数逐一对上）。
数值 `s299_num.py`（种子 `2992026`，`n = 2..7` 各 60 例、精确 `Fraction`）：逐块 4200/4200、整矩阵 360/360、全矩阵闭式 360/360、反证「`+W` 代 `−W`」298/360 不等。**脚本首轮口径错**：`e₄(aug)` 是 `(n+1)×(n+1)` 的全部 `4×4` 主子式之和、不是 `det(aug)`，首轮用 `det` 只 `n = 2` 过关、误得 60/360；订正后全过。
口径订正：§244.6 与 S1 行早先记的 `V = 2`／`U = 4` 是 `quadF`／`dotF` 的因子值，乘积为 `tr·quadF = 6`／`e₂·dotF = 8`；`−4 + 6 − 8 = −6` 的算术一直正确，机器定理 `carrier_components_fin_three` 未动。
结算：S1d 清偿；S1c 由部分清偿转清偿；支撑 7 条清偿 5、余 2（S2 待裁决改写、S3）；Lean 可承接 30 不变。本批**不代拍**任何理论裁决。


第 316 批 号差分配律：`q − p = b` 不是新公设，它就是「幂基 = 2」（**等价判据机检，结清 §263.8 第 1 条**，§264，`MUFPF.SignatureAllocation`，180 行／14 theorem／0 def／0 sorry／0 warning）：

§263.8 第 1 条留的是「`q − p = b` 无来源，属本批新暴露的第三段」。本批证明它不是新前提，而是「幂基 `b = 2`」在号差层的等价改写，整条链**不含任何新人量**。

四步：① `kMax := 2 ^ spaceLayerDim`（`SpacetimeDimensionTwoPostulates` L68 定义面）与 `k_max = 2^(f−1)`（第 32／262 批指数面）相等，由 2 的幂单射得 `spaceLayerDim = f − 1`（`spaceDim_eq_fixedpoint_sub_one`）——这把第 314 批的 `f = 4 ⟹ 3` 从特例升为**对任意 `f` 的一般式**，也把 `ActiveFromCategoryOrder.lean` L143–148 那条只存在于注释里的关系升成定理。② `k_max = f·b = b³`、`b ≥ 2` ⟹ `f = b²`（`fixedpoint_eq_powers_sq`）。③ 由 `p = 1`、`q = f − 1` 纯算术得 `q − p = f − 2`（`sig_gap_eq_fixedpoint_sub_two`）。④ 代入得 `q − p = b² − 2`，而 `b² − 2 = b ⟺ b = 2`（`b ≥ 2`，`powers_sq_sub_two_eq_self_iff`）。主结论 `sig_gap_eq_powers_iff_powers_two : q − p = b ↔ b = 2`。

附带两条：`sig_pair_from_space_dim` 给出 §263 `sig_pair` 的**替代前提**——用 `p = 1`、`q = f − 1` 直接解出 `(1, 3)`，前提里**没有 `b`**，幂基在号差分配中被消去；`gap_ne_powers_for_b_three` 给 `b = 3` 的最小反例（`8 − 1 ≠ 3`，即 `f = 9`、号差差 `7 ≠ 3`），确认该式不是对任意幂基成立的恒等式。

数值证伪（先证伪再证明）：`b = 2..20` 全扫，只有 `b = 2` 命中 `gap = b`，`b ≥ 3` 全部 `gap = b² − 2 > b`；`b² − b − 2 = 0` 的整数解 `{−1, 2}`、`b ≥ 2` 上唯一 `2`；`f·b = b³ ⟹ f = b²` 随机复核 2000/2000。

构建：模块档 `lake build MUFPFormalization.SignatureAllocation` 3094 jobs／0 error／0 warning；库根档 4191 jobs／0 error／10 warning（10 条全落既有基线，与第 315 批补强逐条同址）。

结算：§263.8 第 1 条**结清**；缺口三段并联收为两段——`f = 4`（生成方程，公设级，未动）与 `b = 2`（幂基，§259 开放项，未动），第三段被吸收；B1、B2 **条目数仍 2、均不结清**，但内容改写（此前登记的三段里有两条不再承重）；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；**不代拍**任何理论裁决（尤其不判 `b = 2` 是否已足够、不判 `timeLayerDim = 1` 是否该升为定理）。

第 315 批补强 号差签名的置换不变量：`(1,3)` 与 `(3,1)` 不是换个名字（**已机检，结清 §263.8 第 2 条**，§263.9，`MUFPF.LorentzSignatureTheorem` §7，355 行／48 theorem／4 def／0 sorry／0 warning）：

§263.8 第 2 条留的是「`(1,3)` 与 `(3,1)` 的非同构未机检，本批只用迹区分」。本批把这条补成定理，用的是一个初等事实：**置换不改迹**。

四件机检：① `(3,1)` 对角 `lorD31 i = if i = 3 then −1 else 1`；计数 `lorD31_pos_card = 3`／`lorD31_neg_card = 1`，与 `(1,3)` 的 `1`／`3` 恰好互倒（`lorD31_eq_one_iff`／`lorD31_eq_neg_one_iff` 给出逐点判据）。② 两迹 `sum_lorD = −2`、`sum_lorD31 = +2`。③ `trace_is_perm_invariant (σ) (d) : ∑ i, d (σ i) = ∑ i, d i`，直接 `Equiv.sum_comp`——这一条不是技术引理，它就是「号差签名 `(p, q)` 是置换不变量」的全部内容。④ `no_perm_13_to_31 : ¬ ∃ σ : Equiv.Perm (Fin 4), ∀ i, lorD31 i = lorD (σ i)`：假设存在则两边求和相等，与 `2 ≠ −2` 矛盾（矛盾收尾用 `linarith`）。打包 `sig13_vs_31_distinct` 与 `signature_label_verdict`，后者把 `det_minus_one_not_unique`（det 层分不开）与 `no_perm_13_to_31`（置换层分得开）并置在同一判词里。

**口径**：`(1,3)` 与 `(3,1)` 在维数层相同（都 4，`2^4 = 16`／偶部 8）、行列式层**相同**（都 `det = −1`）、置换层**不同**（迹 `−2` 对 `+2`，且迹在置换下不变）。三层里只有置换层分得开二者，故 §263.7 的判词「唯一锁定靠迹」不是靠「反正 det 分不开」的消极论证撑着，而是被独立确认了一次。

**与 §263.8 第 3 条的接口**：`Cℓ(1,3)` 与 `Cℓ(3,1)` 在 `D = 4` 下确实同构于 `M₄(ℝ)`（非分次）。本节结论与之不冲突——本节的「不同」是**二次型层**（对角迹／号差签名）的不同，不是 **Clifford 代数层**的不同。二次型不同而 Clifford 代数同构，正是「同构不能用来反驳号差结论」的具体形态。

构建：`lake build MUFPFormalization.LorentzSignatureTheorem` 3093 jobs／0 error／0 warning（job 数不变，因新增 §7 不改变下游依赖）。模块 265 → 355 行、34 → 48 theorem、3 → 4 def。

结算：§263.8 第 2 条**结清**；§263.8 第 1 条（`q − p = b` 的来源）**不因本节结清**——「迹分得开」不等于「迹有内生来源」；B1、B2 **均不结清**；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；**不代拍**任何理论裁决。

第 315 批 号差型落地：`det = −1` 锁不住 `(1,3)`，「时间维 = 1」在号差层是命名（**定理产出 + 判别力边界，非清偿**，§263，`MUFPF.LorentzSignatureTheorem`，265 行／34 theorem／3 def／0 sorry／0 warning）：

接 §262.8 登记的边界「`stdQ` 是标准正定型，非号差型」。本批把 `Q` 换成 `Cℓ(1,3)` 号差型 `x₀² − (x₁² + x₂² + x₃²)`（`lorQ`），三项验证全过：点值展开 `lorQ_apply`；基值 `lorQ e₀ = 1`、`lorQ eᵢ = −1`（`i = 1,2,3`）；四向全非迷向 `lorQ_all_nondegenerate`；Gram `diag(1,−1,−1,−1)` 行列式 `= −1 ≠ 0`（`lorGram_det`／`lorGram_det_ne_zero`）；签名计数正 `1` 负 `3` 合 `4`（`lorD_pos_card`／`lorD_neg_card`／`lorD_card_sum`）。Clifford 维数仍为 16／8（`lor_clifford_dim`／`lor_even_dim`），且与正定型逐项相等（`dim_independent_of_signature`）——**维数只依赖 `D` 与非退化，号差只改符号**。

**本批的实质发现（不是技术债，是判别力上限）**：`det = −1` **不能**唯一锁定 `(1,3)`。4 维下 `det(diag) = (−1)^q`，`det = −1 ⟺ q 为奇数 ⟺ q ∈ {1,3}`（`det_minus_one_iff`，`interval_cases` 机检），故 `(1,3)` 与 `(3,1)` 给出**同一个** `det = −1`（`det_minus_one_not_unique` 直接给出 `(3,1)` 这个反例）。数值侧穷举 5 种号差确认：`det = −1` 的解恰为 `(1,3)` 与 `(3,1)` 两个；`(0,4)`／`(2,2)`／`(4,0)` 全是 `+1`。所以「号差非退化」这条判据**挑不出时间轴**。

唯一能锁定的是**迹**：`trace_pin (p q) (p + q = 4) (q = p + 2) : p = 1 ∧ q = 3`；数值侧同时确认 `trace = −2` 的号差**唯一**（`(0,4)` 给 `−4`、`(3,1)` 给 `+2`）。但迹在写下号差时就已写进去，不是导出的。

框架内唯一可能内生的路是把号差与幂基挂钩：`signature_unique (p q f b) (p + q = f) (q = p + b) (f = 4) (b = 2) : p = 1 ∧ q = 3`，闭式 `sig_pair : (f − 1 − b = 1) ∧ (f − 1 = 3)`——空间维 `= f − 1 = 3`（正是 `k_max = 2^(f−1)`／`σ⁻¹ = 2^(f−1) − 1` 的指数），时间维 `= q − b = 1`。**但承重板是「`q − p = b`」**，本批只写成前提 `h2`，不声称它是定理。

缺口的三级位移因此完整：§262 把「`D = 4`」换成「生成方程 `f² = 2^f`」；本批证明**即便有 `f = 4`、即便 `Q` 换成号差型，「哪一维取正」仍不在 `f` 里**。缺口现在是三段并联——`f = 4`（生成方程，公设级）、`f − 1 = 3`（由 `f` 派生，机检）、`q − p = b`（号差分配律，**无来源，本批新暴露**）。前两段已闭，第三段未闭。

技术点四条：① `decide` 在 `Finset.filter` 上卡住（`Real.decidableEq` 走 `Classical.propDecidable`），须先证 `lorD i = 1 ↔ i = 0` 再落 `{0}`；② `def lorGram := Matrix.diagonal lorD` 之后 `rw [Matrix.det_diagonal]` 找不到模式，须先 `unfold lorGram`；③ `set_option linter.style.haveILetI false in` 必须在 doc comment **之前**，写在其后会报 `expected 'lemma'`；④ `rw` 的 `try rfl` 顺手关掉 `1 + 3 = 4`，后接 `norm_num` 报 `No goals`。

构建：`lake build MUFPFormalization.LorentzSignatureTheorem` 3093 jobs／0 error／0 warning；库根 4190 jobs／0 error／10 warning（10 条全落既有基线）；库根 467 → 468 行、444 → 445 imports。

结算：B1、B2 **均不结清**；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；**不代拍**「`q − p = b` 是否升为公设」。诚实边界六条在 §263.0 与模块头：号差 `(1,3)` 是写进定义的、`det` 判别力被明确限死、`trace_pin`／`signature_unique` 都以「迹／号差差」为前提、`q − p = b` 的来源不在本模块、「`p` 那一维是时间」是语义命名。

第 314 批 `D = 4` 的缺口上移：从「整数取值」到「一元生成方程」（**口径位移，非清偿**，§262，`MUFPF.DimensionChainClosure`，111 行／8 theorem／0 sorry／0 warning）：

本批接 §261.7 第 3 条。勘查五个时空维资产文件、三份审计模块与 `f = 4` 上游三模块（第 31／32／35 批）后得到一个穷尽清单：库内给「4」的六条路径中，前五条（`spacetimeDim = 3 + 1`、`catOrderOf = nActive + 1`、`total_eq_four`、`three_is_pinned`、`spaceLayerDim_unique`）的「4」都在 `def` 里，`total_constraint_is_definitional` 已机检「总量约束是定义的」；只有第六条 `sq_selfref_iff_four` 是真正的一条方程，它不预设 `f`。

勘查同时确认一条循环：第 31 批「Mersenne 面与平方差面相减得 `f² = 2^f`」的两面都已把 `f` 写进表达式，`ConstantDualForms` 的 `(sigmaInvSq f = sigmaInvMer f) ↔ f² = 2^f` 只是 `f² − 1 = 2^f − 1` 的定义改写，不构成独立推导；`f = 4 ↔ σ⁻¹ = 15` 互为函数。诊断：`f` 的最小描述就是那个方程，库内不存在比它更上游且不写 `f` 的陈述。

本批产出 `DimensionChainClosure.lean`（8 theorem）：`selfref_forces_four`（`f² = 2^f ∧ 3 ≤ f ⟹ f = 4`）→ `selfref_forces_kmax`（`2^(f−1) = 8`）／`selfref_forces_sigma`（`(f−1)(f+1) = 15`）／`selfref_forces_active`（`f − 1 = 3`）／`selfref_two_faces`（`f² − 1 = 2^f − 1`）；再到跨批合成 `end_to_end_clifford`（`finrank Clifford = 16`）与 `end_to_end_even`（`finrank (evenOdd Q 0) = 8`）；末为打包 `dimension_chain_verdict`。第 6、7 条把第 31／32 批的算术与第 313 批的 Clifford 维数第一次接上——`2^(f−1) = 8` 与 `k_max` 的等同由「解释」变成同一棵树上的两个结点。

缺口位移：位移前 `D` 是自由整数，「为什么取 4」的回答空间是整个 ℕ；位移后 `D` 是生成方程在 `f ≥ 3` 上的唯一解，「为什么生成方程是 `f² = 2^f`」的回答空间是一个方程的形式。后者是自指语义（`f = 2^(f/2)`，`DimensionSelfReference.fixedpoint_implies_selfref`）的代数核，而 MUFPF 的公设层本以不动点为起点。**缺口没有消失，但落回了框架自认为属公设的那一层。**

结算：B1、B2 **均不结清**（负债条目数仍 2）；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；**不代拍**「内生 vs 公设化」、不改 `SpacetimeDimensionTwoPostulates` 模块头。诚实边界七条在 §262.5，最要紧的是第 1 条（生成方程是前提不是结论）与第 7 条（「缺口落公设层」是口径判断，不是定理）。

同批补强（§262.8）：§262.7 第 1、2 条一并做完——`CliffordDimTheorem.lean` 增 `finiteDimensional_clifford` 与 `two_mul_finrank_even'`，消掉调用方的 `[FiniteDimensional]` 前提（须 basis 与 `[Invertible 2]`，二者不可省）；`DimensionChainClosure.lean` 增 `stdQ : QuadraticForm ℝ (Fin 4 → ℝ) := ∑ i, x i²` 与自足版 `end_to_end_even_selfcontained`（8）／`end_to_end_clifford_selfcontained`（16）／`selfcontained_verdict`，`Q`、`v`、非迷向性、`Invertible 2` 全在定理内给出。实质障碍：`∑ i, Q_i` 是函数级求和，`sum_eq_single` 的 `f b = 0` 子目标在函数层不成立，必须先证点值展开再在标量层求和。边界：`stdQ` 是标准正定型，非 `Cℓ(1,3)` 号差型；维数只依赖 `D` 与非退化，故 16／8 与号差无关，但本模块未从 Lorentz 号差构造。模块体量：`DimensionChainClosure` 111 → 159 行／14 theorem／1 def；`CliffordDimTheorem` 205 → 227 行／11 → 13 theorem；两模块均 0 error／0 warning。构建：`lake build MUFPFormalization.DimensionChainClosure` 3092 jobs／0 error／0 warning；库根 4189 jobs／0 error／10 warning（全落既有文件，本模块 0 条；PANIC 540 属既有噪声）；库根 imports 443 → 444。审计刷新 `MODULES=648 / CLOSURE=484 / ORPHANS=164 / MISSING_OLEAN=1 / SORRY_LINES=0`，声明量 `7885 theorem / 622 lemma / 939 def`（Δ +8 theorem、+1 模块、+1 闭包）。

第 313 批 `k_max = 2^(D−1)` 的定理级来源：Clifford 维数绕开 PBW，偶部取半走 `ι v` 乘法（**定理产出，非清偿**，§261，`MUFPF.CliffordDimTheorem`，205 行／11 theorem／3 def／0 sorry／0 warning）：

上一批末尾把下一步定为「自建 PBW／Clifford 维数定理」，本批开头即订正：那个判断建立在「`Mathlib/LinearAlgebra/CliffordAlgebra/` 下三种模式 0 命中」之上，属检索口径不足。Mathlib 不需要这条定理也能给维数——`CliffordAlgebra.equivExterior`（`Contraction.lean` L353）把 `CliffordAlgebra Q` 模同构到 `ExteriorAlgebra R M`，而 `Module.Basis.ExteriorAlgebra`（`ExteriorAlgebra/Basis.lean` L30）给出指标集为 `Finset Idx` 的基，`card (Finset Idx) = 2 ^ card Idx`。PBW 完全不必碰。

五条主链：`finrank_exterior`（`2 ^ D`）→ `finrank_clifford`（同一值，经 `equivExterior` 搬运）→ `finrank_even_eq_finrank_odd`（取非迷向 `v`，`ι v` 乘法双向互逆）→ `two_mul_finrank_even`（`Submodule.finrank_add_eq_of_isCompl` ＋ `evenOdd_isCompl` ＋ `omega`）→ `finrank_even`（`2 ^ (D − 1)`，`pow_succ'` ＋ `Nat.mul_left_cancel`）。

取半**不能**走 `equivExterior`：它是改二次型的模同构，不保 `ZMod 2` 分级，外部代数的偶部搬不回来。故另走 `ι v` 乘法：偶→奇 `x ↦ ι v * x`，奇→偶 `y ↦ (Q v)⁻¹ • (ι v * y)`，落部资格由 `evenOdd_mul_le` 给，`1 + 1 = 0` 由 `decide` 关，互逆由 `ι_sq_scalar` 给。「非迷向」是实质前提：退化二次型上 `(Q v)⁻¹` 不存在。

`D = 4` 落地：`clifford_states_four` 给 `16 = 2⁴`（即 `clStateCount`），`even_states_four` 给 `8 = 2³`（即 `kMax`）。另有 `clifford_states_four_real`／`even_states_four_real` 把 `R` 收窄到 `ℝ`、`M` 收窄到 `Fin 4 → ℝ`（即 `Cℓ(1,3)` 所在域），同样给 `16` 与 `8`——泛型版的 `R` 自由，不收窄则「`16`／`8` 就是框架的 `k_max`」只在符号层成立。框架里两个原本只有 `def` 的量，现在都挂在「时空维 = 4 ＋ 存在非迷向向量」上。

推进与未推进：`k_max = 2^D` 从「无来源的独立公设」降为「`D` 的函子像」，第 312 批清点出的三个侧面（`2^N = 2(N+1)`、`n² − 1 = 2^m`、韦达判别式）共享的承重前提被抽掉「`k_max` 是 2 的幂」这一半，只剩「`D = 4`」这一半。**但 `D = 4` 本身原封不动**——`Idx` 是自由指标集，`Fintype.card Idx = 4` 是给定的。缺口从两条并成一条，没有消失。任何人把本批读成「`k_max` 已内生」都是误读。

附带算术接口：`σ⁻¹ = 15 = 2⁴ − 1 = 16 − 1`，现由 `clifford_states_four`（给 16）与 `AlphaChain.lean` L780–830（给「减 1 = 去掉伪标量冻结层」）两条独立机检合成。

结算：B1、B2 均不结清；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；本批不代拍裁决。诚实边界五条在 §261.5，最要紧的是第 5 条——「偶部维数 = `k_max`」这一等同是框架的解释，不是本模块的定理。

构建：`lake build MUFPFormalization.CliffordDimTheorem` 1859 jobs／0 error／0 warning；库根 4188 jobs／0 error（warning 全落既有文件，本模块 0 条；PANIC 540 属既有噪声）；库根 imports 442 → 443。olean 侧回读（三条 `example` 引 `even_states_four_real`／`clifford_states_four_real`／`finrank_even`）零输出。

第 312 批 三条「D = 4」锁定路径的独立性审计（**审计产出，非清偿**，§260，`MUFPF.LockIndependenceAudit`，156 行／13 theorem／0 sorry／0 warning）：

上一批把链推到边界 `catOrder = 4`，并把「为何时空 4 维」记为单点。本批核清点库里已有的锁定机制，发现三条路径都在给 3：A `2^N = 2(N+1) → N = 3`（`SpacetimeDimensionTwoPostulates.layer_count_unique`）、B `n² − 1 = 2^m → (3,3)`（`KMaxTwoPower.kmax_two_power_unique`）、C `4^N − 2^(N+3) + 4` 为完全平方 → `N = 3`（`ActiveSilentVieta.vieta_discriminant_family_nonsquare` 只管 `N ≥ 4`，本批补 `N = 1,2,3` 成完整锁）。三条齐全，很容易被读成「多重独立收敛」。

机检把该读法判否。去掉「`k_max` 是 2 的幂」后，A 的第二条件与 B 的第三条件（`2(N+1) = n² − 1`）**立即分岔**：该方程有无穷族解 `(N, n) = (2k(k+1) − 1, 2k+1)`（`ab_family`，`ring`），`N < 400` 内 13 组：`(3,3)`、`(11,5)`、`(23,7)`、`(39,9)`、`(59,11)`、`(83,13)`、`(111,15)`、`(143,17)`、`(179,19)`、`(219,21)`、`(263,23)`、`(311,25)`。否定性定理 `not_third_only : ∃ N n, 2 ≤ n ∧ N ≠ 3 ∧ 2(N+1) = n² − 1`（见证 `⟨11, 5⟩`）；`eleven_not_power : 2^11 ≠ 2·12` 指出幂前提正是排除 `N = 11` 的那一条。`one_premise_load_bearing` 把两面并置：无幂前提锁失效、有幂前提唯一。

故三条锁**不独立**，共享唯一承重前提「`k_max` 是 2 的幂」。而 `k_max = 2^(空间层数)` 在 `SpacetimeDimensionTwoPostulates` L68 是 `def` 不是定理；其语义依据是「Clifford 全态数 `2^D`、偶子代数取半」的计数指认，该文件头明写「不构造 Clifford 代数」。本批检索 Mathlib `LinearAlgebra/CliffordAlgebra/` 全部 14 个文件（`finrank … 2 ^`／`rank_eq`／`card_basis` 三模式），**0 命中**——Mathlib 没有 Clifford 代数维数定理。C 同样不独立：`4^N`、`2^(N+3)` 已含底 2，承重前提同为 `k_max = 2^N`。

口径改写：「为何 `N_gen = 3`」「为何 `+1`」「为何 `2×` 加倍」三项不是三个缺口，而是同一前提 `k_max = 2^D` 的三个侧面；待补只剩一条——该前提的定理级来源。「`+1`」这一项本身无问题（`time_dim_forced`：空间 3 + q = 4 ⟹ q = 1），有问题的是总量 4。**负债条目数仍为 2**。

结算：B1、B2 均不结清；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；本批不代拍裁决。诚实边界六条在 §260.7，最要紧的是第 3 条——反例证明幂前提**必在**，不等于必真，亦不等于有来源。

构建：`lake build MUFPFormalization.LockIndependenceAudit` 3131 jobs／0 error／0 warning；库根 4161 jobs／0 error（warning 为 `HallEmergence` 既有 linter 项，属基线）；库根 imports 441 → 442。数值 `s260_lock.py`：A 解集 `[3]`、B 解集 `[(3,3)]`、C 解集 `[3]`、AB 无幂前提 13 组。

第 311 批 幂基 `b = 2` 的来源审计：S202 的登记平凡，定理级的另一条是 Clifford 子集计数（**扫理论产出，非清偿**，§259，`MUFPF.PowerBaseChain`，115 行／12 theorem／0 sorry／0 warning）：

上一批把 `b = 2` 记为「有观察级登记（S202 η/ε），无定理」。本批核对该登记后修正，方向不利于乐观读法：**任何**伴随都有 unit 与 counit 两个自然变换，这是 `Adjunction` 的定义后果，与框架载体无关，「因为伴随有 η/ε 所以幂基是 2」对任何范畴论框架都成立，零区分力。Lean 侧更弱一层——`Adjunction.lean`（82 行）只有 `adjUnit`／`adjCounit` 两个 `noncomputable def`，**无 `Adjunction D R` 实例**，文件头自陈「全范畴上的简化原型」并登记 `RFunctor.map` 结构性不可构造（正确伴随在 `RAP5a_explicit_adjunction.lean` 的 `SpImD` 子范畴）。

另有一条定理级来源：Clifford 基 = 生成元子集（每个生成元「出现／不出现」），故基的个数是 `2^n`。机检 `basis_subsets`（引用 `Finset.card_powerset`）、`basis_subsets_four`（`2^4 = 16`）、`two_pow_succ`（`2^(m+1) = 2·2^m`，取半 ⇔ 指数减一）、`kmax_half_dim`（`2^(4−1) = 8`）、`nonzero_basis`（`16 − 1 = 15`）。与 `FifteenMersenneRoot` 的 `kmax_eq_two_pow_fixedpoint_sub_one`、`AlphaChain` 的 `15 = 1+4+6+4`／`16−15 = 1` 三处同值。

四个「2」清点（数值同、来源不同）：2ᵃ Clifford 基子集（**定理**）、2ᵇ `γ² = ±1` 的符号、2ᶜ 伴随 η/ε（定义后果）、2ᵈ `char 2` 情形参数。机检 `sign_two_is_free`：`∃ s : ℤ, s² = 1 ∧ s ≠ 1`——`+1` 与 `−1` 同时满足且互异，故符号**未被 Clifford 关系锁定**，是自由度而非关系的结论，这条排除「符号 2 作幂基来源」的读法。

整链（四环各有资产）：`1 + 3 = 4`（`catOrder_split`，与 `closure_sum_13` 同值）→ `2^(4−1) = 8`（`kmax_half_dim`）→ `n² − 1 = 8 ⟹ n = 3`（`active_from_kmax`，引用 `kmax_two_power_unique`）→ `16 − 1 = 15`（`nonzero_basis`）。`full_chain` 打包。于是 `N_active = 3` 是「时空维 4 + Clifford 半维律」的唯一解，不再是自由输入。

口径改写：B1／B2 共同剩余项由幂基 `b = 2` 再上移一级到 `catOrder = 4`，即「为何时空是 4 维」；链条已到边界（再往前无可退的结构）。`b = 2` 的状态由「有登记、无定理」细化为「有四个候选，其中一个（子集计数）定理级，但『指派它为幂基』本身是选择」。**负债条目数仍为 2**。

结算：B1、B2 **均不结清**；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；本批不代拍任何裁决。诚实边界六条写在 §259.6，最要紧的是第 3 条——定理级的是「基 = 子集、个数 = `2^n`」，不是「框架的幂基必须是这个 2」；同源问题（§258 边界第 2 条）本批未动。第 4 条——不给时空 4 维，链终止于 `catOrder = 4`，与 S149 既有判定一致。

构建：`lake build MUFPFormalization.PowerBaseChain` 3049 jobs／0 error／0 warning；库根 4160 jobs／0 error／10 warning；库根 imports 440 → 441。数值 `s259_check.py`：子集真枚举 `n = 0..10` 全等 `2^n`、`two_pow_succ` `m = 0..40` 全过、`s² = 1` 整数解恰 `{−1, 1}`、`n² − 1 = 8` 在 `n ∈ [2,50]` 唯一解 `{3}`。

第 310 批 单参数生成表：全部框架常数是幂基 `b` 的多项式（**扫理论产出，非清偿**，§258，`MUFPF.PowerBaseGenerator`，181 行／16 theorem／0 sorry／0 warning）：

接着第 309 批的归并继续扫理论。上一批把 B1／B2 收敛到 `N_active = 3`，并把该点的状态记为「无生成链」。本批核对 `KMaxTwoPowerUnique.lean`、`ActiveSilentVieta.lean` 与 `generative_chain_map.md` 后，发现 `N_active = 3` 落在一条单参数多项式生成表上：以幂基 `b` 为唯一自变量，`N_active = b² − 1`、静默 `= b² + 1`、不动点 `= b²`、`k_max = b³`、对合域 `= b³ − 1`、`σ⁻¹ = b⁴ − 1 = (b² − 1)(b² + 1)`、`tr(BC) = b²(b² − 1)`、全态 `= b⁴`、奇数塔和 `= b²(b + 2)`。

机检三条对任意 `b` 成立的恒等式（全 `ring`）＋九条独立反解（各自唯一给出 `b = 2`）＋一条「只取活跃与 `k_max` 两条即锁定」（`generator_locked`）＋两条与 2 幂唯一性的接口（`active_locked_by_two_power` 直接引用 `kmax_two_power_unique`；`two_locks_agree` 只断言两把锁**同值**，不是同证）。数值侧（`sympy`，`s258_powerbase.py`）：九条在 `b ∈ ℕ⁺` 上反解集均恰为 `{2}`；`b ∈ [2, 20]` 逐点检验，同时满足九条的只有 `b = 2`。

双锚合一：`15` 的 `16 − 1`（`Cl(1,3)` 非标量层）与 `3 × 5`（活跃 × 静默）不再是两条独立读数，而是同一恒等式 `b⁴ − 1 = (b² − 1)(b² + 1)` 在 `b = 2` 的左右两端；`12 = b²(b² − 1)` 同理。须注意 §257.7 第 4 条的禁令仍有效：被合并的是两条**分解式**，不是两条**物理读数**的合法性。

口径改写：B1／B2 的共同剩余项由 `N_active = 3` 降一级到幂基 `b = 2`，其状态由「无生成链」变成「有观察级语义登记（S202 `Rec ⊣ Sp` 的 η/ε），无定理」。自由参数个数不变（仍 1 个）；**负债条目数仍为 2，不得记为 1**。

结算：B1、B2 **均不结清**；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；本批不代拍任何裁决。诚实边界六条写在 §258.7，最要紧的是第 1 条——把「为何 `N_active = 3`」换成「为何 `b = 2`」不是回答，只是把问题挪到更上游；第 2 条——生成表是**同形**，不是**同源**。

构建：`lake build MUFPFormalization.PowerBaseGenerator` 3049 jobs／0 error／0 warning；库根 4159 jobs／0 error／10 warning；库根 imports 439 → 440。

第 309 批 B1／B2 归并：两条本体缺口收敛到 `N_active = 3`（**扫理论产出，非清偿**，§257，`MUFPF.CouplingAnchor`，111 行／12 theorem／0 sorry／0 warning）：

起因是用户复盘「最初的目的是什么，实现了吗」，随后指示「会扫理论寻找解决方案」。本批不改任何档位，只做两件事：全库扫描 B1／B2 的既有资产，再把扫到的资产接成一条链并机检其算术骨架。

扫到五条既有资产（全部原有，无新造）：**S1** `√3 = √(k_max − 静默) = √N_gen`，且据 104az-143 已判「已关闭」、`√3` 已从根集移除（`generative_chain_map.md` L2016／L2409）；**S2** `N_active = 3` 的范畴层推导「未形式化」（同文件 L2024）；**S3** `12` 的身份候选 A = 不动点 × 活跃 = `4 × 3`（`递归模同构_…md` L8879），四候选并列、**从未与 `tr(BC) = 12` 通路接上**——本批 Grep 确认 `inverse_constraint_audit.md` 内「12 = 3×4」零记载；**S4** `4 = 1 + 3 = 时空维 = 不动点 = catOrder`（`closure_sum_13` 已机检）；**S5** `8 = 3 + 5`、`15 = 3 × 5`（`S3简并度语义_立项.md` L34 韦达方程 `x² − 8x + 15 = 0`）。

归并：令 `n := N_active`，四条读数全写成单参数函数——`√3 = √(k_max − n)`、`σ⁻¹ = n(k_max − n)`、`tr(BC) = n(1 + n)`、`catOrder = 1 + n`；代入 `k_max = 8`、`n = 3` 得 `√3`、`15 = 3 × 5`、`12 = 3 × 4`、`4 = 1 + 3`。故 B1 与 B2 的剩余缺口是**同一点**：`N_active = 3` 未形式化（即 S2）。

唯一性分级（归并强度的唯一来源）：`n(1 + n) = 12` 在自然数上**唯一解 `n = 3`**（`coupling_unique`），故 B2 那条无方向歧义；`n(8 − n) = 15` 的解集是 `{3, 5}`（`sigma_pair`），和积对称，方向须另由「活跃 = 代结构」的定义给出——与 §255 韦达链「只夹逼不解名」同型，不是新问题。

矩阵侧：`B = 3·J`、`C = J` 时 `J² = 2J`、`tr(J²) = 4 = 2²`、`tr(3J·J) = 12 = 3 × 块阶²`（`J2_sq_trace`／`threeJ_trace`／`J1_sq_trace`／`J3_sq_trace`）。2+2 分块上块阶平方 `2²` 与已机检时空维 `1 + 3` **同值**（`block_sq_eq_spacetime`），构成双身份重合——与 `15` 的双内生锚（分支计数／`16 − 1`）是同类**现象**，但不是同一条**证明**。

构建：`lake build MUFPFormalization.CouplingAnchor` 3048 jobs／0 error／0 warning；库根 imports 438 → 439。

结算：B1、B2 **均不结清**，口径由「两条互不相干的本体缺口」改为「`N_active = 3` 的两个读数」；支撑 7、清偿 5、余 2 不变；Lean 可承接 30 不变；不新增记账条目；本批不代拍任何裁决。诚实边界四条写在 §257.7，最要紧的是第 2 条：`B = 3·J` 这个**形状**仍无来源，§209 L18822 的原判继续成立——本节只证「若取此形状，则 `tr = 12` 且 `12 = 3 × 4`」。

第 308 批 T1 的第五件：`q` 窗接到混型四次式（**已机检「根存在」一层**，§256，`MUFPF.BandRoots`，242 行／17 theorem／2 noncomputable def／0 sorry／0 warning）：先用平移同一性 `fam e q (1+u) = valleyG e u + q` 与因式分解 `g = u(u−1)(u+1)(u−e)` 把 §253–§255 的结论整体搬到 `F(t) = t(t−1)(t−2)(t−(1+e))` 上；再给 `g` 的五段符号（`+/−/+/−/+`），得 `q>0` 时 `t<0`、`1<t<1+e`、`t>2` 三处无根区段；再把 §254 的夹逼按**整窗**化到 `e` 的显式二次（`Q(e,−2/3) = −e²/12−5e/3−8/9 ≤ −1.09`、`Q(e,3/4) = −11e²/64+15e/8−9/8 ≥ −0.9026`），得整窗口径 `q₁ ≥ 0.2725`、`q₂ ≤ 0.22565`；最后由 `e ∈ [3/25,1/8]`、`q ∈ (0.226,0.2725)` 两次介值证出 `0 < t₁ < 1+r₁ < t₂ < 1` 且 `F+q = 0`：**2 档根存在性已机检**。

结算：S3 **仍不清偿**（三档 1/3 → 「2 档」只清偿存在层，恰根数／0 档／4 档未做）；T1 剩「恰根数」与「0／4 档」；支撑仍 7、清偿 5、余 2；Lean 可承接 30 不变；不新增记账条目；本批不代拍裁决。整窗口径把 `q` 窗口从 §255 的 `0.2248–0.2733` 收窄到 `0.226–0.2725`，这是「对 `e` 一致」的代价，已写进 §256.5。

第 307 批 T1 的第四件：`e = h` 的实例化（**已机检**，§255，`MUFPF.ValleyAtH`，160 行／20 theorem／1 noncomputable def／0 sorry／0 warning）：用 `Real.lt_sqrt`＋`Real.sqrt_lt'` 把 `√3` 夹进 `(1.7320508,1.7320509)`，得 `h ∈ (0.1220084666,0.1220084834)` 且在 §253／§254 的窗内；再用 `(√3)² = 3` 把 `Q(h,·)` 六个端点各夹成五位有理窗；落到三条临界值：`q₁ ∈ (0.2733,0.3392)`、中段极大 `∈ (0.00366,0.00374)`、`q₂ ∈ (0.2010,0.2248)`，并给 `two_band_window`：`q ∈ (0.2248,0.2733) ⟹ q₂ < q < q₁`。窗口两侧余量仅 `1.02e-4`／`6.9e-5`。

数值 `s307_verify.py`（mp 40 位）：六窗全含真值（`Q(h,−3/4)=−1.35632442` 等）；`q₁` 真值 `0.2935559`、`q₂` 真值 `0.2073840`、极大 `0.0037077` 全在窗内；**越界反证**：`e ∈ [0.118,0.126]` 随机 200 例中有 4 例六窗同时成立 —— 故这些窗只在 `h` 的 `1e-3` 邻域内有效，**不能当 `h` 的判定器**。

结算：T1 **不划掉**（剩「区间细化（`√3` 加窄 or 解析三次式夹逼）」与「档位接驳」两步）；S3 **不清偿**（三档仍 1/3，`two_band_window` 只给窗口不给「恰 2 根」）；支撑仍 7、清偿 5、余 2；Lean 可承接 30 不变；不新增记账条目。本批**不代拍**任何理论裁决。

第 306 批 T1 的第三件：临界值降次与三区间夹逼（**已机检**，§254，`MUFPF.CriticalValley`，198 行／23 theorem／0 sorry／0 warning）：把 `4g − Q = (u − e/4)⋅g'` 做成**无条件恒等式**（`Q = (−3e²/4 − 2)u² + (5e/2)u + e²/4`，余式为 `0`，商 `u − e/4`），并证二次式三段单调性（`(−∞,0]` 增、`[1/17,1/16]` 增、`[5/7,∞)` 减），从而得到三条区间夹逼 `Q(−3/4) ≤ 4g(r) ≤ Q(−2/3)`、`Q(1/17) ≤ 4g(r) ≤ Q(1/16)`、`Q(3/4) ≤ 4g(r) ≤ Q(5/7)`，外加十二个精确端点值实例（`e = 3/25`、`1/8` 两档）。`e = h` 上得 `q₁ ∈ (0.273369, 0.339081)`、`q₂ ∈ (0.201128, 0.224698)`（**数值**，Lean 侧尚未引入 `√3` 区间界，只能当数值证据），并划出 2 档窗口 `q ∈ (0.2247, 0.2733)`。S3 仍不清偿（档位接驳未写）；T1 不划掉（剩「区间细化 ＋ 档位接驳」）。

数值 `s306v.py`（mp 40 位 ＋ sympy）：恒等式 `4g − Q − (u − e/4)P` 化简为 0（1/1）；三临界点 `|4g−Q|` 为 `0 / 1.8e-43 / 0`；单调性采样各 200 点三条全过；六端点两档十二值与 Lean `norm_num` 逐一对上；`q₁`／`q₂` 与界相容。

结算：T1 **不划掉**（缺口再降一级：从「谷值夹逼」到「区间细化 ＋ 档位接驳」）；S3 **不清偿**（三档仍 1/3）；支撑仍 7、清偿 5、余 2；Lean 可承接 30 不变；不新增记账条目。本批**不代拍**任何理论裁决。

第 305 批 T1 的中间件：三次临界式的三根定位（**已机检**，§253，`MUFPF.CubicCritical`）：`g'(u) = 4u³ − 3e u² − 2u + e` 的三个实根被夹进三个互不相交的有理区间，并封成 `card = 3`；S3 仍不清偿（本批只动前置，不动档位）。

**本批实际交付**
- 25 theorem：`criticPoly` 三条（多项式、点值、次数、非零性）；六端点仿射六条；六符号六条（各带最小前提）；装配三条（五点严格序、`Icc→Ioo` 两条与合成）；`card_three_set`；主定理 `cubic_three_real_roots`／`card_eq_three_critic`／`no_root_outside_brackets`；实例两条（`e = 3/25`／`1/8`）。
- `e` 的可用窗：中段 `(1/17,1/16)` 两端符号只在 `e ∈ (287/2431, 127/1012) = (0.118058412, 0.125494071)` 内恒定，故把 `e` 限制到 `[3/25,1/8]`（含 `h`）。越界反证证实这不是保守取值：`e ∈ (0.126, 0.30]` 200 例 **200/200** 夹逼失效。
- 口径订正：`Finset.card_insert_of_notMem`（**大写 M**）实测可用；第 302 批记的「`Finset.card_insert_of_not_mem` 不存在」指的是**小写拼写**。
- 复核（`s305_verify.py`，种子 3053053，0 失败）：三根 500/500、区间归属 1500/1500、每根变号 1500/1500、残差 1500/1500、符号恒定 41×6、精确 `Fraction` 复核全过、越界 200/200 失效。

**未给**：临界值降次恒等式的 Lean 化（式已定形并订正：`4g(u) = (−3e²/4 − 2)u² + (5e/2)u + e²/4`，初稿误记一次项 `3e − e²/2`，见 §253.10）、「三点皆单根 ⟹ `− + − +` 符号模式」的机检、`q₁`／`q₂` 的任何界。故 2 档／0 档仍空。

结算：T1 **不划掉**（缺口再降一级：三根已定位，剩「谷值夹逼」）；S3 **不清偿**（三档仍 1/3）；支撑仍 7、清偿 5、余 2；Lean 可承接 30 不变；不新增记账条目。本批**不代拍**任何理论裁决。

第 304 批：Rolle 回归、区间唯一根、四档精确化（**已机检**，§252，`MUFPF.RollePoly`）：推翻第 302 批「无 Rolle／MVT」的前提，把「区间内恰一根」做成工具，并把 S3 的四档由下界升为精确；2 档／0 档的缺口性质降级为「三次根定位的工作量」，S3 与 T1 仍不结清。

**本批实际交付**
- 前提订正：`exists_deriv_eq_zero`（Rolle）与 `exists_hasDerivAt_eq_slope`（MVT）都在 `Mathlib.Analysis.Calculus.Deriv.MeanValue` 内，`Polynomial.hasDerivAt`、`Polynomial.differentiable` 亦可用；第 302 批的 `unknown constant` 是窄 import 的产物。`Polynomial.exists_root_derivative_between`、`Polynomial.Sturm`、`card_root_le_degree`、`exists_root_of_sign` 确实仍无。
- 十定理：`poly_rolle_between`、`poly_mvt_slope`；三个「恰一根」定型（唯一性由 Rolle 反证，代价只有 `hcrit`）；`mixedShift_natDegree = 4`；`card_eq_four_mixed`／`card_eq_four_mixed_single`（恰 4）＋ `card_four_at_eighth`／`card_four_near_h` 两实例。
- 复核（种子 2522526，0 失败）：恰四根 400/400、Rolle 400/400、唯一根 203/203、MVT 400/400、边界反证 200 例中 180 例不足 4 根。
- 界限：§251 的四段介值区间**不是**单调段（`c₁` 落在第一段、`c₃` 落在第三段），四档的精确性来自次数封顶，不是分段唯一性。

结算：S3 的 4 档精确、2／0 档待三次根定位；T1 **不划掉**（缺口改写为工作量）；支撑仍 7、清偿 5、余 2；Lean 可承接 30 不变；不新增记账条目。本批**不代拍**任何理论裁决。

第 303 批 T1 的第二件：混型四次式的四根下界（**已机检**，§251，`MUFPF.MixedQuarticCerts`）：S3 的「4 档」从模板变成定理，但 2 档／0 档仍空，S3 不结清。

标的式 `f(t) = t(t−1)(t−2)(t−1−e) + q`（`q = (gk)² > 0`）不可因式分解，§250 的乘法分解只给「至多 4」。本批走**有理证书**：`u = t−1` 坐标下 `∏ = u⁴ − e u³ − u² + e u`，两只谷各取一个有理点——谷一 `u = −2/3`（`t = 1/3`）给 `b₁ = 20/81 + 10e/27`，谷二 `u = 21/29`（`t = 50/29`）给 `b₂ = 176400/707281 − 8400e/24389`（分母 `29³ = 24389`／`29⁴ = 707281`）。`e > 1/100` 时 `b₂ ≤ b₁`（`binding_is_second`），故谷二恒为较紧侧，单证书版 `four_le_card_mixed_single` 只要求 `q < b₂`。

主定理 `four_le_card_mixed`：`0 < e ∧ e < 1/2 ∧ 0 < q ∧ q < min b₁ b₂ ⟹ 4 ≤ card`。装配走四段介值（`[0,1/3]`、`[1/3,1]`、`[1+e,50/29]`、`[50/29,2]`），互异靠新的**共端点去重** `ne_of_mid_nonzero`（`a ≤ b ≤ c ∧ eval a = 0 ∧ eval b ≠ 0 ⟹ a ≠ c`，替代缺失的 `Finset.card_insert_of_not_mem`），收尾 `three_lt_card` ＋ `omega`。

**结构性负面结论**（§251.4，引用时必须连带）：谷底最小值在 `∏' = 4u³ − 3e u² − 2u + e` 的零点取到，一般非有理，故**任一有理取点的证书都严格浅于谷底**——证书窗口 `(0, b)` 严格含于 `(0, q)`，`b` 随分母增大逼近但永不到达。`e = h` 上 `b₂ = 0.207383963675970`（真 `q₂ = 0.207384025002523`，差 `6.1e-8`，覆盖 99.99997%）、`b₁ = 0.292101901701783`（真 `q₁`，差 `1.45e-3`）。故本批**不得**宣称「达到阈值」。

模块 187 行 / 7458 字符 / 9016 字节 / 15 theorem / 2 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3049 jobs、库根 4151 jobs / 0 error / 10 warning（与第 301、302 批逐字同一基线）、`PANIC` 540；库根 456 行 / 433 imports。

审计 `MODULES=637 / ROOT_IMPORTS=433 / CLOSURE=472 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7718 theorem / 622 lemma / 939 def（Δ = +1 模块、+1 闭包、+15 theorem、+0 lemma、+0 def）。

数值 `s303_verify.py`（种子 `3033026`，精确 `Fraction` ＋ numpy 复根）：恒等式 600/600、四肩点 2400/2400、两证书点 800/800、`b₂ ≤ b₁` 2000/2000、符号模式 500/500、实根计数 ≥ 4 的 400/400。**首轮 numpy 系数误写**（`t²` 系数写成 `5+4e`，应为 `5+3e`）当场报「只有 2 根」，订正后全过。另两例读数已落成 `norm_num` 闭判定实例：`e = 1/8, q = 1/5` 与 `e = 3/25, q = 41/200`。

结算：T1 第二件达成（下界侧），T1 **不划掉**（2 档／0 档需谷底最小值 ⟹ Rolle 仍缺）；S3 **不清偿**（三档只成了「4 档下界」）。支撑仍 7、清偿 5、余 2；Lean 可承接 30 不变；不新增记账条目。本批**不代拍**任何理论裁决。

第 302 批 T1 的第一件：ℝ 互异实根计数（**已机检**，§250，`MUFPF.RealRootCount`）：技术缺口 T1 从「完全无工具」推进到「有最小可用件」；S3 的受阻理由换位，**不结清**。

六件基础设施（与具体多项式无关）：`distinctRoots`（Finset 口径，绕过本 toolchain 的 `rootSet` 是 `Set` 且带 `p ≠ 0`）、`mem_distinctRoots`、`distinctRoots_card_le_natDegree`（无条件，`card_roots'`）、`eq_natDegree_of_natDegree_le_card`（「恰 `n` 根」的标准合成）、`distinctRoots_mul`（整区乘法分解 `p ≠ 0 ∧ q ≠ 0`）、`distinctRoots_pow_two`（重根去重）、两条变号取根（`intermediate_value_Icc`／`intermediate_value_Icc'` ＋ `Polynomial.continuous`）。

路线裁决（探针 `n302p.lean`／`n302p2.lean`／`n302p3.lean`）：本 toolchain **无** Rolle／MVT（`Polynomial.differentiable`、`Polynomial.exists_root_derivative_between`、`exists_deriv_eq_zero`、`exists_hasDerivAt_eq_slope` 全部 unknown），故台账原设想的「临界点 → 单调段 → 每段取一根」无法起步，改「次数封顶 ＋ 见证下界 ＋ 因子分解」。另实测：五条 `import` 路径的 olean 不存在（正确路径是 `Mathlib.Topology.Order.IntermediateValue`、`Mathlib.Algebra.Polynomial.Roots` 等）；`rootSet` 返回 `Set S` 而非 Finset；`Finset.card_insert_of_not_mem` 与 `Finset.eq_empty_iff_forall_not_mem` 不存在（下界走 `one_lt_card`／`three_lt_card` 见证式，空集走 `card_eq_zero` ＋ `ext`）；`compute_degree!` 可用；`Polynomial` 的 `instSub`／`instMul` 是 **noncomputable**，故五个常量多项式必须 `noncomputable def`。

三档判决（三只抽象四次式）：`quartFour = (X²−1)(X²−4)` 给 `card = 4`、`quartTwo = (X²−1)²` 给 `card = 2`、`quartZero = (X²+1)²` 给 `card = 0`；并列定理 `trio_dichotomy`。`quartFour` 的 4 有两条独立路线（`three_lt_card` 四见证 `±1`／`±2`；五点符号 `+ − + − +` ＋ IVT），本批只落左右两段 IVT（`[−3,−3/2]`、`[3/2,3]`），中两段**有意不落**（§250.5）。

模块 294 行 / 11553 字符 / 13860 字节 / 34 theorem / 6 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3048 jobs、库根 4150 jobs / 0 error / 10 warning（与第 301 批逐字同一基线）、`PANIC` 540；库根 455 行 / 432 imports。

审计 `MODULES=636 / ROOT_IMPORTS=432 / CLOSURE=471 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7703 theorem / 622 lemma / 939 def（Δ = +1 模块、+1 闭包、+34 theorem、+0 lemma、+0 def——6 个 def 全为 `noncomputable def`，按 `s257` 行首口径不入 `def` 列，非漏记）。

数值 `s302_num.py`（种子 `3022026`，精确 `Fraction`）：恒等式 `x⁴−5x²+4 = (x²−1)(x²−4)` 500/500；五点符号 `40, −35/16, 4, −35/16, 40` 四次全交替；`quartTwo` 400 点无一为负、`quartZero` 400 点无一非正（采样最小 `1`）；`(x²+1)² = x⁴+2x²+1` 200/200。

结算：T1 第一件达成（标的物「ℝ 根计数基建」的可用部分），T1 **不划掉**（Rolle 缺席、零根侧需临界点），S3 **不清偿**（标的物不可因式分解）。支撑仍 7、清偿 5、余 2；Lean 可承接 30 不变；不新增记账条目。本批**不代拍**任何理论裁决。

第 301 批 `k = 3` 的一般 `n`（**已机检**，§249，`MUFPF.NewtonThreeGeneral`）：§224 边界第 2 条结清，`6·e₃ = p₁³ − 3p₁p₂ + 2p₃` 从 `Fin 3` 升到任意 `n`、任意 `CommRing`。

主定理 `six_esymmSum_three_general`：`∀ n M, 6 * esymmSum M 3 univ = newton3Form M`，按 `Nat` 结构递归；路线是「`Φ − 6e₃` 在加边框下不变」，不是 `det` 的 `n!` 项展开，也不是 Newton 递推。

三件支撑：`aug_self`（自增广分解，`omit [CommRing R]`，逐格回代 §241 四条分格求值）、`newton3Form_sub_esymm_invariant`（§225 `newton3_increment` 的 `Φ` 增量与 §242 `two_mul_esymmSum_three_aug` 的 `e₃` 增量**同一个 `X`**，`3·(2X) = 6X` 对齐）、`six_esymmSum_three_of_aug`（归纳步）。`e₂` 口径桥 `e2sum_univ_eq_esymmSum_two` 复用 §241。

交叉验证 `newton3Form_eq_six_mul_det_fin_three`：`Fin 3` 上重得 §223 主定理，但只经 `esymmSum_top`（charpoly 零次系数），不经 `det_fin_three` 六项展开——`Fin 3` 档现有两条互相独立的机检路径。另附 `ℚ` 上除法形式 `esymmSum_three_rat_general`（唯一用到 `6` 可逆的定理）与两只定锚 `anchor4`／`anchor5`。

模块 179 行 / 7601 字符 / 8721 字节 / 13 theorem / 2 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3066 jobs、库根 4149 jobs / 0 error / 10 warning（与第 300 批逐字同一基线）、`PANIC` 540；库根 454 行 / 431 imports。

审计 `MODULES=635 / ROOT_IMPORTS=431 / CLOSURE=470 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7669 theorem / 622 lemma / 939 def（Δ = +1 模块、+1 闭包、+13 theorem、+0 lemma、+2 def）。

数值 `s301_num.py`（种子 `3012026`，`n = 2..6` 各 60 例、精确 `Fraction`）：恒等式 300/300、`aug` 不变性 300/300、反证「`+2p₃` 写成 `+3p₃`」仅 5/100 相等（那 5 例 `p₃ = 0`，退化巧合）。定锚读数：`n = 4` 给 `tr = 13 / tr₂ = 53 / tr₃ = 259 / e₃ = 108 / 6e₃ = 648`；`n = 5` 给 `16 / 70 / 388 / 252 / 1512`，两例与 Lean `native_decide` 逐一对上。

结算：§224 边界第 2 条结清（标的物「任意 `n`／任意 `CommRing` 的 `6e₃ = p₁³ − 3p₁p₂ + 2p₃`」达成，证伪条件「取任一 `n ≥ 2` 具体矩阵使两侧不等」未触发，且三栏原未入账、本批在 §249.1 补记，故**不改 §4 档位**：支撑仍 7、清偿 5、余 2）。T1 仍未开工（本批走另一方向）；S2 仍待裁决；Lean 可承接 30 不变；不新增记账条目。本批**不代拍**任何理论裁决。

第 300 批 `det(aug)` 的末槽灵敏度（**已机检**，§248，`MUFPF.DetAugSlopeAudit`）：§231.5 的两条登记读数结清，判据是「斜率 = `det A`」而不是「判据尚未取得」。

主定理 `det_aug_slope`（任意 `n`、任意 `CommRing`）：`(aug A b c (d+t)).det = (aug A b c d).det + t · A.det`；桥 `det_bordered_eq_det_aug`（§245 `bordered_eq_aug_submatrix` ＋ `Matrix.det_submatrix_equiv_self`）；判据 `det_aug_frozen_iff`（`(∀ t, 冻结) ↔ det A = 0`）；移动见证 `det_aug_moves_of_det_ne_zero`（见证 `t = 1`）。
第三载体分离（§231.5 明确要求的那只）：`carrierSep = diag(1,2,3)`（`det = 6`／`tr = 6`／`e₂ = 11`）上 `det(aug) = 6d`（`d = −1,0,1,2` 给 `−6, 0, 6, 12`）；载体 A（`det = 0`／`e₂ = 2`）上 `det(aug) ≡ −6`；`det_aug_frozen_separated` 把「`det A ≠ 0 ∧ e₂ ≠ 0` 必移动」与「`det A = 0 ∧ e₂ ≠ 0` 冻结」并列机检。
模块 173 行 / 6946 字符 / 8257 字节 / 16 theorem / 3 def / 0 sorry / 0 warning、纯 LF 无 BOM；模块构建 3065 jobs、库根 4148 jobs / 0 error / 10 warning（与第 299 批同一基线）；库根 453 行 / 430 imports。
审计 `MODULES=634 / ROOT_IMPORTS=430 / CLOSURE=469 / ORPHANS=165 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0 / BROAD_SORRY_HITS=0`，声明量 7656 theorem / 622 lemma / 937 def（Δ = +1 模块、+1 闭包、+16 theorem、+0 lemma、+3 def）。
数值 `s300_num.py`（种子 `3002026`，`n = 2..6` 各 60 例、精确 `Fraction`）：斜率式 300/300、`det A = 0` 的 13 例全冻结、`t ≠ 0` 的 253 例全移动、反证「斜率 = `tr A`」仅 38/300 相等。
S3 技术前置判定（探针 `n300p.lean`）：Mathlib 无 `Polynomial.Sturm`、无 `card_root_le_degree`、无 `exists_root_of_sign`，只有 `Polynomial.card_roots'`／`intermediate_value_Icc`／`StrictMonoOn`／`Polynomial.derivative` ⟹ 4/2/0 分档的机检要自建 ℝ 根计数基建（且四次式的导数三次式还需同类论证，递归依赖），登记为技术缺口 T1，S3 改「受阻于 T1」。
结算：§231.5 结清；新登记 T1；支撑仍 7（清偿 5、余 2）；Lean 可承接 30 不变；记账新增 A4。本批**不代拍**任何理论裁决。

## 4. 支撑七条（S4、S1n、S1、S1c、S1d 已清偿；S2 待裁决改写、S3 受阻于 T1 剩余件）

| 编号 | 条目 | 标的物 | 证伪条件 | 不做的后果 | 来源 |
| --- | --- | --- | --- | --- | --- |
| S1 | `k = 4` 的增广增量（`Φ₄ = tr⁴ − 6 tr² tr₂ + 3 tr₂² + 8 tr tr₃ − 6 tr₄`） | 把 §228 的四条斜率谱补到 `k = 4` | 增量式在 `n = 4` 上与 `24 det` 不等 | 斜率谱停在 `k = 3`，`n ≥ 4` 的空缺无读数 | §225.9⑤、§228.6① **；部分清偿（第 296 批，§244，`MUFPF.E4AugIncrement`）**：`n = 3` 档 14 theorem 机检——主式 `det_aug_fin_three_closed :: (aug A b c d).det = d·det A − cᵀA²b + tr A·cᵀAb − e₂(A)·cᵀb`（任意 `CommRing`）、槽语言改写 `e4_aug_fin_three_rat`、斜率两条 `e4_aug_fin_three_slope_rat`（`= t·det A`）与 `e4_aug_fin_three_increment_rat`（`= t·e₃(A)`）、与 §224 交叉核对 `phi4_aug_fin_three`（`Φ₄(aug) = 24·(d·det A − W + V − U)`，与 `24 det` 读数同值）、阶梯并列 `slope_ladder_k3_k4_fin_three`、载体四条（`e₄ = −6`、`Φ₄ = −144`、分量 `det A = 0`／`tr = 3`／`e₂ = 2`／`W = 4`／`quadF = 2`／`dotF = 4`（因子；乘积 `V = tr·quadF = 6`、`U = e₂·dotF = 8`，第 299 批订正，见 §247.8））、否定一条 `not_e4_slope_eq_e2`（`k = 4` 的斜率不能读成 `e₂(A)`：单位阵、`b = c = 0` 给 `1 ≠ 3`）。证伪条件（`n = 4` 上增量式与 `24 det` 不等）**未触发**：数值 `s296_num.py`（种子 `2962026`，`n = 3..6` 各 60 例、精确 `Fraction`）主式 240/240、斜率 240/240；三条反证（`U` 换成全局 `e₂(A)·cᵀb` 240/240 不等、`V` 换成 `tr A·W` 240/240 不等、漏 `d·e₃(A)` 223/240 不等）。**不整条划掉的理由**：N1 判据（下游是否读这个读数）在此为**肯定**——`k = 4` 增量是斜率谱的第四档、`Φ₄` 侧直接读它，故只能标部分清偿；一般 `n` 的论证是构造性分解（`n = 4` 的五个 4×4 主子式中含末位的四个都是 `n = 3` 实例，其 `d`-系数之和 `= e₃(A)`），未 Lean 化，转新开口 **S1n**。**已清偿（第 297 批，§245，`MUFPF.E4AugSlopeGeneral`）**：一般 `n` 的增量 `esymmSum_aug_increment :: e₄(aug, d + t) = e₄(aug, d) + t·e₃(A)`（任意 `n`、任意 `CommRing`）机检通过，标的物「四条斜率谱补到 `k = 4`」达成，证伪条件未触发（`s297_num.py` 与 `s297b_num.py` 各 300/300）；闭式（`W`／`V`／`U` 三束的任意 `n` 形式）不在本条标的物内，转新开口 **S1c** |
| S2 | `N = 4` 的 `√3` 读数（具体载体） | 「`√3` 只进迹、不进行列式」是否越出 2+1 载体 | 取 `detA ≠ 0` 的 4×4 载体使 `√3` 进入 `e₃` | 该现象永远只是 `n = 2` 的局部事实 | §223.8④、§228.5；**§230 更新：2+2 载体（4×4，`detA = 0`）上 `e₃` 的 `√3` 系数为 `−2/3`、`det` 为 `−11 − √3`，故「`√3` 只进迹」在 4×4 上已不成立；本条证伪条件（要求 `detA ≠ 0`）字面上仍未触发，建议改写为「`√3` 在 4×4 上的分布是否受 `detA` 控制」——改写属账本结构调整，待用户裁决** |
| S3 | 4/2/0 根分档写成 Lean 定理 | 把 `c_i`／`q_i` 的分档从扫描结果升为定理 | 存在使分档改变的参数点 | 该分档只能以「数值证据」引用，不能进结论栏 | 清单原第 17 条 **；第 302 批进展（§250，`MUFPF.RealRootCount`）：T1 第一件已机检，`4/2/0` 在三只抽象四次式（`(X²−1)(X²−4)`／`(X²−1)²`／`(X²+1)²`）上成立；但 S3 的标的物是 §47／§71 的混型四次式 `t(t−1)(t−2)(t−(1+e)) + (gk)²`，`q > 0` 破坏四个实线性因子、**不可因式分解**，故本条**仍未清偿**，受阻理由换位为「不可因式分解 ＋ 零根侧需临界点」**；**第 303 批进展（§251，`MUFPF.MixedQuarticCerts`）：四根下界机检**——两条有理证书 `b₁ = 20/81 + 10e/27`（`t = 1/3`）与 `b₂ = 176400/707281 − 8400e/24389`（`t = 50/29`）；`e > 1/100` 时 `b₂ ≤ b₁`（`binding_is_second`），谷二恒为较紧侧；主定理 `four_le_card_mixed`：`0 < e < 1/2 ∧ 0 < q ∧ q < min b₁ b₂ ⟹ 4 ≤ card`（四段介值 ＋ 共端点去重 `ne_of_mid_nonzero` ＋ `three_lt_card` ＋ `omega`）；`b₂(h) = 0.207383964` 与真 `q₂` 差 `6.1e-8`（覆盖 99.99997%），且证书窗口恒严格窄于真实窗（§251.4）。**但 2 档与 0 档仍空**（需谷底最小值 ⟹ 需 Rolle，T1 仍缺），；**第 304 批进展（§252，`MUFPF.RollePoly`）：四档由下界升为精确（`card = 4`，次数上界一夹即得），并订正第 302 批「无 Rolle」误判（Rolle／MVT 在 `Deriv.MeanValue`，是窄 import 产物），故 2 档／0 档的缺口性质由「工具缺失」降为「三次根定位的工作量」**；但 2 档与 0 档仍空，故本条**仍不清偿**，账档不动**（第 305 批再确认：`g'(u)` 三根已机检定位、`card = 3`、区间外无根；但临界值界仍未入 Lean，2 档／0 档仍空，故档位不动；**第 306 批再确认：降次恒等式（无条件）、三段单调性与三区间临界值夹逼已机检（§254，`MUFPF.CriticalValley`，198 行／23 theorem），档位判定仍未写出；**第 307 批再确认：`e = h` 已实例化（§255，`MUFPF.ValleyAtH`），三临界值有五位数值窗与 2 档窗口 `q ∈ (0.2248,0.2733)`，但「窗口内恰 2 根」的档位判定仍未写出；**第 308 批：2 档的「根存在」层已完备机检（§256 `exists_two_roots`：`e ∈ [3/25,1/8]`、`q ∈ (0.226,0.2725)` ⟹ `0 < t₁ < 1+r₁ < t₂ < 1`），恰根数／0 档／4 档仍未做，故仍不清偿）** |
| S4 | `diagonal` 载体的 `e_k` 求值引理链（第 294 批新入账，§242.6） | 把 §242 的一般增量式在 §236／§237 的框架载体上做 Lean 内读数复算，使一般式与 `−6`／`−8` 两档读数在库内互校 | 复算值与 §236 `carrier_e3_minus_six`（`−6`）或 §237 的 `−8` 读数不等 | 一般式与载体读数之间只剩数值侧（`s294_num.py`）一种校验，Lean 内无交叉路径；且这层缺口会挡住后续任何 `diagonal` 载体的 `e_k` 计算 | §242.6；已实测 `Matrix.det_diagonal` 存在而 `Matrix.diagonal_submatrix` 不存在，需自建 `det (diagonal v).submatrix f f = ∏ i, v (f i)`（`f` 单射） **；已清偿（第 295 批，§243）**：`MUFPF.DiagCarrier` 的 `esymmSum_diagonal` 把求值族补全（`diagonal_submatrix_inj` ＋ `Matrix.det_diagonal` ＋ `Finset.prod_coe_sort`），两档载体读数复算得 `−6`／`−8`，与 §236／§237 直算式两路同值；证伪条件未触发。求值族范围比标的物更宽：对任意 `n`／`k`／`s` 成立，故后续任何 `diagonal` 载体的 `e_k` 计算已无基建缺口 |
| S1n | 一般 `n` 的 `k = 4` 增量机检（`W`／`V`／`U` 三束与 `Fin n \ {i} ≃ Fin 3` 的指标搬运） | 把 §244.5 的构造性分解（`n = 4` = 四个 `n = 3` 实例之和）升成任意 `n` 的定理，`e₄(aug) = e₄(A) + d·e₃(A) − W + V − U` 全档机检 | 在 `n = 4` 上任取 4×4 载体，使 `esymmSum (aug) 4 univ` 与 §244 主式在四个 3-子集上的展开之和不等 | 一般 `n` 的 `k = 4` 读数只有数值证据，`n ≥ 4` 的 `√3`／`det` 分布进不了结论栏 | §244.5、§244.7 边界一（第 296 批新入账）；**已清偿（第 297 批，§245，`MUFPF.E4AugSlopeGeneral`）**：换 `Option ι` 载体（`bordered`）＋只证斜率的路线，把三束与 `Fin n \ {i} ≃ Fin 3` 的搬运整块绕开；主定理两条 `esymmSum_bordered_increment` 与 `esymmSum_aug_increment`（任意有限 `ι`／任意 `n`、任意 `CommRing`）机检通过，桥三条（`optionFinEquiv`、`bordered_eq_aug_submatrix`、`esymmSum_submatrix_equiv`）使 `aug` 口径的一般 `n` 定理成立；模块 462 行 / 19 theorem / 7 def / 0 sorry / 0 warning；证伪条件未触发（`s297_num.py` 300/300、`s297b_num.py` 300/300、`none ∉ s` 结构核验 1260/1260） |
| S1c | 一般 `n` 的 `e₄` 闭式（第 297 批新入账）：`e₄(aug) = e₄(A) + d·e₃(A) − W + V − U`，其中 `W = Σ_{|T|=3} c_TᵀA_TT²b_T`、`V = Σ tr(A_TT)·c_TᵀA_TT b_T`、`U = Σ e₂(A_TT)·c_Tᵀb_T`，求和遍历 `↥T` 口径的三元子集 | 把 §244.4 的 `n = 3` 档主式升成任意 `n` 的绝对值分解，使 §244.6 的读数独立性检查（`−6` 不是 `−8` 的系数倍）可推广到 `n ≥ 4` | 在 `n = 4` 上任取载体，使 `e₄(aug) − e₄(A) − d·e₃(A)` 与 `−W + V − U` 不等 | `k = 4` 层只有「增量」，没有「绝对值的分解」；`Φ₄` 只能作为整体读数引用，无法按 `W`／`V`／`U` 三束归因 | §244.5、§245.8（N1 为否、N2 为半：斜率层已闭，闭式属结构解释层，不改变任何读数）；**部分清偿（第 298 批，§246，`MUFPF.E4AugClosedGeneral`）**：rank-one 形式 `e₄(bordered A b c d) = e₄(A) + d·e₃(A) + Σ_{|T|=3} [det(A_TT − b_T c_Tᵀ) − det A_TT]` 对任意有限指标类型、任意 `CommRing` 机检（`esymmSum_bordered_closed`、`esymmSum_aug_closed` 与零档 `esymmSum_bordered_zero`），证伪条件未触发（`s298_num.py` 300/300；首次运行因 rank-one 方向写反在 `n = 3` 上即炸，订正后通过）；`W`／`V`／`U` 三束写法不在本条已机检部分，转 **S1d**；**已清偿（第 299 批，§247，`MUFPF.E4AugThreeBundle`）**：三束等价机检后，本条标的物＝§246 的 rank-one 形 ＋ §247 的 `esymmSum_aug_closed_three_bundle`（`e₄(aug) = e₄(A) + d·e₃(A) − ΣW + ΣV − ΣU`，任意 `n`）之合取，两件均已机检；证伪条件（`n = 4` 上任取载体使 `e₄(aug) − e₄(A) − d·e₃(A) ≠ −W + V − U`）未触发（`s299_num.py` 闭式 360/360、反证「`+W` 代 `−W`」298/360 不等）；限定语保留：任意有限指标类型、任意 `CommRing`、不除 `2`；`k = 4` 之外的档不在本条 |
| S1d | 三束等价（第 298 批新入账）：把 S1c 的 rank-one 残差 `Σ_T [det(A_TT − b_T c_Tᵀ) − det A_TT]` 写成 `−W + V − U`，`W = Σ_{|T|=3} c_TᵀA_TT²b_T`、`V = Σ tr(A_TT)·c_TᵀA_TT b_T`、`U = Σ e₂(A_TT)·c_Tᵀb_T` | 使 §244.6 的读数独立性检查（`−6` 不是 `−8` 的系数倍）可按 `W`／`V`／`U` 三束归因，而非只作 `Φ₄` 整体读数 | 在三元子集上取 `det(P − u vᵀ) ≠ det P − vᵀ(P² − tr P·P + e₂(P)·1)u` 的载体（即 rank-one 引理或 3×3 Cayley–Hamilton 在库内不成立） | `k = 4` 层有三束数值读数却无机检归属；`Φ₄` 的分解只能引 §244 手算 | §244.5、§246.8（第 298 批）；数值证据：`s298_num.py` 三束形式与 rank-one 残差逐例相等 300/300（**不是机检**）；**已清偿（第 299 批，§247，`MUFPF.E4AugThreeBundle`）**：模块 234 行 / 14 theorem / 6 def / 0 sorry / 0 warning —— 三束标量 `dotG`／`quadG`／`cubeG`、换标号卫生五条（`trace_submatrix_equiv_self`、`vecMulVec_submatrix`、`dotG`／`quadG`／`cubeG` 等变）、`Fin 3` 桥 `esymmSum_two_univ_fin_three`（`esymmSum A 2 univ = e2poly A`，任意 `CommRing`）、`Fin 3` 单块 `res_eq_three_bundle_fin_three`、一般单块 `res_eq_three_bundle`（`T.card = 3`）、块级 `WF`／`VF`／`UF` 与 `sum_res_eq_three_bundle`、合流 `esymmSum_aug_closed_three_bundle`（任意 `n`）、载体复算四条（`W = 4`／`V = 6`／`U = 8`／重组 `−6`）；证伪条件未触发，且触发它所需的两条前提（rank-one 引理、`3×3` Cayley–Hamilton）在本批证法里根本未作前提出现（逐块式由 `Matrix.det_fin_three` ＋ `ring` 直接闭合）；模块构建 3069 jobs、库根 4147 jobs / 0 error / 10 warning（全为基线），审计 `MODULES=633 / CLOSURE=468 / SORRY_LINES=0`，声明量 7640 theorem / 622 lemma / 934 def |

S1–S2 有明确物理标的（`√3` 的入口位置），S3 只有结构标的，S4 是工具缺口（已于第 295 批清偿，不影响任何读数，只影响校验路径）。第 296 批把 S1 标为部分清偿（`n = 3` 档斜率与闭式已机检，一般 `n` 只有数值与构造分解），并把机检缺口拆成 S1n；第 297 批把 S1n 清偿（换 `Option ι` 载体、只证斜率的路线）并连带清偿 S1，同时把「一般 `n` 的闭式」这一更强目标新入账为 S1c。第 299 批把 S1d 清偿（三束等价机检，§247），并使 S1c 由部分清偿转清偿（§246 rank-one 形 ＋ §247 三束等价之合取即其标的物）。七条都不改变框架常数。
T1（技术缺口，2026-12-07 第 300 批新登记，不占档位）：ℝ 根计数基建。S3 的 4/2/0 分档要在 `Polynomial ℝ` 上判「恰 4／恰 2／恰 0 个实根」，而本 toolchain 的 Mathlib 无 `Polynomial.Sturm`、无 `Polynomial.card_root_le_degree`、无 `Polynomial.exists_root_of_sign`，可用的只有 `Polynomial.card_roots'`（`roots.card ≤ natDegree`）、`Polynomial.count_roots`（重数）、`Polynomial.derivative`、`intermediate_value_Icc`、`StrictMonoOn`。故必须自建「临界点 → 单调段 → 每段 IVT 取一根 → 次数上界封顶」的组合；四次式的导数三次式本身还要一轮同类论证（递归依赖），这就是 S3 的真实前置。与 S4 同型：它是工具缺口，不影响任何物理读数，只影响校验路径；填不上不影响 S3 的物理结论，只让它继续只能以「数值证据」引用。

**第 302 批对 T1 的更新**：T1 的**第一件**已机检（§250，`MUFPF.RealRootCount`，294 行／34 theorem／0 sorry／0 warning）。可用部分是六件与具体多项式无关的基建（`distinctRoots` 的 Finset 口径、`mem_distinctRoots`、`distinctRoots_card_le_natDegree` 的无条件次数上界、`eq_natDegree_of_natDegree_le_card`、`distinctRoots_mul` 的整区乘法分解、`distinctRoots_pow_two`、两条变号取根），并在 `4/2/0` 三档形态上当场判决。**T1 本身不划掉**：探针实测本 toolchain 无 Rolle／MVT（`exists_deriv_eq_zero`、`exists_hasDerivAt_eq_slope` 均 unknown），故「临界点 → 单调段 → 每段取一根」这一支仍缺；零根侧（`q > q₁` 时无实根）必须靠求谷底最小值，正是卡在临界点的那一步。台账原设想的三件（`Polynomial.Sturm`、`card_root_le_degree`、`exists_root_of_sign`）实测仍全无。

**第 303 批对 T1 的更新**：T1 的**第二件**已机检（§251，`MUFPF.MixedQuarticCerts`，187 行／15 theorem／0 sorry／0 warning）：下界侧由「有理证书 ＋ 四段介值 ＋ 共端点去重」实现，`4 ≤ card` 定理化。至此 T1 两件各占一侧——上界（§250 次数封顶 ＋ 三档模板）、下界（§251 证书）。剩余缺口收敛为**一条缺失引理**：Rolle 或其等价（`exists_deriv_eq_zero`／`Polynomial.exists_root_derivative_between`／`exists_hasDerivAt_eq_slope`，两批探针实测均 unknown）。缺它的直接后果是**谷底最小值不可证**，于是「2 档」「0 档」仍空白——S3 的三档判决到此只有 1/3。**T1 不划掉**；若后续在 Mathlib 其它包找到可用 MVT，应列为 T1 的第一优先复检项。


**第 304 批对 T1 的更新**：第 303 批「Rolle 仍缺」一句**已被推翻**——`exists_deriv_eq_zero`（Rolle）与 `exists_hasDerivAt_eq_slope`（MVT）都在 `Mathlib.Analysis.Calculus.Deriv.MeanValue` 内，第 302 批的 `unknown constant` 来自窄 import。本条把两者落到多项式上（§252，`MUFPF.RollePoly`），并给出「端点异号 ＋ 开区间无临界点 ⟹ 恰一根」。缺口因此改写为**三次式临界点的有理夹逼**：`g'(u) = 4u³ − 3e u² − 2u + e` 的三个实根（`e = h` 时 `u = −0.693228193 / +0.060777215 / +0.723957329`，即 `t = 0.306771807 / 1.060777215 / 1.723957329`）须逐个夹进有理区间，再用 §252 的唯一根定理把 `q₁`、`q₂` 夹成有理区间。**T1 仍不划掉**，但性质从「工具缺失」降为「工作量」。

**第 305 批对 T1 的更新**：第 304 批留下的「三次式临界点的有理夹逼」已机检（§253，`MUFPF.CubicCritical`，290 行／25 theorem／0 sorry／0 warning）：三个实根被夹进 `(−3/4,−2/3)`、`(1/17,1/16)`、`(5/7,3/4)`，且 `card = 3`、区间外无根（`no_root_outside_brackets`）。`e` 的窗压到 `[3/25,1/8]`，原因是中段两端符号的恒定区只有 `(287/2431, 127/1012)`；越界 `e ∈ (0.126,0.30]` 200 例全失效，说明窗是真边界。**T1 仍不划掉**：剩余件是「谷值夹逼」——临界值降次为关于 `u` 的开口向下二次式（§253.5，尚未入 Lean），再由区间端点取界，才谈得上 2 档／0 档。

**第 306 批对 T1 的更新**：剩下的「谷值夹逼」已机检一半（§254，`MUFPF.CriticalValley`）：临界值降次式不再是草稿——`4g − Q = (u − e/4)⋅g'` 是**无条件恒等式**（余式 0），于是 `g'(r) = 0` 时 `4g(r) = Q(r)`，而 `Q` 是开口向下的抛物线，在三个分区上各是单调的（左段只需 `e > 0`，中段与右段用 `e ∈ [3/25,1/8]`），故 `g(r)` 被端点值夹住。得到 `q₁ ∈ (0.273369, 0.339081)`、`q₂ ∈ (0.201128, 0.224698)`。**两点限制**：(i) 这两个数是 `e = h` 的数值取值，Lean 侧只到符号形式（`Q(端点)` 是 `e` 的有理式），代入 `h` 还差 `√3 ∈ (1.7320508, 1.7320509)` 这步区间套；(ii) 区间偏粗（宽 `0.0657`／`0.0236`），要到 `1e-4` 级需在分区内再切子区间并逐点判 `P` 的符号。**T1 仍不划掉**：剩余件是「区间细化」与「把 `q` 的窗口接到混型四次式的根数上」两步。

**第 307 批对 T1 的更新**：`e = h` 的实例化已完成（§255，`MUFPF.ValleyAtH`）：`√3 ∈ (1.7320508,1.7320509)` ⟹ `h ∈ (0.1220084666,0.1220084834)` 且在可用窗内；六个端点 `Q(h,·)` 各得五位窗，从而 `q₁ ∈ (0.2733,0.3392)`、`q₂ ∈ (0.2010,0.2248)`、中段极大 `∈ (0.00366,0.00374)`，并给出 2 档窗口 `q ∈ (0.2248,0.2733)`。**限制**：(i) 窗宽 `1e-4`，由 `√3` 的两位区间决定；(ii) 越界反证显示 `e ∈ [0.118,0.126]` 内 4/200 例六窗同时成立，故这些窗**不是 `h` 的判定器**，只是数量级窗；(iii) 窗口两侧余量仅 `1.02e-4`／`6.9e-5`，不能再收紧末位。**T1 仍不划掉**：剩「区间细化」与「档位接驳」两步。

**第 308 批对 T1 的更新**：档位接驳的**第一层**已机检（§256，`MUFPF.BandRoots`）：`F(t) = t(t−1)(t−2)(t−(1+e))` 与谷形读数由平移同一性钉死；`q>0` 时 `t<0`、`1<t<1+e`、`t>2` 三处无根；整窗临界值界 `q₁ ≥ 0.2725`、`q₂ ≤ 0.22565`；`e ∈ [3/25,1/8]`、`q ∈ (0.226,0.2725)` 时 `(0,1)` 内**至少两根**（`0 < t₁ < 1+r₁ < t₂ < 1`）。**仍未做**：恰两根（Rolle 或三段单调）、0 档（`q > q₁` 零根，须 Fermat 求 `(e,1)` 上全局下界）、4 档（`q < q₂`）。故 T1 仍不划掉。

## 5. 冻结十六条

冻结不是废弃。解冻条件单一：**某条被提升为判据、或某个物理目标明确需要它**。否则不动。

| 编号 | 条目 | 不做的后果 | 来源 |
| --- | --- | --- | --- |
| F1 | §219.7 边界一：退化尺寸（`m`／`n` 为 0 或 1 的混合块） | 无 | §219.7 |
| F2 | 特征 2 平凡化判据（`F₂` 上 `2 = 0` 使 `2·` 形式两边恒零） | 无 | §219.7 |
| F3 | `n = 0` 的 `e₂`／`e₃` 退化单列定理 | 无（数值 E 组 24 条已全过） | §225.9②、§226.10.5 |
| F4 | §210 点值→`charpoly` 抬升只做 2+2 | 无 | §210 |
| F5 | §208 反方向未做 | 无 | §208 |
| F6 | §209「错位」无完整分类 | 无 | §209 |
| F7 | `ZMod 4` 只是「有零因子可失败」，非充要 | 无 | §211 |
| F8 | §213 只审 `ZMod 1` 与 `Fin 2` | 无 | §213 |
| F9 | §214 只做 `Fin 0` 与 `ℚ` | 无 | §214 |
| F10 | §216 只做素数域 | 无 | §216 |
| F11 | §217 只判「点值恒零」一种约束 | 无 | §217 |
| F12 | §218 四格闸门只证 `det ≠ 0`，不复算 `κ` | 无 | §218 |
| F13 | 特征 2 ⟹ `K` 是 `F₂`-向量空间 | 无 | 早期 GRID |
| F14 | `dite` 单一等式 | 无 | 早期 GRID |
| F15 | §165 三条 `if (2:K)=0` 式改写为类型级 | 无 | §165 |
| F16 | `gtag → tagR/tagC` 加粗映射写成定理；§137.7-5 逐轨读出表 | 无 | 早期 GRID |

十六条的共同点：每条都已在某处给出实例或数值，缺的是「一般化」这一步；而一般化后的结论不参与任何物理读数的计算。

## 6. 本体缺口两条：公设化负债表

这两条 Lean 承接不住，因为缺的不是证明，是一个生成机制。二选一（内生／公设化）只能由用户裁决，本文件只记账。

| 编号 | 缺口 | 现状 | 公设化后的后果 |
| --- | --- | --- | --- |
| B1 | `√3` 的内生来源与生成链本体 | §200 已把清偿义务降阶为「一个数」；§228 起 `√3` 被证明只进迹；**第 309 批归并（§257）**：`√3 = √N_active`（`N_active = k_max − 静默 = 3`）的**算术**部分已机检，剩余缺口与 B2 合并为同一点 `N_active = 3` 的范畴层推导（S2，`generative_chain_map.md` L2024 明载未形式化）；**第 310 批（§258）**：`√3 = √(b² − 1)`，与 B2 同源于幂基 `b`，共同剩余项再降一级为 `b = 2`（S202 观察级语义登记，无定理）；**第 311 批（§259）**：S202 登记判为平凡（任何伴随都有 η/ε），共同剩余项再上移一级为 `catOrder = 4`（为何时空 4 维），链已到边界；**第 312 批（§260）**：三把锁（A／B／C）均收敛到 3 但**不独立**，共享唯一承重前提「`k_max` 是 2 的幂」；去掉该前提后 `2(N+1) = n² − 1` 有 13 组解（次解 `(11,5)`），锁失效；该前提在库内是 `def` 非定理，Mathlib 无 Clifford 维数定理，故剩余项精确定位为「`k_max = 2^D` 的定理级来源」 | 所有含 `√3` 的读数转成「条件于 B1 公设」的结论：2+2 纯标量 `−(2+√3)/3`、1+3 单通道 `−2(1+h)`、§207 第四格 `−157/630 − √3/18`、2+1 载体 `tr = 3 + h` |；**第 313 批（§261）**：`k_max = 2^D` 的定理级来源已补——`CliffordDimTheorem.finrank_clifford` 机检 `finrank (CliffordAlgebra Q) = 2^D`（经 `equivExterior` 绕开 PBW），`finrank_even` 机检偶部 `= 2^(D−1)`，`D = 4` 时即 `16` 与 `8`。故 `k_max` 不再是独立公设，而是 `D` 的函子像；剩余缺口收缩为「`D = 4` 无来源」一条。**不结清**：本批只把缺口的形状改小，未给出内生生成链。；**第 314 批（§262）**：`N_active = f − 1` 由生成方程 `f² = 2^f` 在 `f ≥ 3` 上锁定为 3（`selfref_forces_active`），且 `f` 与 Clifford 偶部维数 `8` 首次同链（`end_to_end_even`）；生成方程本身仍是前提，故本格状态为「算术已闭合、方程形式待裁决」；**第 315 批（§263）**：号差型已落地（`lorQ`、Gram `det = −1`、四向非迷向、16／8），但 `det` 只把负项数限到 `{1,3}`，`(3,1)` 是同 `det` 的反例，故「时间维 = 1」在号差层仍是命名；仅凭 `q − p = b` 与 `p + q = f` 联立才得 `(1,3)`，而 `q − p = b` 无来源（本批新暴露的第三段）；**§263.9 补强**：`(1,3)` 与 `(3,1)` 的非同构已机检（`no_perm_13_to_31`），故该段是实质缺口而非命名问题；**第 316 批（§264）**：`q − p = b` 与 `b = 2` 等价（`sig_gap_eq_powers_iff_powers_two`，180 行／14 theorem／0 sorry／0 warning），号差分配不再是独立公设；本行剩余项回到「`f = 4` 生成方程 ＋ `b = 2` 幂基」两项，条目数仍为 2，本批**仍不结清**
| B2 | `tr(BC) = 12` 的内生来源 | §207 搬运常数；§220 取 `B = 3J`、`C = J`；Lean 侧无来源定理；**第 309 批归并（§257）**：`12 = N_active(1 + N_active)` 的算术部分已机检，且 `n(1 + n) = 12` 在 ℕ 上**唯一解 `n = 3`**（`coupling_unique`）；但 `B = 3·J` 的**形状**仍无来源，剩余缺口与 B1 合并为同一点；**第 310 批（§258）**：`12 = N_active(1 + N_active) = b²(b² − 1)`，与 `b⁴ − b²` 是同一式；**第 311 批（§259）**：`k_max = 2^(catOrder−1)` 的定理级来源是 Clifford 基子集计数（`2^n`），取半 ⇔ 指数减一；**第 312 批（§260）**：`k_max = 2^D` 是 B1／B2 与 A／B／C 三把锁**共同的**唯一承重前提，Mathlib `CliffordAlgebra/` 14 文件检索 0 命中，闭合路径只剩自建 Clifford 维数定理 | `B = 15`、`q = 225`、`14400 = (k_max × B)²`、`g_p/2 = 40217/14400` 整条链转成条件结论 |；**第 313 批（§261）**：`k_max = 2^D` 已定理化（`CliffordDimTheorem.finrank_clifford`），偶部 `= 2^(D−1)` 亦机检（`finrank_even`），`D = 4` 给出 `k_max = 8`。`12 = N_active(1 + N_active)` 的算术与 `N_active = 3 ⟸ k_max = 8` 的算术因此在形式上更顺，但 `B = 3·J` 的**形状**仍无来源，且 `D = 4` 本身未导出。**不结清**。；**第 314 批（§262）**：`N_active = f − 1` 由生成方程 `f² = 2^f` 在 `f ≥ 3` 上锁定为 3（`selfref_forces_active`），且 `f` 与 Clifford 偶部维数 `8` 首次同链（`end_to_end_even`）；生成方程本身仍是前提，故本格状态为「算术已闭合、方程形式待裁决」；**第 315 批（§263）**：号差型已落地（`lorQ`、Gram `det = −1`、四向非迷向、16／8），但 `det` 只把负项数限到 `{1,3}`，`(3,1)` 是同 `det` 的反例，故「时间维 = 1」在号差层仍是命名；仅凭 `q − p = b` 与 `p + q = f` 联立才得 `(1,3)`，而 `q − p = b` 无来源（本批新暴露的第三段）；**§263.9 补强**：`(1,3)` 与 `(3,1)` 的非同构已机检（`no_perm_13_to_31`），故该段是实质缺口而非命名问题；**第 316 批（§264）**：`q − p = b` 与 `b = 2` 等价（`sig_gap_eq_powers_iff_powers_two`，180 行／14 theorem／0 sorry／0 warning），号差分配不再是独立公设；本行剩余项回到「`f = 4` 生成方程 ＋ `b = 2` 幂基」两项，条目数仍为 2，本批**仍不结清**

负债的量化口径：一旦两条公设化，σ_score 可算性仍是 0/8 中的 0 —— 公设化不产生预测值，只是把「无源」改成「有账」。

第 309 批归并后的读法：两条负债的共同剩余项只有 `N_active = 3` 一项；若它被内生解决，B1、B2 同时消账；若它被公设化，则 B1、B2 合并为**一条**公设而非两条——负债条目数由 2 降为 1，但 σ_score 可算性仍不变（仍是 0）。

第 310 批降级后的读法：共同剩余项继续上移一级，从 `N_active = 3` 变成幂基 `b = 2`。两者都是「一个数」，区别只在后者有语义登记而前者没有；**这不改变负债条目数**（仍 2 条），也不改变「若内生解决则两条同时消账、若公设化则并成一条」的判定结构。第 311 批再降级后的读法：剩余项已从 `b = 2` 上移到 `catOrder = 4`，而这一格是本链的边界——`1 + 3 = 4` 里的「3」在库里是登记不是定理，S149 亦判「为何 `N_gen = 3`」未闭合。因此后续若继续沿此线推进，唯一有内容的动作是攻「时空维 4」，而不是继续在常数表上做算术。此前一条仍然成立的判断是：

真正新增的可操作项只有一条：`N_active = 3` 与 `k_max = 8` 已由 `kmax_two_power_unique` 唯一锁定，而这条锁定**不依赖 `b` 的来源**——即便「为何 `b = 2`」永远不证，这两个数也不再是两条独立输入。
这是可审的状态，不是可发表的状态。

第 312 批定位后的读法：剩余项停在 `catOrder = 4` 之后，本批进一步确认「4」没有第二条独立证据。三条锁看起来是三路收敛，实际共享同一个前提 `k_max = 2^D`；把该前提抽掉，`2(N+1) = n² − 1` 立刻给出无穷族（13 组在 `N < 400` 内），锁完全失效。因此「多重锁定 ⇒ 结论稳健」这类读法在本链上不能用。剩下的动作只有一个，而且是纯技术的：在 Lean 里证 Clifford 维数定理 `finrank = 2^(p+q)`，或至少证「子集乘积构成基」（PBW）。这块工作量大于本轮任何一批，Mathlib 无现成桥梁，须先登记为独立开口，不与 G4 混记。

第 313 批定位后的读法：第 312 批写下的「剩下的动作只有一个——在 Lean 里证 Clifford 维数定理 `finrank = 2^(p+q)`，或至少证 PBW」只完成了前半，且实现路径与当时设想不同：不需要 PBW，也不需要专门证维数，只需把 `equivExterior` 与外部代数的基指标接上。这一条已在 §261 机检（`finrank_clifford`），偶部取半亦已机检（`finrank_even`）。故 `k_max = 2^D` 这一格从「公设」变成「定理」，剩余项收缩为单一的 `D = 4`。**负债条目数不变（仍 2 条）**：B1、B2 的账并不因这一格变定理而消，因为二者要求的是内生生成链，而 `D = 4` 仍无来源。可审口径因此改为：`k_max` 不再是缺口，`D` 是。

第 314 批位移后的读法：第 313 批把剩余项收缩为单一的 `D = 4`，本批把这一格再上移一级——`D` 不再是自由整数，而是生成方程 `f² = 2^f`（`f ≥ 3`）的唯一解。于是 B1、B2 的共同剩余项从「`catOrder = 4` 这个数字」换成「生成方程的形式」。这不是清偿：方程本身是前提，其语义动机（自指）是框架解释。但它改变了负债的**性质**——原来挂着一个物理侧的数字，现在挂着一条框架自己声称属公设的一元方程。若用户裁决「接受生成方程作公设」，则 B1、B2 合并为**一条**公设（条目数 2 → 1）；若要求生成方程也内生，则缺口回到 §209 L18822 的 `B = 3·J` 形状问题。本批不代拍。（**第 315 批补强后「合并为一条公设」失效**，见下段。）

第 315 批位移后的读法：第 314 批把剩余项从「`D = 4` 这个数字」上移到「生成方程 `f² = 2^f` 的形式」，本批接着把 §262.8 那条「`stdQ` 不是号差型」的边界补掉，结果是**负债的性质再变一次**：原来隐含的假设是「号差型一构造出来就自然有 1 个时间维 + 3 个空间维」，本批证明该假设不成立。`det = −1` 在 4 维下有两个解 `(1,3)` 与 `(3,1)`（`det_minus_one_not_unique`），维数 16／8 对二者相同（`dim_independent_of_signature`），所以非退化判据与维数判据**都挑不出时间轴**。能挑出的只有迹，而迹是号差的定义式。

于是 B1、B2 的共同剩余项在号差这一层分裂为**两段而非一段**：`f = 4`（§262，生成方程，公设级）已闭；`f − 1 = 3`（由 `f` 派生）已闭；新增的第三段 `q − p = b`（号差正负维数之差 `=` 幂基）**无来源**。这一段是本批唯一的新开口，已列 §263.8 第 1 条。**负债条目数仍 2**——因为 `q − p = b` 与生成方程同属「框架自认属公设的那一层」，尚未到「能否内生」的判定。

第 315 批补强后的读法：补强段把「`(1,3)` 与 `(3,1)` 是否只是命名不同」这个疑问彻底排除——两者在二次型层**确实不同**（迹 `−2` 对 `+2`，且置换不改迹），所以第三段 `q − p = b` 不是「命名偏好」问题，而是**有实质内容的、必须在框架内找到来源或宣布为公设**的一条。这让第 315 批的裁决项变得更硬：用户若接受生成方程 `f² = 2^f` 作公设，仍需单独面对 `q − p = b`——它不由生成方程派生，也不由 `f − 1 = 3` 派生。故「B1、B2 合并为一条公设」的乐观读法（第 314 批位移后的读法末句）在补强后**不再成立**：公设至少是两条（生成方程 ＋ 号差分配律），除非另有发现把二者接上。本批不代拍。

第 316 批后的读法：本批把「第三段 `q − p = b`」从负债表里摘了出去——它不是新公设，与幂基 `b = 2` 等价（§264，`sig_gap_eq_powers_iff_powers_two`）。于是 B1、B2 的共同剩余项**回到两项**：`f = 4`（生成方程 `f² = 2^f` 的形式）与 `b = 2`（幂基，§259 的开放项）。条目数不变（仍 2 条），但第 315 批补强段末句「公设至少是两条（生成方程 ＋ 号差分配律）」这一读法被**订正**：号差分配律不再是公设候选，只剩「生成方程」与「幂基」两条。需注意 `timeLayerDim := 1` 仍是 `def`，本批没有把它升为定理，也没有把它计作第三条负债——它与 `f = 4` 的关系是「给定 `f` 后号差的分配方式」，不是独立生成项。


第 317 批后的读法（2026-12-08）：本批不结清 Lean 缺口，而是把「4 从哪来」的口径重排为**两段式**，并落第一个可机检接口。

口径裁决（用户已接受，非助手代拍）：`4` **不是**从范畴结构推出。三条判否证据已机检：① `Sp` 非严格 4-范畴（`SpFiveLayer` L33 ＋ `SpTowerWitness` L110/L126 非退化见证，`CatOrderIsTimeOnly` L20）；② 全范畴右伴随不存在（`RAP5a` L467），子范畴 `DIm ⊣ RIm` 中 `R` 仅取 `src`（L110）、`DR_iso`（L145）为 `rfl` 级；③ `Cardinal.cantor : a < 2^a` 判死幂集结构不动点。故范畴只承担「定界」与「分类」，不承担「取值」。

剩余项重述（条目数仍 2，未新增）：

- 项 1 由「生成方程 `f² = 2^f` 的形式」改述为「`d_H = ln 15` 经取整落到 3」这一**离散化判据**：`⌈·⌉` 是物理输入，`SpectralBridgeDimension.dimOfDensity_critical` 已把敏感度写成定理（`2 ↦ 2`、`3 ↦ 3`、`65/24 ↦ 3`）。生成方程的算术面（`2^(f−1) = 8`）第 314／316 批已闭合。
- 项 2 不变：`b = 2`（幂基），无内生来源。

历史回扫结论（§265.2，实据）：原始理论（`分形谱去递归理论框架.md`）的不动点是 Schröder 方程 `σ ∘ φ = λ σ` 的标度不动点（L103–107、L125–135），自相似是函数方程（L61），去递归是「迭代 → 谱」（L113–151）；`N_active`／层数是后期新加（第 41 批 `sp_consistency_order_preresearch.md` L5505 判定早期 8 份文档命中 0）。命名演化：`8aed34f` 由「通用不动点分形谱范畴框架」改为「元通用不动点函子范畴框架」。

本批产出：`SpectralBridgeDimension.lean`（132 行／13 theorem／1 def／0 sorry／0 warning），模块档 3171 jobs、库根档 0 error／10 warning（基线不变）；审计 `MODULES=651 / CLOSURE=487 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`，声明量 `7968 theorem / 622 lemma / 942 def`（`noncomputable def dimOfDensity` 按行首口径不入 `def` 列）。数值证伪 `v317.py` 全过（`exp_add` 残差 3.55e-14、`log 15 = 2.70805020110221`、`ceil = 3`）。

本批**不结清** B1／B2：它把剩余项从「方程形式」改述为「取整判据」，并把「必须从范畴长出 4」这一要求判为不可满足。

第 318 批后的读法（2026-12-08）：本批把两段式的第一段补上一格。

`d_H = ln 15` 此前只是数值。本批给出来源：均匀相似 IFS 的 Moran 方程 `n c^d = 1`，在 `c = e^{-1}`、`n = 15` 下解出 `d = ln 15`（`moran_uniform_iff`、`moran_ln15`）。同时 `σ ∘ φ = λ σ` 的相似映射档已机检：单项解标度 `λ = a^k` 是**等价**判定（`schroeder_monomial_iff`），解空间对加法封闭、对乘法封闭且标度相乘（`schroeder_add`、`schroeder_mul`，即特征指数可加）。

新入账的定量边界：`⌈ln n⌉ = 3` 对 `n ∈ [8, 20]` 全部成立（`ln 8 = 2.0794`、`ln 20 = 2.9957`，窗口宽 0.9163），故 **维数 3 不鉴别 `n`**。`n = 15` 只能由 `σ⁻¹ = 3 × 5` 独立给定，不能由维数反推。这条把「取整是物理输入」从原则变成定量事实，也使 B1／B2 剩余项 `b = 2` 的不可省性更硬。

B1／B2 仍不结清、条目数仍 2；第一段由「取整判据」单点扩为「Moran ＋ 取整」两格。模块 `SchroederKoenigs.lean`（135 行 / 12 theorem / 0 sorry / 0 warning）；模块档 3172 jobs；库根 0 error / 10 warning（基线）；审计 `MODULES=652 / CLOSURE=488 / ORPHANS=164 / SORRY_LINES=0`，声明量 `7980 theorem / 622 lemma / 942 def`；库根 471 行 / 448 imports。

第 319 批后的读法：本批补上一般 Koenigs 的前二阶系数。

§266 只给单项共变档（`φ(x) = a x`、`σ(x) = x^k`），缺口是 `b ≠ 0`。本批取 `φ(x) = a x + b x²`、`σ(x) = x + s₂x² + s₃x³` 做二阶截断：二阶方程 `b + s₂a² = a s₂` ⟺ `s₂(a² − a) = −b`（分母非零需 `a ∉ {0,1}`），三阶 `2s₂ab + s₃a³ = a s₃` ⟺ `s₃(a³ − a) = −2s₂ab`（分母非零需 `a ∉ {0,1,−1}`），联立给乘法闭式 `s₃(a³ − a)(a² − a) = 2b²a`（即 `s₃ = 2b²/((a² − a)(a² − 1))`）。单位根崩塌档：`a² = a` 时二阶方程退化，非线性 φ 必须 `b = 0`——Koenigs 前提 `φ'(0) ≠ 0` 从口头条件变成可判否方程。

本批最重要的诚实项：**截断不是解**。见证 `a = 2、b = 1` 给 `s₂ = −1/2、s₃ = 1/3`，`x⁴` 残余 `= 7/2 ≠ 0`（机检 `koenigs_truncation_not_exact`）。故本节只给形式系数匹配，收敛性与整体存在唯一（真正 Koenigs 定理）仍不在机检范围。§266 的诚实边界第 1 条由「一般 Koenigs 未覆盖」收窄为「收敛性与高阶未覆盖」。

数值证伪 `v319.py`（种子 3192026）六通道 6693 项全过；首轮 3 项 FAIL 全因 `a → 1` 时 `a³ − a → 0`、巨数相减造成灾难性抵消，排除 `|a − 1| < 0.05` 邻域后 0 FAIL——该邻域正是 §267 所述代数奇异点的数值投影。

B1／B2 仍不结清、条目数仍 2。变化在第一段的一般档：`b ≠ 0` 的前二阶系数由「未做」变为「已机检（截断档）」。`b = 2` 与 `n = 15`、`c = e^{−1}` 的来源本批不生成，账本不动。

增补（可积档）：`a = 2、b = 1` 有非截断精确解 `σ = log(1+x)`、`φ = 2x + x²`、`σ ∘ φ = 2σ`（`koenigs_log_phi_two`），形式系数恰为 `sₙ = (−1)^{n+1}/n`；逐阶残余 `x⁴ = 7/2`、`x⁵ = −6`、`x⁶ = 31/3` 均非零，四阶一般式 `s₄(a⁴ − a) = −(s₂b² + 3s₃a²b)`，四阶分母只需 `a ∉ {0,1}`。精确有理数证伪 `v320b.py` 1922 项全过（2–6 阶残差严格 0、7 阶残余非零）。这使「截断不是解」从否定命题升级为「有限截断永不成解、精确性只来自无穷级数」的对照结论；可积档外仍无精确解证据（log 属超越函数，不在分形谱 RKHS 类）。

模块 `KoenigsRecursion.lean`（增补后 233 行 / 29 theorem / 0 sorry / 0 warning）；全库 4194 jobs / 0 error / 10 warning（基线）；审计 `MODULES=653 / CLOSURE=489 / ORPHANS=164 / SORRY_LINES=0`，声明量 `8009 theorem / 622 lemma / 942 def`；库根 472 行 / 449 imports。

第 320 批后的读法：本批把上节留下的两条开口换成一般命题，不新增物理内容。

1) `a = -1` 退化档补完。二阶在 `a = -1` 处良定、唯一解 `s₂ = −b/2`；三阶在同档退化为 `s₂b = 0`，两式联立强制 `b = 0`（`minus_one_obstruction`）。结论比 §267 的「排除 `a = -1`」更强：不是三阶分母为零算不出 `s₃`，而是 `a = -1 ∧ b ≠ 0` 时二阶与三阶同时不可满足、任何形式解都不存在；三阶方程是任何解的必要条件，故此项不受「只做到二阶截断」限制。Koenigs 前提的代数投影由此分成两层——`a = 1` 一阶就崩（`λ = 1` 不是标度），`a = -1` 一阶给 `λ = -1`（是标度）但非线性项没有相容解。

2) 逐阶唯一性一般化。任意 `m`，`a^m ≠ a` 时 `c + sₘa^m = a sₘ` 的 `sₘ` 唯一（`coeff_unique`）；证明只用 `(sₘ − sₘ')(a^m − a) = 0` 与 `mul_eq_zero`，与 `c` 的具体形式无关。形式解在每一阶只有「唯一」或「分母为零」两种情形，不存在第三种。这替换了 §267 靠 n ≤ 6 见证值建立的印象。

3) 奇异档刻画。`a^m − a = a(a^(m−1) − 1)`（`pow_sub_factor`）；`a ≠ 0` 时 `a^m = a ⟺ a^(m-1) = 1`（`singular_iff`），分母零点恰是 `a^(m−1) = 1` 的实解集（`m` 奇只有 `1`，`m` 偶加 `−1`）。逆否式 `coeff_denominator_ne` 可直接供后续阶当分母判据。这条把 §267 的分母因子结构（二阶 `a(a−1)`、三阶 `a(a−1)(a+1)`、四阶 `a(a−1)(a²+a+1)`，四阶只差 `±1` 因 `a²+a+1 > 0`）恒等式化。

诚实项：本批是纯形式侧。`b`（`φ` 的二阶系数）在 MUFPF 内仍无物理来源，「`a = -1` 无解」不排除任何框架取值——框架只用到 `a = φ'(0)` 这一档标度，`b = 2` 的幂基取值另在 §266／§267 标价。此项不该被读成「框架排除 `a = -1`」。收敛性与整体解唯一仍不在机检范围（Mathlib 无复动力系统 Koenigs 基建）。

数值证伪 `v321.py`（种子 3212026，`Fraction` 精确有理数）五通道 2204 项全过：逐阶唯一性与闭式 `s = −c/(a^m−a)` 逐一相等、`a = -1 ∧ b ≠ 0` 无解、`a = -1 ∧ b = 0` 得 `s₂ = 0`、`a^m = a ⟺ a^(m−1) = 1`、因式分解 `m = 1..8`。全为精确零／精确判否，无容差。

模块 `KoenigsUniform.lean`（124 行 / 10 theorem / 0 sorry / 0 warning）；库根 473 行 / 450 imports；全库 4195 jobs / 0 error / 10 warning（基线）；审计 `MODULES=654 / CLOSURE=490 / ORPHANS=164 / SORRY_LINES=0`，声明量 `8019 theorem / 622 lemma / 942 def`。

B1／B2 仍不结清、条目数仍 2；`b = 2`、`n = 15`、`c = e^{−1}` 的来源本批不生成，账本不动。

第 321 批后的读法：本批不清开口，清的是「假开口」。

`RAP5a_explicit_adjunction.lean` 里四条以 `True` 命题加 `trivial` 证明的「登记式定理」已全部降为文档块：`DFunctor_full_open`、`SpImD_carries_Image_witness`、`SpImD_morphisms_are_RecHom_only`、`SpImD_is_unique_full_decomposition`。它们不是 sorry（`SORRY_LINES=0` 一直干净），但 `True` 不携带信息、不能被下游引用，却以 theorem 名义计入声明量——属于「登记式收尾」，与既定纪律相违。

四条的实际身份：①第一条的真命题早机检为否（`D_not_full`、`no_bijection_homSp_homRec`），空壳把「已判否」包装成「未定」；②第二条是 `SpImD` 字段投影的直接展开（`E.src` / `E.tgt` / `E.conn`），无可证内容；③第三条的真命题版本已机检（`DIm_full`、`DIm_faithful`）；④第四条是**未做的证明**（需两互逆函子 + 三角恒等式），被写成空壳。第④条此后按开放项处理，**不再以定理形式出现**。

机检影响：声明量 `8019 → 8015 theorem`（−4），`622 lemma` / `942 def` 不变；`MODULES=654 / CLOSURE=490 / ORPHANS=164 / SORRY_LINES=0` 全部不变（改的是既有闭包模块内部，不新增文件）；全库 4195 jobs / 0 error / 10 warning，warning 条数不变，但 `RAP5a` 的 `haveI` linter 位置由 L413 移到 L417（删 4 行、插入 4 行说明）。

读数订正：此后任何批次的 theorem 增量都以 **8015** 为基线，不再以 8019 读；`basic 10 warning` 的「位置固定」表述对本条改为「同一 warning，行号随编辑位移」。

新登记开放项：`SPIMD_EQUIV_UNIQUENESS` —— SpImD 作为「使 D full 分解的子范畴」的等价唯一性（两互逆函子 + 三角恒等式），未构造，需在 `AdjunctionAnchor.lean` 侧处理 universe 问题。

B1／B2 条目数仍 2；`b = 2`、`n = 15`、`c = e^{−1}` 来源本批不生成，账本不动。

### 第 322 批后的读法（2026-12-10）

本批两件事，一件进主线、一件补开口。

**进主线**：`KoenigsPow.lean`（148 行 / 12 theorem / 1 def / 0 sorry / 0 warning）建起 Koenigs 系数链的**幂展开工具层**——`(phiP a b)^k` 的展开式与系数闭式（`k ≤ n ≤ 2k` 时 `b^(n-k)·a^(2k-n)·C(k,n-k)`，两侧为 0），并自建两条 Mathlib 缺失的系数引理（`X^e * C s₀` 的系数、单项式乘自然数标量的系数）。数值证伪 37048 项 / 0 失败。审计真值：`MODULES=655`／`CLOSURE=491`／`ORPHANS=164`／`MISSING_OLEAN=1`／`SORRY_LINES=0`，声明 `8027 theorem / 622 lemma / 942 def`，全库 4196 jobs / 0 error / 10 warning（基线十处未动）。

**补开口**：第 321 批第 9 号开口（「未全库扫同类空壳」）本批补做。`: True :=` 字面扫描命中 **58 处 / 30 模块**（清单与四分类处置原则见 `inverse_constraint_audit.md` §270.7）。**未删任何一条**——58 条要逐条读上下文判定身份，按每批 8–10 条分批清理。新登记开放项 `TRUE_SHELL_SWEEP`。

**新暴露的裁决项**：声明量正则只认行首 `^def `，全库 1048 处 `noncomputable def`（另有 `abbrev` 107、`instance` 92、`private def` 2）**未计入 `def` 计数**，故「942 def」只是行首 `def` 子类。选项 (A) 保留口径、改标注；(B) 扩正则、历史序列整体跳变。本批未擅自动脚本，等裁决。

**下一批（323）的入口**：`Polynomial.comp` 展开桥 `sigmaTrunc.comp (phiP a b) = Σ_k C(s_k)·(phiP)^k`，桥成之后「截断残余通式」直接由本批的 `phiP_pow_coeff_mem` 逐项求和得出，不再需要 §267 的定点截断见证。

**第 323 批后的读法（2026-12-10）**

第 323 批（`KoenigsComp.lean`，143 行 / 9 theorem / 1 `noncomputable def` / 0 sorry / 0 warning）把第 322 批写下的「下一批入口」做完了：`sigmaTrunc` 与 `Polynomial.comp` 的桥全部自建（`comp_add'`、`comp_finset_sum`、`comp_C_mul_X_pow`、`comp_sigmaTrunc`、`coeff_comp_sigmaTrunc`；Mathlib 本环境无 `coeff_comp`／`comp_add`／`comp_mul`／`sum_hom`）。桥一成，残余连升两级：`coeff_residual_decomp`（`N+1` 次残余 = 逐阶贡献之和）→ `coeff_residual_general`（闭式 `Σ_{k<N, N≤2k+1} s_{k+1} · b^{N−k} · a^{2k+1−N} · C(k+1, N−k)`）。数值证伪 4344 例（随机 3000 ＋ 边界 144 ＋ 有理 1200，`Fraction` 精确，A/B 双路径独立）＋ `coeff_sigmaTrunc` 1500 例，全 0 失败。构建：单模块 3049 jobs / 0 error / 0 warning；同口径全库 4197 jobs / 0 error / 10 warning（基线十处未动）。审计：`MODULES=656`／`CLOSURE=492`／`ORPHANS=164`／`MISSING_OLEAN=1`／`SORRY_LINES=0`，声明 `8036 theorem / 622 lemma / 942 def`（行首口径），库根 475 行 / 452 imports。

**结构性收获（对后续批次的口径影响）**：残余通式表明第 `N+1` 项方程是未知 `s_1..s_N` 的**线性方程**（`b` 的指数 `N−k`、`a` 的指数 `2k+1−N`，有效 `k ≥ ⌈(N−1)/2⌉`）。这意味着「截断残余能否被吸收」从「求和是否为零」变成「一条线性方程的秩问题」——第 324 批应沿此推进，而不是继续逐阶枚举。

**仍未关闭的两层**：① `s_k` 的一般组合闭式（把 `σ∘φ = aσ` 的系数递推解成 `k` 阶通式）；② 截断残余的可解性判据（线性方程何时可被后续 `s` 吸收）。本批只关闭「给定 `s` 时的残余通式」这一层，两层仍计入开口。

**口径提醒**：`sigmaTrunc` 是 `noncomputable def`，按 §270.8 的口径 A 不计入 `def` 计数列；`def` 仍报 942，theorem 从 8027 → 8036（+9 = 本批九条）。

#### 第 382 批后的读法（2026-10-23 之后第二十三批，日期 2027-01-01）

**本批关闭了什么。** 命题 B 在 `n = 16` **闭合**。新建 `KoenigsCyclotomicAssembleSixteenth.lean`
（411 行 / 18663 字符 / 22141 字节 / 35 theorem / 0 def / 0 `noncomputable def` / 0 sorry / 0 axiom /
0 warning），把 381 的十五张非整除证书装成整链：`IsCoprime (X^k − 1) p16Q` 对 `k = 1 … 15` 逐档成立，
经 `coprime_pow_range_16` 收成全称口径，再经 `mapRingHom (algebraMap ℚ ℝ)` 提升到 `p16P`（落点由 `p16Q_map` 钉住）。
配套读数：`MODULES=715 / CLOSURE=551 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] /
SORRY_LINES=0`，声明 `9160 theorem / 622 lemma / 962 def`（theorem +35）；
单模块 3162 jobs / 115 s、库根 510 → 511 imports、全库 4256 jobs / 0 error / 10 warning（＝基线逐文件十处，
新模块 0 贡献）；独立复核 `v382_verify.py` `TOTAL_BAD = 0`。装配链至此六档齐全：
`n = 11`（369，`k ≤ 10`）、`n = 12`（372）、`n = 13`（373）、`n = 14`（376）、`n = 15`（379，`k ≤ 14`）、
`n = 16`（本批，`k ≤ 15`）。

**与 379 的差别只有一档，而这一档是结构上的第一次。** 骨架、引擎（`q` 提成变量）、判词、`ℝ` 端全沿用；
新增只有 `k = 15`，其因子集 `{1, 3, 5, 15}` 一次摘引 `Φ_1`、`Φ_3`、`Φ_5` 与 `Φ_15` 自己。
`15 = 3·5` 是装配链上**第一个非素数幂的非平凡阶**（`12` 之后第一个带两个不同素因子、且两因子都不是 `2` 的奇数），
故 `X^15 − 1` 的四个分圆因子**互不为链上彼此的倍数**，四个都是独立障碍 —— 与 `k = 14`（`{1,2,7,14}`，含 `2 = 2·1`）不同。
两处对钉式再验一次：`theorem = 2·d_max + 5`（本批 35，379 是 33）、判词顶层合取 `= 2·k_max + 3`（本批 33，379 是 31）；
下一阶 `n = 17`（`d_max = k_max = 16`）应得 `37` 与 `35`。摘引账：`Σ_{k ≤ 15} τ(k) = 45`（379 是 41），
单个 `Φ_d` 的进链次数恰是 `⌊15/d⌋`，故 `Φ_1` 进 15 次、`Φ_2` 进 7 次、`d ≥ 8` 的每个只进 1 次。

**可复用的三条收据。**
1. **装配层与障碍层的成本量级完全不同。** 本批单模块 **115 s**（3162 jobs），与 379 同量级，且与 381 的
   **1585 s** 相差 13.8 倍 —— 而两批项数只差 18%（93 项 vs 79 项）。差距全部来自障碍层的 `ring`
   （十五遍 93 项稠密恒等式），不在 `IsCoprime` 链上。推论：`n ≥ 17` 继续「一批一档」直推是安全的，
   装配批次便宜、障碍批次贵，排期应按此分配。
2. **`simp` 参数集必须按集合大小分支。** 十五档统一写 `Finset.mem_insert, Finset.mem_singleton` 会让
   `k = 1`（`Nat.divisors 1 = {1}`，单元素、无 `insert` 层）触发 `unusedSimpArgs`，本批首轮即因此
   得到 1 warning。改「单元素集只用 `mem_singleton`」后 0 warning。这条对 383 之后的同构批次直接照抄。
3. **复核脚本第四次「计数口径自伤」—— 一律先反查脚本。** `v382_verify.py` 首跑 `TOTAL_BAD = 1`，
   报 `theorem=35, expect 34`，错在脚本常量 `1 + DMAX + KMAX + 3`（漏数引擎与判词各一项）。
   累计四次同型：379／380「正则写法错」、381「`SRCS` 漏列本模块自身」、382「常量项式错」。
   纪律：`TOTAL_BAD > 0` 时先证明脚本对，再怀疑产物。

**口径提醒（不要越界引用）。** ① 命题 B（16）已闭合，但只到 `k ≤ 15 = n − 1`；`n ≥ 17` 全未涉。
② `Φ_16` **未造**，本批也不需要（`16 ∤ k` 对 `k ≤ 15` 恒成立）；它有 `properDivisors 16 = {1,2,4,8}`，
属 `n = 17` 那批。③ `IsCoprime` 是存在性，不给 Bézout 显式系数；`ℝ` 端只经 `mapRingHom`，
**不主张** `X^k − 1` 在 `ℝ` 上不可约。④ 381 的「商次高次系数为零集 `{4,8,9,12}`」与本批「非素数幂阶 15 的因子集
`{1,3,5,15}`」交集为空 —— 两个现象在 `n = 16` 这一阶互不解释，**只记录**。

**仍未做。** `P₁₇` 分子对象（383）；`p17Q` ＋ `Φ_16`（384，`d = 16` 是第一个 `2` 的幂且 `> 8` 的档）；`Φ_1 … Φ_15`
全称识别判决（`phi_ident_all_16` 只是汇总）；`Φ_16`／`Φ_17` 未造；命题 A 的 `a` 幂冗余在 `n = 13 … 16` 的复核
（347 只到 `n = 12`）；`§286` 递推通道的 Lean 化（自 370 起）；`p14P` ↔ `p14Poly` 转录钉（375 债第二半）；
`P_n(a)` 通项；「递推 ⇒ 闭式」的 Lean 归纳桥；`unitPart` 端 `Q₁₆` 的显式式；`Scratch198.lean` 去留裁决。
本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 381 批后的读法（2026-10-23 之后第二十二批，日期 2027-01-01）

**本批关闭了什么。** `n = 16` 的**障碍层**（半程）：新建 `KoenigsCyclotomicSixteenth.lean`
（2160 行 / 58986 字符 / 62556 字节 / 52 theorem / 0 def / 33 `noncomputable def` / 0 sorry / 0 axiom / 0 warning），
`p16Q : ℚ[X]`（93 项 / 次数 94 / 常数 1 / 缺 `a^1` 与 `a^93` / 首项 9694845）对 `d = 1 … 15` 十五档机检
`p16Q = Φ_d · 商_d + 余_d`（余非零且次数低于 `φ(d)`），故 `¬ Φ_d ∣ p16Q`；并新增
`Φ_15 = X^8 − X^7 + X^5 − X^4 + X^3 − X + 1`（`15 = 3·5`，`φ(15) = 8`）与两条机检
（`Φ_15 ∣ X^15 − 1`，余因子 `Φ_1 Φ_3 Φ_5`、次数 `1+2+4 = 7`；`Φ_15 = cyclotomic 15 ℚ`，`properDivisors 15 = {1,3,5}`）。
配套读数：`MODULES=714 / CLOSURE=550 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] /
SORRY_LINES=0`，声明 `9125 theorem / 622 lemma / 962 def`（theorem +52，lemma 与 def 不变；
`noncomputable def` 按口径 A 不入 `def` 列，实际 +33）。模块构建 3158 jobs（1585 s）、库根 509 → 510 imports、
全库 4255 jobs / 0 error / 10 warning（＝基线逐文件十处，新模块 0 贡献）。独立复核 `v381_verify.py` `TOTAL_BAD = 0`。

**与 378 的差别只有「阶」，没有「方法」。** 骨架、引擎、`maxHeartbeats 1000000` 顶置全沿用：对象双版（`p16P`／`p16Q`
＋ `p16Q_map` ＋ `p16P_eval_eq`）→ 新档 `Φ_d` 三件 → 逐档商余三件套 → 判词合取。四处随阶而变：① 档数 `14 → 15`，
`d = 15` 是唯一新档；② 项数 `79 → 93`，商次数一律 `94 − φ(d)`；③ 端点 `rem1_16 = 1307674368000 = P₁₆(1) = 15!`、
`rem2_16 = 259459200 = P₁₆(−1)`（与 380 的独立求值通道对上）；④ 判词 `15 + 3` 项。
**故意不做**：`Φ_16` —— 它只在 `k = 16`（`n = 17`）进链，按「一批一档」留到下一轮（与 378 只造 `Φ_14` 同理）。

**可复用的四条收据。**
1. **规模税分两级：心跳税与墙钟税。** 本批 93 项链式对象定义仍需 `maxHeartbeats 1e6`（与 378 同），但**没有再抬**；
   墙钟从 378 的 390 s 涨到 **1585 s**（项数只涨 18%、档数涨 7%，墙钟涨 4.06×）—— `ring` 对十五遍稠密恒等式的代价是
   **超线性墙钟**，不是心跳。下一批装配若直接对 `p16Q` 做 `Finset.prod_induction`，按此外推会落到半小时以上，
   **`q` 提成变量（373 的诊断）在本阶不是优化而是必需**。
2. **「0 warning」这条证据会被日志写法毁掉。** `… 2>&1 | Tee-Object -File L | Select-Object -Last 25` 只落下摘要行
   （117 字符），中间 warning 全被 `Select-Object` 吞掉；改成 `& lake build … *> L` 才数得出「10 warning ＝ 基线逐文件」。
3. **判词规模的生成前对钉式再验证一次**：`theorem = 6 + 3·d_max + 1`（本批 52，378 是 49）、
   `noncomputable def = 3 + 2·d_max`（本批 33，378 是 31）。下一档 `d_max = 16` 应得 `55` 与 `35`，可直接在生成前对钉。
4. **商项数的「少 1」四点不随 `n` 变。** `d ∈ {4, 8, 9, 12}` 的商次高次系数为零 —— 378（`p15Q`，79 项）与本批（`p16Q`，93 项）
   得到**同一集合**，而 `{4, 8, 9, 12}` 恰是 `d ≤ 15` 里非平方自由的四个。本批只写成**观察**，不升格为公式。

**口径提醒（不要越界引用）。** ① 本批只做到**障碍层**：`k ≤ 15` 的 `IsCoprime` 装配**未做**，命题 B（16）**未闭合**；
`Φ_16` 未造，故 `k = 16` 也未覆盖。② `Φ_15` 的识别是**单档**，`Φ_1 … Φ_15` 的整链识别判决仍不存在
（`phi_ident_all_16` 若要写只是**汇总**）。③ `p16Q` 的系数是 380 批 `p16Poly` 的**转录值**，两条桥只保证
`p16Q → p16P → p16Poly` 一致，仍**不是**「递推 ⇒ 闭式」的归纳桥。④ 余数只证非零、不证最小；余系数大小无结构含义。
⑤ `rem1/rem2 = 5040 = 7!` 在 `n = 15` 与 `n = 16` 两阶同值 —— **只记录**，不外推。

**仍未做。** `k ≤ 15` 装配（382，命题 B（16）的最后一格）；`Φ_16`（`properDivisors 16 = {1,2,4,8}`，`n = 17` 那一批）；
`Φ_1 … Φ_15` 全称识别；命题 A 的 `a` 幂冗余在 `n = 13 … 16` 的复核（347 只到 `n = 12`）；`§286` 递推通道的 Lean 化
（自 370 起）；`p14P` ↔ `p14Poly` 的转录钉（375 债第二半）；`P_n(a)` 通项；「递推 ⇒ 闭式」的 Lean 归纳桥；
`unitPart` 端 `Q₁₆` 的显式式；`Scratch198.lean` 去留裁决。本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 380 批后的读法（2026-10-23 之后第二十一批，日期 2027-01-01）

**本批关闭了什么。** `n = 16` 的**分子对象**成形：新建 `KoenigsSixteenth.lean`
（422 行 / 16735 字符 / 18883 字节 / 14 theorem / 1 def / 1 `noncomputable def` / 0 sorry / 0 axiom / 0 warning），
把 `s₁₆ · cDen a 16 = −1 · a^11 · b^15 · P₁₆(a)` 立成定理：`P₁₆` 93 项 / 最高次 94 / 常数项 1 / 系数全正 /
首项 9694845 ＝ `C₁₅` / 缺 `a^1` 与 `a^93`；`P₁₆(1) = 1307674368000 = 15!`（带前置 `−1` 即 `−15!`）、
`P₁₆(−1) = 259459200`、`cDen 2 16 = 12578879429466970868093213428115607552000`（＝ `cDen 2 15 × 65534`）、
`s₁₆(2,1) = −1/16`、`p(16) = 11` ⇒ 约简分母 `a^4 Q₁₆`（次数账 `120 − 11 = 109 = 4 + 105`）。
配套读数：`MODULES=713 / CLOSURE=549 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] / SORRY_LINES=0`，
声明 `9073 theorem / 622 lemma / 962 def`（theorem +14、def +1、lemma 不变）。模块构建 3149 jobs（186 s）、
库根 508 → 509 imports、全库 4254 jobs / 0 error / 10 warning（＝基线，逐文件一致，新模块 0 贡献）。
独立复核 `v380_verify.py` `TOTAL_BAD = 0`。

**相对 377 的实质增量只有「一阶」，而且只在这一阶的算术上，不在方法上。** ① 骨架全沿 377：14 theorem 一一对应，
`cDen_sixteen_eq` 一句 `simpa`、`hL` 降级、`field_simp`、`ring_nf`，没有一处换招。② 真正的变化是**四个数跟着阶走**：
`k` 范围 `8 … 14 → 8 … 15`（项数 7 → 8，`⌈16/2⌉ = 8`）、假设 `h1 … h14 → h1 … h15`、`cDen` 链 14 → 2 变 15 → 2、
`k = 8` 项的 `a` 幂首次为 0（因子串写成 `1 * b ^ 8`）。③ 结论上的新事实只有三条读数：`c₁₆ = −1`（`|c|` 回到 1 的首次）、
`p(16) = p(15) = 11`（偶数阶增量 0 的第 15 个连续阶）、`|P₁₆(−1)| = 259459200` 让 `|P_n(−1)|` 的偶／奇配对**开启第八对**。

**可复用的三条收据。**
1. **`import` 前缀与 `namespace` 前缀不是同一个东西。** 首版照 377 模板写 `import MUFPF.KoenigsFifteenth`，
   构建在最后一步报 `unknown module prefix 'MUFPF'`（110 s 白跑）；模块前缀必须是 `MUFPFormalization`，
   而 `namespace MUFPF.KoenigsSixteenth`、`open MUFPF.KoenigsFifteenth` 才是 `MUFPF`。跨批平移须把 `import` 段单列核对。
2. **`ring` 的规模税在 94 次稠密恒等式上只吃墙钟。** `s16_cleared` ＋ `s16_recur` 让单模块从 377 的 81 s 涨到 186 s，
   但**默认 `maxHeartbeats 200000` 仍够**（0 error / 0 warning），与 378 那种「79 项链式字面量超心跳、须抬到 1e6」是两种病。
   下一阶若项数过百，先按「项数 × 阶」估墙钟，别急着抬心跳。
3. **复核脚本的口径错要独立记账。** 本批 `v380_verify.py` 首跑 `TOTAL_BAD = 9`，九条全是脚本自己的：八条把
   `\(p8Poly a\)` 当正则（实际括号套整项）、一条把 ∏ 因子数按 `×2` 估（实际每个 `(a^k − a)` 只出现一次，应 `28`）。
   与 379 的 `∧` 计数错、`refine` 串错同型 —— **先反查脚本，再怀疑模块**。

**口径提醒（不要越界引用）。** ① 本批闭合的是 `n = 16` 的**分子对象**，命题 B（16）**未闭合**：`p16Q`、`Φ_15`／`Φ_16`、
十六档非整除、`k ≤ 15` 装配全未做；本批与 374、377 同一步位。② `−1` 是**前置系数**，`P₁₆` 本身系数全正（常数项 1），
故 `p16Poly_pos_of_nonneg` 才成立；引用 `−1·P₁₆(1) = −15!` 时必须带前置号，写成 `P₁₆(1) = −15!` 是错的。
③ `|P_n(−1)|` 序列本批续到 `n = 16`，与前表（`n ≤ 15`）**逐位一致**，说明两批对象口径相同 —— 但配对律在 `n = 16` 停摆，
**不得**外推为「第八对已成立」。④ 本批不产生新的物理读数、不涉裁决项。

**仍未做。** `p16Q`（93 项转录）与 `Φ_15`（次数 8，`15 = 3·5`，`properDivisors 15 = {1,3,5}`）／`Φ_16`（次数 8，
`properDivisors 16 = {1,2,4,8}`）；命题 A 的 `a` 幂冗余在 `n = 13/14/15/16` 的复核（347 只到 `n = 12`）；
`§286` 递推通道的 Lean 化（负债自 370 起）；`p14P` ↔ `p14Poly` 的转录钉（375 债第二半）；`P_n(a)` 通项；
「递推 ⇒ 闭式」的 Lean 归纳桥；`unitPart` 端 `Q₁₅`／`Q₁₆` 的显式式；`Scratch198.lean` 去留裁决。
本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 379 批后的读法（2026-10-23 之后第二十批，日期 2027-01-01）

**本批关闭了什么。** 命题 B（`n = 15`）**闭合**：新建 `KoenigsCyclotomicAssembleFifteenth.lean`
（383 行 / 17370 字符 / 20501 字节 / 33 theorem / 0 def / 0 sorry / 0 axiom / 0 warning），
把 378 的十四张非整除证书沿 369／372／376 的引擎装成整链 —— `IsCoprime (X^k − 1) p15Q`（`k = 1 … 14 ＝ n − 1`）
全档机检，并经 `IsCoprime.map` ＋ `Polynomial.mapRingHom (algebraMap ℚ ℝ)` 提升为 `IsCoprime (X^k − 1) p15P`。
配套读数：`MODULES=712 / CLOSURE=548 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] /
SORRY_LINES=0`，声明 `9059 theorem / 622 lemma / 961 def`（theorem +33，lemma 与 def 不变）。
模块构建 3159 jobs（81 s）、库根 507 → 508 imports、全库 4253 jobs / 0 error / 10 warning（＝基线，新模块 0 贡献）。
独立复核 `v379_verify.py` `TOTAL_BAD = 0`。装配链五档齐全：`n = 11`（`k ≤ 10`）、`12`（`k ≤ 12`）、`13`（`k ≤ 12`）、
`14`（`k ≤ 13`）、`15`（`k ≤ 14`）。

**本批相对 376 的实质增量只有一处，但它是「闭环」而不是「又一层」。** ① `k ≤ 13 → k ≤ 14`，即 `k` 达到 `n − 1`，
这是命题 B（`n`）要求的全部档位，故本批是**闭合**而非中间层（376 是 `n = 14` 的闭合，同理）。② 新档位 `k = 14` 是
**首个非素数四因子档**（`Nat.divisors 14 = {1,2,7,14}`），但它并不增加新证书需求 —— `Φ_14` 的证书 `not_dvd_phi14_15`
由 378 造好，本批只是**第一次把它接进装配链**；376 及以前的所有档一次也没用到 `Φ_14`。③ 全覆盖论证随之定死：
`k ≤ 14` 的因子集闭包 `∪ divisors(k) = {1, …, 14}`，与 378 的识别范围**不多不少**，这就是本批不需要任何新多项式对象的原因。

**可复用的三条收据。**
1. **`q` 提成变量的诊断在本批被反向确认。** 373 实测：直接在 `p12Q`（47 项）上做 `Finset.prod_induction`，
   `k = 9 … 12` 报 `timeout at whnf / isDefEq`，抬心跳到 `1000000` 也只救回 `k = 9`。本批被除对象是 `p15Q`（79 项，
   比 376 的 68 项更重），走同引擎**一次通过 81 s / 0 warning** —— 「这病吃项宽、不吃心跳」成立，故新阶只要项数继续涨，
   `q` 变量写法必须保留，不要改回直接对 `p15Q` 做归纳。
2. **`interval_cases` 的 14 分支顺序与 `exacts` 列表同序是文本层的强制项。** Lean 只查类型不查语义顺序，
   一旦错位不会报错但会取错证书。`v379_verify.py` 把「名字序列」与「`rfl` 分支数」两条独立对钉，可作为后续每阶的固定复核项。
3. **闭合阶的判词规模可作为模板自检量。** 判词顶层合取 = `1（识别组）＋ k_max（Φ 互素）＋ k_max（X^k−1）＋ 2（全称两条）`，
   实测 373／376／本批为 `27／29／31`，与 `k_max = 12／13／14` 逐一对上；theorem 数 = `k_max + 7`（29／31／33 对上）。
   以后新阶只要 `k_max` 定了，这两项就能在生成前算出来与产物对钉。

**口径提醒（不要越界引用）。** ① **本批闭合的是 `n = 15` 这一阶**，不是全称命题 B；`n ≥ 16` 仍需 `P₁₆` 与 `Φ_15`／`Φ_16`。
② `IsCoprime` 是**存在性**（Bézout 系数存在），本批不给显式 `u, v`；`ℝ` 端只经 `mapRingHom` 打过去，
**不主张** `X^k − 1` 在 `ℝ` 上不可约，也不主张 `p15P` 的实根结构。③ `phi_ident_all_15` 是**汇总**（跨 369／372／375／378 取材），
不是新证；「`∀ d ≤ 14, Φ_d = cyclotomic d ℚ`」的全称判决仍**不存在**。④ 本批**不产生任何新数值**：
`rem1_15 = 10897286400`、`rem2_15 = 2162160`、`|P_n(−1)|` 成对同值等读数归属 378，勿在本批名下重引；
`P(1)` 的两套口径（§325.4 带符号 vs `.lean` 对象全正）歧义照旧，只在本批不新增歧义。

**仍未做。** `n ≥ 16` 的分子对象与 `Φ_15`（次数 8，`15 = 3·5`）／`Φ_16`（次数 8，`properDivisors 16 = {1,2,4,8}` 四元素集）；
命题 A 的 `a` 幂冗余在 `n = 13/14/15` 的复核（347 只到 `n = 12`）；`§286` 递推通道的 Lean 化（负债自 370 起）；
`p14P` ↔ `p14Poly` 的转录钉（375 债的第二半）；`P_n(a)` 通项；「递推 ⇒ 闭式」的 Lean 归纳桥；`unitPart` 端 `Q₁₅` 的显式式；
`Scratch198.lean` 去留裁决。本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 378 批后的读法（2026-10-23 之后第十九批，日期 2027-01-01）

**本批关闭了什么。** `P₁₅` 的**障碍层**完成：新建 `KoenigsCyclotomicFifteenth.lean`
（1813 行 / 47541 字符 / 51078 字节 / 49 theorem / 31 `noncomputable def` / 0 def / 0 sorry / 0 warning），
`ℚ[X]` 侧对象 `p15Q`（79 项 / 次数 80 / 常数 1 / 首项 334305 / 缺 `a^1` 与 `a^79`）与 `Φ_14`
（`X⁶ − X⁵ + X⁴ − X³ + X² − X + 1`，`14 = 2·7` 非素数档）入户，`Φ_d ∤ P₁₅` 的 `d = 1 … 14` 十四档
全部机检（每档 `p15Q = Φ_d · 商 ＋ 余`、`余 ≠ 0`、`deg 余 < φ(d)`）；`Φ_14 ∣ X^14 − 1`（余因子
`Φ_1 Φ_2 Φ_7`，次数账 `1 + 1 + 6 = 8`）＋ `Φ_14 = cyclotomic 14 ℚ`（`properDivisors 14 = {1,2,7}`，
两次 `prod_insert` ＋ `prod_singleton`）。两条端点免费对钉：`rem1_15 = 10897286400 = p15Q(1) = 14!/8`、
`rem2_15 = 2162160 = p15Q(−1)`，后者与 375 批的 `rem2_14` **同值**。
配套读数：`MODULES=711 / CLOSURE=547 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] /
SORRY_LINES=0`，声明 `9026 theorem / 622 lemma / 961 def`（theorem +49，lemma 与 def 不变）。
模块构建 3156 jobs（390 s）、库根 506 → 507 imports、全库 4252 jobs / 0 error / 10 warning（＝基线，新模块 0 贡献）。

**本批相对 375 的实质增量有三处。** ① **档位推到 `Φ_14`**：分圆档从 `Φ_13`（375）扩到 `Φ_14`，
且这是**第一次在同一批里同时要求「非素数档识别」与「十四档证书」** —— 372 只做识别（`Φ_11`／`Φ_12` 两档、
`k ≤ 12`），375 只做证书（`Φ_13` 是素数档、单元素捷径）。② **`p15P` 与 377 的 `p15Poly` 对钉**
（`p15P_eval_eq`，逐点求值相等），把 375 起挂着的「转录自洽性」债在 `n = 15` 上清掉一格（`n = 14` 仍未清）。
③ **数据侧多两条端点 ＋ 一条新观察**：`|P_n(−1)|` 在 `n = 2 … 15` 上呈「相邻偶奇成对同值」
（`1,1,6,6,30,30,840,840,7560,7560,166320,166320,2162160,2162160`，七对全中），只用递推与
`.lean` 对象文本回读两条通道核过 —— 只记录，不解释。

**可复用的三条收据。**
1. **非素数档识别不能平移素数档的捷径。** `Φ_13`（`13` 素数）只需 `prod_singleton` 一条；
   `Φ_14`（`properDivisors = {1,2,7}`）必须两次 `prod_insert` ＋ 一条 `prod_singleton`，端点用
   `← phi1/phi2/phi7_eq_cyclotomic` 三句回代。判据是档位的 `properDivisors` 元素数，不是「上一批怎么写的」。
2. **字面量链有规模税，且阈值可实测定位。** 68 项链（375）能过默认 `maxHeartbeats = 200000`，79 项链（本批）
   不能 —— 报错形态是 `synthesize pending MVars`，**级联表现**是 `unfold` 找不到对象，极易误判成「定义写错了」。
   定位手法：抽一个只放 79 项链定义的 `Scratch378Def.lean`，单独调心跳（`2000000` 下 57 s 通过）再回写模块顶置值。
3. **两条 Mathlib 口径坑。** ① `ne_zero_of_natDegree_pos` 要求 `0 < natDegree`，常数余数（`d = 1, 2`）不能走它，
   须 `unfold; norm_num`；生成器按 `max(REM[d]) == 0` 自动分支即可免这处返工。② `eval_natCast` 只吃 `NatCast`
   形态，字面量是 `OfNat`，故 `simp only [… eval_ofNat, eval_one]` 才能闭合，且**闭合后不要再跟 `ring`**
   （报 `No goals to be solved`）。

**口径提醒（不要越界引用）。** ① 本批**不是**命题 B（15）闭合：`IsCoprime (X^k − 1) P₁₅`（`k ≤ 14`）未装配，
下一批（379）才做，模板取 376／373。② `d ≤ 14` 只覆盖 `k ≤ 14`（仅当 `d ∣ k` 时 `Φ_d` 才是 `X^k − 1` 的因子）。
③ **`P(1)` 有两套口径，跨节引用必须注明**：§325.4 的表是**带符号**口径（闭式前置因子已吸收），`.lean` 对象
`p12Q`／`p14Q`／`p15Q` 是**全正系数**口径 —— 两者在 `n = 12`、`n = 14` 符号相反，`n = 15` 一致（前置因子 `+8`）。
本批余数钉的是对象口径。④ `Φ_1 … Φ_14` 仍**没有整链识别定理**（识别分散在 369／372／375／本批）。
⑤ 商项数**不是**恒等于 `81 − φ(d)`：`d = 4, 8, 9, 12` 四档的商在次高次上系数为零（项数少 1），只记录不解释。

**仍未做。** `k ≤ 14` 的 `IsCoprime` 装配（＝命题 B(15)，376／373 模板）；`n ≥ 16` 需要的 `Φ_15`／`Φ_16`
（后者 `properDivisors 16 = {1,2,4,8}`，四元素集）；命题 A 的 `a` 幂冗余在 `n = 13/14/15` 复核（347 只到 `n = 12`）；
`§286` 递推通道的 Lean 化（负债自 370 起）；`p14P` ↔ `p14Poly` 的转录钉（375 债的第二半）；`Scratch198.lean`
去留裁决。本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 377 批后的读法（2026-10-23 之后第十八批，日期 2026-12-30）

**本批关闭了什么。** `n = 15` 的分子对象 `P₁₅` 入库：新建 `KoenigsFifteenth.lean`
（384 行 / 14866 字符 / 16741 字节 / 14 theorem / 1 `noncomputable def` ／ 1 def / 0 sorry / 0 warning），
`s₁₅ · cDen a 15 = 8 a¹¹ b¹⁴ P₁₅(a)`，`P₁₅` **79 项 / 次数 80 / 常数 1 / 首项 334305 = C₁₄/8 / 缺 `a^79` 与 `a^1`**；
`P₁₅(1) = 10897286400 = 14!/8`（带前置 `8` 时 `= 87178291200 = 14!`，阶乘族 `n = 2..15` **十四档全中**）；
`8 · 334305 = 2674440 = C₁₄`（Catalan 族 `n = 5..15` 连续十一阶）；`cDen 2 15 = 191944325532806953155510321788928000`
（`= cDen 2 14 × 32766`）；`s₁₅(2,1) = 1/15`；`p(15) = 11` ⇒ 约简分母 `a³ Q₁₅`（次数账 `105 − 11 = 94 = 3 + 91`）。
配套读数：`MODULES=710 / CLOSURE=546 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] /
SORRY_LINES=0`，声明 `8977 theorem / 622 lemma / 961 def`（theorem +14、def +1 ＝ `p15Poly`）。模块构建 3148 jobs、
库根 505 → 506 imports、全库 4251 jobs / 0 error / 10 warning（＝基线，新模块 0 贡献）。**同时关闭上一批遗留的
未决项**：清分母恒等式「Python 复算 False」已定位为脚本侧口径自伤（见收据①），不是数学错。

**本批相对 375 的实质增量有三处。** ① 分子链再进一阶：`n = 12`（370，47 项）、`n = 13`（371，56 项 / 常数 7）、
`n = 14`（374，68 项）、`n = 15`（本批，79 项），四档的 `P(1)`、`首项`、`c_n` 三条端点族在这条链上逐档对钉；
② **`P₁₅` 首次出现第二个缺项**（`a¹` 与 `a^{d−1}` 同缺），项数账因此首次变成 `项数 = 次数 − 1`，此前十阶一直是
`项数 = 次数` —— 只记录，不解释；③ 复核走「与生成不同的通道 ＋ 回读他人文本」：`s{k}Closed`（`k = 8 … 14`）与
`p{k}Poly` 全部从各自模块**文本回读**，在用 10 组有理点核递推残差（`Fraction` 精确，全零），另有 4 组
`(a,b)` 走完全独立的 x 幂级数通道（直接解 `σ(φ(x)) = a σ(x)`），三档反校（`P₁₂/P₁₃/P₁₄` 逐项全等）全过，
`TOTAL_BAD = 0`。

**可复用的三条收据。**
1. **等价改写要先用本批已机检的对象复现，复现不过就别拿它当模板。** 上一批遗留的「清分母恒等式 False」
   根因是 `Σ u_k · (cDen14/cDen_k)` 这条精确除法，与「`Σ u_k · ∏(a^k − a) · a^{2k−15}`」这条等价改写之间
   夹了两次口径错位（一次多乘、一次漏乘），差 79 项里的若干项、成 ±2 倍反号。改法不是改数据，而是**回到
   比值形式直接对账**（`u₁₅` 与 `−Σ` 逐项 79 项全等、差异 0 项），确认递推侧无误后再回写 ∏ 形态。
2. **`rw` 拆 `cDen` 链的起点看的是「上一步之后的剩余形态」，不是模板的绝对档位。** `hL` 已经把 `cDen a 15`
   消掉，链必须从 `cDen a 14` 起；照 374 平移成从 `cDen a 15` 起，整条链静默不生效，现象是 `field_simp` 后
   剩一大片 `cDen` 分母、`ring_nf` 打出一个超长多项式并报 `unsolved goals` —— 极易误判成「多项式太大」。
3. **空 `∏` 不要套模板。** 清分母第 7 项（`n = 14`）的 `∏_{k=15}^{14}` 是空积，套模板输出 `* ()`，Lean 报
   `expected term`。374 的末项恰好也是空积、恰好也没写，平移时最易漏这一处。

**口径提醒（不要越界引用）。** ① 本批**只是分子对象**，命题 B（15）**未启**：`IsCoprime (X^k − 1) P₁₅`（`k ≤ 14`）、
`ℚ[X]` 侧 `p15Q`、`Φ_14`／`Φ_15` 的显式式与识别、十四档非整除证书全未做。② 下一批的**难点换了位置**：
`Φ_14`（次数 6，`14 = 2·7`）与 `Φ_15`（次数 8，`15 = 3·5`）都不是素数档，`properDivisors` 不是单元素集，
识别链要回到 372 的 `Finset.prod_insert` 多档写法，不能照 375 的 `Φ_13` 单元素写法。③ `P_n(a)` 通项仍未给，
`c_n` 序列 `1,2,1,2,2,4,1,2,2,4,2,4,4,8` 与 `p(n)` 序列 `0,1,1,3,3,4,4,7,7,8,8,10,10,11` 仍只是数据。④ 递推与导数
方程的**等价性只在 10 组有理点上数值核过**，Lean 里没有「递推 ⇒ 闭式」的归纳桥；`unitPart` 端 `Q₁₅` 只到
「存在且非零」，无显式式。⑤ `a = −1` 处零点阶、复域、`a < −1` 均未覆盖。

**仍未做。** `p15Q`（`ℚ[X]` 侧）与 `Φ_14`／`Φ_15` 的显式式 ＋ `cyclotomic` 识别 ＋ 十四档非整除证书（＝ 375 的模板，
但档数与非素数分解都变难）；`k ≤ 14` 的 `IsCoprime` 装配（＝ 命题 B(15)，376／373 的模板）；命题 A 的 `a` 幂冗余在
`n = 13/14/15` 复核（347 只到 `n = 12`）；`§286` 递推通道的 Lean 化（负债自 370 起，本批仍未动）；`Φ_1 … Φ_14`
整链识别判决；`Scratch198.lean` 去留裁决。本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 376 批后的读法（2026-10-23 之后第十七批，日期 2026-12-29）

**本批关闭了什么。** 命题 B 在 `n = 14` **闭合**：新建 `KoenigsCyclotomicAssembleFourteenth.lean`
（348 行 / 16062 字符 / 18984 字节 / 31 theorem / 0 `noncomputable def` / 0 sorry / 0 warning），
`IsCoprime (X^k − 1) p14Q` 对 `k = 1 … 13` 全档成立，并经 `IsCoprime.map` ＋ `mapRingHom (algebraMap ℚ ℝ)`
＋ `p14Q_map` 落到 `ℝ` 的 `p14P`；13 档识别汇总 `phi_ident_all_14`（跨四批：369 的 `Φ_1…Φ_10`、372 的
`Φ_11`／`Φ_12`、375 的 `Φ_13`）；13 档 `coprime_phi{d}_14`（`coprime_of_not_dvd` ＋ `simpa only
[phi{d}_eq_cyclotomic] using not_dvd_phi{d}_14`）；引擎 `coprime_prod_divisors_14`（`q` 提成变量）；
13 档 `coprime_pow{k}_14`；`coprime_pow_range_14`（`interval_cases`）；判决 29 项合取。配套读数：
`MODULES=709 / CLOSURE=545 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] /
SORRY_LINES=0`，声明 `8963 theorem / 622 lemma / 960 def`（theorem +31 ＝ 本批 31 条；def 不变，纯装配批
不造新对象）。模块构建 3156 jobs、库根 504 → 505 imports、全库 4250 jobs / 0 error / 10 warning（＝基线）。

**本批相对 375 的实质增量有三处。** ① 装配链补上第四档：`n = 11`（369，`k ≤ 10`）、`n = 12`（372，
`k ≤ 12`）、`n = 13`（373，`k ≤ 12`）、`n = 14`（本批，`k ≤ 13`）；② `k = 13` 这一档首次让 `Φ_13` 进入
`X^k − 1` 的分解（因子集 `{1, 13}` 两元），兑现 373 注释里「`Φ_13` 只在 `k = 13` 才用到」的计划收益 ——
373 不必造 `Φ_13`、本批必须吃它，两批的档数差（12 → 13）正是这条计划的下半截；③ 复核走「与生成不同的
计数口径 ＋ sympy 独立算约数集」：13 档 `Nat.divisors k` 枚举与数学约数集逐档相等、`exacts` 顺序与集合
逐位一致、`rfl` 个数 ＝ 因子数（37 条投送）、`simp only` 的单/多元素两形态按档分岔，`TOTAL_BAD = 0`。

**可复用的三条收据。**
1. **跨批引用的来源集按 import 闭包取，不是「最近两批」。** 复核脚本只扫 375 与 373 两个模块，
   于是 `phi1_eq_cyclotomic … phi12_eq_cyclotomic`（真落 369 与 372）全被判「未定义」，一次 12 条假警报。
   报错时先问「我扫全了吗」，再看名字拼写。
2. **合取计数要分顶层项与嵌套块内 `∧`。** 本批判决 29 项顶层，`phi_ident_all_14` 那 1 项内部还含 12 个 `∧`
   ⇒ 全文 `∧` ＝ 28 ＋ 12 ＝ 40；脚本按平铺写成 28 直接误报。**以证明项列表长度为主口径**，`∧` 总数只作交叉。
3. **同构即校验。** 373 的 27 项判决与本批 29 项在段序、段名、引擎签名上逐位同形，差额恰为一档 `Φ_13`
   ＋ 一档 `k = 13`。任何把 `p13Q` 抄成 `p14Q`、或把 `12` 抄成 `13` 的错位都会打破同形 —— 这条比写得
   更密的断言更省心。

**口径提醒（不要越界引用）。** ① 375 段口径提醒②「命题 B（14）仍未闭合」**已被本批关闭**，历史段不改写，
读账按批次顺序读，以最新段为准。② 本批是**逐 `n` 手工装配**：`n = 11 … 14` 各一个模块、各一套
`coprime_pow{k}`，**没有参数化统一引擎**（要 `∀ n` 得先把 `P_n` 参数化，本批不做也不假装已做）。
③ `IsCoprime` 只给存在性，**不给显式 Bézout 系数 `u, v`**；要用到 `s₁₄` 显式化简得另立批。
④ `ℝ` 端只到「打过去」：不主张 `X^k − 1` 在 `ℝ` 上不可约，不主张 `p14P` 的根的任何几何内容。
⑤ `Φ_1 … Φ_13` 的**整链识别判决**（一条定理打包 13 档）仍未做，现有 `phi_ident_all_14` 只在装配模块内部
作汇总；要对外单独出判决，得另立一条。⑥ 与 `§286` 递推通道的独立重算对照仍未做（该负债自 370 起，
第 5 批）。

**仍未做。** `n ≥ 15` 的装配（需先造 `P₁₅` 与 `Φ_14` … `Φ_15`，按 374／375 两批模板走）；`Φ_1 … Φ_13`
整链识别判决；`p14Q` 与 `§286` 递推通道的独立重算对照；`P_n(a)` 通项；命题 A 的 `a` 幂冗余在 `n = 13/14`
复核（347 只到 `n = 12`）；`§286` 递推的 Lean 化；`Scratch198.lean` 的去留裁决。本批不碰 `b` 的物理来源、
`G2` 分级与族唯一性，无新裁决。执行态遗留：GitHub 远端仍停 `9a3514bf`，本批收尾时补推（Gitee 侧 375 两笔
已到位）。

#### 第 375 批后的读法（2026-10-23 之后第十六批，日期 2026-12-26）

**本批关闭了什么。** `P₁₄` 在 `ℚ[X]` 上对 `Φ_1 … Φ_13` **全档排除**：新建 `KoenigsCyclotomicFourteenth.lean`
（1511 行 / 38086 字符 / 40668 字节 / 45 theorem / 29 `noncomputable def` / 0 sorry / 0 warning），
`p14P`／`p14Q`（68 项、常数 1、只缺 `a^67`、首项 185725）对钉，`Φ_13 = X¹² + … + X + 1` 立住并**首次认定为
`cyclotomic 13 ℚ`**（`properDivisors 13 = {1}`，走 `eq_cyclotomic_iff` ＋ `← phi1_eq_cyclotomic` ＋ `ring`），
十三档除法证书（商次数 `68 − deg Φ_d`，余次数 `0,0,1,1,3,1,5,3,5,3,9,3,11`）与十三档
`not_dvd_phi{d}_14` 全过，打包 `cyclotomicFourteenth_verdict`（16 项合取）。配套读数：
`MODULES=708 / CLOSURE=544 / ORPHANS=164 / MISSING_OLEAN=1 ['MUFPFormalization.Scratch198'] / SORRY_LINES=0`，
声明 `8932 theorem / 622 lemma / 960 def`（theorem +45 ＝ 本批 45 条；`noncomputable def` 不计入 `def` 列）。

**本批相对 374 的实质增量有三处。** ① `ℚ[X]` 侧第一次有了 `P₁₄`（`p14Q`），并顺带撞出一条双通道对钉：
`d = 1` 的余数 `= 1556755200 = P₁₄(1)`、`d = 2` 的余数 `= 2162160 = P₁₄(−1)`，与 374 的**求值**侧独立全等
（除法余数 vs 求值，两条代码互不知情）；② 分圆档位由 `Φ_12` 推到 `Φ_13`，且识别与排除**同批**落地 ——
识别一条孤立引理没有验收面，本批把「认出 `Φ_13`」立刻用于「`Φ_13 ∤ p14Q`」；③ 复核侧换了第三条独立路线：
`Φ_d` 改由 **Möbius 公式**（分子/分母各乘一遍、`Fraction` 精确除）构造，与生成侧的「`X^d − 1` 递归除」
不同源，并自检 `∏_{d|n} Φ_d = X^n − 1`（`n ≤ 13` 十三档），`TOTAL_BAD = 0`。

**可复用的三条收据。**
1. **`open` 的命名空间必须在自己的 import 列表里有来源。** 首轮构建报
   `unknown namespace 'MUFPF.KoenigsCyclotomicAssemble'` ＋ `Unknown identifier 'phi1_eq_cyclotomic'`：
   `KoenigsCyclotomicThirteenth` 只吃 `KoenigsCyclotomicTwelfth`，并不转手 `Assemble`。
   「上一批 open 过」≠「本批可见」，见 `unknown namespace` 先查 import 图，不查名字拼写。
2. **抄模板要抄分档逻辑，不是抄某个分支。** `rem ≠ 0` 有两种写法：次数 0 档用 `unfold … ; norm_num`
   （本批 `d = 1, 2`），次数 > 0 档必须用 `ne_zero_of_natDegree_pos (by rw [rem…_natDegree]; norm_num)`
   （本批 `d = 3 … 13`）。照抄前者在 `d = 10, 11, 12, 13` 四档报 unsolved goals。
3. **`%` 一旦被 `+` 打断就不再是隐式拼接。** `("a%d" % x + "b%d" % y)` 与 `("a%d" + "b%d") % (x, y)`
   不是一回事；生成器把 `hr_block` 用 `+` 拼进 append 后，尾部 `%` 只作用于最后一个字面量，报
   `not all arguments converted`。多段模板一律改 `.format()` 命名占位。

**口径提醒（不要越界引用）。** ① 374 段口径提醒①「`p14Q` 尚不存在」**已被本批推翻**，`p14Q` 现已入库；
历史段不改写，读账按批次顺序读，以最新段为准。② 本批只到「逐因子非整除」，**命题 B（14）仍未闭合** ——
缺的是装配 `IsCoprime (X^k − 1) P₁₄`（`k ≤ 13`），不是新数学（`coprime_of_not_dvd` 与
`prod_cyclotomic_eq_X_pow_sub_one` 都在 372 现成）。③ `Φ_1 … Φ_12` 的识别未回头重做（`Φ_1 … Φ_10` 在 369、
`Φ_11`／`Φ_12` 在 372），本批只补 `Φ_13`；要「`Φ_1 … Φ_13` 全识别」的整链判决，得跨三个模块引用，本批没做。
④ 转录自洽性现有两条通道（Lean 的 `p14Q_map`、Python 的逐项比对），但**都对着 374 的 `p14Poly`**；
与 `§286` 递推通道的对照仍未做。⑤ 余式只证非零，不证「最小」的结构意义；余系数大小（如
`rem13 = 38079 X¹¹ + … + 18837`）不作任何主张。⑥ 全部在 `ℚ[X]` 上，`a` 的取值域仍是 ℝ，复域本体未出现。

**仍未做。** `k ≤ 13` 的 `IsCoprime` 装配（＝命题 B（14））；`Φ_1 … Φ_13` 的整链识别判决；`p14Q` 与
`§286` 递推通道的独立重算对照（该负债自 370 起，第 4 批）；`P_n(a)` 通项；`n ≥ 15` 外推的结构性判据；
命题 A 的 `a` 幂冗余在 `n = 13/14` 复核（347 只到 `n = 12`）；`§286` 递推的 Lean 化；`Scratch198.lean`
的去留裁决。本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 374 批后的读法（2026-10-23 之后第十五批，日期 2026-12-26）

**本批关闭了什么。** `n = 14` 的**分子对象**成形：新建 `KoenigsFourteenth.lean`（360 行 / 13853 字符 /
15612 字节 / 14 theorem / 2 def（含 1 `noncomputable def`）/ 0 sorry / 0 warning），把 `s₁₄` 的分数闭式
`s₁₄ · cDen a 14 = −4 a¹⁰ b¹³ P₁₄(a)` 落成机检对象；`P₁₄` 68 项 / 最高次 68 / **只缺 `a^67`**（「只缺
`a^{d−1}`」第十个连续阶）/ 常数项 1 / 首项 185725（`= C₁₃/4`）。端点三条：`−4 P₁₄(1) = −6227020800 = −13!`
（阶乘族 `n = 2..14` 十三档全中）、`−4 · 185725 = −742900 = −C₁₃`（Catalan 族 `n = 5..14` 连续十阶）、
`P₁₄(−1) = 2162160`；`cDen 2 14 = 5858033496087619885109879808000`（`= cDen 2 13 × 16382`，`16382 = 2¹⁴ − 2`）；
`s₁₄(2,1) = −1/14`。配套读数：`MODULES=707 / ROOT_IMPORTS=503 / CLOSURE=543 / ORPHANS=164 / MISSING_OLEAN=1 /
SORRY_LINES=0`，声明 `8887 theorem / 622 lemma / 960 def`（theorem +14 ＝ 本批 14 条；`noncomputable def`
不计入 `def` 列，故 def 只 +1）。

**本批相对 373 的实质增量有三处。** ① 阶数第一次进到 `n = 14`：`cDen` 十四阶拆解链、`P₁₄` 68 项、
七档残余项（`C(7..13) = 1, 28, 126, 210, 165, 66, 13`）与 `∏_{k=n+1}^{13}(a^k − a)` 全部入库，前置幂序
`p(14) = 10` ⇒ 约简分母 `a³ Q₁₄`，次数账 `104 − 10 = 94 = 3 + 91`；② 复核首现「**纯 Python 整数二变量多项式**」
这条精确通道（此前只有 sympy 与 Lean 两条），把 `∏(a^k − a)` 全展开后与 `−4a¹⁰b¹³P₁₄` 相消为 0；③ 生成与复核
彻底分成两条脚本、两条算术路径（生成走 sympy，复核走整数字典 ＋ `Fraction` 递推），`TOTAL_BAD = 0`。

**可复用的三条收据。**
1. **自检报不一致时，先用上一批复现分辨哪一侧错。** 本批生成器把清分母恒等式断言写成 `lhs − rhs == 0`，
   而定理形态是 `lhs = −rhs`，自检立刻报「不成立」；用同一段代码跑 `n = 13` 通过 ⇒ 定位为 14 侧断言符号错，
   数据没动过。上一批的复现是最便宜的分辨器。
2. **复核脚本的解析器必须与被核文本的书写约定对齐。** 本批 `.lean` 里一次项写成 `7 * a`（无 `^ 1`），
   正则只认 `a ^ k` ⇒ 68 项读成 67 项、`P(1)` 差 7、恒等式残 1 项，一次连带 9 条 BAD。补可选指数后归零。
   **脚本报「产物错」之前，先证明「脚本读对了」。**
3. **阶数上行的成本在「项宽」而非心跳。** 与 373 的 `whnf / isDefEq` 爆炸不同源：本批 `s14_cleared` 的 `ring`、
   `s14_recur` 的 `field_simp` ＋ `ring_nf` 一次通过，模块 37 s、0 warning，**未调 `maxHeartbeats`**。
   两件事不要混：项宽（多项式规模）吃时间，defeq（对大对象比同）吃心跳。

**口径提醒（不要越界引用）。** ① `p14Poly` 是 `ℝ` 侧定义（`def p14Poly (a : ℝ) : ℝ`），`ℚ[X]` 侧的 `p14Q`
**尚不存在**，任何「`¬ Φ_13 ∣ p14Q`」「`IsCoprime (X^k − 1) p14Q`」的讨论此刻都不成立；②
`s₁₄ · cDen a 14 = −4 a¹⁰ b¹³ P₁₄` 与命题 B（14）是两件事，前者只是后者的入场券，命题 B（14）需要 `Φ_13`
那一批；③ `P(−1)` 列（`−30, −840, −840, −7560, −7560, −166320, 166320, 2162160`）**无结构**，不得引成族，
`2162160 = 13 × 166320` 是单点观察；④ 本批的判定数（68 项 / deg 68 / 缺 `a^67` / 首项 185725）一律来自
`.lean` 文本回读，不是生成器自报。

**仍未做。** `Φ_13` 的显式式 / `cyclotomic 13 ℚ` 识别 / `¬ Φ_13 ∣ p14Q` 三件事；`p14Q` 的 68 项转录与
`p14Q_map`；12 档（`d ≤ 12`）非整除证书；`k ≤ 13` 的 `IsCoprime` 装配（＝命题 B（14））；`P_n(a)` 通项
（四条族仍是数据）；`n ≥ 15` 外推的结构性判据；命题 A 的 `a` 幂冗余在 `n = 13/14` 复核（347 只到 `n = 12`）；
`§286` 递推的 Lean 化；`Scratch198.lean` 的去留裁决。本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 373 批后的读法（2026-10-23 之后第十四批，日期 2026-12-25）

**本批关闭了什么。** 命题 B 在 `n = 13` **闭合**：新建 `KoenigsCyclotomicAssembleThirteenth.lean`
（331 行 / 14638 字符 / 17123 字节 / 29 theorem / 0 `noncomputable def` / 0 sorry / 0 warning），把 371 的
12 张非整除证书沿 369／372 的引擎装成整链 —— 12 档 `coprime_phi{d}_13 : IsCoprime (cyclotomic d ℚ) p13Q`
（`d = 1 … 12`，逐档 `simpa only [phi{d}_eq_cyclotomic] using not_dvd_phi{d}_13`）→ 12 档
`coprime_pow{k}_13 : IsCoprime (X^k − 1) p13Q`（`k = 1 … 12`）→ `coprime_pow_range_13` 全称 →
`ℝ` 端 `coprime_real_p13P_range`（`p13P`）；`cyclotomicAssembleThirteenth_verdict` 打包 27 项。
配套读数：`MODULES=706 / ROOT_IMPORTS=502 / CLOSURE=542 / ORPHANS=164 / MISSING_OLEAN=1 / SORRY_LINES=0`，
声明 `8873 theorem / 622 lemma / 959 def`（theorem +29 ＝ 本批 29 条；lemma 与 def 不动）。

**本批相对 372 的实质增量有两处。** ① 371 的「非整除层」首次在 `n = 13` 升到 `IsCoprime` 装配，`P₁₁`／`P₁₂`／`P₁₃`
三个对象至此**都已装到命题 B 所需的 `k` 档**（`k ≤ 10`、`k ≤ 12`、`k ≤ 12`），`k` 档与 `n` 的关系表在 §321.4 固定；
② 372 批从 `k` 档规则推出的计划收益被证实：**373 真的不必先造 `Φ_13`**，本批没有为识别多写一条引理，
12 条识别全部来自 369／372 的既有入库定理。与 372 不同的是本批**没有加强档**：`k ≤ 12 = n − 1` 恰好够，
`k = 13` 才需要 `Φ_13`，属 `P₁₄`。

**可复用的三条收据。**
1. **被装配的对象必须留在定理语句里，不能留在 `prod_induction` 的谓词里。** 首轮照 372 模板写
   `(fun x => IsCoprime x p13Q)`，`k = 9 … 12` 四处 `timeout at whnf / isDefEq`（`maxHeartbeats 200000`）；
   抬到 `1000000` 只救回 `k = 9`，`k = 10 … 12` 仍超时 —— 渐近爆炸，不是差一点。正解是新增引擎
   `coprime_prod_divisors_13 (q : Polynomial ℚ) …`，对变量 `q` 一次装配，逐档只剩「枚举因子集 ＋ 摘引」
   （模块 3153 jobs / 50 s / 0 warning，默认心跳）。
2. **`whnf / isDefEq` 超时先问「为什么这一项要对大对象做 defeq」，再考虑调 `maxHeartbeats`。** 调上限会把
   真实代价藏起来，且只推迟一两档；把大对象换成变量是结构性解法。
3. **复核脚本的期望值本身也是待证对象。** 本批复核脚本首跑报 `6:verdict_arity` 不一致，实测 26 处
   `IsCoprime`（12 ＋ 12 ＋ 2），是我把期望写成 25 —— 属于期望错、不是产物错。**不一致时先分辨哪一侧错，
   不要放宽容差把脚本改绿。**

**口径提醒（不要越界引用）。** ① 命题 B（`n`）只需 `k ≤ n − 1`，本批 `k ≤ 12` 就是 `n − 1`，**没有加强档**；
372 的 `k = 12`（`= n`）才是加强档，两者不要混读；② `p13Q` 有 56 项（常数 `7`、一次项 `14`、缺 `a^55`、
首项 `52003`），比 `p12Q` 的 47 项更重，凡对它做 defeq 密集的操作都要按收据 1 处理；③ 本批未新增商余证书，
372 的「落盘回读商余」在这里换成「换路径重算 `∏_{d ∣ k} Φ_d` 与大对象的 `gcd`」；④ `Φ_13` 的显式式／识别／
`¬ Φ_13 ∣ p14Q` 三件事全在 `P₁₄` 一侧，本批不涉。

**仍未做。** `P₁₄` 分子对象（`n = 14` 的全部前置）；`Φ_13` 的显式式与 `cyclotomic 13 ℚ` 识别；
`P₁₁` 的 `k = 11` 加强档（368 只到 `d ≤ 10`，对命题 B（11）无需求）；命题 A 的 `a` 幂冗余在 `n = 13` 复核
（347 只到 `n = 12`）；`n ≥ 15` 外推的结构性判据（现只有 `n ≤ 14` 的恒等式证据）；`§286` 递推的 Lean 化；
368 那条递推独立重算通道对 `p13Q` 仍未走（转录值负债从 370 挂到现在）。本批不碰 `b` 的物理来源、`G2` 分级
与族唯一性，无新裁决。

#### 第 372 批后的读法（2026-10-23 之后第十三批，日期 2026-12-23）

**本批关闭了什么。** 命题 B 在 `n = 12` **闭合**：新建 `KoenigsCyclotomicAssembleTwelfth.lean`
（442 行 / 19080 字符 / 21795 字节 / 32 theorem / 2 `noncomputable def` / 0 sorry / 0 warning），把
`Φ_11`（`properDivisors 11 = {1}`，几何和）与 `Φ_12`（`properDivisors 12 = {1, 2, 3, 4, 6}`，
`X⁴ − X² + 1`）双双认定为 `cyclotomic d ℚ`，为 `p12Q` 补上第 12 档除法证书
（`quot12_12` 44 项、`rem12_12 = −37316X³ + 27076X² + 39700X − 28748`），得 `¬ Φ_12 ∣ p12Q`；
随后是 12 档 `IsCoprime (cyclotomic d ℚ) p12Q` → 12 档 `IsCoprime (X^k − 1) p12Q`（`k = 1 … 12`）
→ 全称口径 → `ℝ` 端 `p12P`；`cyclotomicAssembleTwelfth_verdict` 打包 29 项。配套读数：
`MODULES=705 / ROOT_IMPORTS=501 / CLOSURE=541 / ORPHANS=164 / MISSING_OLEAN=1 / SORRY_LINES=0`，
声明 `8844 theorem / 622 lemma / 959 def`（theorem +32 = 本批 32 条；lemma 不动；`noncomputable def`
不计入 `def` 列，def 不动）。

**本批相对 371 的实质增量有三处。** ① 从「非整除层」升到「`IsCoprime` 装配」—— 这是 369 之后第一次把
`n ≥ 12` 的对象装到底，且是本项目第一次让 `k` 档达到 `k = n`；② `Φ_11`／`Φ_12` 首次做等式识别
（371 只造了 `Φ_12` 的显式式与整除证书，从未与 `cyclotomic 12 ℚ` 对齐），识别一律走 `eq_cyclotomic_iff`
＋ `decide` ＋ `ring`，**不走半角化**（`mathlib` 无 `Φ_{2m}(X) = Φ_m(−X)`）；③ 新增**结式判据**这条独立复核
通道（`Res(X^k − 1, P₁₂) ≠ 0` ＋ extgcd 常数为 `1`，`k = 1 … 12`），与 Lean 内「逐档不可约因子 ＋
`Finset.prod_induction`」不同源。

**可复用的三条收据。**
1. 整链批量生成时，`simp only [Finset.mem_insert, Finset.mem_singleton]` 必须按因子集大小分档：
   `Nat.divisors 1 = {1}` 时 `mem_insert` 无用，`linter.unusedSimpArgs` 会报警（不致命，但破 0 warning 基线）。
2. `open` 369 命名空间后，新模块定理名不能沿用其 `coprime_cyclotomic_d`／`coprime_X_pow_sub_one_d`
   （`open` 进来的同名定义会与本模块定义歧义），一律改成 `coprime_phi{d}_12`／`coprime_pow{k}_12` 形态。
3. 识别**能硬展开就别自证新引理**：`Φ_12` 的半角化关系在 `mathlib` 缺席，但 `eq_cyclotomic_iff` 只要
   「`properDivisors 12` 的乘积式」，四层乘积 ＋ `ring` 一次过，比补一条半角化引理便宜得多。

**口径提醒（不要越界引用）。** ① 命题 B（`n`）只需 `k ≤ n − 1`，本批的 `k = 12` 是**加强档**，
不要反读成「命题 B 需要 `k = n`」；② `k = 12` 档能做的唯一原因是 `Φ_12 ∤ p12Q` 这条新证书，
而它此前属于「为 `P₁₃` 备料」的范畴；③ 规划上的一条收益：命题 B（13）只需 `k ≤ 12`，371 的 `d ≤ 12`
证书已够 —— **373 不必先造 `Φ_13`**，`Φ_13` 只在 `k = 13`（`P₁₄` 的命题 B）才需要；④ 一条被否掉的伪通道：
「整数点 `gcd(P₁₂(a), a^k − 1) = 1`」不是 `ℚ[X]` 互素的推论（实测 `a = 2, k = 2` 得 `gcd = 3`），命题 B 的
判据始终是 `ℚ[a]` 内的多项式 `gcd`（§297.4）。

**仍未做。** `P₁₃` 侧的 `IsCoprime` 装配（373）；`P₁₁` 的 `k = 11` 加强档（368 只到 `d ≤ 10`，对命题 B（11）
无需求）；`P₁₄` 分子对象；命题 A 的 `a` 幂冗余在 `n = 13` 复核（347 只到 `n = 12`）；`n ≥ 15` 外推的结构性
判据（现只有 `n ≤ 14` 的恒等式证据）；`§286` 递推的 Lean 化；368 那条递推独立重算通道对 `p12Q` 仍未走通。
本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 371 批后的读法（2026-10-23 之后第十二批，日期 2026-12-23）

**本批关闭了什么。** 命题 B 在 `n = 13` 的**非整除层面向 `k ≤ 12`** 推进一档：新建 `p13Q : ℚ[X]`
（56 项、常数 `7`、一次项 `14`、缺 `a^55`、首项 `52003`，`p13Q_map` 对钉 `p13P`），新增
`Φ_12 = X⁴ − X² + 1`（12 阶本原单位根，余因子 `X⁸ + X⁶ − X² − 1`），对 `d = 1 … 12` 逐档给除法证书
`p13Q = Φ_d · 商_d + 余_d` 并机检 `¬ Φ_d ∣ p13Q` 十二档；`cyclotomicThirteenth_verdict` 打包 14 项。
配套读数：`MODULES=704 / ROOT_IMPORTS=500 / CLOSURE=540 / ORPHANS=164 / MISSING_OLEAN=1 /
SORRY_LINES=0`，声明 `8812 theorem / 622 lemma / 959 def`（theorem +41 = 本批 41 条；lemma 不动；
`noncomputable def` 不计入 `def` 列，def 不动）。

**本批相对 370 的实质增量只有两处。** ① 分圆因子上限由 `Φ_11` 推到 `Φ_12`；② 新增一条**余式与已证取值
定理的对钉**：`Φ_1 = X − 1` 的余即 `p(1)`、`Φ_2 = X + 1` 的余即 `p(−1)`，故 `rem1_13 = 119750400`、
`rem2_13 = 166320` 必须等于第 366 批已机检的 `p13P_eval_one`／`p13P_eval_neg_one` —— 实算逐字相符
（`P₁₂` 侧同一格为 `−166320`，符号相反，源自 345 批闭式的前置 `−2`）。在这类「换对象重跑模板」的批次里，
这是唯一还能产出新证据的位置：它把转录自洽从 `map` 一条桥升级成与已入库定理的数值对钉。

**可复用的三条收据。**
1. 分圆因子按阶复用、跨批只加不重写：`Φ_1 … Φ_10` 来自 368、`Φ_11` 来自 370；新模块必须**既 `import`
   提供者模块，又 `open` 其命名空间** —— 缺 import 报 `unknown namespace`，缺 open 报
   `Local variable has no definition`，两者不能互相替代（本批首跑两条都撞过）。
2. 商余对象按对象编号加后缀（`quot{d}_13`／`rem{d}_13`），与 368 的 `quot{d}`／`rem{d}`、370 的
   `quot{d}_12`／`rem{d}_12` 三批并存不撞名；同一 `open` 列表里可同时引入两批命名空间。
3. 转录前先做系数逐项对照（`p13Poly` ↔ `p13P`，56 项全等）再进分圆除法；解析源文件时注意排版——本批
   的 `p13Poly` 一次项写作 `14 * a +`、常数项 `7` 单独一行、`+` 落在行末，正则需容错（首跑即漏末两项）。

**口径提醒（不要越界引用）。** ① 本批是「非整除」，不是 `IsCoprime`；② `Φ_11`／`Φ_12` 均未与
`cyclotomic d ℚ` 做等式识别，`Φ_12 = Φ_6(X²)` 的半角化在 `mathlib` 无现成引理；③ `d ≤ 12` 对应
`k ≤ 12` 只因 `d ∣ k ⟹ d ≤ k`；`Φ_13` 只在 `k = 13` 出现，属 `P₁₄` —— 而 `P₁₄` 对象不存在（366 只到
`p13P`），故本批把分子侧库存用尽。

**仍未做。** `P₁₂`／`P₁₃` 的 `cyclotomic` 识别与 `IsCoprime` 装配；命题 A 的 `a` 幂冗余在 `n = 13` 复核
（347 只到 `n = 12`）；`n ≥ 15` 外推的结构性判据（现只有 `n ≤ 14` 的恒等式证据）；`§286` 递推的 Lean 化；
**新增前置**：`P₁₄` 分子对象（要在 `n` 方向继续命题 B，必须先造 `p14P` 及其 `p14Q_map` 对钉）。本批不碰
`b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 370 批后的读法（2026-10-23 之后第十一批，日期 2026-12-15）

**本批关闭了什么。** 命题 B 在 `n = 12` 的**非整除层面向 `k ≤ 11`** 推进一档：新建 `p12Q : ℚ[X]`
（47 项、常数 `1`、缺 `a^46`，`p12Q_map` 对钉 `p12P`），新增 `Φ_11 = 1 + X + … + X^10`（11 素数几何和），
对 `d = 1 … 11` 逐档给除法证书 `p12Q = Φ_d · 商_d + 余_d`，并机检 `¬ Φ_d ∣ p12Q` 十一档；
`cyclotomicTwelfth_verdict` 打包。配套读数：`MODULES=703 / ROOT_IMPORTS=499 / CLOSURE=539 /
ORPHANS=164 / MISSING_OLEAN=1 / SORRY_LINES=0`，声明 `8771 theorem / 622 lemma / 959 def`
（theorem +38 = 本批 38 条；lemma 不动；`noncomputable def` 不计入 `def` 列，def 不动）。

**为什么本批只走到「非整除」。** 368 的引擎 `not_dvd_of_eq_mul_add` 只需要「余数非零 ＋ 次数低于
除数」，不需要不可约性；`IsCoprime` 要挂 `cyclotomic.irreducible_rat`，前提是先把显式 `Φ_d` 认定为
`cyclotomic d ℚ`。本批复刻 368 的证书层，把认定与装配留给后续批次，因此 `p12Q` 与 `Φ_d` 目前只是
「非整除」，不是「互素」。

**可复用的三条收据。**
1. `Φ_d` 首一：在 `ℚ[X]` 上做首一多项式长除，商、余系数必为整数；落 Lean 前先在 sympy 断言
   `Φ_d·商 + 余 = p`（恒等式）、余非零、`deg 余 < deg Φ_d`，三条全过再转录。
2. 分圆因子可跨批次复用：`Φ_1 … Φ_10` 与非整除引擎直接 import 368 模块，本批只需新造 `Φ_11`；
   商余对象按对象编号加后缀（`quot{d}_12`／`rem{d}_12`）避免与 368 的 `quot{d}`／`rem{d}` 撞名。
3. 转录前先过三点取值：`p(1)`、`p(−1)`、`p(0)` 与既有注释数据对上，再进分圆除法；错位一项会当场失配。

**口径提醒（不要越界引用）。** ① 本批是「非整除」，不是 `IsCoprime`；`p12Q` 系数为转录值，未走
368 那条 §286 递推独立重算通道，一致性只由 `p12Q_map` 一条桥保证。② `Φ_11` 未与 `cyclotomic 11 ℚ`
做等式识别；`deg 余 < deg Φ_d` 的余式只证明非整除，不证明余数「最小」。③ `d ≤ 11` 对应 `k ≤ 11` 是因为
`d ∣ k ⟹ d ≤ k`，因子闭包 `{1,…,11}` 与识别范围重合；`Φ_12` 只在 `k = 12` 出现，属 `P₁₃`。

**仍未做。** `P₁₃` 同型闭档（新增 `Φ_12 = X⁴ − X² + 1`，`d ≤ 12` 十二档）；`P₁₂`／`P₁₃` 的
`cyclotomic` 识别与 `IsCoprime` 装配；命题 A 的 `a` 幂冗余在 `n = 13` 复核（347 只到 `n = 12`）；
`n ≥ 15` 外推的结构性判据（现只有 `n ≤ 14` 的恒等式证据）；`§286` 递推的 Lean 化（现为 Python 通道
＋ 逐阶 `ring`）。本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 369 批后的读法（2026-10-23 之后第十批，日期 2026-12-15）

**本批关闭了什么。** 命题 B（`gcd(P_n, a^k − 1) = 1`）在 `n = 11` 上全档闭合：`k = 1 … 10`
（= `n − 1` 全部）在 `ℚ[X]` 上逐条 `IsCoprime (X^k − 1) p11Q`，并沿 `ℚ → ℝ` 提升为
`IsCoprime (X^k − 1) p11P`。第 368 批登记的两条边界（`Φ_d` 与 `mathlib` 的 `cyclotomic`
未认定、整链 `IsCoprime` 未装配）都在本批消掉。配套读数：`MODULES=702 / ROOT_IMPORTS=498 /
CLOSURE=538 / ORPHANS=164 / MISSING_OLEAN=1 / SORRY_LINES=0`，声明 `8733 theorem / 622 lemma /
959 def`（theorem +34 = 本批 34 条，lemma 与 def 不动，因为本批不引入新对象）。

**为什么承重的是「识别」这一步。** 368 的十档 `Φ_d` 是自己转录的显式多项式，`mathlib` 的
`cyclotomic d ℚ` 是另一个对象；没有 `Φ_d = cyclotomic d ℚ` 这条等式，`irreducible_rat`
就挂不上去，也就没有 `Irreducible.coprime_iff_not_dvd` 可用，整条链在本批第一级就断。
识别走 `eq_cyclotomic_iff`（`P = Φ_n ⟺ P · ∏_{i ∈ properDivisors n} Φ_i = X^n − 1`），
而不是 `cyclotomic_prime`／`cyclotomic_prime_pow_eq_geom_sum` —— 后者覆盖不到 `Φ_6`、`Φ_10`，
`mathlib` 也没有 `Φ_{2m}(X) = Φ_m(−X)` 这条半角化引理。按分母递增顺序逐档认定，
每档只依赖更小的档，十档一次成功。

**可复用的三条收据。**
1. `Finset.prod_induction f p hom unit base` 比手写 `IsCoprime.mul_left` 链稳：结合律交给库，
   人只负责「乘法封闭」与「基元成立」，`k` 档模板不再需要猜摊开后的括号结构。
2. 单元素集合是 `Singleton.singleton` 不是 `insert a ∅`：`Finset.prod_insert` 匹配不到 `{a}`，
   必须 `Finset.prod_singleton`；多元素集合是「(m−1) 次 `prod_insert` ＋ 一次 `prod_singleton`」。
3. `ℝ` 端提升要走 `Polynomial.mapRingHom (algebraMap ℚ ℝ)` ＋ `Polynomial.coe_mapRingHom`；
   直接喂 `algebraMap ℚ ℝ` 类型不匹配（那是 `ℚ →+* ℝ`）。加上 `p11Q_map` 就对钉到 `p11P`。

**口径提醒（不要越界引用）。** ① `IsCoprime` 在此是存在性陈述（Bézout 系数存在），本批
**没有**给出显式 `u, v`；域上等价于 `gcd = 1`，但不等于「有可复算证书」。② `ℝ` 端结论只由
`ℚ` 端映射而来，**不主张** `X^k − 1` 在 `ℝ` 上不可约（`Φ_5`、`Φ_8` 在 `ℝ` 上可约，368 已记）。
③ 识别里的 `decide` 只针对 `d = 1 … 10` 十个具体值，换 `n` 必须重做（模板可照抄）。
④ `k ≤ 10` 之所以够，是因为 `k ≤ 10` 的因子集合的并恰为 `{1, …, 10}`，与十档识别范围重合；
这是算术巧合，不是一般定理。

**仍未做。** `P₁₂`／`P₁₃` 的同型闭档（需先识别 `Φ_11` 与 `Φ_12 = Φ_6(X²)`）；命题 A 的
`a` 幂冗余在 `n = 13` 上的复核（347 只到 `n = 12`）；`n ≥ 15` 外推的结构性判据（现只有
`n ≤ 14` 的恒等式证据）；`§286` 递推的 Lean 化（现为 Python 通道 ＋ 逐阶 `ring`）。
本批不碰 `b` 的物理来源、`G2` 分级与族唯一性，无新裁决。

#### 第 368 批后的读法（2026-10-23 之后第九批，日期 2026-12-15）

- **新关闭**：①§286 递推的**独立重算通道**落成 —— 从 `num_1 = 1` 用整数算术逐阶重建 `m = 2 … 13`，
  与入库转录 `p7Poly` … `p13Poly` 逐项全等（`ALL_MATCH_7_13 = True`）；②`P₁₁` 的**逐因子排除** ——
  `¬ Φ_d ∣ p11Q`（`d = 1 … 10`），每条都由除法证书 `p11Q = Φ_d · 商_d + 余_d`（`余_d ≠ 0`、次数更低）给出，
  并与 `Φ_d ∣ X^d − 1`（十档余因子）打包成 `cyclotomic_verdict`（21 项）。
- **结构性读法（这一步在补什么）**：367 的实域闭合只碰得到 `±1`；`X^k − 1` 的其余因子全是 `Φ_d`（`d ≥ 3`）。
  这些因子在 **ℝ** 上可约（`Φ_5`／`Φ_8` 都拆成两个二次式），故判别只能在 `ℚ[X]` 上做 —— 这也正是本批
  把整个模块建在 `Polynomial ℚ` 上的理由。于是「`P₁₁` 与 `X^k − 1` 还可能共有什么」这个问题，
  已经被压缩成「十个 `Φ_d` 是否整除 `P₁₁`」，且答案是十连否。
- **可复用引擎**：`not_dvd_of_eq_mul_add {p q s r} (h : p = q * s + r) (hq : q ≠ 0) (hr : r ≠ 0)
  (hdeg : r.natDegree < q.natDegree) : ¬ q ∣ p`。四步：`rintro ⟨c, hc⟩` → 得 `q ∣ r` →
  `Polynomial.natDegree_le_of_dvd` → `omega`。**不用 `Polynomial.gcd`、不用结果式、不用除法机器**，
  只要「余数非零 ＋ 次数更低」两张证书。配套 `ne_zero_of_natDegree_pos`（次数为正蕴非零）省掉逐项 `norm_num`。
- **手法存档（三坑，均为可复用级）**：
  ① `p11Q_map`（`ℚ[X] → ℝ[X]`）：`C 4199` 的内层 `4199 : ℝ` 是 `OfNat` 而非 `Nat.cast`，故
     `C_eq_natCast` 正反两向都匹配不上。最终解：`← Polynomial.C_ofNat`（把 `(4199 : ℝ[X])` 收成 `C 4199`）
     ＋ `map_add/mul/pow/X/C` ＋ `norm_num`。**结论：字面量化形先统一到 `C` 一侧，再推 `map`，最后算术收尾。**
  ② 生成器模板写 `max(PHI[d])`（`PHI[d]` 是幂→系数字典）→ `max` 返回 `(k, 系)` 元组，报 9 处
     `Type mismatch (k, 1)`。改为 `max(k for k, v in PHI[d])` 一次全清。**连带证伪一条旧怀疑**：
     此前以为「`noncomputable def` 与 `compute_degree!` 不兼容」，实测不是 —— `compute_degree!` 在
     `noncomputable def` 上正常。先怀疑脚本，再怀疑工具链。
  ③ `dvd_sub` 要整除证据不是等式（`⟨c, hc⟩`）；`q ∣ q * s` 用 `dvd_mul_right`（`dvd_mul_left` 给 `q ∣ s * q`）。
- **仍未做**：`IsCoprime (X^k − 1) P₁₁`（`k ≤ 10`）的整链装配（要 `Φ_d = cyclotomic d ℚ` 的识别 ——
  `d = 2,3,5,7` 走 `cyclotomic_prime`、`d = 4,8,9` 走 `cyclotomic_prime_pow`、`d = 6,10` 需
  `Φ_{2m}(X) = Φ_m(−X)` 类技巧；再接 `prod_cyclotomic_eq_X_pow_sub_one`／`cyclotomic.isCoprime_rat`／
  `IsCoprime.prod_left`／`IsCoprime.map`）；`P₁₂`／`P₁₃` 同型；`n ≥ 15` 外推；十个 `Φ_d` 与 sympy
  命题 B 证书（`n = 2..13`）逐条对账 —— 本批是自证，不是对账。
- **口径提醒**：`p11Q` 的系数由递推通道生成、与 344 的 sympy 转录同结论；两通道**共享同一套 §286 递推口径**，
  系统性错误会一起错。唯一的外部见证是 `s_m(2,1) = (−1)^{m+1}/m`（`m = 2..13` 十二档闭式自检）。
  余数只证非零，不证最小；`d = 9` 余数里 `100／6570` 这类大小无结构意义。
- 声明量：8699 theorem（+55）/ 622 lemma（不变）/ 959 def（+0，31 个 `noncomputable def` 按行首口径不入列）。
- 审计：`MODULES=701 / CLOSURE=537 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`。
- 构建：模块 `3148 jobs`（0 error / 0 warning，100 s）；全库 `4242 jobs`（0 error / 10 warning ＝ 基线，49 s）。
- 功能提交 `59cba584`。

#### 第 367 批后的读法（2026-10-23 之后第八批，日期 2026-12-15）

- **新关闭**：三档 `P_n`（`n = 11, 12, 13`）与 `X^k − 1` **对一切 `k`** 不可整除（实域全闭合，含 `k = 0`）；
  以及 `IsCoprime P (X − 1)`／`(X + 1)`／`(X^2 − 1)` 各三条 —— **命题 B 第一次以 `IsCoprime` 形式被机检**，
  虽然只三个因子。
- **结构性读法（重要）**：`X^k − 1` 在 `ℝ` 上的根只有 `±1`，且恒有 `(X − 1) ∣ (X^k − 1)`，故实系数下
  「`∀ k, X^k − 1 ∤ P`」⟺「`P(1) ≠ 0`」。升级律 `not_dvd_pow_sub_one_of_not_dvd_X_sub_one` 就是这条的机器版。
  推论：**本方向的剩余难度全部落在复域**（`k ≥ 3` 的非实单位根）。
- **可复用引擎**：`isCoprime_of_eval_ne_zero : p.eval a ≠ 0 ⟹ IsCoprime p (X − C a)`（对任意 `Polynomial ℝ`）。
  证书是显式 Bezout `C c⁻¹ · p − (C c⁻¹ · q) · (X − C a) = 1`（`c = p.eval a`、`q = p /ₘ (X − C a)`），
  只用 `modByMonic_add_div` ＋ `modByMonic_X_sub_C_eq_C_eval`，**不依赖 `Polynomial.gcd`／`GCDMonoid`**。
  理由记下：`Polynomial` 上没有现成的 `isCoprime_iff_gcd_eq_one`，走 gcd 路要自己搭桥，成本远高于造证书。
- **手法存档（探针四处坑）**：
  ① `modByMonic_add_div` 的签名是 `(p q : R[X])`，**没有 monic 参数**（与 `modByMonic` 一族不同）。
  ② 反向重写 `rw [← hdiv]` 会炸：`p` 同时嵌在 `p.eval a` 与 `p /ₘ (X − C a)` 里。解法是先把出现抽干净 ——
     `generalize hc : p.eval a = c at h ⊢` ＋ `set q`／`set r`。
  ③ `change ¬ (X - C (1:ℝ) ∣ p11P)` 会撞 `isDefEq` heartbeats 200000（`1 : ℝ[X]` 与 `C 1` 的定义相等要在
     37 项表达式上判定）。改用桥定理 `X_sub_one_eq_C_one : (X − 1) = X − C 1`（`by simp`）＋ `rw`。**桥比 `change` 稳。**
  ④ `mul_add` 展开后是 `1 + A + B`，不是 `1 * A`，故 `one_mul` 报 "no occurrence of `1 * ?a`"；删掉，`ring` 直接闭合。
- **仍未做**：`IsCoprime P (X^k − 1)`（`k ≥ 3`，含 `X^3 − 1 = (X − 1)(X^2 + X + 1)` 那个判别式 `−3` 的二次因子）、
  `a ∈ ℂ` 版本、`n ≥ 14`、与 sympy 命题 B 证书（`n = 2..13`）逐条对账。
- **口径提醒**：`IsCoprime P (X^2 − 1)` 由 `IsCoprime.mul_right` 从 `X − 1`／`X + 1` 拼出，**不是独立证明**；
  `unitCoprime_verdict` 是 18 项合取打包，不当第 34 条之外的新结论引用。
  本批 0 `def`（`theorem` 侧 `+34`），故 `959` 未变是真实的零新增，不是口径漏计。
- 声明量：8644 theorem（+34）/ 622 lemma（不变）/ 959 def（+0）。
- 审计：`MODULES=700 / CLOSURE=536 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`。
- 构建：模块 `3150 jobs`（0 error / 0 warning，48 s）；全库 `4241 jobs`（0 error / 10 warning ＝ 基线，58 s）。
- 功能提交 `ace6b5a0`。

#### 第 366 批后的读法（2026-10-23 之后第七批，日期 2026-12-15）

- **新关闭**：`n = 11, 12, 13` 的 `P_n` 由 `ℝ → ℝ` 函数升成 `Polynomial ℝ` 对象（`p11P`／`p12P`／`p13P`），
  并配上四类接口：求值桥（`pXXP.eval a = pXXPoly a`）、次数（`37／47／56`）、缺项（`coeff 36／46／55 = 0`）、
  三点取值（`a = 0, 1, −1`）。**`IsCoprime` 一类命题从此可以陈述**，此前是"无法陈述"而非"没时间证"。
- **读法（转录取证强度）**：桥的证明是一步 `simp [pXXP, pXXPoly]`，没有任何约化，故它等价于
  "系数向量逐项相等"。抄错任何一位都会当场报错 —— 转录层被证书钉死。但三个**函数定义**本身来自
  344／345／348 的 sympy 生成链，本批不重算，故"桥／次数／三点值"三道截面**同源、不独立**；
  上游若错，本批原样继承。
- **可复用范式**：对显式定义的多项式，`unfold pXXP` ＋ `compute_degree!` 一条命令即出次数
  （360／358 时代是一条条 `natDegree_add_eq_left_of_natDegree_lt` 手搭）。代价是要 `maxRecDepth` 放宽。
- **手法存档（首轮 5 错 ＋ 2 警告）**：
  ① `maximum recursion depth`（47／56 项多项式上 `compute_degree!` 与 `simp`）→ 文件级
     `set_option maxRecDepth 10000`；这是环境适配，不是数学，别的文件未必有。
  ② `simp [p12P]` 对 `coeff 46` 留下一元目标 `coeff 1 46 = 0`：尾项 `C 1` 被化成多项式常量 `1`，
     其系数化简引理是 `Polynomial.coeff_one`（不在默认 simp 集）。
  ③ 修补时无差加 `Polynomial.coeff_one` 到三档 → `p11P`／`p13P` 触发 `unused simp argument` 警告；
     改为按"常数项是否为 `C 1`"条件化。
  ④ 生成器模板两处坑（落盘前自查发现，未进编译）：负值分支会把 `+166320` 生成成 `(-1 : ℝ)`；
     无条件加 `coeff_one`。**教训：机械生成要"值进证书"，数值直接来自解析结果，中途不写 `if` 改形。**
- **仍未做**：`IsCoprime`／`gcd(P_n, a^k − 1) = 1` 本身（一个字未碰）、复域 `ℂ`（命题 B 的真陈述在 ℚ＋ℂ 上）、
  `n ≥ 14`（`p14Poly` 不存在）、`p_n` 通项、上游 sympy 链的独立复核。
- **口径提醒**：`p11P`／`p12P`／`p13P` 是 `noncomputable def`，按 `scripts/s257_sorry_scan.py` L34 的
  `^def ` 口径不计入 `def` 列，故 `959` 未变（不是零新增），`theorem` 侧 `+19`。
  `polyCoeffs_verdict` 是打包（12 项合取），不当第 19 条之外的新结论引用。
- 声明量：8610 theorem（+19）/ 622 lemma（不变）/ 959 def（+0，口径见上）。
- 审计：`MODULES=699 / CLOSURE=535 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`。
- 构建：模块 `3147 jobs`（0 error / 0 warning，102 s）；全库 `4240 jobs`（0 error / 10 warning ＝ 基线）。
- 功能提交 `7d75d363`。

#### 第 365 批后的读法（2026-10-23 之后第六批，日期 2026-12-15）

- **新关闭**：`qProd` 的**系数矩** —— 系数和、交错和、偶/奇分半，以及 `fullRest` 的同型两条。
  此前系数层没有定理（350–360 只给次数，363／364 只给 `a = ±1` 两点取值）。
  落点：通用桥 `coeff_sum_eq_eval_one`／`coeff_alt_eq_eval_neg_one`（对任意 `Polynomial ℝ` 成立）→
  `evenSum`／`oddSum` ＋ `odd_filter_eq` ＋ `even_add_odd` ＋ `alt_eq_even_sub_odd` →
  `qProd_coeff_sum_closed`（`Σ cᵢ = N!/2^⌊N/2⌋`）／`qProd_coeff_alt_closed`（`Σ (−1)ⁱcᵢ = ⌊N/2⌋!`）→
  `qProd_evenSum_closed`／`qProd_oddSum_closed`（`E/O = (A ± B)/2`，`hA`／`hB` ＋ `linarith`）→
  `fullRest_coeff_sum`／`fullRest_coeff_alt_sum`（后者带 `(−1)^(n−1)`）。数值档 `coeffSums_table`：
  `N = 3,4,8` 的 `E/O = 2/1`、`4/2`、`1272/1248`。
- **读法（聚合有损，勿当系数表）**：`N ≤ 2` 三档 `E/O` 全同（`1/0`）而多项式不同 ——
  `qProd 2 = 1`、`qProd 3 = 1 + X + X²`。故"矩相同"不蕴含"多项式相同"，引用时只能说"矩"，
  不能说"系数"。`E − O = ⌊N/2⌋!` 是 `hB` 本身，属读法不是新定理。
- **可复用接口**：两座桥不依赖 `qProd` 家族，是 §303.8 系数侧的前置 —— 一旦
  `p11Poly`／`p12Poly`／`p13Poly`（现为 `ℝ → ℝ` 函数：`KoenigsEleventh` L38、`KoenigsTwelfth` L36、
  `KoenigsThirteenth` L39）升成 `Polynomial ℝ` 对象，系数和／交错和即可直接读，不必逐阶手算。
- **手法存档（三处 ＋ 两条弃用）**：
  ① `if_pos`／`if_neg` 已弃用，改 `ite_eq_left`／`ite_eq_right`（363 已记同类，本批在同一条
     `neg_one_pow_eq_ite` 链上再犯：`split_ifs`／`ite` 系列模板复用前须查当前等价名）。
  ② **判决里的"关系式"先用数值档试**：`(E+O)−(E−O)` 我写成 `2 * ↑(⌊N/2⌋)!`，实为 `2O = A − B`；
     Lean 报 unsolved goals，目标形如 `↑N.factorial * 2⁻¹^(N/2) − ↑(N/2)! = ↑(N/2)! * 2`。
     这是本批唯一被编译器当场抓出的**数学**错误，其余全是写法。
  ③ `rw` 已闭合目标后仍接 `ring` → `No goals to be solved`，删 `ring` 即过。
  ④ 模块头占位行不得进编译（首次编译前已整行换成真 `/-`），故未重演 364 的两连错。
- **仍未做**：逐项系数（只到矩）、`posF`／`qF` 单因子系数、`fullRest` 的偶/奇分半、`n ≥ 15`、
  复域 `ℂ`、`IsCoprime` 整链（§303.8 命题 B，卡在 `p_n` 无多项式对象）、`p_n` 通项。
- **口径提醒**：审计的 `def` 计数按行首 `^def ` 匹配（`scripts/s257_sorry_scan.py` L34），
  `noncomputable def` 不计入 —— 本批两条故 `959` 未变，不作"零新增声明"解读；
  `theorem` 侧 `+15` 与本批 15 条定理（含打包 `coeffSums_verdict`）相符。
- 声明量：8591 theorem（+15）/ 622 lemma（不变）/ 959 def（+0，口径见上）。
- 审计：`MODULES=698 / CLOSURE=534 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`。
- 构建：模块 `3060 jobs`（0 error / 0 warning）；全库 `4239 jobs`（0 error / 10 warning ＝ 基线）。
- 功能提交 `4f45f894`。

#### 第 364 批后的读法（2026-10-23 之后第五批，日期 2026-12-15）

- **新关闭**：`qProd` 在 `a = −1` 处的**值**（此前只有 355 的"`−1` 处非零"＋360 的次数，没有值）。
  落点：`qF_eval_neg_one`（单因子 `if Even (m+1) then ↑((m+1)/2) else 1`）→ `nVal`／`qNumNeg`
  （`ℕ` 计数）→ `qProd_eval_neg_one_nat` → **`qNumNeg N = ⌊N/2⌋!`**（`ℕ` 归纳，`by_cases h : Even (N+1)`
  两档）→ `qProd_eval_neg_one_closed : eval (−1) = ↑(⌊N/2⌋!)`；`qProd_eval_neg_one_pos`（由
  `Nat.factorial_pos` 直接得，不走"因子非零乘积非零"）。数值档 `qNumNeg 0..8 = 1,1,1,1,2,2,6,6,24`。
- **读法（可直接引用的组合事实）**：`−1` 处 `sqPoly t ↦ t`、`geomPoly (m+1) ↦ 1`（项数奇），故只剩
  `m` 奇那半串贡献：`eval (−1) = ∏_{m<N, m 奇}(m+1)/2 = ⌊N/2⌋!`。与 363 的 `+1` 侧（`N!/2^⌊N/2⌋`）
  合看：`+1` 侧"偶档减半、奇档原样"，`−1` 侧"偶档归 1、奇档减半后只剩 1..⌊N/2⌋" —— 同一串因子的
  两种塌缩。两侧之积 `N!·⌊N/2⌋!/2^⌊N/2⌋` 只是算术合成，**未单独机检**，引用时须注明属读法。
- **手法存档（五条新错，全是写法／命名）**：
  ① 模块头要用块注释 `/-` 开头；只写内容＋结尾 `-/` 会得到 `unexpected identifier; expected command`
     连带 `invalid 'import' command`。
  ② `import` 的名字是**模块名**（`MUFPFormalization.…`，包名＋文件名），`MUFPF` 只是命名空间；
     写错得到 `unknown module prefix`，且 Lean 会把整串 search path 打出来，别误判成路径／olean 问题。
  ③ `absurd : a → ¬a → b`，**第一参数是命题本身**：首支握 `h : Even …` 时写
     `absurd h (not_even_…)`；写反会得到 `… expected ¬¬Even …`。
  ④ `split_ifs` 两**不对称**：首支握 `c`、次支握 `¬c`，两分支不能套同一模板（本批次支须
     `absurd (even_…) h`）。
  ⑤ `refine ⟨?_, …⟩` 的占位符数须等于合取项数（本批九项），且 tactic 分隔符是 `<;>` 不是 `<<`。
  奇偶档的 `Even`／`¬Even` 事实由 `Nat.not_even_iff.mpr (by omega)`／`Nat.even_iff.mpr (by omega)`
  在 `% 2` 上给出，比经 `Even` 的 `∃` 展开去证更稳。
- **仍未做**：一般 `a`（非 `0, ±1`）的阶／值、`posF`／`prod_posF` 的**值**、`fullRest` 的**系数**、
  `ℚ[a]` 的 `IsCoprime` 整链（§303.8 命题 B）、分子 `p_n` 通项、`n ≥ 15`、复域（`a ∈ ℂ`）。
  `±1` 两档的"值"线索到本批为止已无未做项，后续批重心应回 §303.8。
- **口径提醒**：`qNumNeg`／`nVal` 是 `ℕ` 层计数，`qProd` 是 `Polynomial ℝ`；`qProdNegOne_verdict`
  只是打包，不要当第五条独立结论引用；`qProd` 次数（360）与本批的值是两条独立线，不要相互"代入验证"。
- 声明量：8576 theorem（+14）/ 622 lemma（不变）/ 959 def（+2 = `nVal`／`qNumNeg`）。
- 审计：`MODULES=697 / CLOSURE=533 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`。


#### 第 363 批后的读法（2026-10-23 之后第四批，日期 2026-12-15）

- **新关闭**：`qProd` 在 `a = 1` 处的**值**（此前只有"`±1` 处非零"＋次数，没有值）。落点：
  `qNum N * 2^(N/2) = N!`（`ℕ`，无除法形态）→ `(qProd N).eval 1 = N!/(2:ℝ)^(N/2)`；
  推论 `2^(N/2) ∣ N!`。数值档 `qNum 0..9 = 1,1,1,3,6,30,90,630,2520,22680`。
- **读法（可直接引用的组合事实）**：`qVal` 偶档取 `(m+1)/2`、奇档取 `m+1`，故
  `qNum N = (⌊N/2⌋)! · ∏_{m<N, m 奇}(m+1) = N!/2^(⌊N/2⌋)` —— `N!` 的偶因子被 `2^(⌊N/2⌋)` 除尽，
  奇因子原样留下。于是 `qProd` 在 `a = ±1` 两个"通分公式失效点"上都已有可写下的数（`−1` 侧在排队）。
- **手法存档（三条，都是写法而非数学）**：
  ① `if_pos`／`if_neg` 已弃用，且在此类目标上不重写语句侧那个 `if`；同条件出现两处 `if` 时用
  `split_ifs with h` 一次分尽。
  ② `Nat.cast_prod` 只走**正向**（`↑(∏)` → `∏ ↑`）；反向 `rw [← …]` 在
  `∏ (if … then ↑ … else ↑ …)` 形态上找不到键。
  ③ `Nat.factorial_succ` 给 `(n+1)! = (n+1) * n!`，`calc` 尾步要补 `Nat.mul_comm`；
  `(2:ℝ)` 不是 `↑(2:ℕ)` 的语法形态，`← Nat.cast_pow` 抓不到，须先 `show` 换形。
- **仍未做**：`a = −1` 侧（目标 `qProd (−1) = ⌊N/2⌋!`，需 `Finset.prod_bij` 把"只保留奇数 `m`"的
  因子按 `(m+1)/2` 重编号，预计拆两批）、`posF`／`prod_posF` 的值、`fullRest` 的**系数**、
  `ℚ[a]` 的 `IsCoprime` 整链、分子 `p_n` 通项、`n ≥ 15`、复域、一般 `a` 的阶。
- **口径提醒**：`qNum`／`qVal` 是 `ℕ` 层计数，`qProd` 是 `Polynomial ℝ`；`qProdAtOne_verdict`
  只是打包，不要当第五条独立结论引用。
- 声明量：8562 theorem（+13）/ 622 lemma（不变）/ 957 def（+2 = `qVal`／`qNum`）。
- 审计：`MODULES=696 / CLOSURE=532 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`。

#### 第 362 批后的读法（2026-10-23 之后第三批，日期 2026-12-15）

- **新关闭**：361 的四张 `Nat` 判定表（`n ≤ 39`）被解析证明取代 —— `restGeo`／`zeroRest`、
  `fullRest`、余因子束三条路线对一切 `n`（`fullRest` 带 `2 ≤ n`）成立；并落回实体：
  `(n−1) + deg restGeo = (n−1) + (n−1)/2 + deg fullRest = deg cDenPoly`（`n ≥ 2`）。
- **手法存档（最可复用的一条）**：`Nat` 截断除法不要硬消，用 `Nat.add_mul_div_left` 把
  `(x + y*z)/y` 搬成 `x/y + z`；`sub_add_cancel` 负责"减掉再加回"，`ac_rfl` 负责重排
  （它把带减法的子项当原子，不必先证线性）。这三件套足以处理 `Nat` 的二次分子除常数。
- **仍未做**：`qProd` 在 `±1` 的取值（排队中，需要 `eval` 机器，预计拆两批）、`fullRest` 的系数、
  `ℚ[a]` 的 `IsCoprime` 整链、分子 `p_n`、`n ≥ 15`、复域、`n = 0,1` 的 `fullRest` 边界。
- **口径提醒**：`fullRest` 的**定义**在 `MUFPF.KoenigsDenomFullFactor`（355），
  `natDegree_fullRest` 在 `MUFPF.KoenigsFullRestDegree`（360）——定义与次数定理分居两个命名空间，
  `open` 链两条都要写。
- 声明量：8549 theorem（+13）/ 622 lemma（不变）/ 955 def（不变）。

#### 第 361 批后的读法（2026-12-15）

- **新关闭**：四条次数闭式（351／357／358／360）现已证明落在同一条算术恒等上——`restGeo`、`zeroRest`、
  `fullRest` 三路线在 `ℚ` 上对一切 `n` 相等，且 `fullRest` 路线的 `X+1` 档与 `restGeo` 的 `X` 档逐项相消
  （`fullRest_total_eq_restGeo_total`）。
- **仍未做**：`Nat` 一般 `n` 封口（现只有 `n ≤ 39` 的 `decide` 穷举）、`qProd` 在 `±1` 的取值、
  `fullRest` 的系数、`ℚ[a]` 的 `IsCoprime` 整链、分子 `p_n`、`n ≥ 15`、复域。
- **可复用**：①要在一般 `n` 上做有理数恒等，搬到 `ℚ` 用 `ring`，别在 `Nat` 上硬碰截断除法
  （`ℤ` 也不行，不是域）；②`decide` 可核 40 项以内的 `Nat` 穷举表，不必 `native_decide`；
  ③同一命题只证一遍、其余用 `:= 已有定理 n` 复用。
- 声明量：8536 theorem（+10）/ 622 lemma（不变）/ 951→955 def（+4，`chkRest` 等四个判定函数）；
  行首 `noncomputable def` 1090（不变）。
- 口径提醒：`zeroRest` 与 `restGeo` 同型（357 已证次数相等），本批只登记不复算。

#### 第 360 批后的读法（2026-12-14）

- **新关闭**：`qProd` / `fullRest` / `mixedProd` / `cmbG` / `prodPos` 五处次数与首一 —— §303.8 的
  「余因子次数」至此整笔清空（九项次数总账见笔记 §308.9）。
- **仍未做**：`qProd` 在 `±1` 的两条数值闭式、一般 `n` 的符号恒等式（现仅 `n = 3..6` 数值档）、
  `ℚ[a]` 的 `IsCoprime` 整链、分子 `p_n`、`n ≥ 15`、复域、Koenigs 迭代解析存在性。
- **可复用**：①`natDegree_prod_of_monic` ＋ `sum_range_id` 直接吃乘积次数，不必归纳；
  ②`omega` 遇 `N*(N−1)/2` 这类非线性被除数会失败，结论必须先折成可加式再用 `Nat.add_sub_cancel_left`；
  ③`Monic.of_mul_monic_left` / `_right` 取决于待证因子在乘积的哪一侧，用错会报"因子顺序被换掉"。
- 声明量：8526 theorem（+18）/ 622 lemma（不变）/ 951 def（不变）；行首 `noncomputable def` 1090（不变）。
- 口径提醒：`cDenPoly` 在 `MUFPF.KoenigsDenomPoly`，不在 `KoenigsRestDegree`——新模块 `open` 链要逐个核。

#### 第 359 批后的读法（2026-12-14）

- **新关闭**：355 未给的「`sqPoly` 次数」——`2t − 2`（`t ≥ 1`），首一同步落地；`qF` 偶档分支的次数
  已可用（`m` 奇 ⟹ `m − 1`）。另新增纯算术引理 `∑_{m<N} (m % 2) = N/2`，是偶档因子个数。
- **仍未做**：`qProd` / `fullRest` / `prodPosF` 次数——360 走 `cmbG` 路线合成（不经 `if` 归纳）。
- **可复用**：①`sum_mod_two` 已成通用工具；②`C 1` ↔ `1` 的改写范式
  `rw [show … = … − C 1 by rw [C_1]]` 再 `exact`；③新模块开笔先核 `open` 链——缺 `open` 会伪装成
  `Function expected` ＋ `whnf` 心跳超时。
- 声明量：8508 theorem（+9）/ 622 lemma（不变）/ 951 def（不变）；行首 `noncomputable def` 1090（不变，本批无 def）。
- 注意：本批模块零 `noncomputable def`，故 951 与 1090 双双不动，与 358 的「+1 def 不入列」口径相反方向。

#### 第 358 批后的读法（2026-12-14）

- **新关闭**：351 的「无除法形态未接数学意义」——分母次数落地 `(n−1)(n+2)/2`；352 未给的
  「`geomPoly` 首一性与次数」；「余因子次数」清到只剩 355 的 `fullRest`（两侧补因子
  `restGeo`／`zeroRest` 均为 `(n−1)n/2`）。
- **仍未做**：`fullRest`（355）次数与 `sqPoly` 次数；要 `∑ (m % 2) = N / 2` 计数，留给第 359 批。
- **可复用三条**：①首一性用 `Monic.of_mul_monic_right` 从「积首一」倒推；②次数用 `Monic.natDegree_mul`
  两端对照；③`2·d = P` → `d = P/2` 走 `Nat.mul_div_cancel_left`，不必先证整除。
- **口径提醒**：`rw` 键控匹配对 `C 1` 与 `1`、`range (n−1)` 与 `range (x+1)` 都敏感；跨写法一律
  用 `_gen` 版本或 `exact`。证伪脚本必须逐字照 Lean 定义（本批首跑因 `range(1,n)` 偏移 26 项全红）。
- 声明量：8499 theorem（+20）/ 622 lemma（不变）/ 951 def（不变，`noncomputable def` 不入此列）；
  行首 `noncomputable def` 1090（+1，`restGeo`）。

#### 第 357 批后的读法（2026-12-14）

**本批做了什么**：补上第三处零点阶，`cDenPoly n` 在 `{0, 1, −1}` 三处的阶全部成为自然数等式——

  `rootMultiplicity (0) = n − 1`（`1 ≤ n`）；`natTrailingDegree = n − 1`（`1 ≤ n`）

`a = 0` 侧的关键动作是**换余因子**：把 `X^(n−1)` 从 352 的余因子里提出来，得 `zeroRest n = (X − 1)^(n−1) · ∏ geomPoly (m+1)`，`cDenPoly n = X^(n−1) · zeroRest n`，而 `zeroRest n` 在 `0` 处取值 `(−1)^(n−1) = ±1 ≠ 0` ⟹ `X ∤ zeroRest n` ⟹ 上界到手。

**账上变化**：

1. 356 读法里「`a = 0` 侧重数」这条**关闭**；原以为要「`natTrailingDegree` ＋系数账」，实际 `rootMultiplicity_eq_natTrailingDegree'` **不带 `p ≠ 0`**，故零系数账。
2. 三处零点阶总账成表（`0 / 1 / −1` → 下界来源、上界来源、阶），见笔记 §305.9。
3. 新增三条**可复用口径**：`zero_pow` 新签名吃 `n ≠ 0`（不是 `0 < n`）；`rootMultiplicity_eq_natTrailingDegree'` 无需非零假设；`Finset.prod_eq_one` 处理「全 1 之积」。
4. `noncomputable def` 计数 1088 → 1089（`zeroRest`）；行首 `def` 仍 951，两列不同源勿相加。

**仍未做的**：余因子 `natDegree`（355 的 `fullRest`／`qProd` 尚未消费）、复域、一般 `a`（需 `a^m ≠ 1` 类前提）、`n ≥ 15`、`ℚ[a]` 的 `IsCoprime` 整链、分子 `p_n` 对象、`qProd` 两条闭式升格；Koenigs 迭代的**解析存在性**仍未机检——重数形态提供「分母零点阶」，不提供收敛性。

**口径提醒**：`n = 0` 边界仍不打官司（`¬ X^0 ∣ 1` 为假，上界那步在 `n = 0` 失效）；本批全部主定理都带 `1 ≤ n`。

#### 第 356 批后的读法（2026-12-14）

**本批做了什么**：把 352／354／355 的**整除形态**升级为 `rootMultiplicity` **重数形态**——

  `rootMultiplicity (1 : ℝ) (cDenPoly n) = n − 1`（`1 ≤ n`）；`rootMultiplicity (−1 : ℝ) (cDenPoly n) = (n − 1)/2`（无条件）

夹逼口径：下界 `le_rootMultiplicity_iff`，上界 `rootMultiplicity_le_iff`；上界的非整除来自 352 的 `rest_not_dvd` 与 354 的 `negCount_succ_not_dvd`；消去幂因子用 `mul_left_cancel₀`（`ℝ[X]` 自带 `NoZeroDivisors`），**不引** `IsLeftCancelMulZero`（全 mathlib 未见 `ℝ[X]` 实例），也不用除法／极限／解析存在性。

**账上变化**：

1. §303.8 第 1 条「`rootMultiplicity` 桥」**关闭**；350–355 的整除形态在本批闭环。
2. `a = ±1` 两侧的阶从「整除形态」变成**自然数等式**，可直接与 mathlib 的重数引理复合（`pow_rootMultiplicity_dvd`、`pow_rootMultiplicity_not_dvd` 一类）。
3. 新增三条**可复用工程口径**：`mul_left_cancel₀` 优先于 `mul_dvd_mul_iff_left`（后者要 `IsLeftCancelMulZero`，`ℝ[X]` 无实例）；指数改写必须用 `conv_lhs`（否则 `rw` 会把 `cDenPoly n` 的实参一并改写）；`simp at h` 已闭合目标后不能再接 `norm_num`（报 `No goals to be solved`，是 error）。
4. 新增两条**未做项**：`a = 0` 侧重数（需 `natTrailingDegree` ＋系数账）、余因子 `natDegree`。

**仍未做的**：0 侧重数、余因子次数、复域、一般 `a`（需 `a^m ≠ 1` 类前提）、`n ≥ 15`、`ℚ[a]` 的 `IsCoprime` 整链、分子 `p_n` 对象、`qProd` 两条闭式升格；Koenigs 迭代的**解析存在性**仍未机检——重数形态**不**提供收敛性，只提供「分母的零点阶」。

**口径提醒**：本批只有「分母的零点阶」，不含「解的存在性／唯一性」；`def` 侧本批 **0** 个新增 `noncomputable def`（与 355 的 def 口径无增量）。

#### 第 355 批后的读法（2026-12-13）

**本批做了什么**：把第 352 批（`a = 1` 侧）与第 354 批（`a = −1` 侧）两副因子化合成**一条**，
并用「偶档联合提公因子」把两束因子同时提净——全程不引除法。

  主定理：`cDenPoly n = (X − 1)^(n−1) · ((X + 1)^((n−1)/2) · (X^(n−1) · qProd (n−1)))`

支点：`sqPoly t · (X² − 1) = X^(2t) − 1`（`geom_sum_mul (x := X²)`），于是
`X^(2t) − 1 = (X − 1)(X + 1)·sqPoly t`——偶档一个因子同时供两束，这是 352／354 各自办不到的一步。

**账上变化**：

1. 「两侧零点阶」从**两个分开的整除形态**变成**一条式子同时读出**：`(X − 1)^(n−1)` 与
   `(X + 1)^⌊(n−1)/2⌋` 在同一条分解里，余因子 `fullRest n` 在 `±1` 都不为零。
2. 第 354 批读法里那条「两侧合并的单条全因子式」**关闭**。
3. 新增两条可写进论文的**算术闭式**（数值层）：`qProd(1) = N!/2^{⌊N/2⌋}`、`qProd(−1) = ⌊N/2⌋!`
   ——它们说明「余因子在两端点不消失」不是巧合，而是阶乘结构。
4. 新增两条**工程口径**（可复用）：`eval` 推 `Finset.sum` 必须显式 `eval_finsetSum`；
   `prod_congr` 在 `rw` 位置会反向，需 `have` 定向。

**仍未做的最大一条**：`rootMultiplicity` 桥（阶仍是整除形态）。其次：余因子次数、复域、`n ≥ 15`、
`ℚ[a]` 的 `IsCoprime`、分子 `p_n` 对象、`sqPoly` 两条闭式升格为定理。

**口径提醒**：本批**不**主张「首一性/次数」的任何新结论；`def` 侧只报增量（+9），
不与历次「951 def」相加（不同源）。
#### 第 354 批后的读法（2026-12-13）

**本批做了什么**：把第 353 批的**逐因子**模板装成**乘积级定理**，并补上此前只有数值证据的**计数桥**。

三块：

1. 计数桥 `card_odd_range : #{m < N \| Even (m+1)} = N / 2`（`card_step` ＋ `card_step_two` ＋
   `Nat.strong_induction_on` ＋ `Nat.add_div_of_dvd_right`）。
2. 乘积级因子化 `prod_neg_factor : ∏_{m<N}(X^(m+1) − 1) = (X+1)^{#偶} · ∏_{m<N}(if Even (m+1)
   then −altPoly (m+1) else X^(m+1) − 1)`（具名因子 `rawDenF` / `negDenF`）。
3. 拼装与阶：`cDenPoly n = (X+1)^{(n−1)/2} · negRest n`（`cDenPoly_neg_order`）、
   `negRest n` 在 `−1` 处非零、`(X+1)^{negCount n + 1} ∤ cDenPoly n`。

**账上变化**：

1. 「`a = −1` 零点阶 `⌊(n−1)/2⌋`」由第 353 批的**逐因子 ＋ 数值**升为**定理（整除形态）**——
   与 `a = 1` 侧（第 352 批）同口径，两个特殊点的零点阶至此都在账上。
2. 第 353 批读法里那条「仍未做的最大一条（拼装）」**关闭**；§301.8 第 1、2 两条（拼装层、`X^(n−1)` 束）
   同批关闭。
3. 新增一条**可复用工程口径**：对 `∏_{m<N} f m` 做归纳而 `f` 里含 `m + 1` 型下标时，
   必须把因子提成具名函数，否则 `Finset.prod_range_succ` 的代入会把 `Even (m+1)` 变成
   `Even (1+N)`，与假设 `Even (N+1)` 不同形、`ite_eq_*` 失配（§302.4）。

**仍未做的最大一条**：`rootMultiplicity` 桥（阶的形态仍是整除，不是 `Polynomial.rootMultiplicity`），
以及「两侧合并的单条全因子式」。次数、复域、`n ≥ 15`、`ℚ[a]` 的 `IsCoprime`、分子 `p_n` 对象仍未动。

**口径提醒**：`negRest` 的显式端点值有闭式 `2^{⌈(n−1)/2⌉} · ∏_{偶 k ≤ n−1} k`（§302.6 D 通道），
这是「余因子非零」的**算术**根据，可写进论文；但它是数值/算术事实，定理里只用「≠ 0」。

#### 第 353 批后的读法（2026-12-13）

**本批做了什么**：`a = −1` 侧的**逐因子模板**。造交替几何和 `altPoly k := ∑_{i<k} (−X)^i`，
用 `geom_sum_mul (x := −X)` 一步得 `altPoly k · (−(X+1)) = (−X)^k − 1`；偶 `k` 时 `(−X)^k = X^k`，
于是 `X^k − 1 = (X + 1) · (−altPoly k)`，且余因子在 `−1` 处取值 `−k ≠ 0`
（偶指数零点**恰一阶**）；奇 `k` 该因子在 `−1` 处取值 `−2 ≠ 0`（不贡献零点）。

**账上变化**：

1. 「`a = −1` 零点阶 `⌊(n−1)/2⌋`」的**逐因子**部分从数值升为机检。此前它只在第 351 批
   §299.5 的数值表里（`n = 2..11`）；本批把每个因子的行为固定下来，数值表扩到 `n = 14`。
2. 第 352 批 §300.8 第 1 条（「`a = −1` 侧未做，需 `X^k + 1` 对称因子化」）**已部分关闭**：
   缺口从「不知道怎么做」变成「已做逐因子、只剩拼装」。
3. 新增一条**已定位前置**：拼装层需要偶/奇拆分 ＋ 计数桥 `card = (n−1)/2`
   （或 `k = 2j` 配对 ＋ `prod_bij`）。这是第 354 批的全部工作量。

**仍未做的最大一条**：**拼装**（`(X + 1)^⌊(n−1)/2⌋ · 余因子`、余因子非零、非整除性）。
本批**没有**声称 `cDenPoly` 的阶已是定理；它仍是数值结论 ＋ 模板机检。

**口径提醒**（与 352 同）：阶仍走整除形态，不引 `Polynomial.rootMultiplicity`；
`a = −1` 侧因「只有偶数 `k` 贡献」而必须显式计数，这一点在论文里若用语言描述须点明。

#### 第 352 批后的读法（2026-12-13）

**本批做了什么**：把 `cDen` 的每个因子按几何和拆开，得主因子化
`cDenPoly n = (X − 1)^(n−1) · (X^(n−1) · ∏_{m<n−1} geomPoly (m+1))`，并证余因子在 `a = 1`
处非零（`= (n−1)!`）且不被 `X − 1` 整除 —— 即「`a = 1` 处零点阶恰为 `n − 1`」的整除形态。
另给函数级公式 `cDen a n = (a−1)^(n−1)·(a^(n−1)·∏ ∑_{i<m+1} a^i)`。

**账上两件变化**：

1. 「`a = 1` 零点阶 = `n−1`」从第 347 批的**数值**升为**机检（整除形态）**。此前它只在
   第 347 批「`a = 0` / `a = 1` 处零点阶恰为 `n−1`」的结论里出现（那批走的是几何和分解
   的标量版）；本批把它做成**对象级因子化**，可直接复用到别的写法。
2. 新增两条**具体前置**（都不做，但列为「已定位」而非「未知」）：
   - `geomPoly` 首一 ＋ `natDegree = k − 1`（把 §300.7 的结构核算变成定理的前置）；
   - 余因子次数 `2·natDegree(rest) = n(n−1)`。
   两条都只是第 351 批已有换元术的复用，属「低成本可关」项。

**仍敞着的最大一条**：`a = −1` 侧的重数 `⌊(n−1)/2⌋`。它需要 `X^k + 1` 侧的对称因子化
（`k` 偶时 `X^k − 1` 在 `−1` 处消失），是本批**唯一**被明确指出的「同族但未做」项——
模板已由本批给出（§300.3 第 2 条）。

**口径提醒**：本批的「阶」是整除形态，不是 `Polynomial.rootMultiplicity`；论文若用后者
须补桥（已入账）。

#### 第 351 批后的读法（2026-12-13）

**本批做了什么**：给 `cDenPoly` 补 `natDegree`，形式是**无除法**的
`2 * (cDenPoly n).natDegree = (n − 1) * (n + 2)`（`n ≥ 2`）。链：`natDegree_X_pow_pred` →
`natDegree_factor_prod`（`natDegree_prod_of_monic` ＋ `natDegree_X_pow_sub_C`）→ `sum_shift`
（`sum_range_succ'` 一次平移）→ `natDegree_eq_sum`（`(n−1) + ∑_{i<n} i`）→ `natDegree_two_mul`
（换元 `n = x+1` ＋ `sum_range_id_mul_two` ＋ `ring`）→ `natDegree_pos` →
`natDegree_two_mul_small`（`n = 2..6` → `4/10/18/28/40`）→ `natDegree_verdict`。

**账上的三件变化**：

1. 「`deg_a cDen = (n−1)(n+2)/2`」从**数值观察**升为**机检定理**（无除法形式）。虽是等价
   记号，但此前第 347／350 两批都把它列为未做项，本批结清。
2. 新增一条**登记而不做**的条目：**除法桥**（`2 ∣ (n−1)(n+2)` ＋ `Nat.div_mul_cancel`，
   把无除法形式换成 `(n−1)(n+2)/2`）。不做的理由：纯记账，对结论零贡献；代价：论文若要写
   商式须补一条桥（§299.3）。
3. `a = −1` 处零点阶的数值范围从「`n ≤ 13` 只在第 347 批谈过」收窄为「`n = 2..11` 逐档
   核到 `⌊(n−1)/2⌋`」，**仍不是定理**——这是本批唯一擦边但未推进的项（§299.5 末段）。

**对主线的位置**：分母侧现在有「对象（350）＋ 首一/零点集（350）＋ 次数（351）」三件；
分子侧仍只有「函数 ＋ 逐阶系数」，两者还不能在同一环里相见。**下一步的自然接口**是
「分子侧多项式对象」，它同时解锁 `IsCoprime`（命题 B 的整链形式）与「`P_n` 次数」两件事，
是当前最省的一次性投入。

**口径提醒（沿用）**：`cDen 数值`、命题 A／B 判决、第 349 批的实数域结论，本批一律未动。

#### 第 350 批后的读法（2026-12-12）

- 新入链：`KoenigsDenomPoly.lean`（提交 `7a31ec47`）—— 分母的**多项式对象**：`cDenPoly n = X^(n−1) * ∏_{m ∈ range(n−1)}(X^(m+1) − 1)`。此前 `cDen` 只是函数 `ℝ → ℕ → ℝ`，`natDegree`／`Monic`／`IsCoprime` 三个词进不了 Lean；本批补上对象。
- 焊点 `cDenPoly_eval`：`(cDenPoly n).eval a = cDen a n`（∀ a n）——对象正确性由定理承担，不再是断言。
- 首一链：`Monic.mul`＋`(monic_X_add_C 0).pow`＋`monic_prod_of_monic`＋`monic_X_pow_sub_C` ⟹ `cDenPoly_ne_zero` **无条件**（比 §327 的 `cDen_ne_zero`（需 `a ≠ 0`）强：对象恒非零，函数在某点为零是另一件事）。
- 零点集完整化（对象层，无 `a ≠ 0` 前提）：`eval a = 0 ↔ (2 ≤ n ∧ a = 0) ∨ ∃ m ∈ range(n−1), a^(m+1) = 1`；由此 `n ≥ 2` 时常数项为 0。
- **仍未做**：`natDegree`（`(n−1)(n+2)/2`，卡在 ℕ 除法账而非数学）、`ℚ[a]`／`ℂ` 上的 `IsCoprime`（对象在 ℝ 上，换域＝双写风险）、分子侧 `p_n` 对象。故本批是**底座**，不是次数或互素的清偿。
- 审计：`MODULES=683 / CLOSURE=519 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`，`683 = 519 + 164`；声明量 `8380 theorem / 622 lemma / 951 def`；全库 4224 jobs 0 error / 10 warning ＝ 基线。

#### 第 349 批后的读法（2026-12-12）

- 新入链：`KoenigsUnitRootNonzero.lean`（提交 `65cacf3b`）—— 命题 B 的**实数域**投影机检：`unitPart a n = 0 → p_nPoly a ≠ 0`（`n = 7..13`）。链条＝`prod_eq_zero_iff` 拆因子 ＋ `real_unitroot` 得「零点 ⇒ `±1`」；`n ≥ 3` 补反向得**零点集恰为 `{±1}`**；七个分子 `±1` 处 `norm_num` 非零。
- **命题 B 状态改写**：从「只有 sympy 证书」→「ℝ 上机检 ＋ `ℚ[a]` 上 sympy 证书（`gcd(P_n, a^k − 1) = 1`，`n = 2..13`、`k = 1..12`，故含复域含义）」。**仍未做**：Lean 侧 `IsCoprime`（两障碍：`p_nPoly` 非 `Polynomial ℚ` 元素；复档需全部 `k` 次单位根）。故本条**不是**命题 B 的整链清偿。
- 覆盖口径：只到有命名多项式 def 的七阶（`n = 2..6` 无 `p2Poly..p6Poly`）。`unitPart_zero_iff` 的 `hn : 3 ≤ n` 是硬前提，`n = 2` 档零点集只有 `{1}`。
- 端值符号提醒：核多项式按「内容取正」抽出后，`n = 8 / 10 / 12` 与对应模块的 `p_nPoly` **符号相反**（模块把符号吸收进前置系数）；绝对值一致（`180 / 5040 / 20160 / 181440 / 907200 / 19958400 / 119750400`）。跨模块引用端值时**必须核对符号**，不得凭记忆。
- 审计：`MODULES=682 / CLOSURE=518 / ORPHANS=164 / MISSING_OLEAN=1（Scratch198）/ SORRY_LINES=0`，`682 = 518 + 164`；声明量 `8371 theorem / 622 lemma / 951 def`；全库 4223 jobs 0 error / 10 warning ＝ 基线。

#### 第 348 批后的读法（2026-12-12）

- 新入链：`n = 13`（`KoenigsThirteenth.lean`，提交 `37ba5e23`）：`s₁₃ · cDen a 13 = 4 a¹⁰ b¹² P₁₃`；`P₁₃` 56 项 / 次 56 / 只缺 `a⁵⁵` / 常数 7 / 首项 `52003`；`4 P₁₃(1) = 12!`、`4 · 52003 = 208012 = C₁₂`、`P₁₃(−1) = 166320`；`cDen 2 13 = 357589640830644602924544000 = cDen 2 12 × 8190`；`s₁₃(2,1) = 1/13`。
- 第 347 批的**命题 A** 再验证一阶：`cDen a 13 = a¹⁰ · (a² Q₁₃)`、`s₁₃ · (a² Q₁₃) = 4 b¹² P₁₃`、次数账 `90 − 10 = 80`。命题 A 未被推翻，也仍不是定理（它逐阶成立是结构性的，但通项没给）。
- 新数据一条：前置幂 `p(13) = 10`（`n = 11/12` 均为 8，故 12→13 跳 2）；增量序列奇数阶 `1,2,1,3,1,2`、偶数阶恒 `0` —— 只登记，不外推（第 343 批已证伪一次跨阶外推）。
- **仍挂账、优先级按「能否改变结论」排序**：①命题 B 的 Lean 化（现只有 `n = 2..13` 的 sympy 证书）；②`natDegree` 三件（`deg_a cDen`、首一、只缺次高次）；③`a = −1` 处零点阶；④`P₁₃` 负支零点（`P₁₃(−1) = 166320 > 0` 使「必有根」理由缺失，须换判据）；⑤`n = 14` 与通项；⑥复域与 `a < −1`。
- 读法：本批是「多一个阶 ＋ 一阶冗余验证」，不改任何既有结论；`P_n` 的四条数据族（Catalan 九阶、阶乘十二档、只缺次高次九阶、前置幂增量）都停在「数据」档，任何一条都不足以支撑通项猜测。

#### 第 347 批后的读法（2026-12-12）

- **`cDen` 最小性这句话要拆成两条**：命题 A「冗余只落在 `a^{p(n)}`」——本批机检（`n = 10/11/12`：
  `cDen = a^{p(n)} · (a^{n−1−p(n)} unitPart)`，且 `s_n · (约简分母) = 分子` 清分母形式已证）；
  命题 B「`∏(a^k − 1)` 与分子互素」——本批只有 sympy `gcd` 证书（`n = 2..12`，`ALL_COPRIME = True`），
  Lean 侧 `IsCoprime` 未做。**不要把 A 当成 B。**
- 零点集已完整化（去掉 `a ≠ 0`）：`cDen = 0 ↔ (2 ≤ n ∧ a = 0) ∨ (2 ≤ n ∧ a = 1) ∨ (3 ≤ n ∧ a = −1)`。
- 零点阶（多重度）：`a = 0` 与 `a = 1` 处**恰为** `n − 1`（几何和分解 ＋ `G(1) ≠ 0`，机检）；
  `a = −1` 处为 `⌊(n−1)/2⌋`（数值 `n ≤ 12`，未机检）。
- 次数账：`cDen` 次数 `(n−1)(n+2)/2`、首一；约简分母次数差恰等于前置幂表（数值 `n = 2..12`）。
  正式化要 `natDegree`（`cDenPoly` ＋ `Monic` 链），未做。
- 工程坑（新增两条）：`prod_range_succ` 要 `range (n+1)`；`intro` 拆行触发 `linter.style` 警告。

#### 第 346 批后的读法（2026-12-12）

- **已闭**：递推前提最小化（第 344 批登记、第 345 批重列的第 1 项挂账）。新模块 `KoenigsPremiseMin.lean`（123 行 / 6069 字符 / 9 theorem / 0 sorry / 0 warning；单文件检查零输出；模块 3144 jobs 0/0）。**结论分两层**：数学最小前提 = `{a ≠ 0, a ≠ 1, a ≠ −1}` 三条（`s10/s11/s12_recur_min` 均以三条前提重述并通过）；而 `h1..h11` 十一条版本不是冗余写法，它是 `field_simp` 逐条消费的喂料形式——两者并行，旧定理不改。
- **可推出性（机检）**：`pow_ne_one_of_ne_pm_one` —— 由 `a ≠ 1`、`a ≠ −1` 两条推出全部 `k ≥ 1` 的 `a^k − 1 ≠ 0`（依据第 330 批 `real_unitroot`：实单位根只有 `±1`）。故 `h3..h11` 全是推论。
- **必要性口径（机检 + 限定）**：`cDen 1 12 = 0`、`cDen (−1) 12 = 0`、`cDen 0 12 = 0`（后者由本批新增 `cDen_zero_at_zero : ∀ n ≥ 2, cDen 0 n = 0`，从 `cDen a 2 = a(a−1)` 经 `Nat.le_induction` ＋ `cDen_succ` 乘出）。故 `a ∈ {0,1,−1}` 处商无定义；但 Lean 除法全域（除零得 0），三点在命题真值层面未必是反例 —— **「不可删」只能在「使商有意义」的数学口径上说**，不得说成「删掉后命题为假」。
- **路线侧证伪（本轮探针 `%TEMP%\PremiseProbe.lean`）**：仅给 `ha` 的 `s10` 版本（`field_simp` 证明体照抄、`h` 全删）**失败**（留 `(… )⁻¹` 未清）；三条前提的 `s12_recur_min` **通过**。即最小化不是「删前提」，而是「先派生再喂」。
- **审计真值**：`MODULES=679`／`CLOSURE=515`／`ORPHANS=164`（`515+164=679` 自洽）／`MISSING_OLEAN=1`／`SORRY_LINES=0`／`BROAD_SORRY_HITS=0`；声明量 `8315 theorem / 622 lemma / 950 def`（相对第 345 批 `+9 theorem`、`+0 def`）；库根 498 行 / 475 imports；全库 4220 jobs、0 error、10 warning ＝ 基线。
- **本批后仍未闭（按成本升序）**：① `cDen` 最小性 —— 有了 §294.4 的零点结构后，可改述为「`a ∉ {0,±1}` 时每个 `(a^k − a)` 因子都不可省」，由「任一因子为零 ⟹ `cDen` 为零」机检即可，比原抽象论证便宜；② `P_n` 通项（§291.8 线索仍未检验）；③ `n = 13` 未推进；④ `P₁₁`／`P₁₂` 负支零点唯一性未谈；⑤ 区间外（`a < −1`）与复域未覆盖（`ℂ` 上单位根稠密，`cDen` 零点不再只有 `0, ±1`，本批的最小前提**不能**移植到复域）；⑥ Koenigs 解析存在性与解集级双射未机检。

#### 第 345 批后的读法（2026-12-12）

- **已闭**：`n = 12` 全档（`KoenigsTwelfth.lean`，276 行 / 11 theorem / 1 `def`（`p12Poly`）/ 1 `noncomputable def`（`s12Closed`）/ 0 sorry / 0 warning；单文件检查零输出；模块 3143 jobs 0/0；库根追加后 497 行 / 474 imports，`lake build MUFPFormalization` 4219 jobs / 0 error / 10 warning＝基线）。审计：`MODULES=678`／`CLOSURE=514`／`ORPHANS=164`（`514+164=678` 自洽）／`MISSING_OLEAN=1`／`SORRY_LINES=0`／`BROAD_SORRY_HITS=0`；声明量 `8306 theorem / 622 lemma / 950 def`（相对上批 `+11 theorem`、`+1 def`，`noncomputable def` 仍按口径 A 不入列）。
- **`n = 12` 真值（脚本给出，无手算）**：`s₁₂·cDen 12 = −2 a⁸ b¹¹ P₁₂`；`P₁₂` 47 项 / 次数 47 / 只缺 `a⁴⁶` / 常数项 1；首项系数 `29393`，`pre ×` 首项 `= −58786 = (−1)^{13} C₁₁`；`P₁₂(0)=1`、`P₁₂(1)=19958400 = 11!/2`、`P₁₂(−1)=−166320`；`cDen 2 12 = 43661738807160513177600 = cDen 2 11 × 4094`（`4094 = 2¹²−2`）；`s₁₂(2,1) = −1/12`。落盘前 `DIVIDED_DIFF_IS_ZERO` 与 `CLEARED_DIFF_IS_ZERO` 两条符号恒等式均 `True`（`degA = 0`），另有 `s₂..s₁₂` 独立重建与入库分子逐项全等（`ALL_MATCH_2_11`）。
- **两条定理继续并存**：`s12_cleared`（清分母，不需 `cDen ≠ 0`，单位根处同样成立）与 `s12_recur`（除法，前提 `ha` ＋ `h1..h11`）。`hL` 桥＋十一级 `cDen_succ` 链＋`field_simp`＋`unfold`＋`ring_nf` 模板在 `n = 12` 一次通过，说明该模板随 `n` 线性扩展（第 344 批对"模板止于 n = 10"的撤回再获一档支持）。
- **`dP7..dP10` 抄写审计已做（第 344 批登记的那项主动顺延，本批补做）**：`q345d.py` 从四个模块取 `p7Poly..p10Poly` 与 `dP7..dP10` 文本、sympy 符号求导逐项相减，`n = 7..10` 全部相等（项数 `9/15/20/28` 亦一一相等），`DP_TRANSCRIPTION_FAILS = 0`。**判定**：`dP` 的**正确性**风险已双层排除（Lean 侧 `deriv_pXPoly` ＋ 脚本侧无抄写错），残余只是"同一事实两处手写"的**维护性重复**；改成从 `Polynomial.derivative` 派生须重构四个模块与 Bernstein 下游，成本高而收益仅"少一处同步"，**本批不重构，登记为维护性重复；若 `n = 13..16` 每阶再加一份硬编码，累计成本将超过一次重构，届时重启该判定**。
- **三条结构观察各延一阶（仍只是观察）**：Catalan 首项 `n = 5..12` 连续八阶（末项 `−58786`）；核心式在 `a = 1` 取 `(−1)^{n+1}(n−1)!` 十一档全中（`n = 12` 给 `−11!`）；`n ≥ 4` 只缺 `a^{d−1}` 连续九阶（`n = 12` 缺 `a⁴⁶`）。第 343 批已证伪跨阶外推，口径不变：入笔记、不入定理、不入论文。
- **两个工程坑（同族复发，已定纪律）**：① 字符串 `%` 格式化拼 `cDen` 链会错位实参（`%d` 收到 `str`）→ **生成 Lean 语句一律 f-string**；② `rw [` 链条目必须以逗号连接，写成换行分隔报 `unexpected token 'show'; expected ']'`（第 344 批 `e344d.log` 同因第二次）。
- **本批后仍未闭（按成本升序）**：① 递推前提最小化（`h1..h11` 过宽；并回核 `s10_recur` 的 `h5..h9` 是否偶然）；② `cDen` 最小性（只证"够用"）；③ `P_n` 通项（§291.8 线索在 `n = 11`／`12` 上仍未被检验，须 `n = 2..12` 十一档全等才可证）；④ `n = 13` 未推进；⑤ `P₁₁`／`P₁₂` 负支零点唯一性未谈（`n = 7..10` 已闭）；⑥ 区间外（`a < −1`）与复域（`ℂ` 上单位根稠密）仍未覆盖；⑦ Koenigs 定理的解析存在性（收敛性）未机检、解集级双射未构造。

#### 第 344 批后的读法（2026-12-12）

- **已闭**：`n = 11` 全档（`KoenigsEleventh.lean`，262 行 / 11 theorem / 1 `def` / 1 `noncomputable def` / 0 sorry / 0 warning）。`cDen_eleven_eq`、`s11Closed`（`4 a⁸ b¹⁰ P₁₁ / cDen a 11`）、`s11_denom`、`p11Poly_pos_of_nonneg`、`s11_cleared`（清分母恒等式，无需 `cDen ≠ 0`）、`s11_recur`（除法形式，前提 `ha` ＋ `h1..h10`）、`s11Closed_eq_zero_iff`、`s11Closed_ne_zero_of_nonneg`、`s11_lead_coeff`、`cDen_two_eleven`、`witness_s11`、`koenigs_eleventh_verdict`。数值层：`P₁₁` 37 项 / 次数 37 / 缺 `a³⁶` / 常数 3；`4 P₁₁(1) = 10!`；`P₁₁(−1) = −7560`；`cDen 2 11 = 10664811628519910400`；`s₁₁(2,1) = 1/11`；6 组精确有理残差 0。
- **撤回上批一条误判**：第 343 批曾记「嵌套 `field_simp` ＋ `ring_nf` 模板适用范围止于 `n = 10`」。**不成立**：真实原因是 `n = 6` 项的系数漏了 `a^{2n−11} = a¹`（写成 `6 b⁵`，应为 `6 a b⁵`）。补齐后同一套模板在 `n = 11` 直接通过。教训：目标与恒等式不符时，先怀疑语句/系数抄写，再怀疑战术；反解（"要成立需要什么 `Π₆`"）比硬试战术快一个数量级。
- **订正两条旧笔误**：① `n = 9` 前置 `a` 幂旧记 `a⁴ b⁸`，实为 `a⁷ b⁸`（幂序 `n = 2..11`：`0, 1, 1, 3, 3, 4, 4, 7, 7, 8`）；② 「`P₉(0) = 15` 是常数项笔误」这条本身不成立（撤回），`P₉(0) = 15` 无误。§290.2 / §290.3 与账本旧表述以本条为准，原句不删。
- **三条结构观察（仍只是观察）**：Catalan 首项 `n = 5..11` 连续七阶；核心式在 `a = 1` 取 `(−1)^{n+1}(n−1)!` 十档全中；`n ≥ 4` 只缺 `a^{d−1}` 连续八阶。第 343 批已证伪跨阶外推，本批同口径：入笔记、不入定理、不入论文，除非另裁。
- **前提最小化仍欠账**：`s11_recur` 给了 `h1..h10`（过宽）；`s10_recur` 只给 `h5..h9` 却也通过——`field_simp` 会消化冗余前提，这**不等于**前提已最小。
- **本批后仍未闭**（按成本升序）：① `dP7/dP8/dP9/dP10` 仍硬编码，未从 `pXPoly` 用 `deriv` 导出（已登记"主动顺延"）；② 递推前提最小化；③ `cDen` 最小性（只证"够用"）；④ `n = 12` 未推进；⑤ `P_n` 通项（§291.8 的"对 `k` 有限求和"线索在 `n = 11` 上仍未被检验）；⑥ `P₁₁` 负支零点唯一未谈；⑦ 区间外 `a < −1` 与复域未覆盖；⑧ 解析存在性（收敛性）与解集级双射未构造；⑨ `Scratch198.lean` 去留；⑩ `TRUE_SHELL_SWEEP` 58 处 `: True :=`；⑪ T1 剩余四件、S3、B1/B2。
- **审计真值（本批后）**：`677 / 513 / 164 / 1 / 0`，声明量 `8295 theorem / 622 lemma / 949 def`，库根 496 行 / 473 imports，`lake build` 4218 jobs、`error 0 / warning 10`（等于基线）。

#### 第 343 批后的读法（2026-12-11）

- **已闭**：`P₁₀` 负支零点唯一（`KoenigsNegRoot10.lean`，339 行 / 17 theorem / 1 `noncomputable def` / 0 sorry / 0 warning）。链：`dP₁₀` 在 `[−1,−1/2]` 的 29 个基系数全正（min `585167823/268435456 ≈ 2.17992`，首项 `dP₁₀(−1) = 161712`）⇒ 严格单增；`P₁₀(−1) = −7560 < 0 < 1011978765/536870912 ≈ 1.88496 = P₁₀(−1/2)`；`P₁₀` 在 `[−1/2,0]` 的 30 个基系数全正（min 同上，即 `i = 0` 项）⇒ 右段无零点。根在 `(−1,−1/2)`。至此 `n = 7..10` 四档负支唯一全部机检。
- **被证伪并订正的一条**：§290.8 曾预言"`n = 10` 的分段点更靠近 `−1`，甚至 `den ≤ 16` 无可行点"。`q343.py` 在 `den ≤ 64` 扫出 **105 个**可行点，`−1/2`（`den = 2`）即其一且余量最大（`2.17992`）。**「分段点随阶向 `−1` 移动」不成立**——`P₉` 在 `den ≤ 8` 一个可行点都没有，`P₁₀` 在 `den = 2` 就可行。今后分段点一律逐阶脚本重算，禁止跨阶外推。
- **口径提醒**：`w341/w343.bern()` 返回 `N_i = b_i·C(d,i)`，`q343.py` 返回裸 `b_i`；两者的"最小基系数"不同值（右段 `1.88496` vs `0.83453`）。笔记与 Lean 注释统一用 `N_i` 口径。
- **判据与选点的分工**：Bernstein 正性判据四档连续成立（稳健）；选点每阶重算（不稳健、无规律）。因此"`P_n` 通项"即使达成，也省不掉"挑分段点"这一步。
- **本批后仍未闭**：`cDen 11`／`s₁₁`、`P_n` 通项、`dP` 自动导出（第四批顺延）、`s_n,recur` 前提最小化、区间外（`a < −1`）、复域、`b ≠ 0` 前提、`cDen` 最小性。

#### 第 342 批后的读法（2026-12-11）

- **已闭**：`P₁₀` 闭式（`KoenigsTenth.lean`，156 行 / 10 theorem / 1 `noncomputable def` / 0 sorry / 0 warning）。`s₁₀ · cDen a 10 = −2 a⁷ b⁹ P10(a)`，`P10` 29 项 / 最高次 29 / 常数项 3 / 只缺 `a²⁸`；`P10(0) = 3`、`P10(−1) = −7560`、`P10(1) = 181440`；`cDen 2 10 = 5212517902502400`；可积档 `s₁₀(2,1) = −1/10`；首项 `−4862 = −C₉`，Catalan `|C_{n−1}|` 在 `n = 5..10` 连续六阶（观察级，不升格为公式）。
- **边界打开**：`n ≥ 10` 不再因为「分子算不出来」而排在边界外；本批只打开了「闭式」这一层，**负支零点、`cDen 11`、通项仍未闭**。
- **方法产出（比闭式更值钱）**：「先证伪再证明」在本链第一次完整执行 —— 先在 Python 按残余方程独立重建 `s₂..s₉`（不引用任何闭式），**八档逐项与已入库 Lean 分子全等**，才算 `s₁₀`；再做 6 组随机精确有理残差复核（`Fraction`，0 失败）。两处规格错留档：`m = 11` 的截断残差被误当失败（截断残差是下一阶的输入，不是误差）；`P10` 抽取时符号未抽干（`−PN/(2a⁷b⁹)`）。
- **口径升级**：「系数全非负 + 常数项严格正」的求和恒正，先试 `positivity`；`nlinarith` 在 29 项 / 系数 16709 规模上失败（`KoenigsNinth` 19 项能过只是规模在阈值内，不是方法可靠的证据）。
- **口径差异（不推翻旧观察）**：第 338 批 `v338` 记 `P₁₀`「29 项 / 次数 32 / 总 `a` 次数 36」，实测 29 项 ✓、总 36 ✓，但独立分子次数是 **29**（`a⁷` 为极大前置）；「32」是 `a⁴` 前置口径。
- **主动顺延**：`dP` 自动导出（`dP7/dP8/dP9/dP10` 仍硬编码）——本批优先解锁边界，技术债顺延，不是遗漏。
- **本批后仍未闭**：`P₁₀` 负支零点唯一（第 343 批）、`cDen 11`／`s₁₁`、`P_n` 通项、根区间细化与闭式根、复域、`b ≠ 0` 前提、`cDen` 最小性、`s10_recur` 前提最小化。

#### 第 341 批后的读法（2026-12-11）

- **已闭**：`P₉` 负支零点唯一（`KoenigsNegRoot9.lean`，303 行 / 17 theorem / 1 `noncomputable def` / 0 sorry / 0 warning）。链：`dP₉` 在 `[−1,−13/16]` 的 21 个基系数全正（min `311464741576190811519200599/1208925819614629174706176 ≈ 0.2576`）⇒ 严格单增；`P₉(−1) = −840 < 0 < 634648130377942991806012545/19342813113834066795298816 ≈ 32.8105 = P₉(−13/16)` ⇒ 根在 `(−1,−13/16)`；`P₉` 在 `[−13/16,0]` 的 22 个基系数全正（min `15 = P₉(0)`）⇒ 右段无零点。主定理 `p9Poly_neg_root_unique`；见证 `p9Poly_not_strictMonoOn`（`P₉(−1/2) ≈ 16.397 > 10.846 ≈ P₉(−1/4)`）。
- **§282 缺口整条闭合**：`n = 7`（§287）、`n = 8`（§288）、`n = 9`（§289）三档各一条 `∃!` 主定理 + 一条判据失效见证；判据（Bernstein 正性）跨三档可移植。
- **分段点随阶向 `−1` 移动**：`P₇` `−1/2` → `P₈` `−1/4` → `P₉` `−13/16`；`P₉` 在 `den ≤ 8` **无可行点**（余量仅 `0.2576`），故必须挪。
- **订正**：此前（§288.8 与账本）引用的 `−13/16` min 基系数 `257.638` 系 `q340b.py` 打印口径错误，实测 `0.2576`；可行点集合不受影响，数值一律以 Lean 模块 `lean_rat` 输出为准。
- **新口径教训**：`t` 参数化漏除以区间长度会让 `linarith` 与 `ring` 在同一条 `have` 上同时失败；遇此现象先查参数化映射。
- **本批后仍未闭**：`n ≥ 10`（`P₁₀` 闭式未算）、`P_n` 通项、根区间细化与闭式根、`dP` 自动导出、复域、`b ≠ 0` 前提、`cDen` 最小性；三档给的是「根在 `(−1,s]`」，`s` 不是根的界。

#### 第 340 批后的读法（2026-12-11）

- **已闭**：`P₈` 负支零点唯一（`KoenigsNegRoot8.lean`，286 行 / 17 theorem / 1 `noncomputable def` / 0 sorry / 0 warning）。链：`dP₈` 在 `[−1,−1/4]` 的 17 个基系数全正（min `24746870317/4294967296 ≈ 5.76183`）⇒ `P₈` 严格单增；`P₈(−1) = −840 < 0 < 9921449475/17179869184 ≈ 0.5775 = P₈(−1/4)` ⇒ 根在 `(−1,−1/4)`；`P₈` 在 `[−1/4,0]` 的 18 个基系数全正（min = `P₈(−1/4)`）⇒ 右段无零点。主定理 `p8Poly_neg_root_unique`；旧判据失效见证 `p8Poly_not_strictMonoOn`。
- **判据可移植性首次通过**：同一 Bernstein 判据在 `n = 7`、`n = 8` 两档机检成立，判据本体与次数、系数无关；每阶必须重算的只有分段点与基系数，已由 `q340b.py` 脚本化（`den ≤ 64` 全扫描，三条筛选）。`−1/2`、`−3/4` 对 `P₈` 均不可行，`den = 4` 上唯一可行点 `−1/4`（余量 `5.76`；`−1/16` 亦可行但余量仅 `0.0168`）。
- **未闭（第 341 批第一项）**：`P₉` 负支零点唯一。分段点已筛出 `−13/16`（min 基系数 `0.2576`、`P₉(−13/16) ≈ 32.81`；首版误记 `257.638`，见 §289.2），且 `P₉` 在 `den ≤ 8` **无可行分段点**（全部 6 个去重可行点都在 `den ≥ 16`）。
- **新增方法学（四条，均脚本层）**：① `Poly.terms()` 返回 `(monom_tuple, coeff)`，次数取 `mon[0]`；② Bernstein 基系数计算必须全程 `Fraction`（`nsimplify` 会给出 `2**(49/55)*…` 这类无理形式，随后 `sp.Rational` 报 `invalid input`）；③ 导数链必须传**原始项**的 `(c, k)`，传导数项会多乘一次 `k`，`norm_num at h` 后与目标类型不匹配；④ 常数项函数必须 `fun _ : ℝ =>`，否则触发 `linter.unusedVariables`（本批唯一一条 warning 的来源）。
- **代价曲线（第五点）**：`n = 7` 258 行 / `n = 8` 286 行；单模块 jobs `3139 / 3140`；库根 `4213 / 4214`。行数 +28 全在系数串（17 ＋ 18 项）与 15 层导数链，**证明侧仍无增长**。

#### 第 339 批后的读法（2026-12-11）

**本批闭掉的是**：第 338 批读法「仍未闭的」第 3 条——`n ≥ 7` 负支的根位置。范围明确到 `P₇`：`P₇` 在 `(−1, 0)` 上**恰有一个零点**，存在性与唯一性都机检。

**怎么闭的**：先证伪再换判据。

* **旧判据一（导数严格正 ⇒ 严格单调）被实测否证**：`q339.py` 1999 点 `Fraction` 采样显示 `P₇`／`P₈`／`P₉` 三个分子在 `(−1,0)` 上**都不单调**，导数区间内部变号（`dP₇(−1) = 361`、`dP₇(−1/10) ≈ −0.59556`；`P₈` 最小值 `−0.1451` 在 `x ≈ −0.0295`；`P₉` 最小值 `−104.7` 在 `x ≈ −0.664`）。§282 的判据在 `n ≥ 7` 上不是「不够强」而是**不成立**。
* **旧判据二（比值单调）被系数级否证**：`D₁ = B² − (A′B − AB′)` 的幂系数含负项 3 个（`n = 7`）／9 个（`n = 8`）／14 个（`n = 9`）。
* **新判据：Bernstein 正性**。`dP₇` on `[−1,−1/2]` 11 个基系数全正（最小 `267/1024`）；`P₇` on `[−1/2,0]` 12 个基系数全正（最小 `1`）。配合 `P₇(−1) = −30 < 0 < 2295/2048 = P₇(−1/2)` 得唯一根在 `(−1,−1/2)`，右段由 `P₇ > 0` 排除。判据对任意 `n`、任意子区间通用。

机检：`KoenigsNegRoot.lean`（258 行 / 17 theorem / 1 `noncomputable def` / 0 sorry / 0 warning），含主定理 `p7Poly_neg_root_unique`，以及**判据失效的 Lean 见证** `p7Poly_not_strictMonoOn`（`¬ StrictMonoOn p7Poly (Ioo (−1) 0)`），把「旧判据不能照搬」这条从叙述变成机检事实。

**方法学产出（三次模板层失误，都不是数学错误）**：

1. **`change` 不能替代 `rw`**：`p7Poly` 定义体是 `HAdd ℝ ℝ` 左结合，`Pi.add` 嵌套是另一 instance 路径，**逐点相等但不 defeq**，`change` 直接报 not definitionally equal。正解是写函数级等式 `p7Poly_as_piadd`（`funext` ＋ `simp only [Pi.add_apply]` ＋ `ring`）再 `rw`。附带：`funext a; unfold …; ring` 对 `Pi.add` 嵌套的 RHS 必失败，`ring` 会在函数层做加法。
2. **行首 `+`／换行 `=` 是 layout 陷阱**：30 余条 `unknown identifier 't'` 的真正原因是 `theorem … : dP7 (…)` 在换行处被当作语句结束，后随的 `= …` 成了新命令。正解：`=` 留首行末、项串用**行末 `+`**续行。
3. **`have` 显式声明类型时必须自己写全**：把 `t` 硬抄进 `x` 的表达式导致 `unknown identifier`。正解是不声明类型、直接 `have := dP7_bern_left (2 * (x+1))` 让 Lean 实例化。

另一条已验证的 Lean 行为：`positivity` 对「首项严格正 ＋ 其余非负」的求和能给 `0 < 和`，对全项只 `≥ 0` 的求和只给 `0 ≤ 和`。故 strict 版必须传严格的 `0 < 1 − t`。

**结构支点**：本批**不产生任何新多项式**，`P_n` 的 Catalan／次数／前置幂／项数四条支点状态原封不动（`n = 9` 仍是素材上限），无新增判断。

**仍未闭的（按会否改变结论排序）**：

1. **`P_n(a)` 的因子式通项**：素材仍停在 `n = 9`，本批未推进闭式列，三维度无规律，通项仍无入口。**会改变**「闭式是通项还是个案」。
2. **`cDen` 的「最小」性**：同前，只证「够用」。**会改变**读数口径。
3. **`n ≥ 8` 的负支唯一性**：本批只机检 `n = 7`。`P₈`、`P₉` 的基系数已数值验证全正，但未进 Lean；且分段点须逐阶重算（`P₈` 的变号点 `−0.0295`、`P₉` 的 `−0.664` 与 `P₇` 的 `−0.141` 不同）。**会改变**「判据是否对全 `n` 通用」——判据本身通用，但每阶的**分段选择**是个案。
4. **复域**：同前，未动。

**读法**：第 339 批把第 3 条从「数值层必有根」推到「`P₇` 机检唯一」，且判据换成对任意次数通用的 Bernstein 正性。代价实测：行数从 166 跳到 258（+92，全在 23 行系数串与两段代入脚本），单模块 jobs 反而从 3140 回落到 3139，库根 4212 → 4213。这与第 338 批读法「增长只在抄写量，不在证明侧」的判据一致。

下一批（第 340 批）按「依次处理」有两条可选，助手取前者：

* **A：把 Bernstein 判据扩到 `n = 8`／`n = 9`**——判据已通用，剩的是分段点重算与系数串生成，可两阶并作一批，代价约 +50 行／阶。它把 3 条从「`P₇` 已闭」推到「负支唯一性全闭」。
* **B：转攻 `cDen` 最小性**——口径问题，成本低但会改写读数。

取 A 的理由：3 条是同一开口的剩余部分（`n ≥ 8`），做完即「一般档零点集是否普遍单点」可给出**全 `n = 5..9` 的机检答案**，信息增量最大；B 属口径、可随时插入。

**风险登记**：若 `n = 8`／`n = 9` 的分段点找不到「一段全正」的 Bernstein 区间，则须退到「多段拼接 ＋ 每段单调」或「Sturm 序列」；此时须明确登记为「未机检」而非「已闭」。回退顺序：先降为多段拼接，再降为 Sturm，两者都失败则只保留「端点异号 ＋ 数值零点计数 = 1」，并登记为数值。

#### 第 338 批后的读法（2026-12-11）

**本批闭掉的是**：第 337 批读法「读法」段指定的下一批任务——`n = 9` 闭式（`21 项分子，sympy 生成式落盘`），以及同段点名的可核查项「手抄是否为零错误源」。

**怎么闭的**：`s₉ · cDen a 9 = 2a⁷b⁸P₉(a)`，`P₉` **21 项**、最高次 21、常数项 15、系数全正（`a ≥ 0` 时 `P₉ ≥ 15`，`p9Poly_pos_of_nonneg`）。通分式、递推自洽（`s₉(a⁹−a) = −(5s₅ab⁴ + 20s₆a³b³ + 21s₇a⁵b² + 8s₈a⁷b)`）、零点等价、首项展开（`7 + 21 = 28`）、`cDen 2 9 = 5100311059200`、可积档 `s₉ = 1/9` 全部机检（`KoenigsNinth.lean`，166 行 / 10 theorem / 2 def / 0 sorry / 0 warning）。数值证伪 `v338.py` 6350 例 0 失败。

**方法学结论（本批主产出）**：生成式落盘的判据**成立**。首次生成后单文件检查报的错**全部落在手写模板**（import 前缀 `MUFPF.…` 应为 `MUFPFormalization.…`；用了 `p8Poly` 却只 import 到 `KoenigsSeventh`），**无一条与 42 项项串有关**；修正模板后一次通过。故：

1. **多项式抄写已不再是错误源**，后续可按阶继续上升，只需把 import 段固定成模板常量；
2. 剩余错误类型是「凭记忆写 import／`open`」，与阶数无关、不随 `n` 增长；
3. 副产物：`autoImplicit` 会把未 import 的标识符静默当成隐式变量，报出 `Function expected at s7Closed`（`?m.1`）这类**症状级错误**而非「未定义」——遇到混排时先查 import／`open`。

**结构支点复核**：

1. **首项系数 = Catalan**：`2 × 715 = 1430 = C₈`，`n = 5..9` 连续成立。真支点。
2. **总次数 = 二项系数**：`7 + 21 = 28 = C(8,2)`，与 `n = 7`（15 = `C(6,2)`）、`n = 8`（21 = `C(7,2)`）成**连续三阶命中**。但 `n = 5`（9 ≠ 6）与 `n = 6`（13 ≠ 10）两个反例仍在场，仍判**巧合、不升格**。连续三阶命中的误导性比两阶更强，已在 §286.5 记为「反例必须继续在理由」。
3. **前置 `a` 幂序**：`n = 2..9` 为 `0,1,1,3,3,4,4,4,7`，`n = 9` 首次跳到 7。与第 337 批读法第 3 条一致：按「整除剥离」走，无闭式。
4. **项数**：`3, 6, 10, 16, 21`（差分 `3,4,6,5`），无规律；`P₉` 的 21 项对 21 次意味着缺 `a²⁰`，缺项位置无规律。

**仍未闭的（按会否改变结论排序）**：

1. **`P_n(a)` 的因子式通项**：素材到 `n = 9`，三个维度（项数、前置幂、缺项位置）都无规律，通项问题在「有入口」这一条上仍为零。**会改变**「闭式是通项还是个案」。
2. **`cDen` 的「最小」性**：全链只证「够用」，未排除更小公分母。它挂在 `B = 15` 的谱结构上，若 `cDen` 非最小，「分母 = 谱分母」的读法要重写。**会改变**读数口径。
3. **`n ≥ 7` 负支的根位置**：`P₇(−1) = −30`、`P₈(−1) = −840`、`P₉(−1) = −840`（末两者同值，属巧合）只给「必有根」；分子次数 11／17／21 已使 §282 的配方式单调性判据不再有保证。**会改变**「一般档零点集是否普遍单点」——这是 §282／§283 一路留到现在的那一条。
4. **复域**：同前，未动。

**读法**：第 336／337／338 三批把「闭式」列从 `n = 6` 推到 `n = 9`，代价曲线三批全平（155 / 155 / 166 行，jobs `3139 / 3139 / 3140`），且抄写侧已移交给脚本、判据成立。**闭式列的边际信息已明显下降**：每阶只多钉一个具体多项式，而三个真缺口（通项、`cDen` 最小性、负支根位置）一个都没动，且第 3 条自 §282 起挂了六批。

因此助手按「依次处理」把下一批（第 339 批）从「继续沿 `n` 上升」**改为「攻 `n ≥ 7` 负支根位置」**，理由有三：① 它是 §283.8 第 4 条原话留下的「定位」那一半，属既有开口、不是新开分支；② 它直接决定「一般档零点集是否普遍单点」这一判断，信息增量高于再多一个多项式；③ 它的困难是**真困难**（配方式判据对 11 次以上失效），必须换判据，而换判据的结论对后续所有 `n` 通用——一旦找到，`n = 7,8,9,10…` 可一次覆盖。

风险登记：若第 339 批找不到对高次分子通用的单调性判据，则负支根位置只能退回到「数值层必有根 + 区间扫描」，此时须明确登记为「未机检」而不是「已闭」，且回退方案是先做 `cDen` 最小性（口径问题，成本低）。

---

#### 第 337 批后的读法（2026-12-11）

**本批闭掉的是**：第 336 批读法「仍未闭的」第 3 条——`n ≥ 8` 的闭式（`q336b.py` 已数值给出、未进 Lean）。

**怎么闭的**：`s₈ · cDen a 8 = −a⁴ b⁷ P₈(a)`，其中

`P₈(a) = 429a¹⁷ + 165a¹⁵ + 396a¹⁴ + 621a¹³ + 705a¹² + 630a¹¹ + 267a¹⁰ + 531a⁹ + 495a⁸ + 415a⁷ + 162a⁶ + 89a⁵ + 69a⁴ + 60a³ + 5a² + 1`（16 项）

十六项系数全正、常数项 1，故 `a ≥ 0` 时 `P₈ ≥ 1`（`p8Poly_pos_of_nonneg`）；通分式、递推自洽（`s₈(a⁸−a) = −(s₄b⁴ + 10s₅a²b³ + 15s₆a⁴b² + 7s₇a⁶b)`）、零点等价、首项展开全部机检（`KoenigsEighth.lean`，155 行 / 10 theorem / 2 def / 0 sorry / 0 warning）。数值证伪 `v337.py` 6342 例 0 失败。

**结构支点复核**：

1. **首项系数 = Catalan 数**：`|−1 × 429| = 429 = C₇`，`n = 5..8` 连续成立（`C₄, C₅, C₆, C₇`）；`n = 9` 的 sympy 观察 `2 × 715 = 1430 = C₈`，仍成立。真支点。
2. **总次数 = 二项系数**：`4 + 17 = 21 = C(7,2)` 在 `n = 8` 又命中一次，且 `n = 7` 也命中（`4 + 11 = 15 = C(6,2)`）。**连续两阶命中更容易诱人误判**，但 `n = 6` 的 `3 + 10 = 13 ≠ 10` 反例在场，仍判巧合。
3. **前置 `a` 幂序**：`n = 2..8` 为 `0, 1, 1, 3, 3, 4, 4, 4`，`n = 9` 为 7。第 336 批读法第 3 条只说「不规律」，本批进一步订正：它**不按 `⌊(n−1)/2⌋` 走**（该式给 `n = 7` 为 3，实测 4；给 `n = 8` 为 3，实测 4），而是按「分子整除剥离后剩余最低次」走，无可指认闭式。
4. **项数**：`n = 5..9` 为 `3, 6, 10, 16, 21`，差分 `3, 4, 6, 5`，既非等差也非 `2^k`，无规律（`n = 9` 的 21 项为 sympy 实测；本段初稿误记 20 项，第 338 批订正）。

**代价实测：预测被推翻（这是本批最重要的工程结论）**。

第 336 批读法给出的判据是「`n = 8` 的代价是否比 `n = 7` 翻倍」，若翻倍则停止沿 `n` 上升。实测：

| 指标 | `n = 7`（第 336 批） | `n = 8`（第 337 批） |
| --- | --- | --- |
| 模块行数 | 155 | 155 |
| theorem / def | 10 / 2 | 10 / 2 |
| 单模块构建 | 3139 jobs | 3139 jobs |
| 库根构建 | 4210 jobs | 4211 jobs |
| 证伪例数 | 6332 | 6342 |
| 分子的项数 / 最高次 | 10 / 11 | 16 / 17 |

**代价没有翻倍，是完全同规模**。原因在 §284.6／§285.8 指定的地方：十节骨架逐节对应，模板复用使「行数—定理数—构建时间」全是平的；真正增长的只有 `p_nPoly` 的抄写量与 `nlinarith` 的 `pow_nonneg` 事实数（9 → 15）。所以第 336 批的「超线性」预期错在**把抄写量当成了总代价**。

据此更新排期判据：沿 `n` 上升在证明侧没有障碍，障碍转移到**抄写侧**——`n = 9` 的分子 21 项、最高次 21，手抄风险高于证明风险。故下一批起改为**由 sympy 生成 Lean 文本再落盘**（不再手抄多项式），并把「手抄是否为零错误源」作为可核查项：若生成式落盘后单文件检查一次通过，则手抄问题可判定为已消除。

**仍未闭的（按会否改变结论排序）**：

1. **`P_n(a)` 的因子式通项**：素材已积到 `n = 2..8` 九个分子（`n ≤ 7` 机检、`n = 8` 本批机检、`n = 9` 仅 sympy）。项数序列 `3, 6, 10, 16, 21` 无闭式，故通项问题在「项数」这一维度上证据更偏负面。**会改变**「闭式是通项还是个案」。
2. **`cDen` 的「最小」性**：全链只证「这个分母够用」，从未排除「存在更小公分母」。**会改变**「`cDen` 是否是结构量」这一判断，且它挂在 `B = 15` 的谱结构上（若 `cDen` 非最小，则「分母 = 谱分母」的读法要重写）。
3. **`n ≥ 7` 负支的根位置**：`P₇(−1) = −30`、`P₈(−1) = −840` 只给「`(−1,0)` 内必有根」；单调性判据（§282 配方式）在 11 次／17 次多项式上不保证可复用。**会改变**「一般档零点集是否普遍单点」。
4. **复域**：同前，未动。

**本批新增两条可复用的教训（已写入 §285.6）**：

1. **「构建成功」不等于「已入库」**。`lake build MUFPFormalization.KoenigsEighth` 成功只证明该模块自身可编译；库根 import 是另一件事，必须独立读回（行数／imports 计数／末行）。本轮正因内联 `python -c` 的语法错误使 import 未插入，而构建照跑成功，形成假阳性。
2. **内联 `python -c` 不可承载「读-改-写」逻辑**。任何改文件的操作必须落成独立脚本文件再执行；`python -c` 的整段脚本在编译期失败时，前面的语句一条都不执行，且退出码与 stdout 都留给后面被链式执行的命令。

**读法**：第 336 批把「闭式」列推到 `n = 7`，第 337 批推到 `n = 8`，并用实测把「逐阶一模块」的代价曲线判为**平**（不比前一阶贵）。分岔点因此从「要不要继续沿 `n` 上升」改成「沿 `n` 上升时抄写由谁负责」：证明侧已可模板化，抄写侧必须移交脚本生成。助手按「依次处理」取下一批为 `n = 9` 闭式（21 项分子，sympy 生成式落盘），并把「手抄零错误」作为该批的附带验证项。

---

#### 第 336 批后的读法（2026-12-11）

**本批闭掉的是**：§283.8 第 2 条里的**「闭式」那一半**——`s₇ · cDen a 7` 是不是多项式、分子是什么。「定位」那一半（单调性、根区间、零点唯一）原样留着，下一批做。

**怎么闭的**：`s₇ · cDen a 7 = 4 a⁴ b⁶ P₇(a)`，其中

`P₇(a) = 33a¹¹ + 12a⁹ + 27a⁸ + 37a⁷ + 30a⁶ + 8a⁵ + 12a⁴ + 15a³ + 5a² + 1`

十条系数全正，故 `a ≥ 0` 时 `P₇ ≥ 1`（`p7Poly_pos_of_nonneg`）；`P₇(0) = 1`、`P₇(−1) = −30`，故负支在 `(−1, 0)` 内必有根——但**只到「必有」**，唯一性与区间未进 Lean。

**结构支点的复核结果（一条真支点、一条破）**：

1. **首项系数 = Catalan 数**：`4 × 33 = 132 = C₆`，与 `n = 5`（`2 × 7 = 14 = C₄`）、`n = 6`（`2 × 21 = 42 = C₅`）连成 `C_{n−1}`，`n = 7` 继续成立。这是真支点。
2. **总次数 = 二项系数**：`4 + 11 = 15 = C(6,2)` 在 `n = 7` 恰好成立，但 `n = 6` 已是 `3 + 10 = 13 ≠ C(5,2) = 10`。故这条**不能升格为规律**，`n = 7` 的「15」只是巧合性巧合。
3. **前置 `a` 幂序**：`n = 2..7` 为 `0, 1, 1, 3, 3, 4, 4`，差分 `1, 0, 2, 0, 1, 0` 不规律，本批只记观察，未机检成定理。

**本批顺带实测了「逐阶一模块」的代价（这是 §284.1 明确要做的事）**：模块 155 行 / 10 theorem / 2 def / 0 sorry / 0 warning；需要一次独立 sympy 探查（递推解到 `m = 8`）＋ 一次 6332 例精确有理数证伪；单模块构建 3138 jobs / 19 秒，库根 4210 jobs / 23 秒。

**仍未闭的（按会否改变结论排序）**：

1. **`P_n(a)` 的因子式通项**：只到 `n = 7` 有具体多项式。**会改变**「闭式是通项还是个案」。本批没有推进它，反而把它变紧了一点——`n = 6` 的次数已偏离二项系数，说明「次数」不是可套用的模式，通项只能从 `s_n` 递推的线性结构里另找。
2. **`s₇` 的单调性与根位置**：`P₇(−1) = −30 < 0 = P₇(0)` 已给「根在 `(−1,0)`」，但唯一性与有理区间未机检。**会改变**「一般档零点集是否普遍单点」这一判断（与 §283.8 第 2 条同一条）。
3. **`n ≥ 8` 的闭式**：八阶分子已由 `q336b.py` 数值给出（15 项，本批未用、未进 Lean、未机检）。**会改变**「逐阶上升是否还能维持一个模块」这一工程判断。
4. **复域**：`ℂ` 上单位根稠密，`cDen a n` 的零点集不再是 `{±1}`。与 §282／§283 同一条限制，本批未动。

**本批新增两条可复用的证明教训**（已写入 §284.6）：

1. `field_simp` 之后目标里还留着 `⁻¹` 残项，说明缺一条该因子的 `≠ 0` 事实，不是 `ring` 不够强。本轮残项是 `(1 − a − a² + a³)⁻¹`，拆成 `(a−1)²(a+1)`、`a ≠ ±1` 由 `h4` 的逆否给出后一次清空。
2. `def` 参与恒等式时 `ring`／`ring_nf` 不会自动展开，必须 `unfold`。这与 §282 的「端点值须先 `unfold fivePoly`」同类，但触发点在 `ring_nf`。

**读法**：第 335 批把负支从「分子」抬到「系数」，第 336 批把「闭式」这一列从 `n = 6` 推到 `n = 7`，并把「逐阶一模块」的代价第一次量出实数。分岔点仍在 §335 读法第 4 条（因子式通项）上：**沿 `n` 上升的收益是每阶再钉死一个具体多项式（信息增量递减、代价超线性），打通项的收益是一次覆盖所有 `n`（但当前没有可套用的模式）**。助手按「依次处理」暂取前者，下一批做 `n = 8` 的闭式，并以「`n = 8` 的代价是否比 `n = 7` 翻倍」为判据：若翻倍，则不再沿 `n` 上升，转打通项或转做「结构支点（首项系数 Catalan、前置幂序）」的一次性机检。

---

#### 第 335 批后的读法（2026-12-11）

**本批闭掉的是**：§282.8 第 2 条（负支「分子零点唯一」与「分母零点」是否重叠）。

**怎么闭的**：`s₅ = 分子 / cDen a 5`，两个负区间内 `a ∉ {0, ±1}`，由 §333 `cDen_ne_zero_of_ne_pm_one` 得分母任意阶非零，于是 `s₅ = 0 ⟺ fivePoly a = 0`、`s₆ = 0 ⟺ sixPoly a = 0`；再与 §334 的区间 `∃!` 合成，得 `s₅`／`s₆` 在负区间**恰有一个零点**（`s5Closed_unique_zero_on_interval`／`s6Closed_unique_zero_on_interval`）。

**这个结论的档位**：从「多项式零点唯一」抬到「系数 `s₅`／`s₆` 零点唯一」。前者与 Koenigs 链隔着一次除法，后者才是链上的陈述。这是 §276–§282 那串一般档闭式第一次拿到「零点集的完整刻画」。

**仍未闭的（按会否改变结论排序）**：

1. **区间外的 `a < 0` 支**（`(−∞, −1)`、`(−1, 0)`）：分母非零可由 `cDen_ne_zero_of_ne_pm_one` 给出（实数域奇点只有 `±1`，§278 已机检），但「区间外零点是否仍唯一」未机检化。**不改变已得结论，只改变结论的覆盖范围**。
2. **`s₇` 及以上**：分子单调性与根位置全未机检。**会改变**「一般档零点集是否普遍单点」这一判断，因而会改变 §281–§283 这条链的最终形态。
3. **复域**：`ℂ` 上单位根稠密，`cDen_zero_iff_pm_one` 的三分律失效。**会改变**「`cDen` 的零点集是否只由 `±1` 决定」这一判断。
4. **`P_n(a)` 的因子式通项**：只到 `n = 6` 有具体因子，「`cDen` 是最小公分母」只在 `n ≤ 6` 有机检支点（§333 的 `cDen_five_eq`／`cDen_six_eq`）。**会改变**「闭式是通项还是个案」这一判断。

**读法**：第 335 批是第 334 批的直接延伸，两批合起来把「五阶、六阶负支」从「分子层面」做到「系数层面」。下一批若继续沿 `n` 上升（`s₇`），代价是每个 `n` 需要一个新模块；若要一次覆盖一般 `n`，则必须先解决第 4 条（因子式通项），那是本条链的分岔点。

---

## 第 334 批后的读法（2026-12-11）

`KoenigsNegBranch` 把第 333 批读法第 6 条留下的 `a < 0` 缺口关掉了：`s₅`、`s₆` 的分子在 `ℝ` 上**各恰有一个零点**，且被钉在有理区间内。

- `fivePoly a = 7a³ + 2a + 3`：唯一实根 `≈ −0.6289992896`，`∈ Icc (−11/16) (−5/8)`（端点值 `−2661/4096` 与 `21/512`）。
- `sixPoly a = 21a⁷ + 7a⁵ + 14a⁴ + 14a³ + 3a + 1`：唯一实根 `≈ −0.2654736230`，`∈ Icc (−9/32) (−1/4)`（端点值 `−2846891245/34359738368` 与 `1275/16384`）。

读法要点：

1. 两条 `∃!` 定理（`fivePoly_root_bracket`、`sixPoly_root_bracket`）是「存在 + 唯一」的完整闭合：存在靠 `intermediate_value_Icc`，唯一靠 `StrictMono`。此前 §333 只给「`a > 0` 时非零」，零点集在负半轴是空白；现在空白被填成单点区间。
2. **非零性档位升级**：`s5Closed_ne_zero_of_nonneg` / `s6Closed_ne_zero_of_nonneg` 把前提从 `a > 0` 降到 `a ≥ 0`。`a = 0` 的情形由 `hc : cDen a n ≠ 0` 直接排除（`cDen 0 n = 0`），故「正半轴零缺口」在 n = 5、6 已是定理。**这不是「全阶非零」**，n ≥ 7 未机检（§282.8 第 4 条）。
3. **零点集形态变了**：`s₅`/`s₆`（n ≤ 6）的零点集 = 「分母零点」∪「唯一分子零点」，前者由 §278 定在 `a ∈ {1, −1}` 的窗口上，后者由本批定在 `a ≈ −0.63 / −0.27`。两支是否重叠仍未判定（§282.8 第 2 条），这是下一层开口。
4. 手段上确认：`HasDerivAt` 组合 ＋ `strictMono_of_hasDerivAt_pos` 是比 `deriv` 求值更稳的路（本 toolchain `simp` 对 `deriv` 无进展，`hasDerivAt_pow` 不存在）。`intermediate_value_Icc` 可用，但 `Polynomial.continuous`、`ContinuousOn.intermediate_value_Icc` 不存在，连续性只能 `fun_prop`。
5. 数值证伪 8623 例 0 失败（种子 3342026，`Fraction` 精确）：单调 1995×2、导数正 2000×2、区间外符号 315 / 318；根位置另由 sympy `CRootOf` 与 `Fraction` 二分独立交叉，与 Lean 区间一致。
6. 仍缺：n ≥ 7 的分子单调性与根位置；复域（`ℂ` 上单位根稠密）；`a < 0` 支分母零与分子零是否重叠；`P_n(a)` 因子式通项；「cDen 最小公分母」仍只在 n ≤ 6 有机检支点。
7. 踩坑新增：`convert … <;> ring` 触发 `unnecessarySeqFocus`，必须写 `convert … using 1; ring`；`mul_ne_zero` 嵌套须与分子左结合括号一致（`2 * a ^ 3 * b ^ 4 * fivePoly a` 是四层，别写成四元一次）；端点值须先 `unfold` 再 `norm_num`。

### 第 333 批后的读法（2026-12-11）

`KoenigsFifth` 把第 332 批的通分多项式化从 n ≤ 4 推到 n ≤ 6：

- `s₅ · cDen a 5 = 2a³b⁴(7a³ + 2a + 3)`
- `s₆ · cDen a 6 = −2a³b⁵(21a⁷ + 7a⁵ + 14a⁴ + 14a³ + 3a + 1)`

`b` 的幂仍恒为 n − 1，与 §273「b 只承载标度」第三次对齐。

读法要点：

1. 两条通分定理（`s5_denom`、`s6_denom`）只把 `cDen` 当原子，故前提收缩为单条 `cDen a n ≠ 0` —— 比第 332 批三条（各自展开到 `cDen a 2`）更省。这不是证明技巧差异，而是把分母结构集中在 `cDen` 一层的直接后果。
2. 两条递推一致性（`s5_recur`、`s6_recur`）继续证明闭式是真解：`s₅(a⁵−a) = −(3s₃ab² + 4s₄a³b)`、`s₆(a⁶−a) = −(s₃b³ + 6s₄a²b² + 5s₅a⁴b)`。
3. **前提随阶收缩**（本批新增的结构性观察）：`s5_recur` 只需 `a³−1 ≠ 0`、`a⁴−1 ≠ 0`；`s6_recur` 只需 `a³−1 ≠ 0`、`a⁴−1 ≠ 0`、`a⁵−1 ≠ 0`，连 `a⁶−1 ≠ 0` 都不必（探针实测未被 `field_simp` 引用）。机制：左端乘 `(aⁿ−a)` 后，`cDen a n = (aⁿ−a) · cDen a (n−1)` 的第 n 层因子正好消掉，只需清到 `cDen a (n−1)`。**推论**：第 332 批 `s4_recur` 所列的 `a ≠ 0`、`a ≠ 1`、`a² − 1 ≠ 0` 三个前提是展开式写法留下的冗余，不是真需求。
4. **Catalan 支点升级**：`s5_lead_coeff` 机检 `2a³(7a³+2a+3) = 14a⁶ + 4a⁴ + 6a³`（首项 14 = `C₄`、次数 6 = `C(4,2)`）；`s6_lead_coeff` 机检 `−2a³(…) = −(42a¹⁰ + 14a⁸ + 28a⁷ + 28a⁶ + 6a⁴ + 2a³)`（首项 42 = `C₅`、次数 10 = `C(5,2)`）。故「整式首项系数 = Catalan、总次数 = `C(n−1,2)`」在 n = 5、6 上已有定理支点，不再只是 q328.py 的数值观察（与第 332 批读法第 5 条相比，这里前进一步，但通项仍非定理）。
5. **§280.7 第 3 条清偿**：`cDen_ne_zero_of_ne_pm_one (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ −1) (n) : cDen a n ≠ 0` 把三处零散分母前提合成一条入口，直接由 §278 `cDen_zero_iff_pm_one` 反证。以后凡「非单位根 ⇒ 全阶可解」的论证都从这里起。
6. 仍缺：`P_n(a)` 的因子式通项（只到 n = 6）；「cDen 是最小公分母」仍只在 n ≤ 6 有机检支点；n ≥ 7 未机检；复域未覆盖；`s5Closed_ne_zero` / `s6Closed_ne_zero` 只在 `a > 0` 分支成立（`a < 0` 时分子三次/七次多项式有实根，未刻画）。
7. 踩坑新增：`field_simp` 在分母只以 `cDen` 符号出现时无需展开 `cDen`，展开反而引入冗余前提；`rw [show cDen a n = (a ^ n - a) * cDen a (n-1) from by ...]` 是清到下一层的标准动作。

### 第 332 批后的读法（2026-12-10）

`KoenigsFourth` 把 s₂、s₃、s₄ 的分数闭式放到了 **cDen 通分口径**下：右端分别是 −b、2ab²、−a b³(5a²+1)，全是 a、b 的多项式，不留有理函数残渣。这是 §275.7 第 2 条（`c_n · cDen` 是多项式）在 n ≤ 4 的机检实现。

读法要点：

1. 结构上真正被钉住的是「**c_n 的分母恰是 cDen**，未多未少」——cDen 从 §275 的「一个可用分母」升为「唯一分母」。但只在 n ≤ 4 有机检支点，不能升格为全阶定理（见 §280.7 第 2 条）。
2. 两条递推一致性（`s3_recur`、`s4_recur`）比通分式更有分量：它证明闭式是真的递推解，不是事后拟合。以后引用 s_n 闭式时可以直接当解用，不必再过一遍 sympy。
3. 四阶系数的零点只有 a = 0、b = 0 两处（5a²+1 无实根），与 §279 的「b = 0 → 零链」正好闭环：四格表里的「b 管有没有内容」现在有了第二重机检支撑。
4. 已知但未机检的更强事实：n = 2..9 时 `s_n · cDen` 一律形如 `± 2^{e_n} a^{p_n} b^{n−1} P_n(a)`，其中 b 的幂恒为 n−1、P_n 常数项 1。a 的幂序列 0,1,1,3,3,4,4,7 每两步升一次 —— 这是下一批（n = 5、6 闭式）的指路牌。
5. `P_n(a)` 通项仍缺；已知「次数 = C(n−1,2)、首项系数 = Catalan C_{n−1}」只是数值观察（q328.py，n ≤ 12），未机检。若要把「族唯一性」论证的 Catalan 依赖写成机检，这是唯一支点。
6. 踩坑新增：`field_simp` 在处理 `x/x = 1` 型残项时需要显式的「分母非零」前提（如 `a² − 1 ≠ 0`），否则停在校验目标上；`s2_denom` 这类简单式子 `field_simp` 单条即可，不能再跟 `ring`（会 `No goals to be solved`）。

### 第 331 批后的读法（2026-12-10）

`KoenigsLinear` 补上 `b = 0` 的正面结论：线性 `φ` 的幂是单项式，第 N+1 阶匹配右端恒零，故 `s_{N+1} = 0` —— b = 0 不是断裂而是**零链**（s_n = 0, n ≥ 2，s_1 自由）。

读法要点：

1. 四格表已补齐：b 管「有没有内容」（b = 0 → 零链；b ≠ 0 → 有链），a 管「能走多远」（§277/§278 窗口与三分律）。二者正交，可分别引用。
2. §267 的 `s_2 = −b/(a² − a)` 里 b 在分子，正是本批结论的解析影子；以后不必再把它当成公式特例。
3. b = 0 与 a = ±1 的交互（a = 1, b = 0 时 φ = x 恒等、任何 σ 都是解）未处理，属「非唯一」而非「零链」，不要混为一谈。
4. 踩坑：`if_neg` 已弃用，用 `simp only [hne, ↓reduceIte]`；`simp [hne]` 会过度化简 if 分支产出怪目标。
5. s_1 自由只被描述、未机检成定理，是下一批候选。
6. `c_n(a)` 分子通式仍未动。

### 第 330 批后的读法（2026-12-10）

`KoenigsRealTrichotomy` 给出实数域内 a 方向的**三分律**：实数单位根只有 ±1，故可解窗口只有三类（a=1 → {0,1}；a=-1 → {0,1,2}；其他 → 全体）。

读法要点：

1. 「a 方向只剩 ±1 两个断点」不再是经验观察，而是定理（`real_unitroot`）。此前所有数值样本只出现 ±1，原因已闭合。
2. 结构性否定：实数域不存在「比 {0,1,2} 更长又必然断裂」的窗口。凡需要「链在第 4 阶或更晚必然停住」的论证，a 必须离开 ℝ（进 ℂ/代数数域），或断裂改由 b 方向/别的机制承担。这条把「链为何在第 f = 4 阶停住」逼回 b 方向与取整判据。
3. 引用窗口结论时不必再写「a 不是 1..n-1 次单位根」这种一般条件：直接三分（`real_trichotomy`）或直接显式（`cDen_zero_iff_pm_one`）更快。
4. 踩坑：`pow_eq_one_iff` 需要 `IsMulTorsionFree`，ℝ 上合成失败（synthInstanceFailed）；用 `lt_trichotomy` + `pow_lt_one₀`/`one_lt_pow₀` 三分法代替。已登记 §278.2。
5. 三分之一律在 ℂ 上失效（任意阶都有单位根），若将来把 a 放到 ℂ，窗口结构仍成立但 m 可任意 —— 未机检，不要默认沿用。
6. a ≠ 0 前提未放松；仍是形式级数层面（收敛性未机检）。

### 第 329 批后的读法（2026-12-10）

`KoenigsWindow` 把 a 方向的可解性结构闭合为**前缀窗口**：`cDen a k != 0 <-> k <= m`（a 为最小 m 次单位根下），并证明断裂不自愈。

读法要点：

1. a 方向的三批（§275 零点集 / §276 单调收缩与断点 / §277 窗口充要）已互相闭合。往后凡需要「链在某档停住」，只引 `solvable_window` 一条即可，不必重走逐阶归纳。
2. 不要再把「某一阶可解」和「断点」当成两件独立事实：窗口判据同时给出上界与断点位置，`window_max` 是它的 m 端陈述。
3. `cDen_ne_zero_iff` 是稳定引用点：凡需「a 不是 1..n-1 次单位根」这一前提，直接引它，无需临时 `push_neg`。
4. `nonunit_all` 只在 `a = 2` 一支机检；一般 a 的「窗口无界」尚未机检，但可由 `cDen_ne_zero_iff` 加前提取得，属低成本补齐项（已登记）。
5. 仍未动的是分子 `c_n(a)` 的通式与「`c_n·cDen` 是多项式」的机检 —— a 方向唯一剩下的实质开口，本批未推进。
6. 判据仍是形式级数层面；收敛性未机检，引用时须标注。

### 第 328 批后的读法（2026-12-10）

`KoenigsSolvable` 把两套分母口径接上：第 272 批的「逐步」判据与第 327 批的「累积」闭式，证明为同一可解域的两个描述（`cDen_steps_iff`），并把可解域随阶数单调收缩、断点位置一并机检（`cDen_mono`、`unitroot_breaks`）。

读法要点：

1. 以后写「可解性」不必再在逐步与累积之间做选择：两者等价，任一均可作为前提引用另一方的定理。
2. 逐步分母的索引必须抬到 `a^(k+2) - a`；写成 `a^(k+1) - a` 会在 `k = 0` 命中恒零项 `a - a`，把索引错位当成奇异性。这是可复用陷阱，已登记进 §276.2。
3. 「a 是单位根就断在第 m+1 阶」这条结论**必须带最小性前提**：`a = -1` 同时是 2 次与 4 次单位根，缺最小性会误判断在第 5 阶（实际第 3 阶）。凡引用断点结论，须同时给出「m 最小」。
4. 可解域只减不增（`cDen_mono`），这解释了为何累积判据一次定全 = 逐步判据在所有低阶上的合取；后续不必再单独证明「低阶优先可解」。
5. 仍未给的是分子：`c_n(a)` 的通式，以及「`c_n·cDen` 是多项式」的机检。这是 a 方向剩下的唯一实质开口 —— 本批没有推进它。
6. 判据仍是形式级数层面的；收敛性仍未机检，引用时须标注。

### 第 327 批后的读法（2026-12-10）

`KoenigsDenom` 把一般档的逐步分母累积成闭式 `cDen a n = a^(n-1)·∏_{m<n}(a^m-1)`，并证明零点集恰为单位根集。

读法要点：

1. 可解性判据已收缩到一条：`a != 0` 且 `a` 不是 `1..n-1` 次单位根。此前散在 §267（a∉{0,1}）、§268（a=-1 障碍）、§272.5（逐步 a^{N+1}≠a）三处的条件，现为同一定理的三个侧面，不再需要分别记忆。
2. 后续批次不要再重复论证「a=1 / a=-1 各自为何奇异」——统一由 `cDen_eq_zero_iff` 给出，只引用即可。
3. 仍未给的是分子：`c_n(a)` 的通式（以及「c_n·cDen 是多项式」的机检）。这是 a 方向剩下的唯一实质开口。
4. 判据是形式级数层面的；收敛性（Koenigs 定理的解析存在性）仍未机检，引用时须标注。

### 第 326 批后的读法（2026-12-10）

`KoenigsScaleBi` 把 §273 的单向分离补成双向：`sScale` 与 `sUnscale` 在 `b ≠ 0` 时互逆，`Rsum (sUnscale t b) N a b = Rsum t N a 1 * b^N`，方程级同样成立。

读法要点：

1. `b` 的地位已完全定死：可逆标度参数，不是内生结构参数，也不是不可逆塌缩点。凡谈「`b` 的选择改变了什么」，答案是没有——除非取消 `b ≠ 0`。
2. 剩余主战场只有 `a` 方向：`c_n(a)` 的闭式。后续批次应集中于此，不再重复「`b` 方向」的论证。
3. 本批是算子级（置换）闭合，不是解集级同构；凡引用「解族一一对应」，须注明这是算子级的说法。

### 第 325 批后的读法（2026-12-10）

`KoenigsScale` 把 Koenigs 系数列的「`b` 方向」关闭：`s_n = c_n(a)·b^{n−1}`，`b` 只作整体标度（`Rsum (sScale s b) N a 1 = Rsum s N a b / b^N`），方程的可解性判据 `a^{N+1} − a ≠ 0` 不随 `b` 变。

读法要点：

1. 「`b = 2` 从哪来」在**递推内部**已答完：递推不给 `b` 任何特权，故 `b = 2` 必须由外部（幂基／物理标度选择）给定。此后凡写「`b` 由框架内生」，须指明是别的生成链，不是 Koenigs 递推。
2. 余下唯一的结构在 `a` 方向：`c_n(a)` 的闭式仍是全开项，下一步是把 `c_n(a)` 定义为 `b = 1` 递推的解并攻其通式。
3. `b = 0` 不在本批范围（`phiP a 0 = a x` 属 §266 单项共变档）；凡谈「常数项 `φ`」须先分档。

### 第 324 批后的读法（2026-12-10）

`KoenigsStep` 把 §271 的「残余通式」升级为「一阶递推 ＋ 显式解」：`s_{N+1} = −R_{N+1}/(a^{N+1} − a)`，其中可解性只由 `a` 决定、`b` 只进右端（`step_solvable` 的双向等价＋`phiP_pow_self_coeff` 的对角系数）。数值 3260 例 0 失败，`a = 2, b = 1` 递推输出 `s_n = (−1)^{n+1}/n` 与第 319 批解析档独立对齐。

读法要点：

1. 此后谈「Koenigs 系数可解」时，口径是「分母 `a^{N+1} − a ≠ 0`」，不再泛谈「一般 `a`」；`a` 为单位根即逐档失效。
2. 「截断残余可解性」由未动降为部分关闭：单档判据与单步显式已到位，整族充要条件与秩结构仍开。
3. 解析收敛性（Koenigs 定理的收敛半径）仍完全在形式幂级数之外，未机检——凡涉及 `log`／收敛的句子须显式标注「形式层面」。

## 7. 待裁决八组

① 「读数非零」是否升格为 `B_耦合` 判据公设；② `B⁴ = 1` 是否接受；③ 层标号取类型设计还是结构定理；
④ §27.6 两项（`B` 与 `σ⁻¹` 同形）；⑤「载体不足」两出口是否冻结；⑥ `FiniteField` 前提（§169 已推翻、§195 已改用 `FiniteField.card`，只等表态）；
⑦ 工程与写作侧五项（`master` 对齐、论文编号、`226` 是否关闭、`ProbeTraceMain` 去留、`8.12e-17` 处置、`k_max=8` 张力、`b ≥ 2` 幂基、三相可分离）；
⑧ 三处偏强 doc 是否就地订正。

⑨ 两段式口径（2026-12-08 用户接受）：`4` 不由范畴结构推出，范畴定界、算术取值；`⌈·⌉` 与 `b = 2` 两处明码标价为物理输入。此项已非待裁决，改记入 §450 读法段，保留编号供追溯。

八组均不阻塞 Lean 线：主干八条在任何裁决下都可推进。

## 8. 记账四条

| 编号 | 条目 | 性质 |
| --- | --- | --- |
| A1 | 165 个孤立模块的归属分类 | 分类，不需证明；`CLOSURE` 口径限 `src` 树内可解析 import |
| A2 | `Scratch198.lean` 去留 | 删除需用户裁决，此前弹窗超时；它是 `MISSING_OLEAN=1` 唯一来源 |
| A3 | 审计两条判据每批重跑 | 已常态化：`scripts/p7_lean_olean_audit.py` 与 `scripts/s257_sorry_scan.py` |
| A4 | §231.5 的 `det(aug)` 冻结性 | 已结清（第 300 批）：判据 `det_aug_frozen_iff`（任意 `n`，斜率 = `det A`）＋ 第三载体 `diag(1,2,3)` 分离实验，见 §248 |

## 9. 判死规则

1. 主干与支撑条目：**两个批次**内无实质进展，强制三选一 —— 降级为公设、改写为明确的反例定理、删除并留档。
2. 冻结条目：不适用期限，解冻时才恢复计时。
3. 任何新开口入账前必须先填三栏；任一栏填不出，直接进 §5 而非 §3。
4. 数值通过一律标注「数值证据」，不得写成「已证」。

## 10. 与本笔记链的接口

| 接口 | 位置 |
| --- | --- |
| 账本自身 | 本文件 |
| 笔记正文对应节 | `notes/inverse_constraint_audit.md` §229 |
| 状态文件 | `RESEARCH_STATE.md` 逆向约束审计条 |
| 外部对照口径 | `notes/external_check_feasibility_2026-12-04.md`（0/8） |
| 既有裁决记录 | `notes/decision_dossier_2026-12-04.md`（甲–戊五节） |
