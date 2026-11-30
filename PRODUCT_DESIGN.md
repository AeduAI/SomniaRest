# Somnia REST — App 版产品设计

> 基于现有 Demo（https://somniarest.netlify.app/）梳理核心机制，设计原生 App 版本的完整产品方案。
> 市场、用户、定价等事实依据以团队报告《Somnia REST: An Executive Summary》（ET5001，NTU，2026 年 9 月）为准，详见 [PRD.md](PRD.md)。

---

## 0. 一句话说明

Somnia REST 不是一个"睡眠追踪 App"，而是一个**反向计算晚安时间 + 到点后自我限制娱乐 App 的睡前守护工具**：根据"明天第一件事几点开始"倒推出今晚该几点开始放下手机、几点该睡，并在这段"REST 时段"里限制你自己选定的几个易上瘾 App。

产品只解决一个问题：**手机导致的睡前拖延**（phone-associated bedtime procrastination），机制是 **Connect–Adapt–Act**：
- **Connect**：从日历读取次日安排
- **Adapt**：从最早的安排反推，生成个性化睡眠计划
- **Act**：到就寝时间时提醒并启用 Lockdown Mode（REST Mode），限制非必要 App

---

## 1. 问题定义

- 大部分睡眠类 App 解决的是"睡着之后"的问题（追踪睡眠质量），但真正让人睡不着/睡得晚的是**睡着之前**的行为——刷手机刷到很晚、没有明确的"该睡了"信号。
- "几点睡"这个决定本身就是一种决策疲劳：每天要重新盘算"我明天几点起、几点出门、所以我几点该睡"。
- 单纯的"少刷手机"意愿很难对抗睡前的 TikTok/Instagram/YouTube 等 App 的即时反馈机制，需要一个**外部结构**（deadline + 限制），而不是靠自控力。

报告中的证据（详见 PRD §2）：
- NTU 一手问卷（n=36）中所有人都有睡眠问题，61.1% 选择"睡前用手机"，是最常被选的可干预因素
- 第 2 轮问卷中 46.7% 有睡前拖延
- NTU 2018 年调查显示 80% 的本科生睡不够 7–9 小时
- 新加坡的睡前拖延中，65% 由手机驱动（Massar & Chee, 2021）

Demo 中的三句话精准概括了产品主张：
- A deadline based on tomorrow（一个基于明天的截止时间）
- A pause before you keep scrolling（刷手机前的一次暂停）
- Progress you can look back on（可回顾的进度）

## 2. 目标用户

主用户画像：**日程多变的大学生**，v1 种子市场是 **NTU（新加坡南洋理工大学）本科生**。报告里的 persona 是 **Mabel**：大二学生，有的天 8am 开始，有的天到凌晨 2 点才结束，没有固定就寝时间，睡前放松刷手机经常远远超出原本的打算。

- 作息不规律，常见"报复性熬夜刷手机"
- 每天第一件事的时间会变（早八课 / 无课 / 兼职 / 健身房），不是固定闹钟能覆盖的
- 对"说教式"睡眠 App 有反感，需要语气上可选、不带 guilt 的反馈（Demo 的 Supportive / Direct / Analytical 三种语气正是为此设计）
- 手机是主要娱乐兼社交工具，无法"全面断网"，只能限制部分 App

次要人群：远程办公者、倒班人群、任何"隔天有固定第一事项"的用户，可作为 V2 扩展方向，但 MVP 聚焦大学生场景（校历/课表接入更容易讲清楚定位）。报告的 SAM 也以高校学生为主（全球 4,300 万–1.37 亿人），NTU 可触达的 SOM 约 2,540–8,090 人，扩展到 NTU + NUS + SMU 后约 6,770–21,550 人。

## 3. 核心价值主张

1. **倒推式计划**：不问"你想几点睡"，而是问"明天第一件事几点开始"，App 自动倒推出 wind-down 开始时间、入睡时间、起床时间。
2. **只限制你自己选的 App**，其余（电话、闹钟、消息、地图、交通、校园认证类 App）永远不受限——降低"被 App 控制"的抵触感，用户始终有掌控权。
3. **零羞耻的反馈**：三种语气可选，周期性回顾而非每日审判；"一晚没做到不会抹杀过去的进步"。
4. **本地优先、可解释**：Demo 里专门有"How was this calculated"和数据说明页，强调数据留在设备本地、计算逻辑透明——这是建立信任的关键，尤其涉及"限制自己用手机"这种敏感权限。

