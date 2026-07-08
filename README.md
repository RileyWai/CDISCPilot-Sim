# CDISCPilot-Sim

基于 CDISC Pilot 项目（阿尔茨海默病 II/III 期临床试验）的模拟 SDTM / ADaM / TFL 端到端临床编程交付项目。

## 项目简介

本项目展示了一个完整的临床 SAS 编程工作流：
从原始数据生成符合 CDISC 标准的 SDTM 数据集，派生出 ADaM 分析数据集，最终输出统计分析表格（TFL）。

所有代码在 **SAS OnDemand for Academics**（SAS 免费云端版）上编写和运行，零依赖，复制即用。

## 研究概况

| 项目 | 说明 |
|------|------|
| 研究药物 | Xanomeline（占诺美林）经皮贴片 |
| 试验设计 | 随机、双盲、安慰剂对照、平行三组 |
| 治疗组别 | Placebo / Xanomeline Low Dose (54 mg) / Xanomeline High Dose (81 mg) |
| 受试者 | 306 例 50 岁以上很可能阿尔茨海默病患者 |
| 周期 | 26 周治疗 + 2 周随访，共 13 次访视 |
| 主要评估 | ADAS-Cog（阿尔茨海默病评估量表-认知子量表） |
| 数据来源 | CDISC Pilot 项目 + PHUSE Test Data Factory |

## 项目结构

```
CDISCPilot-Sim/
├── data/                              # 原始 SDTM XPT 数据备份
│   ├── dm.xpt                         #   人口学
│   ├── ae.xpt                         #   不良事件
│   └── lbch.xpt                       #   实验室检查（生化）
│
├── docs/                              # 文档
│   ├── SDTM-Specification-精简版.xlsx  #   SDTM 变量映射规范
│   ├── ADaM-Specification-精简版.xlsx  #   ADaM 变量映射和派生规则
│   ├── 仓库内容介绍.md                 #   三个数据仓库的通俗介绍
│   └── 模拟项目计划-精简两天版.md       #   项目执行计划
│
├── sdtm/                              # SDTM 交付
│   ├── datasets/
│   │   └── dm_output.xpt              #   生成的 SDTM DM 数据集
│   └── programs/
│       ├── 01_read_xpt.sas            #   读取 XPT 并查看数据结构
│       ├── 02_sdtm_spec.sas           #   提取变量元数据生成 Specification
│       └── 03_make_dm.sas             #   SDTM DM 域生成程序
│
├── adam/                              # ADaM 交付
│   ├── datasets/
│   │   ├── adsl.xpt                   #   受试者级分析数据集
│   │   └── adae.xpt                   #   不良事件分析数据集
│   └── programs/
│       ├── 04_adsl.sas                #   ADSL 派生程序（含 SAFFL/FASFL）
│       └── 05_adae.sas                #   ADAE 派生程序（含 TRTEMFL/ANL01FL）
│
└── tfl/                               # TFL 输出
    ├── programs/
    │   ├── 06_t_dm.sas                #   Table 1: 人口学与基线特征
    │   └── 07_t_ae.sas                #   Table 2: 不良事件汇总（SOC/PT）
    └── output/
        ├── table-01-demographics.rtf  #   人口学汇总表
        └── table-02-ae-summary.rtf    #   不良事件汇总表
```

## 技术栈

| 层面 | 工具/标准 |
|------|----------|
| 编程平台 | SAS OnDemand for Academics（SAS 9.4） |
| 数据标准 | CDISC SDTMIG 3.2 / ADaM IG 1.1 |
| 递交格式 | SAS XPORT V5（.xpt） |
| 输出格式 | ODS RTF |
| 编码字典 | MedDRA（不良事件 + 病史） |
| 治疗领域 | 阿尔茨海默病（神经系统） |

## 使用方法

### 环境要求

