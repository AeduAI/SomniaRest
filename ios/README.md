# Somnia REST · iPhone 应用

> 更新：2026-09-29（按报告修订后的 PRD 对齐）。当前阶段：**模拟器可覆盖的路径已全量验收并修复，真机验收仍未开始，未达到上架状态。**
>
> **下一步先做：配置开发者签名，在真实 iPhone 上跑通「授权 → 选择 App → 拦截 → 临时解锁 → 自动恢复拦截 → 次日结束」的完整流程。** 页面骨架和主要交互已经建立，当前最重要的是验证系统保护是否可靠。

产品依据：[PRD](../PRD.md)、[产品设计](../PRODUCT_DESIGN.md)、[视觉规范](../design/DESIGN.md)、[交互原型](../prototype/index.html)。

SwiftUI 原生实现，无第三方依赖；最低部署版本 iOS 17。目前使用 Xcode 26.6 / iOS 26.5 SDK 开发。

## 1. 什么已经完成

“已实现”表示已有代码；“已验证”仅指下表列出的检查，不代表已经通过真机或上线验收。

| 模块 | 已实现内容 | 验证情况 |
| --- | --- | --- |
| 原生工程 | 主应用及三个 Screen Time 扩展、共享 scheme、工程生成脚本 | 模拟器编译通过；授权跳转版本曾通过未签名真机 SDK 编译；最近设置改版通过模拟器编译 |
| 首次引导 | 欢迎页、睡眠／收尾／准备／通勤四项参数、授权说明、反馈语气 | 模拟器走通引导及跳过授权后的规划流程 |
| 每晚计划 | Quick Set、倒推完整时间线、调整参数、确认计划、按星期记忆时间；凌晨 5 点前规划当天早上，计划只能覆盖一晚 | 模拟器确认流程及重启保留计划已验证；时间逻辑测试通过 |
| REST 页面 | 未规划、已规划、进行中三态；手动开始和提前结束入口 | 规划页面已检查；真实保护中的完整流程待真机验收 |
| 授权跳转 | 共用 Screen Time 请求、请求期间防重复点击、成功后 App 选择器、失败后重试／设置入口；返回时检查权限 | 模拟器提示、取消返回、打开系统设置及返回已验证；真实授权成功／拒绝／撤销待验收 |
| 系统拦截 | Family Controls、ManagedSettings、夜间 DeviceActivity 调度、深色 Shield、Shield 按钮处理 | 代码及扩展编译通过，实际拦截未验收 |
| 临时解锁 | 选择一个 App、说明原因、15 秒等待、15 分钟访问、后台重新拦截调度；先注册恢复任务再放行；同一晚第 3 次起的轻提醒、连续 3 晚的语气化跨夜提醒 | 代码已实现；锁屏及主应用退出后是否可靠恢复待真机验收 |
| 日历 | 用户选定 1 个规划日历（免费版口径，PRD §8），只读取其中首个非全天事件开始时间；首次使用时弹出选择，计划页和设置页可更换；拒绝后设置入口；返回授权成功后继续读取；Quick Set 保持可用 | 代码已实现，权限与真实事件端到端流程未验收 |
| 提醒 | 截止前五分钟与 wind-down 通知、通知设置入口及授权恢复 | 代码已实现，实际送达及拒绝后恢复未完整验收 |
| 进度 | 本周／近四个日历周、三个指标、真实记录图表、本地语气模板、会话详情 | 模拟器空状态已检查；真实多晚记录及扩展完成标记待验收 |
| 设置改版 | 简洁分类列表、图标／摘要／箭头、每类独立详情页、自动保存、已保存星期时间编辑 | 首页、作息详情、反馈详情及返回导航已检查；所有详情的修改与持久化尚未逐项验收 |
| 本地数据 | JSON 原子保存、App Group 共享私有 token、JSON 导出、清除本地数据 | 模型序列化测试与计划重启恢复通过；导出／清除完整 UI 流程待验收 |
| 主题 | 四个主题（Warm Dusk / Moonlit Ink / Lavender Hush / Paper Moon），各有日间 / 夜间两套配色；引导第 4 步和设置 › Theme 可选；标题字体随主题（Lavender 无衬线） | 模拟器已逐一切换检查浅色 / 深色；对比度由 ModelTests 逐项断言 |
| App 图标 | 每个主题一套图标（`scripts/render_icons.swift` 从 `ThemeIconArt` 渲染），主题确定后调用 `setAlternateIconName` | 模拟器已验证：引导结束、离开 Theme 页时切换，系统弹出确认，主屏幕图标随之改变 |
| 小组件 | `RestWidget`：主屏幕小 / 中，锁屏矩形 / 单行；显示未规划、已规划、收尾、REST Mode 四种状态，按主题配色，深色和 REST Mode 用夜间一组；点按打开计划页或 Tonight | 模拟器已验证小尺寸：添加、跟随主题、跟随深色、确认计划后自动更新、点按打开计划页。中尺寸和锁屏样式只确认编译通过 |
| 视觉 | 主题化配色、REST 强制深色（使用所选主题的夜间色）、SF Symbols、动态字号基础支持 | 常规字号的主要规划页面已检查；全量深色、大字号及 VoiceOver 待验收 |

### 设置页现在的结构