## 4. 现有 Demo 机制拆解（已验证的交互）

通过实际操作 Demo，还原出以下完整流程：

### 4.1 首次引导（3 步 Routine 设置）
1. **Your Routine**：Sleep time（4–12h，默认 7h30m）、Wind-down time（0–2h）、Getting ready（0–3h）、Travel time（0–3h）— 均为滑块，一次设置、随时可调。
2. **Your Apps**：勾选要在 REST Mode 中限制的 App（Instagram / TikTok / YouTube / Reddit / Games / Shopping），并明确告知"Essentials"（电话、闹钟、消息、地图、交通、校园认证）永远不在限制范围。
3. **Your Feedback**：选择反馈语气（Supportive / Direct / Analytical）。

### 4.2 每日计划（Plan tonight）
- 输入"明天第一件事几点开始"：支持 Quick Set（手动输入时间）或 Calendar（从日历读取明天的事件）。
- 自动生成 **Suggested REST deadline**（例如 11:50pm）。
- **Review my plan**：以时间线形式展示完整倒推链条——
  REST deadline → wind-down → intended bedtime → wake up → getting ready → leave → first commitment，每一步都标注用了哪个参数。
- Confirm 后进入"Tonight, planned"状态页，可以随时"Adjust"或直接"Begin REST Mode now"。

### 4.3 REST Mode（进行中）
- 展示 deadline、起床时间、被限制的 App 列表。
- 强调 Essentials 永远可用、"never require a countdown"。
- 提供 End session / View progress 入口。

### 4.4 Progress（进度回顾）
- This week / Last 4 weeks 切换。
- 核心指标：Reached morning（是否撑到早上）、No-override finish rate（未申请临时解锁而完成的比例）、Access minutes / Temporary-access minutes。
- 按天的柱状/点状图表（周视图）。
- 语气化的文字反馈段落。
- Session history 列表（含 access request 次数）。
- 明确免责声明："这些数字不衡量睡眠时长或质量"。

### 4.5 隐私/透明页（Essential access 入口）
- 分点说明：Essentials 范围、数据本地存储、日历仅用于计算、限制范围仅限用户选择的 App、语气仅影响文案。

**关键发现**：Demo 里已经埋了"access request""override""temporary-access minutes"等字段，说明产品设计者已经预设了「用户在 REST Mode 中申请临时解锁受限 App」这个核心冲突点——但这个交互流程在当前 Demo 中还没有被实现出来。这是 App 版必须补全的**全产品最关键的一个屏**（下面第 6.3 节详细设计）。

## 5. App 版信息架构

```
├─ Onboarding（首次使用，对应 Demo 3 步 + 权限申请）
│   ├─ Routine 设置
│   ├─ App 选择（含系统级授权，见第7节）
│   ├─ 反馈语气选择
│   └─ 通知权限 + 屏幕使用时间权限申请
│
├─ Home / Today（合并 Demo 的 Plan → Review → Confirmed 三个状态）
│   ├─ 未规划：CTA「Plan tonight」
│   ├─ 已规划未开始：倒推时间线 + Adjust / Begin REST Mode
│   └─ REST Mode 进行中：deadline 倒计时、受限 App 列表、Access request 入口
│
├─ Access Request（新增，REST Mode 中触发）
│
├─ Progress
│   ├─ Week / 4-Week 切换
│   ├─ 指标卡：Reached morning / No-override rate / Access minutes
│   ├─ 柱状趋势图
│   ├─ 语气化反馈文案
│   └─ Session 历史列表（可展开单次详情）
│
├─ Calendar 集成设置
│
└─ Settings
    ├─ Routine 参数调整
    ├─ App 限制列表管理
    ├─ 反馈语气切换
    ├─ 通知设置（wind-down 提醒、deadline 前提醒）
    ├─ 隐私说明页（沿用 Demo 的 Essential access 页文案）
    └─ 数据管理（导出 / 清除本地数据）
```