- [SAS OnDemand for Academics](https://welcome.odamid.oda.sas.com/) 账号（免费注册）
- 或任何 SAS 9.4 环境

### 运行步骤

1. **上传数据**：将 `data/` 下的 `dm.xpt`、`ae.xpt` 上传到 SAS OnDemand 的 `cdisc_data/` 文件夹
2. **按序运行程序**：
   ```
   03_make_dm.sas  → 生成 SDTM DM  → 输出 dm_output.xpt
   04_adsl.sas     → 派生 ADSL     → 输出 adsl.xpt
   05_adae.sas     → 派生 ADAE     → 输出 adae.xpt
   06_t_dm.sas     → Table 1        → 输出 table-01-demographics.rtf
   07_t_ae.sas     → Table 2        → 输出 table-02-ae-summary.rtf
   ```
3. **查看输出**：在 SAS OnDemand 左侧刷新后下载 `.xpt` 和 `.rtf` 文件

> **注意**：所有程序的 `%let root` 宏变量需改为你自己的 SAS OnDemand 用户名路径。

## 核心技能展示

| 能力 | 体现 |
|------|------|
| **SDTM Specification** | 对 DM/AE/LBCH 三个域制作了变量映射规范（Origin 分类 + Mapping 逻辑） |
| **SDTM 编程** | `03_make_dm.sas` 演示了 Assigned/Derived/CRF/Protocol 四类变量的生成逻辑 |
| **ADaM Specification** | ADSL 和 ADAE 变量级派生规则文档 |
| **ADSL 派生** | 日期转换（ISO 8601 → SAS 数值）、SAFFL/FASFL 人群标志 |
| **ADAE 派生** | 治疗突发标志 TRTEMFL、研究日 ASTDY/AEENDY、日期填补处理 |
| **TFL 输出** | ODS RTF 生成人口学汇总表和 AE SOC/PT 层级汇总表 |
| **SAS 编码规范** | 每段代码含程序头注释、逻辑分段注释、变量 Label、数据验证步骤 |

### AE 派生四段核心逻辑


```sas
/* ① 日期转换：字符 → 数值 */
AESTDT = input(AESTDTC, IS8601DA.);

/* ② 研究日计算 */
if AESTDT >= TRTSDT then ASTDY = AESTDT - TRTSDT + 1;
else                    ASTDY = AESTDT - TRTSDT;

/* ③ 治疗突发标志 */
if AESTDT >= TRTSDT and AESTDT <= TRTEDT + 30 then TRTEMFL = "Y";

/* ④ 分析标志 */
if TRTEMFL = "Y" then ANL01FL = "Y";
```

## 学习要点

在完成这个项目的过程中，我理解和实践了以下关键概念：

- **CDISC 标准理解**：SDTM 域结构、变量角色（Identifier/Topic/Timing/Qualifier）、ADaM BDS 结构
- **数据追溯**：CRF → SDTM → ADaM → TFL 的完整数据流
- **日期处理**：ISO 8601 格式（`YYYY-MM-DD`）与 SAS 数值日期的互转，研究日（Study Day）计算惯例
- **治疗突发概念**：治疗突发不良事件（TEAE）的定义——治疗开始至末次给药后 30 天
- **人群标志**：Safety Population（SAFFL）和 Full Analysis Set（FASFL）的判定逻辑
- **XPORT V5 格式**：`libname` 引擎 + `proc copy` 读写 XPT，以及 reopen 限制问题的处理

## 未来扩展

- [x] ~~生成 SDTM Define-XML 2.0~~（已完成，使用 phuse-scripts definexml_v1 宏）
- [ ] Pinnacle 21 合规验证
- [ ] 增加更多 SDTM 域（CM、VS、QS、MH 等）
- [ ] 增加更多 ADaM 数据集（ADLBC、ADVS、ADTTE 等）
- [ ] 制作 aCRF（注释版 CRF）
- [ ] GitHub Actions 自动化运行 SAS 检查

## 参考资料

- [CDISC Pilot 项目](https://www.cdisc.org/kb/articles/cdisc-pilot-project)
- [PHUSE Test Data Factory](https://github.com/phuse-org/TestDataFactory)
- [PHUSE Scripts](https://github.com/phuse-org/phuse-scripts)
- [SAS OnDemand for Academics](https://welcome.odamid.oda.sas.com/)

---

*本项目为临床 SAS 编程学习作品，基于 CDISC 公开的 Pilot 项目数据构建。*