首页只显示分类与当前摘要，点击进入独立设置页：

- Sleep & morning routine：四个作息参数。
- Distracting apps：授权状态、选择受限 App、临时访问说明。
- Feedback style：Supportive / Direct / Analytical 及文案预览。
- Evening reminders：提醒开关和通知设置。
- System permissions：Screen Time、日历、通知相关入口。
- Privacy & data：本地存储说明、导出、清除数据。
- Saved weekday schedules：已有记录时进入星期时间编辑，没有记录时显示 Quick Set 引导。

参考图里的 Full App Preview 和 Free & REST+ **尚未实现**（主题不属于付费功能，四个都免费）；当前列表使用实际已有功能，没有虚构全功能预览、订阅或购买入口。

## 2. 什么还没完成

### 必须优先完成：核心保护与权限验收

- [ ] 确认 Apple 开发者账号、开发团队、四个 target 的 Bundle ID、Family Controls 能力和 App Group 配置，完成真机签名安装。
- [ ] 真机验证 Screen Time 首次授权、认证取消、拒绝后重试、设置中撤销及返回、成功后选择 App。
- [ ] 真机验证选中 App 确实被拦截，未选中 App 保持可用。
- [ ] 真机验证 15 分钟临时访问到期后自动恢复拦截，包括锁屏、切换应用和退出主应用。
- [ ] 真机验证次日自动结束、提前结束以及相应进度记录。
- [ ] 检查冷启动、重启、时区变化和延迟回调下的状态恢复，修复发现的问题（冷启动误判撤销与早晨完成标记已修，待真机复验）。

**上述两处代码风险已在 2026-09-09 修复，但修复本身仍待真机验收：**

- `AppStore.refresh()` 原先同步读取 `AuthorizationCenter.shared.authorizationStatus`，而该状态在冷启动后有一段时间返回 `.notDetermined`，会把正在进行的会话误判为授权撤销并直接结束。现在未授权读数需经过 3 秒后的复检才会被采纳；复检期间若恢复为 `.approved` 则继续保护。同时该结束路径补上了 `data.plan = nil` 和取消待发通知，与其他两条结束路径一致。
- `RestMonitor.intervalDidEnd` 原先要求扩展内授权状态为 `.approved` 才写入 `completedSession`；扩展进程存活时间很短，该状态通常尚未加载，会导致每天早晨都丢失完成标记、`reachedMorning` 永远为 false。现在改为依据 `Protection.wake` 仍然存在且已到达——所有提前结束路径都会调用 `Protection.stop()` 清除 `wake`，因此该条件本身即是"保护持续到早晨"的证据。

**仍需真机确认：** 3 秒复检窗口对真实撤销场景是否足够；真实撤销在 iOS 上表现为 `.notDetermined` 还是 `.denied`；夜间回调延迟时完成标记是否仍然写入。编译通过不能排除这些状态问题。

### 2026-10-02 简体中文

- **范围：** App、小组件、拦截屏（Shield）、通知、权限说明（日历权限弹窗）全部支持简体中文，共 311 条文案 + 1 条 Info.plist 文案。翻译在 `Shared/Localizable.xcstrings`（App、小组件、拦截屏共用）和 `SomniaREST/InfoPlist.xcstrings`。
- **代码改动：** 共享组件（`Heading`、`PageTitle`、`NoteCard`、`SettingsLink` 等）的文字参数改为 `LocalizedStringResource`，由模型拼出的文案（语气、主题名、错误提示、通知）改用 `String(localized:)`；单复数改为成对的英文 key（中文共用同一句）。
- **保存的数据不随语言变化：** 语气、记录来源（Quick Set / Calendar）、临时解锁原因仍按英文原始值保存，显示时再翻译；用户自己写的备注原样显示。切换语言后，以前的记录会用新语言显示。
- **英文回退：** 所有 Info.plist 写明开发语言为英文，三个包都同时带 `en.lproj` 和 `zh-Hans.lproj`，避免英文或其他语言的设备上小组件、拦截屏误用中文。
- **排版：** 中文不套用英文的大写 + 宽字距标题样式（原来会把"你的 App"变成"你的 APP"、字间距过宽）。
- **验证：** 模拟器（中文系统）逐页检查：引导 5 页、Tonight 三种状态、计划页、Progress（含图表和展开的历史记录）、设置首页与已保存时间、REST Mode、临时解锁原因页与等待页（这两页用临时构建模拟已授权，检查后源码已还原）、主屏幕小组件；并用 `-AppleLanguages (en)` 确认英文界面不受影响。拦截屏只能真机查看。
- **以后加新文案：** 在 Xcode 里构建后，新字符串会自动出现在 String Catalog 里，标记为未翻译，补上中文即可。注意：三元表达式写在可选参数位置时（例如 `subtitle: a ? "x" : "y"`），编译器只提取了第一个分支，这类写法请改成单独的非可选属性（见 `AccessView.subtitle`）。
- **待人工审阅：** 中文文案由我先写了一版，三种语气（尤其"直接"）和整体用词建议请中文母语的组员再读一遍。

### 2026-09-29 全部页面图标对齐设计稿