## 6. 关键流程详细设计（在 Demo 基础上补全）

### 6.1 Onboarding 中的系统授权（Demo 未体现，App 必须有）
Demo 是网页原型，"限制 App"只是数据记录，不是真实拦截。原生 App 要做到真实限制，第一次进入"Your Apps"步骤时必须插入一屏**系统授权说明**：
- iOS：引导用户开启 **Screen Time / Family Controls** 授权（`FamilyControls` framework 的 `AuthorizationCenter`），并用 `FamilyActivityPicker` 替代 Demo 里的静态复选框列表——iOS 出于隐私限制，App 不能自己枚举"用户装了哪些 App"，必须用系统选择器，且 App 拿不到具体选了哪些 App 的明文（只拿到 opaque token）。
- Android：引导开启 **Usage Access** 权限 + 前台常驻的 Accessibility Service 或 `DeviceAdmin`，用于识别前台 App 并弹出拦截页。
- 文案基调延续 Demo 隐私页的坦诚风格：明确告知"我们看不到你的浏览内容，只用来判断是否该显示拦截页"。

### 6.2 REST Mode 拦截交互（App 特有，网页版做不到）
用户在 REST Mode 期间打开一个受限 App 时：
1. 系统层拦截，跳转到 Somnia 的**拦截屏**（Shield UI，iOS 用 `ManagedSettings` 的 Shield Configuration 自定义）。
2. 拦截屏文案沿用反馈语气设置（如 Supportive 语气："这个可以等到早上。你今晚的目标是 11:50 睡下。"）。
3. 两个出口：
   - 「Close app」— 直接关闭，不计入 access minutes。
   - 「I need this right now」— 进入 6.3 的 Access Request 流程。

### 6.3 Access Request（临时解锁）流程 —— 全新设计，呼应 Demo 已埋的字段
这是产品"防自欺"设计的核心，参考同类产品（Opal、One Sec）的摩擦设计，但要契合 Somnia 的"不羞辱"基调：

1. **说明理由**（可选但鼓励填写）：预设几个原因 tag（"等一个重要消息" / "临时任务" / "只是想刷" / 自定义），选"只是想刷"这种诚实选项时不惩罚，只是纯记录。
2. **摩擦缓冲**：一段 **15 秒** mindfulness 暂停（而不是直接放行），文案例如"Take a small pause."。参考 One Sec 的暂停机制：类似功能让 57% 的用户减少了打开 App 的次数（Grüning et al., 2023）。目的是打断无意识的肌肉记忆式点击。
3. **限时解锁**：只解锁**一个 App**，持续 **15 分钟**，其他受限 App 继续拦截。到时自动重新拦截，且**不会无限连续申请**：同一晚第 3 次起会显示一句轻提醒；连续 3 晚都申请过时，按用户选择的反馈语气显示跨夜提醒（不说教）。更细的干预自定义（时长、暂停长度等）属于 REST Plus+ 的能力。
4. 这次 access 会计入 Progress 页的 `Access minutes` 与 `Temporary-access minutes`，影响 `No-override finish rate`。

### 6.4 Progress 页的指标解释与再设计
延续 Demo 三个核心指标，App 版增加：
- **趋势对比**（本周 vs 上周），帮助用户看到"变好/变差"而不只是单周快照。
- 语气化反馈段落由本地规则引擎生成（不需要接大模型，用条件模板即可，保证离线可用、成本为零）：
  - Supportive：强调坚持和自我关怀。
  - Direct：给出具体数字和一句行动建议。
  - Analytical：展示模式（如"周三、周四最容易申请临时解锁，是否这两天有固定的晚间安排？"）。

### 6.5 日历集成
- Demo 已有 "Calendar" tab 与 Quick Set 并列。App 版对接系统日历（iOS `EventKit` / Android `CalendarContract`），免费版由用户**选定 1 个日历**（多日历属于 REST Plus+），只读取其中**明天第一个事件的开始时间**，不读取事件详情内容，符合 Demo 隐私页"仅用事件时间计算"的承诺。
- 支持"记住这个时间"（Demo 里"Remember this time for Thursdays"）→ 按星期几缓存常用首事项时间，减少每天手动输入。

