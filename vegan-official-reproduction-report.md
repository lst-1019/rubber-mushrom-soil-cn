# vegan 官方示例数据完整分析报告

## 1. 分析目标与边界

本报告使用 `vegan` 自带示例数据演示并复现以下流程：

1. 数据完整性检查；
2. Hellinger、Wisconsin、presence/absence、CLR/Robust CLR 预处理；
3. Bray-Curtis、Jaccard、Robust Aitchison 距离；
4. Alpha 多样性、稀化与物种累积；
5. DCA、NMDS、PERMANOVA、PERMDISP；
6. CCA、环境拟合与方差分解；
7. SIMPER 物种贡献；
8. vegan 标准可视化。

这里使用的是 `dune`、`BCI`、`varespec`、`mite` 等教学示例数据，不是实际橡胶林或微生物组数据。因此，本报告验证的是方法学流程的可复现性，不应把结果外推为橡胶林间作食用菌的生态学结论，也不应把群落关联写成因果作用。

运行环境：

- R 4.6.1；
- vegan 2.7.8；
- 官方文档审计快照：vegan 2.8-0，GitHub `master` 提交 `29d863aa0995c0d563dabffd55a72d1dffe5044d`；
- 官方预期输出来源：`tests/Examples/vegan-Ex.Rout.save`。

## 2. 数据审计与预处理

| 数据 | 样本数 | 特征数 | 最小值 | 最大值 | 零值比例 | 空样本 | 全零特征 |
|---|---:|---:|---:|---:|---:|---:|---:|
| dune | 20 | 30 | 0 | 9 | 67.17% | 0 | 0 |
| BCI | 50 | 225 | 0 | 247 | 59.65% | 0 | 0 |
| varespec | 24 | 44 | 0 | 84.3 | 41.86% | 0 | 0 |
| mite | 70 | 35 | 0 | 723 | 56.82% | 0 | 0 |

预处理检查：

- Hellinger 变换后，每行平方和与 1 的最大误差为 `2.22e-16`，没有负值；
- `pa` 变换后取值严格为 `0/1`；
- `rclr(impute = TRUE)` 与带 pseudocount 的 `clr` 均得到有限数值；
- `robust.aitchison` 距离全部为有限值；
- `dune` 的 Bray-Curtis 距离范围为 `0.2273–1.0000`，Jaccard 距离范围为 `0.3704–1.0000`。

详细结果：

- `preprocessing-audit.csv`
- `dataset-audit.csv`

## 3. 数据探索与 Alpha/Beta 多样性

### 3.1 BCI 样地多样性

| 生境 | 平均观测物种数 | 平均稀化物种数 | 平均 Shannon | 平均 Pielou 均匀度 | γ 物种数 | γ/α−1 |
|---|---:|---:|---:|---:|---:|---:|
| OldHigh | 85.75 | 78.06 | 3.639 | 0.817 | 158 | 0.843 |
| OldLow | 91.77 | 84.17 | 3.876 | 0.858 | 210 | 1.288 |
| OldSlope | 91.58 | 83.54 | 3.887 | 0.861 | 183 | 0.998 |
| Swamp | 94.00 | 93.71 | 4.004 | 0.881 | 128 | 0.362 |
| Young | 90.00 | 73.01 | 3.247 | 0.720 | 117 | 0.300 |

描述性结论：

- `Swamp` 的观测丰富度、稀化丰富度、Shannon 多样性、Simpson 多样性和 Pielou 均匀度均为最高或接近最高；
- `Young` 的平均 Shannon 多样性和均匀度最低，稀化丰富度也最低；
- `OldLow` 的 γ/α−1 最高，说明该生境在样地之间包含较多的额外物种组成差异；
- `Swamp` 虽然样地内 α 多样性最高，但 γ/α−1 较低，说明其样地内多样性高而样地间更替相对较少。

这些是各生境的平均值描述，未在本流程中额外对生境差异进行专门的多重比较，因此不能表述为经显著性检验支持的组间因果差异。

### 3.2 稀化与物种池

- BCI 样本总数最少为 340，因此统一稀化至 340 个个体；
- 不同稀化深度下丰富度排序会改变，符合官方多样性 vignette 的提示：稀化曲线可能交叉，顺序并非恒定；
- 观测物种总数为 225；Chao 估计为 236.37，一阶 jackknife 为 245.58，二阶 jackknife 为 247.87，bootstrap 为 235.69。

![BCI 稀化曲线](figures/01-bci-rarefaction.png)

![BCI 生境多样性](figures/02-bci-alpha-by-habitat.png)

## 4. Dune 群落结构统计分析

### 4.1 排序结构

- DCA 总惯量为 `2.1153`，前四轴长度约为 `3.70、3.12、1.30、1.48`；
- NMDS 使用 Bray-Curtis 距离和 2 个维度，随机种子为 2026；
- 最佳 NMDS 解重复出现 4/20 次，最终 stress 为 `0.1183186`，与官方 `vegan-Ex.Rout.save` 完全一致；
- NMDS 仅用于描述群落排序结构；本报告不使用“NMDS 解释了百分之多少方差”这样的表述。