App 原来用 SF Symbols，和设计稿的线性图标（原型 `prototype/index.html` 里的 36 个 `i-*` symbol，24 单位网格、1.5 圆头描边）风格不一致：SF 的 `calendar` 顶部实心、`bubble` 形状不同、`bed` 的枕头实心、`sunrise` 带箭头、`arrow.right` 表示离开、选中标记是空心圆里一个勾，设置页 `slider.horizontal.3`、`gearshape` 等也都不是设计稿的样子。

| 改动 | 说明 |
| --- | --- |
| `Shared/IconData.swift` | 36 个设计稿图标的 SVG 源码**原样复制**，另加设置页需要、原型没有的 `sliders`、`palette`（同样的网格和线宽）。内置一个小型 SVG 解析器（M L H V C S Q T A Z、相对坐标、紧凑数字和弧线标志），设计稿改了图标可以直接粘贴替换 |
| `SomniaREST/Icons.swift` | `Icon`（按设计稿的圆头描边绘制，随动态字号缩放，与文字首行居中对齐）、`SelectionTick`（原型 `.tick`：空心圆 → 强调色实心圆 + 勾；"Something else" 用笔）、`IconBox`（原型 `.ic-box`）、`NoteCard`（原型 `card quiet row` 的说明卡）、`ContinueLabel`（"Continue ›"）、细线 chevron 的展开样式；Tab 栏图标渲染成模板图，由系统着色 |
| 引导 | 返回箭头、每步主按钮带 ›；第 1 步加入原型的 ⓘ 说明卡（用当前作息算出 8:30 对应的截止时间）；第 2 步 shield 图标块 + 必要 App 卡片（锁 + 电话 / 闹钟 / 信息 / 地图 / 交通 / 校园认证 6 个图标）；第 3 步改成原型的选项样式（前置勾、Default 标签、选中为 raised 底 + 1pt 强调色描边）+ ⓘ 说明卡 |
| Tonight | 卡片里的锁、时钟、ⓘ；计划页"使用日历"加日历图标 |
| 时间线 | 月亮、床（原型 `i-bed`）、日出（无箭头）、离开（原型 `i-leave`，替换箭头）、旗 |
| 临时访问 | 原因选项改为原型第 10 屏样式；诚实选项"Just want to scroll"选中时显示"Fair enough…"；计时说明卡；等待页的说明卡；跨夜提醒按语气排版（Supportive 居中）；备注输入框改用主题颜色 |
| Progress | 反馈文字移入原型的 ✦ 反馈卡（写明当前语气）；历史每行加原型的状态图块：勾 = 撑到早上且未临时访问，计时器 = 用过临时访问，月亮 = 提前结束（中性，不用"失败"符号）；展开箭头换成细线 chevron |
| 设置 | 7 个分类图标、行尾 chevron、说明卡、Screen Time / 日历 / 通知卡片图标、日历列表的选中标记（后置，原型第 13 屏）、反馈语气页复用引导的选项样式 |
| 主题选择 | 选中标记改为同样的勾，选中卡片用 raised 底 |
| 月亮插图 | 三个场景的月牙改为直接使用原型的 SVG path 数据，和图标共用同一个解析器 |

模型测试新增：38 个图标全部解析成功且不超出 24 单位边框；路径语法（相对命令、紧凑数字、紧凑弧线标志、M 之后的隐式 lineto、S 的控制点镜像、弧线方向）；原型欢迎页月牙闭合；说明卡文字在 quiet 底上、图块图标在 quiet / raised 底上的对比度（8 组配色全部 ≥ 4.5 / ≥ 3）。已在模拟器上逐页检查：引导 5 页、Tonight 三种状态、计划页、Progress、设置首页及 System permissions、日历列表（拒绝和允许两条路径）、临时访问原因页与等待页（后两者和 REST Mode 用临时构建模拟已授权，检查后源码已还原）、最大动态字号。App 界面里已经没有 SF Symbols；仅系统拦截屏（Shield）仍用 `moon.fill`，因为那是系统级界面，只接受 UIImage。

### 2026-09-29 首页插图与图标对齐设计稿

| 问题 | 修复 |
| --- | --- |
| 首页"未规划"状态和引导欢迎页的月亮用的是 SF Symbol `moon`（细线空心），放在一个几乎透明的椭圆里，看起来像界面小图标。设计稿（原型第 01 屏）是实心强调色月牙 + 天空圆 + 星星 + 两座山丘 | `MoonArt` 按原型的 SVG 坐标重画：强调色实心月牙、`--accent-quiet` 天空圆、星星、`--surface-raised` / `--border` 两座山丘。颜色随主题和日 / 夜变化 |
| REST Mode 状态和"未规划"共用同一张大插图 | 改用原型第 08 屏的小场景（天空圆 + 月牙 + 两颗星），守夜态仍按 DESIGN.md 降到 60% |
| "已规划"状态没有插图，原型第 07 屏的计划卡片顶部有一条星星 + 月牙 + 地平线 | 卡片顶部加入这条 46pt 高的插图 |
| 时间线的 `bed.double` 枕头是实心的，和其他线性图标不统一（DESIGN.md §5 只用线性图标） | 按原型的 `i-bed` 画成线性床 |
| `lock.shield`、`chart.bar.xaxis` 内部是实心 | 分别换成 `lock` / `checkmark.shield`（与原型 `i-shield` 一致）和 `chart.bar` |
| 欢迎页三行图标在原型里是强调色，App 里是正文色 | 改为强调色 |
| Shield 图标原来是空心 `moon` | 改为实心 `moon.fill`，与原型第 09 屏一致（只能在真机上看到） |

