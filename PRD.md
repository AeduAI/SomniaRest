# Somnia REST App — PRD

*基于 [product-manager-skills](https://github.com/Digidai/product-manager-skills) 的 PRD 框架产出。事实依据：团队报告《Somnia REST: An Executive Summary》（ET5001，NTU，2026 年 9 月，下称"报告"）+ 对 [web demo](https://somniarest.netlify.app/) 的实测走查（详见 [PRODUCT_DESIGN.md](PRODUCT_DESIGN.md)）。*

---

## 1. Executive Summary

Somnia REST 是一个单一用途的 App，只解决一个问题：**手机导致的睡前拖延**（phone-associated bedtime procrastination, PABP）。机制是 **Connect–Adapt–Act**：读取用户明天的第一件事（Connect），从最早的安排反推出今晚的睡眠计划（Adapt），到计划的就寝时间时用提醒 + Lockdown Mode 真实限制用户自选的非必要 App（Act）。目标是缩小"想放下手机"和"真的放下手机"之间的差距（intention–action gap）。v1 先在 NTU 本科生中验证，商业模式为无广告 freemium（免费版 + REST Plus+）。

## 2. Problem Statement

**谁有这个问题：** 作息不固定的大学生。他们睡前会不自觉地刷手机，而且第二天的"第一件事"每天不一样（早 8 点的课、兼职、社团、实验）。

**问题是什么：** 睡前拖延的定义是"在有机会、也打算上床的情况下，没有外部原因地主动推迟睡觉"（Exelmans et al., 2016）。报告识别出两个痛点：
1. **规划负担**：日程变化大，每晚都要重新算"明天几点起、所以今晚几点睡"，这件事本身就在消耗精力、制造压力。
2. **自我调节失败**：就算算出了该睡的时间，也很难执行。系统自带的 bedtime / app timer 很容易被忽略或直接关掉。

**证据（报告一手 + 二手数据）：**
- 一手问卷第 1 轮（n=36，NTU）：**所有受访者都报告有睡眠问题**。睡前使用手机是被选最多的**可干预**因素（61.1%），宿舍温度占 36.1%。
- 一手问卷第 2 轮：**46.7%** 的受访者有睡前拖延，并因此每天睡眠时长减少。[flag：报告未写明第 2 轮的样本量]
- NTU 2018 年对 209 名本科生的调查：**80%** 的学生睡不够推荐的 7–9 小时。
- 在 43 个城市的调查中，新加坡睡眠不足排名第 3（Global-Is-Asian, 2023）。全球 46.9% 的本科生有失眠症状（Spyridonidis et al., 2025）。
- NUS 睡眠研究者（n=321，新加坡）：手机驱动的拖延占全部睡前拖延的 **65%**（Massar & Chee, 2021）。
- 后果：短期与 GPA 下降（Kelly et al., 2001）和抑郁症状（Regestein et al., 2010）相关；长期可能导致高血压、胆固醇异常、体重增加（Medic et al., 2017）。

**问题的收窄过程：** 最初的问题是"宿舍太热睡不好"。后来范围扩大到"大学生睡眠不足"，但 opportunity pitch 的反馈是太宽泛、缺乏焦点。团队按 Design Thinking 的 define 阶段重新框定问题，最终收窄为 PABP，因为它是问卷里最常被选的**可干预**成因。

## 3. Target Users & Personas

**主 persona：Mabel，大二本科生**（报告 §2.1）
- 学习和社交都很充实，日程变化很大：有的天 8am 就开始，有的天到凌晨 2 点才结束
- 没有固定的"就寝时间"。她知道自己需要 7–9 小时睡眠（NUHS, 2021），但总是为了手机推迟睡觉
- "睡前放松一下，跟朋友聊聊天、看几个视频"经常远远超出原本的打算，睡眠债越积越多

**次 persona：Leo，研究生助教（TA）** [assumption：团队内部设定，报告的一手研究未覆盖]
- 更看重数据和规律（对应 Analytical 语气），希望看到"周几最容易破例"这类可以复盘的信息

**Jobs-to-be-done（报告 §2.3）：**
- **Functional**：避免睡前刷手机导致睡眠不足；能掌控自己的作息，白天履行责任时不受影响
- **Emotional**：减少对自己睡眠习惯的愧疚感，对自己在睡眠上的自律有信心
- **Social**：白天保持清醒、高效、靠谱，维持正面的社交形象

**Empathy map 核心结论：** 需要减少在规划晚间和早晨日程上花费的精力，同时补上"想放松收尾"到"真正行动"之间的缺口。

> [flag] 报告明确说明：JTBD 只能说明 Somnia 有**潜在**价值，不能证明用户已经认可这个方案。价值主张仍需验证。

## 4. Strategic Context

**业务目标（OKR）** [assumption：KR 阈值是团队暂定的，对应报告 §7 的 pilot 设计]
- O: 通过有对照的 pilot，验证"日程反推计划 + 自选 App 拦截"能否提高睡前行为的执行率，并检验付费意愿
- KR1: Pilot 30 天内，7 日滚动的"Reached morning without override"比例 ≥ 50%，并且显著高于不使用 Somnia 的对照组
- KR2: D7 留存 ≥ 35%；同时开始追踪 M6 留存（报告把"能否坚持使用 6 个月"列为关键未验证假设）
- KR3: 通过 WTP / 定价实验（而不是从"看起来感兴趣"推断）拿到免费转付费的真实信号，对照 3–5% 的基准

**市场规模（报告 §4.1，用区间估算）**

| 层级 | 定义 | 计算 | 规模 |
|---|---|---|---|
| TAM | 睡前因手机拖延的智能手机用户 | 58 亿独立移动用户（GSMA, 2026）× 16%–50.9% 高拖延率（Puzzolante et al., 2025） | **9.3–29.5 亿人** |
| SAM | 日程每天变化的人群，主要是高校学生 | 2.69 亿高校学生（UNESCO, 2026）× 16%–50.9% | **4,300 万–1.37 亿人** |
| SOM | NTU 可触达人群（v1 种子市场） | 全日制本科生 24,452 × 65% 手机驱动占比 × 16%–50.9% | **NTU 约 2,540–8,090 人**（报告写的是 2,600–8,300） |
| SOM（扩展） | NTU + NUS + SMU | 全日制本科生 65,119 × 65% × 16%–50.9% | **约 6,770–21,550 人**（见 §8） |

[flag：报告只引用了新加坡自治大学全日制本科生总数 81,475 人（MOE, 2025），2,600–8,300 反推下来的基数约 2.5 万人，但没有注明 NTU 的数字来源。NTU 官方公布的 AY2025-26 全日制本科生为 24,452 人（另有非全日制 558 人，合计 25,010 人），报告的 SOM 应该是用了含非全日制的合计数。本 PRD 统一只算全日制，因此比报告略低]

**竞争格局（报告 §4.2）：**

| 产品 | 做的事 | 缺口（Somnia 的机会） |
|---|---|---|
| iOS Screen Time / Android Digital Wellbeing | 内置 bedtime schedule 和 app timer，免费 | 很容易被忽略或关掉；一手调研显示睡前拖延依然非常普遍 |
| Opal | 专注评分 + "Hard Mode"强制拦截，US$19.99/月 | 通用的防拖延工具，重复日程设好后很难改；不针对睡眠 |
| One Sec | 打开 App 前插入一段暂停 | 类似的暂停功能让 57% 的用户减少了打开次数（Grüning et al., 2023），但它没有睡眠计划，也不读取次日日程 |
| RISE Science（最接近的直接竞品） | 根据用户数据计算睡眠债，推荐"理想"入睡时间 | 公开功能介绍中没有"读取次日安排并从最早的安排反推"，也不能拦截 App |
| 睡眠追踪硬件（Oura、Whoop 等） | 被动监测 | 测量硬件约占睡眠科技市场的 75.7%（Precedence Research, 2026），行业重心在"追踪"而不是"干预" |

**差异化：** 在报告审阅过的主要替代品中，没有一个产品同时做到"根据用户的安排计算就寝时间"和"到点后拦截分心 App"。Somnia 相当于同时具备 RISE 的"适应"和 Opal 的"执行"，拦截功能免费提供。

> [flag：3Ds 框架] 这个功能组合目前**不算** discontinuous、defensible 或 disruptive，竞品可以复制。报告给出的护城河路径是：pilot 成功后，用积累的行为数据做更个性化的推荐，把这些数据变成竞品难以复制的优势（见 §10）。

**Why now：** 全球睡眠软件市场 2024 年规模 US$8.789 亿，预计 2030 年达到 US$15.7 亿（MarketsandMarkets, 2025）。数字健康和睡前拖延的关注度在上升，大学生群体又容易触达，适合做早期验证。上面的市场缺口可能只是**暂时的窗口**。报告也强调，这只是识别出的机会，**还不是验证过的需求**。

**Tradeoff（已决定）：** **iOS 优先**。用"更晚覆盖 Android 用户"换取"更稳定的系统级拦截和更低的审核风险"（详见第 9 节）。报告里的跨平台表述（FlutterFlow、Google Play、"跨平台 App 限制"）需要按这个决定修改，见 §13。

## 5. Solution Overview

### Connect–Adapt–Act 机制（报告 §3.1）
- **Connect**：从日历读取用户次日的安排（Quick Set 手动输入始终可用）
- **Adapt**：从最早的安排反推，根据睡眠时长、wind-down、准备时间、通勤时间生成个性化睡眠计划
- **Act**：到计划就寝时间时，发提醒并启用 Lockdown Mode（即 REST Mode），限制用户选中的非必要 App，必要功能始终可用

理论依据：写清"在哪里、什么时候、怎么做"的具体计划最容易成功（Bailey, 2019），这对应 Connect + Adapt 自动生成计划。实验表明，限制在床上使用手机与睡眠质量改善相关（Tu et al., 2023），这对应 Act。

### 信息架构（详见 [PRODUCT_DESIGN.md](PRODUCT_DESIGN.md) 第 5 节，此处摘要）
Onboarding（Routine 设置 → App 选择 + 系统授权 → 反馈语气）→ Home/Today（未规划 / 已规划 / REST Mode 中三种状态）→ Access Request（摩擦解锁）→ Progress → Settings。

### 核心用户流程
1. **Routine 设置**（一次性）：Sleep time / Wind-down / Getting ready / Travel time 四个参数
2. **App 选择 + 系统授权**：iOS 用 `FamilyActivityPicker`，需要 `Family Controls` 授权
3. **反馈语气选择**：Supportive / Direct / Analytical
4. **每日 Plan tonight**：输入明天第一件事的时间（Quick Set 或读取系统日历）→ 生成时间线（deadline → wind-down → bedtime → wake up → getting ready → leave → 第一件事）→ 确认
5. **REST Mode**：到 deadline 时，受限 App 被系统级拦截；Essentials（电话/闹钟/消息/地图/交通/校园认证）不受影响
6. **Access Request 摩擦解锁**：打开受限 App → 拦截屏 → 选择原因标签 → **15 秒** mindfulness 暂停 → 单个 App 限时解锁 **15 分钟** → 到时自动重新拦截
7. **Progress**：This week / Last 4 weeks，核心指标 + 语气化文案 + Session 历史

### 从 MVP 迭代中学到的（Build–Measure–Learn，报告 §3.1）
- 第一版 MVP 是 AI 辅助制作的网页 demo，用来确认功能的技术可行性并收集反馈，但**没有验证方案对用户是否实用**
- 自愿参与的早期用户认为**日历同步有用**，但**设置页信息太多**，违背了"实用"这条核心原则 → 设置页改成极简设计，用简单图标替代大段文字
- 设计约束：**功能保持单一**。报告早期的"睡眠生态"方案（App + 宿舍环境改造 + 床边传感器）因为会让用户不知所措而被放弃

### 关键界面说明（非像素级，示意结构）
- Home 三种状态共用同一个容器，CTA 区随状态切换（"Plan tonight" → 时间线 + "Begin REST Mode" → 倒计时 + 受限列表）
- 拦截屏（Shield）要让用户感觉"这是我自己设的规则"，而不是"系统在惩罚我"，文案语气与 Onboarding 里选择的一致
- 设置页遵循 MVP 反馈的结论：图标优先、文字尽量少
- 四个视觉主题（Warm Dusk / Moonlit Ink / Lavender Hush / Paper Moon）在引导最后一步选择，之后可在设置中更改；App 图标、主屏幕 / 锁屏小组件、Shield 拦截屏跟随主题。REST Mode 无论选哪个主题都保持深色（DESIGN.md §2）
- 小组件只显示今晚的 REST deadline、起床时间和 REST Mode 状态，不显示事件标题、所选 App 或解锁原因

## 6. Success Metrics

| 类型 | 指标 | 当前基线 | 目标 | 测量周期 |
|---|---|---|---|---|
| Primary（优化目标） | 7 日滚动 Reached-morning-without-override 比例 | N/A（pilot 前） | ≥ 50%，且高于对照组 | pilot 30 天滚动 |
| Secondary（监控） | D7 留存 / M6 留存 | N/A | D7 ≥ 35%；M6 先观察 | 按周同期群组 |
| Secondary（监控） | Plan-tonight 完成率（打开 App → 确认计划） | N/A | ≥ 70% | 每周 |
| Secondary（监控） | 免费 → REST Plus+ 转化率 | 行业基准 3%–5%（RevenueCat, 2025） | ≥ 3%（盈亏平衡的保守情形） | 定价实验期间 |
| Secondary（监控） | 平均每周 Access Request 次数 | N/A | 只看趋势，不设固定目标 | 每周 |
| Guardrail（不可回退） | 14 天内卸载率 | [assumption] 同类习惯 App 约 25% | 不高于基线 | 按周同期群组 |
| Guardrail（不可回退） | 通知关闭率 | N/A | < 30% | onboarding 后 30 天 |

**定性指标（报告 §7）：** 访谈用户为什么会遵守、override 或放弃干预。行为数据说明"是否遵守"，定性反馈解释"为什么"。

**[flag: metrics theater 风险]** 「Access Request 次数」不能单独当成"越低越好"的目标去优化，否则团队可能会把摩擦做得过重来压低这个数字，反而推高卸载率。这个指标必须和卸载率一起看。

## 7. User Stories & Requirements

**Epic Hypothesis：**
我们相信，给学生一个以次日安排为锚点的睡前计划，再加上对他们自选 App 的真实系统级拦截，能缩小 intention–action gap，提高"不破例撑到早上"的比例。**成立标准**：pilot 中使用 Somnia 的一组 7 日滚动 no-override finish rate ≥ 50%，并且睡前使用行为明显好于对照组。

**关键 User Stories（Gherkin 格式，节选核心场景）：**

---
**US1 — 生成反推计划（Connect + Adapt）**
As a 日程每天不同的本科生（Mabel），I want to 只提供明天第一件事的时间，so that 不用每晚自己算该几点睡、几点起、几点开始收尾。

```
Scenario: 从日历或 Quick Set 生成计划
Given 用户已完成 Routine 设置（睡眠时长、wind-down、准备、通勤时间）
When 用户在 Plan tonight 读取日历，或手动输入明天第一件事为 8:30am
Then 系统生成并展示完整时间线（REST deadline / wind-down 开始 / 预计入睡 / 起床 / 出发 / 第一件事），用户在确认前可以修改其中任意一步
```
验收标准：时间线的每一步都能追溯到具体参数，不是黑盒数字；用户修改任意 Routine 参数后，确认页上的时间线实时重算。

---
**US2 — 真实拦截受限 App（Act）**
As a 已经进入 REST Mode 的用户，I want to 打开被限制的 App 时真的被拦下来，so that 不用靠意志力硬撑。

```
Scenario: REST Mode 期间打开受限 App
Given 用户已授权 Family Controls，并选定 Instagram/TikTok/YouTube 为受限 App
And 当前时间已过用户的 REST deadline
When 用户点击打开 Instagram
Then 系统展示 Shield 拦截屏而不是 Instagram 本身，拦截屏文案使用用户设置的反馈语气
```
验收标准：Essentials 类 App（电话/闹钟/消息/地图/交通/校园认证）任何时候都不触发拦截；拦截命中率必须在真机上测试验证，不能只在模拟器上验证。

---
**US3 — 有摩擦的临时解锁**
As a 深夜确实需要处理紧急消息的用户，I want to 有一个诚实但不容易被滥用的临时解锁方式，so that 不会因为"完全打不开"而失去信任、卸载 App。

```
Scenario: 申请临时解锁
Given 用户在 Shield 拦截屏点击 "I need this right now"
When 用户选择一个原因标签（重要消息 / 临时任务 / 只是想刷 / 自定义）
Then 系统展示 15 秒 mindfulness 暂停，结束后只解锁这一个 App，时长 15 分钟，其他受限 App 保持拦截
And 这次 access 记入当晚 session 的 access minutes
```
验收标准：选择"只是想刷"这类诚实选项不会出现任何惩罚性文案，只做记录；解锁到期后自动重新拦截，不需要用户手动操作；同一晚已申请 2 次后（即第 3 次起）显示一句轻提醒；连续 3 晚（含当晚）都申请过时，改为显示语气化的跨夜提醒。

---
**US4 — 语气化的周期回顾**
As a 更看重数据规律的用户（Leo），I want to 用 Analytical 语气看到自己的破例规律，so that 能识别哪几天最容易破例，并提前调整安排。

```
Scenario: 查看本周 Progress（Analytical 语气）
Given 用户在 Onboarding 中选择了 Analytical 反馈语气
When 用户打开 Progress 页并选择 This week
Then 页面展示 Reached morning / No-override finish rate / Access minutes 三个核心指标，并用本地规则模板生成一段描述规律的文字（例如指出周几的 access request 最集中）
```
验收标准：三种语气的模板都要经过真实用户的文案测试，尤其要避免 Direct 语气读起来像说教（[flag: 需要真实用户语言测试，不能只靠内部审阅]）。

---

**边界情况需覆盖：**
- 用户明天没有安排（例如周末）→ Quick Set 必须始终可用，不强制依赖日历
- 用户中途撤销系统权限（例如关闭 Family Controls）→ App 要检测到，并明确提示"REST Mode 当前无法真实拦截"，不能假装仍然生效
- 连续多晚都申请 Access Request → 从第 3 晚起在申请页显示一句语气化的轻提醒（不说教），解锁流程本身不变
- 凌晨还没睡时做计划（persona 的一天可能到凌晨 2 点才结束）→ 凌晨 5 点前，"明天第一件事"指的是当天早上；计划一次只能覆盖一晚，不能选更晚的日期，否则 REST Mode 会一直拦截到那一天

## 8. 定价与商业模式（报告 §5.1）

**模式：** 无广告 freemium。报告分析了 Duolingo：2024 年营收 US$7.48 亿，广告只占 7%。而且报告提到的睡眠健康类 App 都不放广告，因为健康类 App 靠"结果"（睡得更好）转化付费，不靠拉长屏幕使用时间。所以 Somnia 完全不放广告，收入全部来自订阅。

| 能力 | Somnia REST（免费） | REST Plus+（付费） |
|---|---|---|
| 广告 | 无 | 无 |
| 日历同步 | 1 个日历 | 多个日历 |
| 通勤时间 | 手动输入 | 地图集成自动计算 |
| 睡眠计划 | 核心个性化计划生成 | 安排变化时自动更新，无需用户操作 |
| 行为干预 | 基础提醒 + Lockdown Mode | 更丰富的干预自定义 |

**原则：** 免费版保留完整的 Connect–Adapt–Act 核心机制，不付费也能体验主要价值。Plus+ 只对**额外的便利、自动化和复杂日程的实用性**收费，不因为商业化削弱核心功能。

**价格：** S$3.99/月、S$29.99/年、S$14.99/年（学生价）

**盈亏平衡估算：扣除分成后重算（CapEx = S$5,200，沿用报告口径）**

报告 Table 2 直接用用户支付的价格计算，没有扣除 App Store 分成。iOS 优先后，所有收入都经过 App Store，开发者实际到手的钱（proceeds）要扣两项：

- **Apple 分成**：年收入低于 US$100 万的开发者可以加入 App Store Small Business Program（SBP），订阅分成为 **15%**。没加入的话走标准费率，订阅第一年 30%，同一用户续订满一年后降为 15%。
- **新加坡 GST 9%**：新加坡 App Store 的标价已含 GST，由 Apple 代收代缴，分成按去掉 GST 后的价格计算。[assumption：以 App Store Connect 里新加坡地区实际显示的 proceeds 为准]

每付费用户年均**净**收入 = 标价 ARPPU ÷ 1.09 × (1 − 分成比例)

| 情形 | 套餐分布 | 标价 ARPPU | 转化率 |
|---|---|---|---|
| 情形 1（学生为主，保守） | 70% 学生 / 20% 普通年付 / 10% 月付 | S$21.28 | 3% |
| 情形 2（均衡，乐观） | 10% 学生 / 50% 普通年付 / 40% 月付 | S$35.65 | 5% |

| 扣费口径 | 情形 1 净 ARPPU | 情形 1 付费用户 | 情形 1 活跃用户 | 情形 1 时间* | 情形 2 净 ARPPU | 情形 2 付费用户 | 情形 2 活跃用户 | 情形 2 时间* |
|---|---|---|---|---|---|---|---|---|
| 报告原值（未扣） | S$21.28 | 245 | 8,167 | 8.2 个月 | S$35.65 | 146 | 2,920 | 2.9 个月 |
| SBP 15% | S$18.09 | 288 | 9,600 | 9.6 个月 | S$30.30 | 172 | 3,440 | 3.4 个月 |
| **SBP 15% + GST（推荐基准）** | **S$16.59** | **314** | **10,467** | **10.5 个月** | **S$27.80** | **188** | **3,760** | **3.8 个月** |
| 标准 30%（未加入 SBP，首年） | S$14.90 | 350 | 11,667 | 11.7 个月 | S$24.95 | 209 | 4,180 | 4.2 个月 |
| 标准 30% + GST | S$13.67 | 381 | 12,700 | 12.7 个月 | S$22.89 | 228 | 4,560 | 4.6 个月 |

\* 时间 = 所需活跃用户数 ÷ 每月 1,000 名新用户（报告假设），表示达到所需用户规模的时间，不是现金回本的时间。付费用户、活跃用户均向上取整。

**结论**
1. 按推荐基准（SBP 15% + GST），保守情形需要 **约 10,500 名活跃用户**，比报告多 28%，是 NTU 可触达人群上限（8,090）的 129%。只靠 NTU，保守情形无法盈亏平衡。其实就算不扣分成，报告原值 8,167 也已经略高于 NTU 的上限。
2. 乐观情形需要 **约 3,800 名活跃用户**，相当于 NTU SOM 上限的 46%、下限（2,543）的 148%。如果 SOM 取下限，乐观情形也超出了 NTU 的范围。
3. **必须加入 SBP**。30% 和 15% 之间的差距，在保守情形下意味着多需要约 1,200 名活跃用户。
4. 两个情形里，套餐分布和转化率是捆绑在一起的：保守 = 学生套餐为主 + 3%，乐观 = 均衡套餐 + 5%。如果交叉组合（学生为主 + 5%，或均衡 + 3%），推荐基准下都需要约 6,300 名活跃用户。建议把这两个变量拆开做敏感性分析。

**保守情形扩展到 NUS 和 SMU**

各校可触达人群（SOM = 全日制本科生 × 65% 手机驱动占比 × 16%–50.9% 高拖延率）：

| 学校 | 全日制本科生 | 数据时点 | SOM 下限 | SOM 上限 |
|---|---|---|---|---|
| NTU | 24,452 | AY2025-26 | 2,543 | 8,090 |
| NUS | 30,373 | AY2024/25（2024-09-08）* | 3,159 | 10,049 |
| SMU | 10,294 | 2025-09-15（本科 100% 全日制） | 1,071 | 3,406 |
| **合计** | **65,119** | | **6,772** | **21,545** |

\* NUS 截至本文撰写时尚未公布 2025/26 的本科生数据，因此沿用最近一年的数字。

来源：[NTU AY2025-26 Undergraduate Student Enrolment](https://www.ntu.edu.sg/media/docs/default-source/office-of-data-and-analytics/2025/ay2025-undergraduate-student-enrolment.pdf)、[NUS Summary of Undergraduate Student Enrolment 2024/2025](https://www.nus.edu.sg/registrar/docs/info/student-statistics/enrolment-statistics/undergraduate-studies/ug-enrol-20242025.pdf)、[SMU Statistical Highlights 2025](https://www.smu.edu.sg/sites/default/files/smu/statistical_highlights_20250915.pdf)

保守情形需要拿下多少比例的可触达人群（渗透率 = 所需活跃用户 ÷ SOM，按 SOM 上限 ~ SOM 下限列出）：

| 覆盖范围 | SOM 区间 | 报告原值（8,167） | **SBP 15% + GST（10,467）** | 标准 30% + GST（12,700） |
|---|---|---|---|---|
| 仅 NTU | 2,543–8,090 | 101% ~ 321% | **129% ~ 412%** | 157% ~ 499% |
| NTU + NUS | 5,702–18,139 | 45% ~ 143% | **58% ~ 184%** | 70% ~ 223% |
| NTU + NUS + SMU | 6,772–21,545 | 38% ~ 121% | **49% ~ 155%** | 59% ~ 188% |

超过 100% 表示即使拿下所有可触达的人，也达不到盈亏平衡。

作为对照，乐观情形（3,760 名活跃用户）在三校范围内只需要 **17% ~ 56%** 的渗透率。

**结论**
1. 扩展到三所学校后，保守情形**只有在 SOM 取上限时才有可能**盈亏平衡，而且需要拿下**约一半**的可触达人群（49%）。如果 SOM 取下限（6,772），三校加起来也不够，需要 155%。
2. 对一个学生 App 来说，49% 的渗透率非常激进。所以保守情形的真正结论是：**只靠 NTU、NUS、SMU 三校，盈亏平衡依赖高拖延率取上限，并且渗透率要做到接近一半**。要让它更稳，需要满足下面至少一项：
   - 继续扩大范围：加入 SUTD、SIT、SUSS，覆盖 MOE 统计的全部 81,475 名自治大学本科生，此时 SOM 约为 8,470–26,960 人，需要 39% ~ 124% 的渗透率；或者进入理工学院（polytechnic）和海外市场
   - 提高转化率，或者提高每个付费用户的收入（例如减少学生价的占比）
   - 通过 pilot 证明 SOM 的真实拖延率更接近 50.9% 这个上限
3. 时间不变：按每月 1,000 名新用户计算，达到 10,467 名活跃用户仍需约 10.5 个月。但这意味着三校每个月合计要新增 1,000 人，并且留存下来，获客和留存都需要验证。
4. NUS 是扩展的第一优先：可触达人群最大（上限约 10,000），加入后需要的渗透率从 129% 降到 58%。SMU 规模较小，加入后渗透率再降 9 个百分点。

> [flag：仍未计入的口径]
> - **iOS 优先会缩小 SOM**：可触达人群只剩三校里的 iPhone 用户，表中所有 SOM 都要再乘 iOS 占比，所需渗透率会相应升高。需要补充新加坡大学生 iOS 占比的数据。[assumption：本表没有乘 iOS 占比]
> - 月付用户的收入逐月累计，所以"达到用户规模"之后，还要再经过一段时间才能真正现金回本。
> - S$5,200 包含了首年的 Apple 开发者年费，但第二年起的年费和其他持续成本没有计入。
> - 转化率 3%–5% 是全球移动订阅的基准，没有针对新加坡学生群体做校正。

## 9. Out of Scope（v1 明确不做，及原因）

- **Android 版**：v1 聚焦 iOS，因为 Family Controls 是官方支持的自我管理 API，稳定性和审核路径都比 Android 的 Accessibility 方案好。代价是短期内放弃 Android 用户，换取更稳定的核心拦截体验。Android 放到 v2 以后，初期可以先做"软限制"（全屏提醒），不强依赖 Accessibility Service。
- **REST Plus+ 付费功能**（多日历、地图自动算通勤、自动更新计划、更丰富的干预自定义）：v1 先验证免费核心机制和 WTP，付费功能放到 v2。定价实验可以先用 fake door / 预订页，不需要先把功能做完。
- **被动睡眠追踪（接入穿戴设备 / actigraphy）**：报告明确 Somnia 是"改善睡眠卫生"的工具，不做睡眠分析。硬件已占约 75.7% 的市场，进入追踪赛道没有差异化。
- **硬件与环境类方案**（发光枕套、助眠耳机、智能床垫、香薰机）：报告 §3.2 用 Dreamer–Realist–Critic 评估后淘汰。原因是工程和制造复杂度高、干预力度弱，而且相关市场已经很成熟。
- **社交 / 室友互相监督**：容易演变成攀比或羞辱，与产品"不羞辱"的基调冲突。
- **LLM 生成的动态反馈文案**：三种语气用本地规则模板就能覆盖，v1 不做。
- **广告**：商业模式决定永久不做，不只是 v1。

## 10. Dependencies & Risks

**技术依赖：**
- iOS `Family Controls` / `ManagedSettings` / `DeviceActivity`，需要向 Apple 申请 Family Controls entitlement
- `EventKit` 日历只读权限（只读取事件起止时间，不读内容）
- v2 地图集成（Plus+ 自动算通勤）需要位置权限
- 后端：报告预算用 AWS Lambda 免费额度（每月 100 万次请求），按 3 万用户 × 每天 1 次请求 ≈ 每月 90 万次估算，早期运行成本为 0。[flag：v1 目前是本地优先、数据留在设备上，需要明确哪些请求真的要经过后端，以及这对隐私承诺有什么影响]

**合规依赖：**
- 新加坡 **PDPA**：日历和位置访问必须合规，报告预算 S$1,500 用于法律咨询（Zheng, 2026）
- App Store 审核：Family Controls 的用途说明必须写清楚是"自我数字健康管理"，避免被误判为监控类应用

**预算（报告 Table 3，NTUpreneur S$10,000 种子资金，按 affordable loss 原则首期只花 S$5,200）：**

| 类别 | 说明 | 费用（SGD） |
|---|---|---|
| MVP 开发 | 报告写的是 UI 用 FlutterFlow 自建，App 拦截 / 日历 / 地图集成外包 20 小时 × S$100/h。iOS 优先后改为原生 SwiftUI（仓库 `ios/` 已有实现），见 §13 | 2,000 |
| PDPA 与法律 | 日历和位置访问的合规 | 1,500 |
| Beta 测试 | 300 名测试者使用 1 个月，每人 S$5 Grab 代金券 | 1,500 |
| API 与云托管 | AWS 免费额度 | 0 |
| 商店上架 | iOS US$99/年（报告另列 Google Play US$25，iOS 优先后 v1 不需要） | 200 |
| 应急备用金 | 重建或 pivot | 4,800 |
| **合计** | | **10,000** |

**团队分工（报告 §5.3）：**
- Yiming A（CEO）：负责项目整体推进和合作拓展，招募 beta 测试者、争取机构合作。降低的风险：产品采用率低、缺乏机构支持、方向不清
- Yiming C、Jiahao（Co-Chief Engineers）：App 开发与部署，用内部工程能力降低外包成本，支持快速的 Build–Measure–Learn。降低的风险：技术和产品运营失败
- Liam（CPO）：产品功能与 UX，负责建立产品防御性。降低的风险：PMF 不足、竞品威胁
- Tristan（CFO）：盈利模式、定价和财务规划。降低的风险：现金流、免费转付费不足
- **能力缺口**：法律（以国际学生为主的团队运营公司、数据隐私、睡眠建议的责任问题），计划通过 NTUpreneur 生态内的联系人补上

**风险与缓解：**

| 风险 | 影响 | 缓解措施 |
|---|---|---|
| Act 机制（iOS Family Controls 拦截）技术上不成立 | 核心价值无法兑现 | 这是最大的技术不确定性，要先用可运行的 MVP 在真机上验证 Shield 拦截命中率和 DeviceActivity 的触发可靠性 |
| Family Controls distribution entitlement 审批慢或被拒 | TestFlight / 上架延期，beta 测试无法按时开始 | 尽早向 Apple 提交申请，把审批时间计入 beta 排期 |
| 竞品复制功能组合（不满足 3Ds） | 差异化窗口关闭 | pilot 成功后用行为数据做个性化推荐，形成数据壁垒 |
| 用户无法坚持使用 6 个月 | 留存和付费转化都不成立 | pilot 追踪长期留存 + 定性访谈用户放弃的原因 |
| 付费意愿不足 | 达不到盈亏平衡 | 用 WTP / 定价实验验证，不靠"看起来感兴趣"推断；保守情形需要扩展到 NTU 以外 |
| App Review 因 Family Controls 用途描述不清被拒 | 上线延期 | 提前准备详细的审核说明文档和 demo 视频 |
| PDPA / 睡眠建议的法律责任 | 合规风险 | 预算 S$1,500 法律咨询 + NTUpreneur 法律资源 |
| 拦截过严导致用户短期内卸载 | 核心指标失真 | Access Request 的摩擦强度和解锁时长做 A/B 验证 |
| Direct 语气文案读起来像说教 | 用户反感 | 上线前做真实用户语言测试 |
| 日历权限被拒的比例过高 | Plan tonight 只能靠 Quick Set | Quick Set 必须始终是一等入口 |

## 11. Evidence Quality & Limitations（报告 §6）

- **优势**：大量同行评审研究互相印证；NTU 一手调研证实问题在同龄人中确实存在
- **局限**：
  - 各研究对"睡眠差"和"过度使用"的定义不同，而且多数是自我报告，存在回忆偏差和社会期望偏差
  - 一手样本（n=36）来自团队最亲近的社交圈，不能代表 NTU 整体
  - 自我报告的数据无法证明"睡前用手机"**直接导致**睡眠不足
- **对结论的影响**：问题机会的证据较强，**PMF 的证据不足**。用户是否愿意持续使用 6 个月、是否愿意付费，都还是未验证的假设

## 12. Open Questions

- Access Request 的 15 秒暂停和 15 分钟解锁时长，是否要在 pilot 中做 A/B（例如 10/15/20 秒）？
- REST Mode 是到 deadline 自动开启，还是保持手动点击 Begin？自动开启能减少"忘了开"的失败，但可能让用户觉得"系统替我做了决定"。
- 三校扩展的获客路径是什么？NUS 和 SMU 没有 NTUpreneur 这样的现成渠道，需要确认可以通过哪些社团、宿舍或学生会触达学生。
- 本地优先的隐私承诺和 AWS 后端之间怎么划界？

## 13. 报告待修正问题

以下是对照报告原文发现的问题，按优先级排列，建议在报告定稿或下一版之前修改。

### A. 与"iOS 优先"决定冲突（必须改）

| # | 位置 | 问题 | 建议修改 |
|---|---|---|---|
| A1 | §7 第 1 段 | 把"跨平台 App 限制（cross-platform app restriction）"列为最大的技术不确定性 | 改为"iOS Family Controls / ManagedSettings 拦截的可靠性"，并说明 Android 放到后续阶段 |
| A2 | §5.2 Table 3「MVP Development」 | UI 用 FlutterFlow 自建。Family Controls 的拦截需要原生 App Extension（ShieldConfiguration、ShieldAction、DeviceActivityMonitor），FlutterFlow 不能直接生成 | 改为原生 SwiftUI 开发；仓库 `ios/` 里已有 RestShield / RestShieldAction / RestMonitor 三个 extension |
| A3 | §5.2 Table 3「MVP Development」 | App 拦截、日历、地图集成只预留 20 小时外包，对原生 Family Controls 开发来说明显偏少 | 重新估算工时；如果主要由团队内部完成，就说明外包只覆盖哪一部分 |
| A4 | §5.2 Table 3「App/Play Store Licensing」 | 包含 Google Play US$25 | v1 只保留 Apple Developer Program US$99/年，并注明这是每年都要付的费用 |
| A5 | §5.2 / §7 | 没有提到 Family Controls distribution entitlement 要单独向 Apple 申请审批，这会影响 TestFlight beta 的时间 | 在 next steps 里加上 entitlement 申请，并把审批时间计入 beta 排期 |
| A6 | §3.1「Act」、Table 1 | 功能叫 "Lockdown Mode"，和 iOS 系统自带的安全功能 **Lockdown Mode（锁定模式）** 同名，容易让用户误解，也可能引起 App Review 的疑问 | 统一改成产品里实际使用的名字 **REST Mode** |

### B. 内部矛盾

| # | 位置 | 问题 | 建议修改 |
|---|---|---|---|
| B1 | §5.3 vs §7 | §5.3 说两位 Co-Chief Engineers 负责内部开发，可以降低外包成本；§7 又说"团队目前缺乏独立开发目标产品的技术能力，需要招募有经验的开发者" | 统一口径，例如"UI 和大部分功能由团队完成，iOS 系统级拦截需要有经验的开发者支持" |
| B2 | §4.1 TAM/SAM vs SOM | SOM 乘了 65%（手机驱动占比），TAM 和 SAM 没有乘；但 TAM 的定义本身就是"因手机拖延"的人群 | TAM/SAM 也乘上 65%：TAM ≈ 6.0–19.2 亿人，SAM ≈ 2,800 万–8,900 万人；或者在文中说明为什么不乘 |
| B3 | §4.2 | 说 Somnia 的拦截"不需要用户额外付费"，但 Table 1 把"更丰富的干预自定义"放在付费版 | 写清楚：基础拦截免费，自定义属于 Plus+ |

### C. 数据与计算

| # | 位置 | 问题 | 建议修改 |
|---|---|---|---|
| C1 | §5.1 Table 2 | 没有扣除 App Store 分成和 GST。按 SBP 15% + GST 9% 重算，保守情形需要 314 名付费用户、**10,467 名活跃用户**（报告为 8,167），是 NTU SOM 上限（8,090）的 129%；乐观情形需要 3,760 名活跃用户（报告为 2,920）。完整重算见 §8 | 用净 ARPPU 重算，并说明必须加入 SBP |
| C2 | §4.1 / §5.1 | 保守情形只靠 NTU 无法盈亏平衡。扩展到 NTU + NUS + SMU 后，需要可触达人群上限的 49%（SOM 取下限时为 155%）；iOS 优先还会让 SOM 进一步缩小 | 在 §4.1 加入三校 SOM（6,772–21,545 人），并说明盈亏平衡依赖高拖延率取上限和约 50% 的渗透率；补上 iOS 占比 |
| C3 | §5.1 Table 2 | "Time to Break-Even"算的是达到所需活跃用户数的时间，不是累计收入覆盖 CapEx 的时间；月付用户的收入是逐月累计的；标题 "Time to Break Even to Break-Even" 也重复了 | 改名为"Time to reach break-even user base"，或者补一个现金流版本 |
| C4 | §5.1 / §5.2 | S$5,200 只包含首年的 Apple 开发者年费，第二年起的年费和其他持续成本没有计入 | 补上年度运营成本 |
| C4b | §5.1 Table 2 | 套餐分布和转化率捆绑在同一个情形里，无法看出单个变量的影响 | 拆开做敏感性分析（交叉组合约需 6,300 名活跃用户） |
| C5 | §4.1 SOM | NTU 本科人数没有注明出处；2,600–8,300 反推下来约为 25,010 人，是含非全日制的合计数，与引用的"全日制"口径不一致 | 引用 NTU Office of Data and Analytics 的 AY2025-26 数据，统一用全日制 24,452 人，SOM 为 2,543–8,090 人 |
| C6 | §4.1 TAM | "58 亿独立移动用户"不等于智能手机用户 | 改用智能手机用户数，或者说明这是上限估计 |
| C7 | §1.3 | 第 2 轮问卷（46.7%）没有写样本量和调查方式 | 补上 n 和调查时间 |
| C8 | §4.1 | 16%–50.9% 来自 Puzzolante et al. (2025)，这是会议增刊摘要（EJPH Supplement），证据强度低于正式发表的论文 | 注明来源性质，或者补一篇正式发表的综述 |

### D. 引用与格式

| # | 位置 | 问题 | 建议修改 |
|---|---|---|---|
| D1 | §1.2 | 正文引用了 Exelmans et al. (2016)，**参考文献列表里没有** | 补上文献条目 |
| D2 | §3.2 | 正文写的是 "(Smart Mattress Market, 2024) & (Sleep Headphones Market) & ,"，和参考文献里的 Grand View Research 对不上，还多了一个 "& ," | 改为 (Grand View Research, 2024, 2026) |
| D3 | 参考文献 | Shopify (2025) 和 Duolingo 10-K (2025) 列在参考文献里，但正文没有引用；正文里 Duolingo 的数据引用的是 Warren (2025) | 删掉这两条，或者在正文里引用 |
| D4 | §5.2 | 同一来源一处写 (Wiz, 2025)、一处写 (Wiz.io, 2025)；AWS Lambda pricing 列在参考文献里但正文没有引用 | 统一引用名，并在正文里引用 AWS |
| D5 | §2.2 / §2.3 | 缩写 PABP 从来没有定义过 | 第一次出现时写全称 "phone-associated bedtime procrastination (PABP)" |
| D6 | §4.1 | 正文把 "Somnia Rest" 和 "Somnia REST" 混用 | 统一为 Somnia REST |
| D7 | §4.1 / §4.2 | 有排版和拼写错误："Singapore' s"、"focussed"、"(Massar&Chee,2021)" 缺空格 | 改为 Singapore's、focused、(Massar & Chee, 2021) |
| D8 | §6.1 | 说所用文献"recent"，但也引用了 Kelly (2001) 和 Regestein (2010) | 改成"多数为近年研究" |

---

## Decisions made
- 问题收窄为**手机导致的睡前拖延（PABP）**，明确排除睡眠质量追踪、宿舍环境改造和硬件方案
- 解决方案是单一用途 App，机制为 **Connect–Adapt–Act**
- Access Request 使用 **15 秒 mindfulness 暂停 + 单个 App 15 分钟解锁**（与现有 iOS 代码和原型一致）
- 商业模式为**无广告 freemium**；免费版保留完整核心机制，REST Plus+ 定价 S$3.99/月、S$29.99/年、S$14.99/年（学生）
- 首期支出上限 S$5,200（affordable loss），其余 S$4,800 作为应急金
- 四个主题、对应的 App 图标和小组件**全部免费**，不作为 REST Plus+ 的付费项（它们不增加便利或自动化，只是外观选择）
- 免费版只从用户选定的 **1 个日历**读取（v1 已实现日历选择器），多日历同步留给 REST Plus+
- **v1 平台为 iOS 优先**（原生 SwiftUI + Family Controls），Android 放到 v2 以后；报告需要同步修改（见 §13）

## Assumptions to validate
- [assumption] 3%–5% 的免费转付费率适用于新加坡大学生群体
- [assumption] 用户愿意持续使用 6 个月以上
- [assumption] 每月 1,000 名新用户的获客速度可以实现
- [assumption] 第 2 轮问卷的 46.7% 可以代表 NTU 整体（样本量未注明，来自近距离社交圈）
- [assumption] 14 天卸载率基线（约 25%）为占位数字
- [assumption] Access Request 次数与卸载率之间的关系需要真实数据验证

## Recommended next step
按报告 §7 的计划：先做一个**可运行的 App 版 MVP**，优先在真机上验证 Act 机制（App 拦截）能否成立。然后用 beta 预算（300 人 × 1 个月）跑一个**有对照组的小规模 pilot**：一组用 Somnia，一组不用，同时收集行为数据（遵守 / override / 放弃）和定性访谈，并在 pilot 中嵌入 WTP / 定价实验。结果决定是否继续推进，下一阶段的低成本资源来自 NTUpreneur 生态和机构支持。

STATUS: DONE_WITH_CONCERNS。问题机会的证据较充分（多轮一手问卷 + 同行评审研究），但 PMF、付费意愿和长期留存都还没有验证。平台已定为 iOS 优先；报告里有与之冲突的表述和若干数据、引用问题，清单见 §13。