## 7. 技术可行性与平台差异（App 版必须面对的现实约束）

| 能力 | iOS | Android |
|---|---|---|
| 真实限制/拦截指定 App | `Family Controls` + `ManagedSettings` + `DeviceActivity`（需 App 走 Family Controls 授权，青少年模式外的普通账号也可自我授权） | `UsageStatsManager` 判断前台 App + Accessibility Service 弹出遮罩，或引导用户用系统自带 Digital Wellbeing/Focus Mode 联动 |
| 是否能拿到 App 明确身份 | 不能（`FamilyActivityPicker` 返回 opaque selection，App 侧看不到具体 App 名） | 可以（包名可读） |
| 后台可靠性 | Extension 常驻，苹果官方支持，稳定性较好 | 受各厂商电池优化策略影响大，需要额外的"电池优化白名单"引导页 |
| 上架审核风险 | Family Controls 用途需在审核描述中讲清（非儿童监管，是自我管理），有过因用途说明不清被拒的先例 | 无障碍服务类权限审核趋严，需要清晰的用途声明 + 隐私政策 |

**结论**：MVP 建议先做 **iOS 优先**（Family Controls 是官方支持的自我数字健康 API，比 Android 的 Accessibility 方案更稳定、更不容易被系统杀掉，用户信任成本也更低），Android 作为 V2，且 Android 版初期可以先做"软限制"（到点后只做全屏提醒/遮罩式引导，不强依赖 Accessibility Service），再逐步升级。

## 8. 与 Web Demo 的关键差异总结

| 维度 | Web Demo | App 版 |
|---|---|---|
| App 限制 | 仅 UI 记录，不真实拦截 | 系统级真实拦截（Screen Time / Accessibility） |
| 数据存储 | 浏览器 localStorage，换设备/清缓存即丢失 | 本地数据库（SQLite/CoreData）+ 可选 iCloud/账号备份 |
| 通知 | 无 | wind-down 前提醒、deadline 前提醒、REST Mode 结束提醒 |
| 后台运行 | 不适用 | 需要常驻监测前台 App、需要处理系统杀后台 |
| 日历 | 静态展示 | 真实系统日历读取 |
| Access Request | 未实现（仅指标埋点） | 完整摩擦解锁流程（第 6.3 节） |

## 9. 数据模型（核心实体，简化版）

- `RoutinePreference`：sleepDuration, windDownMinutes, prepMinutes, travelMinutes
- `RestrictedAppSelection`：平台 token / 包名列表
- `FeedbackTone`：enum(supportive/direct/analytical)
- `NightlyPlan`：date, firstCommitmentTime, source(quickSet/calendar), computedTimeline{deadline, bedtime, wakeUp, leaveTime}
- `RestSession`：planId, startedAt, endedAt, reachedMorning(bool), accessRequests[]
- `AccessRequest`：sessionId, requestedApp, reason, grantedDurationMinutes, timestamp

全部默认本地存储，账号体系为可选项（用于跨设备同步），不作为 MVP 强需求——延续 Demo "Saved on this device"的隐私承诺。

## 10. 通知设计（App 新增能力）

- **Wind-down 提醒**（到 wind-down 开始时间推送）："还有 20 分钟，可以开始收尾了。"
- **Deadline 前 5 分钟提醒**。
- **REST Mode 自动开始**（可选设置：deadline 到点自动进入 REST Mode，而不需要用户手动点"Begin"）——这是相对 Demo 手动触发的一个重要增强，减少"我忘了开启"的失败模式。
- **次日 Progress 推送**（早上起床后，一句语气化总结，鼓励回访 App 形成习惯闭环）。

## 11. 商业化（依据报告 §5.1）

**无广告 freemium**。健康类 App 靠"结果"（睡得更好）转化付费，不靠拉长屏幕使用时间来赚广告费，所以 Somnia 永久不放广告，收入全部来自订阅。