主题配色里新增了插图用的两色（`quiet` = `--accent-quiet`，`raised` = `--surface-raised`）。`design/tokens.css` 的四组新配色同步补上了这两个变量，并用脚本核对过：8 组配色、每组 10 个颜色，CSS 与 Swift 完全一致。已在模拟器上用 Moonlit Ink 深色、Warm Dusk 浅色逐一检查三种首页状态和欢迎页（REST Mode 页用临时构建模拟已授权，检查后源码已还原）。

### 2026-09-29 主题、图标与小组件

- **数据：** `AppData.appTheme` 为可选字段，旧数据按 Warm Dusk 加载（已加测试）。主题写入 App Group 的 `theme`，Shield 读取；小组件读取 `widget`（只含主题和今晚的几个时间，不含事件标题、App 选择或解锁原因）。
- **何时换图标：** 引导结束时，以及离开设置 › Theme 页时各换一次。iOS 每次换图标都会弹确认框，所以浏览主题时不会连续弹。
- **小组件刷新：** App 在计划、会话或主题变化时刷新小组件；时间线在 deadline 和起床时刻各有一个条目，不打开 App 也会按时切换状态。
- **已知未解释现象：** 第一次在模拟器上走引导时，选了 Moonlit Ink 后点"Ready for tonight"，保存下来的却是 Warm Dusk，也没有弹换图标确认框。之后用同样的操作顺序重复 3 次（包括完全相同的点按和滚动），每次都正确保存并换了图标，代码里也找不到会写入 Warm Dusk 的路径。原因没有查明，内测时请留意。

### 2026-09-29 对照修订后 PRD 的更新

| 问题 | 影响 | 修复 |
| --- | --- | --- |
| 计划默认日期和日历读取固定为"明天" | persona 的一天可能到凌晨 2 点才结束：凌晨 1 点做计划时会默认到后天 8:30，日历也读后天的事件；确认后 Begin 会把 App 拦截 30 多个小时 | 新增 `Planning.commitmentDay`：凌晨 5 点前规划当天早上；日历只读这一天里还没开始的定时事件 |
| 可以确认任意日期的计划 | 选错日期时，REST Mode 会从 Begin 一直拦截到那一天 | 新增 `NightPlan.isPlannable`，DatePicker 限定范围，Confirm 按钮和 `confirm()` 双重校验 |
| PRD 边界情况"连续多晚申请 → 轻提醒"未实现 | 只有同一晚内的提示 | 新增 `AppData.accessStreak` 和 `FeedbackTone.accessStreakMessage`：连续 3 晚（含当晚）申请时显示三种语气的提醒，解锁流程不变 |
| 读取所有日历里最早的事件 | 与 PRD 免费版"1 个日历"不符；共享日历、订阅日历可能被当成"第一件事" | 新增 `CalendarChoiceView`：首次读取日历时弹出单选，计划页显示 "From … · Change calendar"，设置 › System permissions 可更换；`AppData.calendarID` 为可选字段，旧数据照常加载；日历被删除时自动清除并重新询问；隐藏只有全天事件的 Birthdays |
| 扩展的结束回调要求当前时间 ≥ 计划结束时间，差 1 秒也不行 | 如果系统提前几秒送达回调：临时访问结束时直接 return，不会重新拦截，App 会一直开着，直到主应用下次运行；起床时的完成标记不写入，这一晚会记成 reached morning = false | 新增 `Schedule.hasReached`（60 秒容差），`RestMonitor` 的两个分支都改用它；远早于结束时间的旧回调仍会被忽略 |
| 确认过但没开始的计划，过了起床时间仍留在 Tonight 页 | 页面一直显示过期计划，Begin 只会报"至少需要 16 分钟" | `refresh()` 在没有进行中会话、且计划起床时间已过时清除计划 |
| 提前开始 REST Mode 后，deadline 和 wind-down 提醒仍会推送 | 已经在保护中，提醒是多余的打扰 | `begin()` 成功后取消这两条待发提醒 |
| 临时访问申请页挂在 Tonight 标签上 | 从 Shield 回到 Somnia 时，如果上次停在 Progress / Settings，sheet 可能不弹出，而共享标记已被清掉 | 改为在根视图弹出，任何标签下都能打开 |
| UI 走查（2026-09-29，模拟器浅色 / 深色） | 欢迎页三行图标宽度不同，文字起点不齐；睡眠时长在滑块、时间线里显示 "7.5 hours"，设置里是 "7h 30m"；"1 individual apps" "1 weekdays" 单复数错误；已规划卡片大号 deadline 下面又重复一行 REST deadline；语气卡只靠小勾区分选中；Progress 图表只画到今天，柱宽随周内天数变化、最后一个日期标签被截断；提前结束和撑到早上的夜晚柱子一样高；Analytical 文案在并列或只有 1 晚时仍说某天"最多"；访问原因选项缺少选中状态的无障碍描述 | `AlignedLabelStyle` 固定图标列；统一用 `Copy.duration` / `Copy.count`；已规划卡片隐藏 deadline 行，说明并入标题；选中语气卡加 accent 描边；图表固定显示整周 / 整 4 周，标签居中；撑到早上 = 高柱、提前结束 = 矮柱，图例同步；并列或只有 1 晚时不点名星期；原因选项加 `.isSelected` |
| 第二轮 UI 走查（浅色 / 深色 / 最大动态字号，REST Mode 与临时访问页用本地临时构建模拟已授权状态查看，检查后源码已还原） | ① 日期、图表、日期选择器跟随设备语言，中文系统上与英文界面混排；② 三个标签页顶部导航标题滚动时叠在正文上；③ 未授权时 Begin 与 "Enable Screen Time" 两个入口重复；④ 守夜态里"I need an app right now"是强调色主按钮、"End session"是红色，违反 DESIGN.md §2 / §5；⑤ 临时访问等待只有一个数字，没有 DESIGN.md §7 要求的 15 秒呼吸动效；⑥ Shield 标题是"You made room for rest."，没有按 §8 用用户自己的时间，图标颜色未指定；⑦ 根视图的错误弹窗在 sheet 打开时弹不出来（临时访问失败、计划校验失败等提示看不到）；⑧ 凌晨开始的会话在进度里记到第二天；⑨ 连续申请提醒按会话计数，跳过的晚上也算"连续"；⑩ 已保存的星期时间只能改不能删；⑪ Privacy 页底部写着"First native build"；⑫ 最大字号下：时间行把"Until morning"挤成断字、时间线图标压住标题且各行缩进不一、呼吸圆环里的数字溢出、图表 7 个标签重叠、月亮插图把操作挤出屏幕；⑬ Tab 图标为实心；标题缺少 header 无障碍属性；Settings 首页标题样式与另外两个标签页不一致 | ① `Copy.locale`：英文 + 用户地区（保留 24 小时制和日期顺序），注入整棵视图树，图表和字符串格式化单独传入；② 标签页根页隐藏导航标题，保留滚动边缘渐隐；③ 未授权时主按钮直接写"Enable Screen Time to begin"，只在未规划时显示"Planning only"卡片；④ 守夜态改为次按钮 + 次要色静默按钮；⑤ 新增 `BreathingTimer`（4 秒吸 / 6 秒呼、进度环，Reduce Motion 时只倒数）；⑥ Shield 标题改为"You set 00:10 for yourself tonight."，按 Warm Dusk 配色显式着色；⑦ 新增 `ErrorAlert`，计划页和临时访问页各自承载；⑧ `Planning.night(of:)` 按所属夜晚归档；⑨ `accessStreak(before:)` 按连续日历夜晚计数；⑩ 每个星期加"Forget"；⑪ 显示版本号；⑫ `ValueRow` 在无障碍字号下改为上下排列，时间线去掉装饰图标并左对齐，圆环内文字限高，图表字号上限 xxLarge，月亮插图在无障碍字号下隐藏；⑬ Tab 图标改线性，标题加 `.isHeader`，Settings 首页改用同一 `Heading`；另外单个受限 App 时自动选中、会话详情显示结束时间和"Morning not confirmed"、Direct 语气数字加粗、Supportive 居中 |
| 固定 15 分钟解锁原本列为 PRD 差距 | PRD 已改为固定 15 秒暂停 + 15 分钟单 App 解锁 | 从差距表中移除 |