![Dune NMDS](figures/03-dune-nmds.png)

### 4.2 环境拟合

在 NMDS 上分别拟合环境向量和因子中心：

| 变量 | 类型 | r² | 置换 P |
|---|---|---:|---:|
| A1 | 连续向量 | 0.3649 | 0.022 |
| Moisture | 因子中心 | 0.5014 | 0.001 |
| Management | 因子中心 | 0.4134 | 0.008 |

解释：`Moisture` 与排序轴的拟合最强，`Management` 次之，`A1` 也有关联。但 `envfit` 拟合的是环境变量与排序轴之间的关联，不是环境变量对群落组成的因果效应。

### 4.3 PERMANOVA

整体模型 `dune ~ Management * A1`：

- `R² = 0.58122`；
- pseudo-F = `2.3792`；
- permutation P = `0.002`。

顺序项检验：

| 项 | Df | Sum of Squares | R² | pseudo-F | permutation P |
|---|---:|---:|---:|---:|---:|
| Management | 3 | 1.4686 | 0.34161 | 3.2629 | 0.002 |
| A1 | 1 | 0.4409 | 0.10256 | 2.9387 | 0.019 |
| Management:A1 | 3 | 0.5892 | 0.13705 | 1.3090 | 0.225 |
| Residual | 12 | 1.8004 | 0.41878 | — | — |

证据结论：

- 在 Bray-Curtis 距离和当前线性模型下，`Management` 和 `A1` 与群落结构差异显著相关；
- 未发现 `Management × A1` 交互项的显著证据；
- `Management` 的顺序解释量为 34.16%，是单个项中最大的；
- 该模型是顺序检验，各项 R² 的排序依赖于公式项顺序。

### 4.4 PERMDISP

- 以空间中位数为中心的 PERMDISP：F = `1.9506`，置换 P = `0.165`；
- 六个管理组两两比较的置换 P 均未低于 0.05。

证据结论：没有检测到管理组间离散度显著不同的证据。因此，PERMANOVA 的结果更适合解释为组位置/组成差异，而不是单纯由组内离散度增大造成。但样本量仅为 20，不能把不显著解释为证明离散度相等。

![PERMDISP](figures/05-dune-permdips.png)

### 4.5 偏 CCA

模型：`dune ~ A1 + Management + Condition(Moisture)`。

惯量分解：

| 成分 | 惯量 | 比例 | Rank |
|---|---:|---:|---:|
| Total | 2.1153 | 1.0000 | — |
| Conditional（Moisture） | 0.6283 | 0.2970 | 3 |
| Constrained（A1 + Management） | 0.5109 | 0.2415 | 4 |
| Unconstrained | 0.9761 | 0.4615 | 12 |

条件化后的约束模型总体检验：

- Chi-square = `0.51086`；
- pseudo-F = `1.5701`；
- P = `0.013`。

边际项检验：

| 项 | Df | Chi-square | pseudo-F | P（margin） |
|---|---:|---:|---:|---:|
| A1 | 1 | 0.13679 | 1.6817 | 0.059 |
| Management | 3 | 0.39543 | 1.6205 | 0.012 |

证据结论：

- 在条件化掉 `Moisture` 后，`A1 + Management` 的联合约束仍有显著解释力；
- `Management` 的边际效应显著；
- `A1` 的边际效应为 P = 0.059，属于边缘证据，不能写成“显著”；
- CCA 的惯量是 scaled Chi-square，不是普通方差，因此 24.15% 应称为总惯量的约束比例。

![偏 CCA](figures/04-dune-partial-cca.png)

### 4.6 方差分解

对 Dune 使用 Hellinger 变换并分解 `A1`、`Moisture`、`Management` 三个解释表：

- 三表共同可解释的 adjusted R² 总计为 `0.33735`，残差为 `0.66265`；
- 唯一解释量：
  - A1：`0.01402`；
  - Moisture：`0.11555`；
  - Management：`0.11579`；
- 三个解释表高度共享变异，并出现一个负的共享估计 `-0.01396`；
- 官方 `varpart` 文档允许负的 adjusted R² 或差减组件，不应把它解释为负的生态效应。

证据结论：在本示例中，`Management` 和 `Moisture` 的独立 adjusted R² 都远高于 `A1` 的独立贡献；大量变异由解释表共享，说明不能将某一项单独视为唯一驱动因素。

### 4.7 官方 Mite 方差分解复现

`mite.env` 与 `mite.pcnm` 两表的 adjusted R²：

- 环境唯一部分 `[a] = 0.09141`；
- 空间 PCNM 唯一部分 `[b] = 0.10124`；
- 共享部分 `[c] = 0.34530`；
- 残差 `[d] = 0.46206`。