| 能力 | Somnia REST（免费） | REST Plus+（付费） |
|---|---|---|
| 日历同步 | 1 个日历 | 多个日历 |
| 通勤时间 | 手动输入 | 地图集成自动计算 |
| 睡眠计划 | 核心个性化计划生成 | 安排变化时自动更新 |
| 行为干预 | 基础提醒 + Lockdown Mode | 更丰富的干预自定义 |

- 定价：S$3.99/月、S$29.99/年、S$14.99/年（学生价）
- 免费版保留完整的 Connect–Adapt–Act，不因为商业化削弱核心价值主张
- 盈亏平衡：CapEx S$5,200，转化率 3%–5%。扣除 App Store 分成（SBP 15%）和 GST 后，需要 3,760–10,467 名活跃用户（报告未扣除时为 2,920–8,167，详见 PRD §8）
- 候选附加项（报告未列出，待验证）：多设备同步、更细的 Analytical 报告、自定义拦截屏文案

## 12. 成功指标

- **North Star**：连续 7 天内 "Reached morning"（未 override 完成）比例。
- 关键辅助指标：
  - D1/D7/D30 留存
  - 平均 Access Request 次数/周（越低越好，但要警惕"因为太严格而卸载"的反面失败模式，需配合卸载前调研）
  - Plan tonight 的完成率（打开 App 但没走完计划流程的流失点）
  - 通知点击率（wind-down / deadline 提醒是否被当噪音关掉）
  - 免费 → REST Plus+ 转化率（对照 3%–5% 基准）
  - M6 留存（报告把"能否坚持使用 6 个月"列为关键假设）
- 验证方式：有对照组的 pilot（使用 / 不使用 Somnia），加上定性访谈，了解用户为什么遵守、override 或放弃

## 13. MVP 范围建议

**V1（MVP，iOS 优先）**
- Onboarding 三步 + Family Controls 授权
- 每日 Plan（Quick Set + 日历读取）
- REST Mode 真实拦截 + Access Request 摩擦解锁
- Progress（本周 / 近4周，三个核心指标 + 语气化文案）
- 基础通知（wind-down / deadline 提醒）
- 隐私说明页

**V2**
- Android 版
- 自动开始 REST Mode
- 趋势对比、更细的 Analytical 报告
- 跨设备同步（账号体系）
- REST Plus+ 付费层：多日历、地图自动算通勤（需要位置权限 + PDPA 合规）、计划自动更新、干预自定义

**V3+（探索方向）**
- 与课程表 App/学校系统深度集成（自动识别"明天第一节课"）
- 社交/宿舍层面的"共同 REST 时段"（同伴监督，谨慎设计避免变成攀比或羞辱）

## 14. 风险与开放问题

- **Act 机制的技术不确定性**：iOS Family Controls 拦截的可靠性是最大的技术风险，需要用可运行的 MVP 在真机上验证。
- **平台已定为 iOS 优先**：报告里的 FlutterFlow、Google Play 和"跨平台 App 限制"等表述需要按这个决定修改（清单见 PRD §13）。另外，要尽早向 Apple 申请 Family Controls distribution entitlement。
- **可防御性**：功能组合不满足 3Ds，竞品可以复制。长期壁垒要靠 pilot 后积累的行为数据来做个性化推荐。
- **PDPA 合规**：日历和位置访问必须符合新加坡 PDPA，报告预算 S$1,500 用于法律咨询。

- **Family Controls 审核风险**：需要在 App Store 描述与隐私政策中清晰说明"自我管理用途"，避免被误判为监控类应用。
- **Android 拦截可靠性**：不同厂商省电策略可能导致拦截失效，需要设置引导页 + 失败兜底（如果检测到服务被杀，进度页要如实告知而不是假装数据完整）。
- **"太严格导致卸载" vs "太松导致无效"的平衡**：Access Request 的默认摩擦强度、默认解锁时长需要 A/B 验证，不能拍脑袋定死。
- **日历隐私顾虑**：即使只读时间不读内容，仍需在权限申请文案里讲清楚，降低用户拒绝授权的比例。
- **反馈语气的模板质量**：三种语气如果写得不够克制，容易显得"AI 味"或说教，需要真实用户语言测试（尤其 Direct 语气容易被读成说教）。