模型测试补充了规划日（23:00 / 01:30 / 04:59 / 05:00）、一晚范围校验、连续申请计数、缺少 `calendarID` 的旧数据解码、回调容差边界（提前 1 秒 / 60 秒 / 61 秒 / 10 分钟）。过期计划清除已在模拟器上用写入的过期计划验证。模拟器已验证日历选择器：首次读取时弹出 → 选择后自动读取并提示当天没有事件；设置页显示当前日历、打勾状态、更换后摘要更新；`calendarID` 已写入 JSON。**读到定时事件并回填的路径这次没有在模拟器复验**（模拟器无法直接导入 .ics），需要在日历 App 里手动建一个事件，或在真机上确认。模拟器已确认白天打开计划时默认日期为次日，日期选择器只允许当天和次日。凌晨场景只有模型测试覆盖，还没在模拟器里改系统时间实测。

### 2026-09-10 模拟器验收中发现并修复的问题

| 问题 | 影响 | 修复 |
| --- | --- | --- |
| `PlanEditor` 的 `onChange(of: commitment)` 在赋值之后才触发，把 `source` 覆写回 `Quick Set` | 日历来源的计划**永远**被标成 Quick Set，时间线与持久化的 `plan.source` 都是错的 | 改为在 DatePicker 自己的 setter 里标记来源，只有用户手动改时间才重置 |
| 深色 `text` 用的是 `#B0A091`（规范里的 `--text-secondary`） | `text` 与 `secondary` 同色，深色下文字层级完全消失；规范的 `--text: #F5EDE3` 从未被使用 | 深色正文改为 `#F5EDE3`；`DESIGN.md` 只对守夜态要求压暗，故新增 `Palette.vigil` 标志，插图淡化也一并改为只在守夜态生效 |
| `SystemPermissionSettings` 的 Calendar 卡片传了 `.screenTime` | 日历卡片打开失败时弹出的是"Screen Time access"提示 | 改为 `.calendar` |
| 会话历史固定输出 `1 access requests` | 单复数错误 | 新增 `Copy.accessRequests(_:)` |
| Analytical 语气把设备语言的星期名嵌进英文句子 | 中文系统上出现"星期二 has the most nights…"；时间线的 First commitment 行同样 | 新增 `Copy.weekday(_:)` 用 `en_US_POSIX` 星期名，界面为纯英文时保持一致 |
| `DisclosureGroup` 的内容与折行标签居中 | 与卡片其余左对齐内容不一致，大字号下更明显 | 显式 leading 对齐 + `multilineTextAlignment(.leading)` |
| 所有非主按钮继承 `Page` 的正文色，渲染成纯文本 | "Use tomorrow's first calendar event""Prepare data export""Clear local data"等看不出是可点控件，且点击区域只有文字宽度 | 按 `DESIGN.md` 的三级按钮体系补上 `SecondaryButton`（描边）与 `QuietButton`（accent 文字、整行 44pt 点击区、destructive 变体） |
| 引导第 2 步有两个 accent 实心按钮 | 主次不分，违反"每屏只有一个元素用 accent 全饱和" | 卡内"Enable Screen Time"降为 `SecondaryButton` |