共享部分数值较大，但不能据此断定为环境→空间或空间→环境的因果中介。

![Mite 方差分解](figures/06-mite-varpart.png)

### 4.8 SIMPER 物种贡献

管理组两两 Bray-Curtis 平均差异：

| 对比 | 平均 Bray-Curtis 差异 |
|---|---:|
| BF–HF | 0.4737 |
| SF–HF | 0.5674 |
| SF–BF | 0.6247 |
| HF–NM | 0.7218 |
| BF–NM | 0.7297 |
| SF–NM | 0.7723 |

主要贡献：

- SF–NM：`Poatriv` 0.0783、`Alopgeni` 0.0712、`Agrostol` 0.0565；
- BF–NM：`Lolipere` 0.0907、`Poatriv` 0.0547、`Poaprat` 0.0525；
- HF–NM：`Poatriv` 0.0716、`Lolipere` 0.0545、`Rumeacet` 0.0465。

这些数值表示物种对组间平均 Bray-Curtis 差异的贡献，不等同于物种的因果效应；`simper` 的官方帮助页特别警告高丰度物种即使组间无真实差异也可能产生较高贡献。

![SIMPER](figures/07-dune-simper.png)

## 5. 与官方文档的逐项复现验证

共设置 48 项确定性数值核对，涵盖：

- BCI 各生境 α 与 γ 丰富度；
- BCI 的 γ/α−1；
- `varespec` DCA 原始特征值；
- `dune` NMDS stress；
- Dune PERMANOVA 的顺序 R² 和 pseudo-F；
- Dune PERMDISP 总体 F；
- 偏 CCA 的总/条件/约束/非约束惯量及前四个特征值；
- CCA 环境拟合 r²；
- Mite `varpart` 的 `[a]–[d]` adjusted R²；
- SF–BF 前五个 SIMPER 平均贡献。

结果：

- **48 / 48 项匹配**；
- 最大绝对差为 `4.25 × 10⁻⁵`，来自官方输出表只保留有限小数位所造成的舍入差；
- 置换 P 值使用固定随机种子 2026，且安装版本为 vegan 2.7.8，而官方保存输出来自相邻开发版本，因此 P 值不需要逐位相等；
- P 值的显著性模式与官方示例一致，例如 PERMANOVA 的主效应显著、交互项不显著，PERMDISP 不显著。

逐项记录见 `official-reproduction-comparison.csv`，汇总见 `official-reproduction-summary.csv`。

## 6. 有证据支持的研究结论

### 结论 1：数据预处理链可完整执行且保持数值约束

支持证据：Hellinger 行平方和误差接近机器精度；CLR/RCLR 和 Robust Aitchison 距离均为有限值；没有空样本或全零特征。

### 结论 2：BCI 生境之间呈现明确的多样性格局，但格局依指标而变

支持证据：Swamp 在 Shannon、Simpson、Pielou 与稀化丰富度上均最高；Young 的 Shannon、均匀度和稀化丰富度最低；OldLow 的 γ/α−1 最高。不同稀化深度会改变丰富度排序，因此必须同时报告观测丰富度、稀化丰富度和多样性指标。

### 结论 3：Dune 群落结构与 Management 和 A1 存在显著统计关联

支持证据：整体 PERMANOVA 的 R²=0.581、P=0.002；Management 顺序 R²=0.342、P=0.002；A1 顺序 R²=0.103、P=0.019；交互项不显著。PERMDISP 不显著，降低了解释为组内离散度差异的风险。

### 结论 4：控制 Moisture 后，Management 仍显示较强的唯一关联

支持证据：偏 CCA 总体 P=0.013；Management 边际 P=0.012；A1 边际 P=0.059；方差分解中 Management 唯一 adjusted R²=0.116，A1 唯一 adjusted R²=0.014。

### 结论 5：空间和环境共同解释的部分占主导，不能作单一因果归因

支持证据：Mite 方差分解中共享部分 adjusted R²=0.345，大于环境唯一部分 0.091 和空间唯一部分 0.101。它支持“环境和空间结构共同变化”，不支持把共享成分解释为因果中介。

### 结论 6：最明显的组间差异为 SF–NM，但贡献物种不等于驱动物种

支持证据：SF–NM 的平均 Bray-Curtis 差异为 0.772，高于其他五组；Poatriv、Alopgeni、Agrostol 贡献居前。SIMPER 只能识别贡献结构，不能替代操纵实验或功能测量。

## 7. 复现方式

在工作区根目录运行：

```powershell
& 'C:\Program Files\R\R-4.6.1\bin\Rscript.exe' --vanilla `
  'C:\Users\admin\Documents\Codex\2026-12-14\w\outputs\vegan-official-reproduction\run_vegan_dune_case_study.R' `
  'C:\Users\admin\Documents\Codex\2026-12-14\w\outputs\vegan-official-reproduction'
```

脚本会重新生成全部 CSV、文本输出、RDS 对象和七张 PNG 图。