以上修复均已在模拟器上逐项复验，并补了 `Copy` 辅助函数的回归测试。

### 与 PRD 仍有差距

| 未完成项 | 当前行为 | 下一步 |
| --- | --- | --- |
| Essentials 永远可用 | 要求用户自行排除必需 App；只应用单独选择的 App token，不应用类别或网站 | 验证误选场景，确定可实现的保护方案及产品承诺；目前不满足 PRD 的绝对保证 |
| 上一周期趋势对比 | 只有当前周期指标与图表 | 补充本周与上周等对比及空数据规则 |
| 全量体验验收 | 只检查过部分页面与流程 | 覆盖小屏、大字号、VoiceOver、深色及所有设置详情 |
| 正式发布材料 | 未准备完整 | 补正式 App Icon、隐私 manifest、隐私说明、商店素材和审核说明 |
| 用户验证 | 尚无已完成访谈或内测证据 | 招募目标学生验证使用意愿、反馈语气及解锁等待是否合适 |
| Pilot 数据收集（PRD §7 / Next step） | 纯本地、无分析 SDK，只有完整 JSON 导出 | 待决定：pilot 用导出文件收集数据，还是加入同意后的匿名上报；导出里含自定义原因原文，需要先确认隐私口径 |

### 暂不作为首版必做项

- 自动开始 REST：目前采用手动 Begin；产品设计将自动开始列为后续方向，PRD 也保留了该决策问题。
- Android、账号与跨设备同步、穿戴设备／睡眠追踪、社交功能。
- REST+ 订阅与购买、全功能演示模式。

这些能力尚未实现，也不应阻止先验证 iPhone 的核心流程。

## 3. 接下来该做什么：按顺序推进

### 第一步：你先准备真机开发条件

1. 在 Xcode 中打开 `SomniaREST.xcodeproj`。
2. 确认可用的 Apple 开发者团队，并连接一台 iPhone。
3. 为以下四个 target 配置团队、唯一 Bundle ID、Family Controls 与同一个 App Group：`SomniaREST`、`RestMonitor`、`RestShield`、`RestShieldAction`。第五个 target `RestWidget` 只需要同一个 App Group，不需要 Family Controls。
4. 如果修改 App Group，同步修改 `Shared/Models.swift` 里的 `AppGroup.id`、生成脚本和五个 entitlements。
5. 选择 `SomniaREST` scheme，在真机运行。此时先验证安装和授权，不以模拟器效果判断拦截是否成功。

**完成标准：** 四个 target 可签名构建，主应用可在真机打开，能够完成系统授权并选择测试 App。

仓库包含占位标识 `com.somnia.rest` 与 `group.com.somnia.rest`。目前没有已完成开发者账号配置、权限申请获批或签名安装的验证记录；这些操作不能通过修改 UI 代替。

### 第二步：开发与测试一起跑通核心闭环

在真机上确认计划并手动 Begin，打开一个选中的测试 App，验证 Shield；申请一次临时访问，等待 15 分钟并验证重新拦截；最后验证起床时释放限制及进度记录。

同时分别测试授权被撤销、应用被关闭、提前结束和系统回调延迟。记录设备、系统版本、预期结果、实际结果以及是否通过。

**完成标准：** 用户能看到的保护状态与系统实际限制一致；临时访问和夜间结束均有实测证据。先修复这个流程的问题，再继续扩充功能。

### 第三步：补齐辅助流程和体验

验证日历与通知的首次授权、拒绝、去设置、返回恢复；逐一检查六个设置详情页、星期时间编辑、导出／清除、大字号与深色。为发现的状态问题补充有针对性的测试。

随后处理 Essentials 保障策略、日历选择与进度差异，必要时同步修订 PRD。

**完成标准：** 不依赖系统权限也能完成 Quick Set；拒绝授权后有清晰出口；修改后的设置可保存且摘要正确。

### 第四步：小规模内测，再准备发布

核心真机流程可靠后，邀请 3–5 位目标学生试用，验证是否愿意每晚规划、是否理解限制规则，以及三种反馈语气和 15 秒等待的接受度。结合反馈再决定自动开始等后续功能。

准备分发所需能力与签名配置、隐私材料、图标、测试记录和商店素材，再安排 TestFlight／上架工作。

**完成标准：** 已知核心问题有明确处理结果，内测反馈有记录，发布材料和分发条件已检查完成。

## 4. 已验证记录与限制

截至本次更新，已有以下验证记录：

- 模拟器构建通过，包含主应用及三个扩展；设置分类改版后再次构建通过。
- 授权跳转版本使用 `iphoneos` SDK、关闭签名构建通过；**这不等于真机安装或运行通过**。
- 独立模型测试通过：倒推时间线、跨午夜、春秋两次夏令时切换、参数重算、提前结束时访问分钟数裁剪、JSON 往返。
- iPhone 17 Pro / iOS 26.5 模拟器检查：首次引导、计划确认、重启后计划保留、进度空状态、授权提示及取消、打开系统设置并返回、分类设置首页、作息及反馈详情和返回导航。
- 2026-09-09 授权状态修复后重新运行：独立模型测试通过；`iphonesimulator` 与 `iphoneos`（均关闭签名）构建通过。
- **2026-09-10 模拟器全量检查（iPhone 17 Pro / iOS 26.5）**：这一轮把所有不依赖真机的路径都跑了一遍，发现并修复了 8 个问题（见下节）。已实测通过的项目：
  - 引导四步全流程、滑块调整、语气选择及持久化。
  - Quick Set 倒推时间线、按星期记忆（写入 `rememberedTimes` 已核对 JSON）、Confirm 后重启保留。
  - 日历三条路径：拒绝→提示与设置出口、授权后仅有全天事件→"No timed events tomorrow"（用 50 个真实订阅节日验证全天过滤）、授权后读到定时事件→回填时间并标注来源。
  - 通知授权拒绝路径：开关自动回退 + 提示与设置出口。
  - Progress 两个周期口径与真实多晚记录交叉核对：本周 2 / 33% / 15 min，近四周 4 / 40% / 45 min，图表 bar／circle／diamond／baseline 标记正确；三种语气文案，含 Analytical 的按星期分组计数。
  - 六个设置详情页、星期时间编辑（改动即时落盘）、JSON 导出（文件内容已核对）、清除数据（JSON 复位 + 临时导出文件删除）。
  - 深色模式、`accessibility-extra-large` 动态字号（文本正确重排无截断）。
  - 配色对比度全部计算通过 WCAG AA：深色正文 15.61:1、次要 7.14:1、accent 8.22:1；浅色正文 13.75:1、次要 5.33:1、accent 5.49:1。

**模拟器无法覆盖的部分**（需真机）：Screen Time 授权、实际拦截、Shield 界面、临时访问与后台恢复、夜间结束回调。`begin()` 要求已授权，所以 REST 进行中的三态界面与 `AccessView` 也只能在真机上走通。另外 `UIApplication.openSettingsURLString` 在模拟器上落到设置根页而非 App 自己的页面，真机行为需复验。

尚无完整自动化 UI 测试、真机 Screen Time 验收、多晚运行记录或用户内测结果。

## 5. 当前行为与数据口径

- **启动方式：** 手动点击 Begin；截止提醒不会自动开启 REST。返回系统设置后也不会自动开始。
- **日历：** 只读用户选定的一个日历；不选日历也能用 Quick Set。选择只存日历标识符，不存日历名或事件内容。
- **规划日：** 凌晨 5 点前打开计划，"明天第一件事"指当天早上；计划只能选到这一天结束，不能跨到更晚的日期。
- **跨夜提醒：** 当晚之前连续 2 个日历夜晚都申请过临时访问时（跳过的晚上会打断连续），申请页按反馈语气显示一句提醒；同一晚多次会话合并计算。不增加等待，也不限制申请。
- **界面语言：** 英文和简体中文，跟随 iPhone 的语言设置。App 内「设置 › 语言」显示当前语言，并有按钮直接打开系统设置里 Somnia REST 的页面，在那里的「语言」选项单独切换（iOS 不允许 App 自己切换语言；手机只有一种语言时系统不显示该选项，页面上有说明）。其他语言回退到英文。日期、星期跟随 App 当前语言，时间格式跟随设备地区（例如中国大陆为 24 小时制）。中文界面不使用英文的大写字母间距样式。
- **最短窗口：** 当前 Begin 要求距离起床至少 16 分钟；临时访问要求剩余时间超过 15 分钟，否则提示可提前结束。
- **授权入口：** Screen Time 使用系统授权请求；应用设置与通知设置使用公开 URL。应用设置入口不保证直达 Screen Time 子页，界面给出手动导航说明。
- **Shield 返回：** iOS 26.5 起代码使用返回主应用的响应；旧系统提示手动打开 Somnia。两种路径都待真机验收。
- **日历：** 请求 full access，但应用只使用事件开始时间，不保存／展示标题或详情；不应描述成系统只授予了时间字段访问。
- **数据存储：** 默认本地 JSON，无账号或同步；token 与保护状态通过 App Group 共享。
- **进度：** 分母为所选期间已结束会话；未临时访问且达到早晨才计入 no-override finish rate。Access minutes 是授予访问窗口与有效会话区间的交集，不是实测 App 使用时长。
- **完成证据：** 主应用根据扩展写入的完成标记判断 reached morning；没有标记时保守显示未验证。回调延迟及冷启动行为需实测。
- **统计周期：** 本周，或包含本周的四个日历周；不是最近滚动 28 天。

## 6. 本地运行与检查

以下命令从仓库根目录执行。

```sh
# 模拟器构建，不需要配置签名
xcodebuild -project ios/SomniaREST.xcodeproj -scheme SomniaREST \
  -sdk iphonesimulator -configuration Debug \
  -derivedDataPath /tmp/SomniaBuild CODE_SIGNING_ALLOWED=NO build

# 独立模型测试
swiftc -module-cache-path /tmp/somnia-swift-cache \
  ios/Shared/Models.swift ios/Tests/ModelTests.swift -o /tmp/somnia-model-tests
/tmp/somnia-model-tests

# 检查真机 SDK 代码能否编译；不签名、不安装
xcodebuild -project ios/SomniaREST.xcodeproj -scheme SomniaREST \
  -sdk iphoneos -configuration Debug \
  -derivedDataPath /tmp/SomniaDeviceBuild CODE_SIGNING_ALLOWED=NO build
```

在 Xcode 选择 iPhone 模拟器运行，可以跳过 Screen Time，体验引导、规划、进度和设置。

`python3 ios/scripts/generate_project.py` 可重建工程，无需 XcodeGen 或 CocoaPods。生成结果是确定的：同样的输入会生成逐字节相同的工程文件。它会为每个 target 只加入需要的 `Shared` 文件（Screen Time 扩展不链接 SwiftUI 主题代码，小组件不链接 Screen Time 代码），把 `*.xcassets` 加进资源，并登记备选图标。

修改主题配色或图标画法后，重新渲染图标：

```sh
swiftc -parse-as-library -module-cache-path /tmp/somnia-swift-cache \
  ios/Shared/Models.swift ios/Shared/Theme.swift ios/Shared/ThemeArt.swift \
  ios/scripts/render_icons.swift -o /tmp/somnia-render-icons
/tmp/somnia-render-icons ios/SomniaREST/Assets.xcassets
```

模拟器上想让小组件读到 App Group（未签名构建读不到），可用 ad-hoc 签名构建：在上面的模拟器构建命令里把 `CODE_SIGNING_ALLOWED=NO` 换成 `CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=`。**脚本会重写工程、Info.plist 和 entitlements；配置自己的签名及标识后，应先同步修改生成脚本，再运行它，避免覆盖配置。**

## 7. 工程导航

| 路径 | 用途 |
| --- | --- |
| `SomniaREST/SomniaApp.swift` | 应用入口、根导航、权限弹窗与 App 选择器 |
| `SomniaREST/OnboardingView.swift` | 首次引导 |
| `SomniaREST/TodayView.swift` | Tonight 三态、计划编辑 |
| `SomniaREST/AccessView.swift` | 原因、15 秒等待及临时访问 |
| `SomniaREST/ProgressScreen.swift` | 指标、图表、会话历史 |
| `SomniaREST/SettingsScreen.swift` | 分类设置首页及各详情页 |
| `SomniaREST/AppStore.swift` | 状态、本地持久化、授权、日历、通知 |
| `SomniaREST/PermissionNavigation.swift` | 权限提示和恢复入口 |
| `SomniaREST/Design.swift` | 配色、布局、按钮及时间线组件 |
| `Shared/Models.swift` | 核心模型与倒推计算 |
| `Shared/Protection.swift` | 系统限制、调度及共享保护状态 |
| `Shared/Theme.swift` | `Palette`：按主题和日 / 夜取色，App 与小组件共用 |
| `Shared/ThemeArt.swift` | 月牙形状与主题图标画面，图标渲染、主题选择器、小组件共用 |
| `SomniaREST/ThemePicker.swift` | 主题选择（引导第 4 步与设置 › Theme） |
| `Shared/IconData.swift` | 设计稿图标的 SVG 源码与解析器（从原型复制，勿手改路径） |
| `Shared/Localizable.xcstrings` | 英文 / 简体中文文案（App、小组件、拦截屏共用） |
| `SomniaREST/InfoPlist.xcstrings` | 权限弹窗说明的中英文 |
| `SomniaREST/Icons.swift` | 图标、选中标记、图标块、说明卡等设计稿组件 |
| `SomniaREST/Assets.xcassets` | 四套 App 图标（由脚本生成，勿手改） |
| `RestWidget/` | 主屏幕与锁屏小组件 |
| `scripts/render_icons.swift` | 从主题渲染 App 图标 |
| `RestMonitor/` | 夜间结束与临时访问结束回调 |
| `RestShield/`、`RestShieldAction/` | 系统拦截外观和按钮处理 |
| `Tests/ModelTests.swift` | 独立模型回归测试 |
| `scripts/generate_project.py` | 工程生成脚本 |

API 参考：[DeviceActivitySchedule](https://developer.apple.com/documentation/deviceactivity/deviceactivityschedule)、[ShieldActionResponse](https://developer.apple.com/documentation/managedsettings/shieldactionresponse)、[应用设置入口](https://developer.apple.com/documentation/uikit/uiapplication/opensettingsurlstring)。
