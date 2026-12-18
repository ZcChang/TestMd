# AGENTS.md — 轻记账 HarmonyOS 工程规范

> AI 编码工具（Codex / DevEco 内助手等）启动时读取的项目约束。每条都应可执行、可检查。
> 带 `<...>` 的是必填占位，禁止照抄示例值。
>
> **首次接入真实工程时，发送关键词 `校准项目信息`**（或 `初始化 AGENTS`、`sync-agents`），Agent 按 §13 只读扫描工程并回填本文件。

---

## 0. 项目信息

| 属性 | 值 |
|---|---|
| 产品名 | 轻记账（应用资源使用 `testmd_brand`；正式名称经用户确认） |
| 平台 | HarmonyOS，Stage 模型，ArkTS + ArkUI（`runtimeOS` 配置为 `HarmonyOS`） |
| 包名 bundleName | `com.chang.testmd`（工程配置值，经用户确认为正式包名） |
| 架构 | MVVM；模块策略见 §3 |
| 状态管理 | 统一 V2（`@ComponentV2` / `@ObservedV2` / `@Trace` / `@Local` / `@Param` / `@Event`） |
| 路由 | Navigation + NavPathStack |
| 构建 / 包管理 | hvigor / ohpm |
| 测试 | @ohos/hypium（`src/test`、`src/ohosTest`） |
| 代码检查 | codelinter |
| 全局索引 | `docs/INDEX.md` |
| 任务日志 | `docs/task-log.md` |
| 任务拆解 | `docs/tasks/<任务标识>.md`（复杂任务才建） |
| 架构门禁 | `node scripts/check-arch.js` |
| 最近校准 | `2026-12-18 15:41:32`（UTC+8） |
| 信息来源 | 工程配置只读扫描 + 用户确认；产品名、正式包名、单模块策略和后端状态已确认 |

版本基线（配置扫描；本机工具版本待用户在 DevEco 环境确认）：

- DevEco Studio：`<待确认>`；compileSdk：配置未提供；targetSdk：`26.0.0`；compatibleSdk：`6.1.1 (API 24)`；runtimeOS：`HarmonyOS`
- hvigor：`hvigorw --version` = `<待确认>`；ohpm：`ohpm -v` = `<待确认>`；Node：`v24.21.0`（既有本机校准记录，2026-12-18）
- 应用版本：`versionCode=1000000`、`versionName=1.0.0`；产品 `default`；仅 `entry` 模块。签名配置存在；敏感内容不记录。

后端状态：认证仓库已实现 HTTP 注册 / 登录及本地会话保存；用户确认当前无正式后端接口文档。现有端点与字段仅见源码及历史任务记录，不能视为权威接口定义；新增或调整接口前须取得正式文档 / DTO 确认。账本仓库仍为本地 ArkData。

---

## 1. 初始化清单（全新仓库第一天）

按顺序完成，未完成项在 `docs/task-log.md` 记录原因：

1. 确定正式 bundleName；若计划上架 AGC，同步确定签名证书、Profile 与 AGC 应用，签名文件不入库。
2. `git init`，配置主干保护；提交 `.gitignore`，至少排除：

```
/build/
**/build/
.hvigor/
**/.hvigor/
oh_modules/
**/oh_modules/
local.properties
*.p12
*.p7b
*.cer
*.keystore
```

3. 回填 §0 版本基线；`ohpm install` 后提交 `oh-package-lock.json5`（锁定文件，不手改）。
4. 建立设计 token：`resources/base/element/` 下的 `color.json`、`float.json`、`string.json`，一律语义命名（如 `text_primary`、`spacing_m`），不直接放品牌色十六进制到组件。
5. 搭好三个底层出口并写最小示例：网络封装（baseURL、token 注入、错误码映射）、存储封装（preferences / PersistenceV2）、Navigation 路由表。
6. 放入 `scripts/check-arch.js`，执行一次确认退出码为 0；接入提交前检查或 CI。
7. 建空的 `docs/INDEX.md` 与 `docs/task-log.md`（带标题行）；也可直接在 AI 助手中发送 `校准项目信息`，由 Agent 按 §13 补建并回填。
8. 用第一个完整页面走通：MVVM 分层 → 一个 ViewModel 测试 → 更新 INDEX → 写 task-log，作为后续模板。

---

## 2. 红线速查

1. 依赖单向：`entry → 业务模块 → commons`，禁止反向、禁止业务模块互相引用。
2. View 不直接调网络 / 存储，链路为 `View → ViewModel → Repository`；ViewModel 不持有 UI 组件引用。
3. 状态统一 V2；禁止 `any` / `unknown`、对象数组解构、`obj["key"]`。
4. 路由走 Navigation，禁止 `router.pushUrl` / `replaceUrl` / `back`。
5. 颜色、字号、间距、文案、图片走资源引用，禁止组件内硬编码。
6. 网络、键值存储、路由、公共 UI 能力走统一封装；公共组件按“第三次重复再抽取”，不提前造大组件库。
7. 没实际执行就不写“通过”；测试结论写全总数、失败 / 忽略、本次新增数与用例名。
8. 改完代码同步更新 `docs/INDEX.md` 并追加 `docs/task-log.md`，否则任务未完成。

---

## 3. 目录与模块策略

当前布局：单 `entry` 模块（用户确认暂时保持），包内按 MVVM 分层；现有 `pages/`、`view/`、`viewmodel/`、`model/`，包含 `pages/Index.ets`、登录 / 个人中心视图、认证 / 记账 ViewModel 及本地数据仓库。测试位于 `entry/src/test/` 与 `entry/src/ohosTest/`。当前未建立 `commons/`、`features/` 或 `modules/`；脚本位于 `scripts/`，文档位于 `docs/`。

后续新增仍遵循以下起步结构：

```
entry/src/main/ets/
  pages/       页面（@Entry @ComponentV2）
  view/        子组件，只渲染与转发事件
  viewmodel/   @ObservedV2 状态类，命名 <Page>ViewModel
  model/       实体、接口、Repository
commons/       仅在出现第二个复用方时建立：net / api / storage / types / ui
docs/          INDEX.md、task-log.md、tasks/
scripts/       check-arch.js 等工程脚本
```

规范路由为 Navigation + NavPathStack；截至本次校准，源码未检出其用法，属于已确认的规范 / 实现漂移，暂不擅自修改业务代码。认证代码已有 HTTP 请求，但正式接口文档缺失，字段契约待核对。

拆分多 HAR 的触发条件（满足其一再拆，目录用 `features/<name>/`，规则不变）：

- 出现 3 个以上边界清晰的业务域，且单模块编译明显变慢；
- 多人并行开发频繁产生目录级冲突；
- 需要按业务域独立交付或按需加载。

未触发前不预先建空 HAR；无论单模块还是多 HAR，分层与依赖方向一致。

---

## 4. 全局索引 `docs/INDEX.md`

定位页面、ViewModel、Repository、路由先查索引，不全仓库 Glob。INDEX 是**累计登记表**，不是“本次改动清单”：首次创建或执行 `校准项目信息` 时必须全量扫描并登记已有入口；之后新增追加行，修改更新原行，删除 / 废弃 / 改名也保留行并标记生命周期。`docs/INDEX.md` 或 `docs/` 缺失时按 §12 自动创建。只登记模块、页面、ViewModel、Repository、路由，不登记子组件与工具函数。

```
# <产品名> · 全局索引

更新时间：YYYY-MM-DD HH:mm:ss

> 已删除、废弃、改名的条目不物理删除；通过状态和备注保留追溯关系。详细改动过程见 `task-log.md`。

## 模块
| 模块 | 路径 | 职责 | 状态 | 首次记录 | 最近变更 | 备注 |
|---|---|---|---|---|---|---|
| <模块名> | <相对路径> | <一句话职责> | ⬜ 待建 | YYYY-MM-DD HH:mm:ss | YYYY-MM-DD HH:mm:ss | - |

## 页面与路由
| 页面 | 路由名 | 文件 | ViewModel | 状态 | 首次记录 | 最近变更 | 备注 |
|---|---|---|---|---|---|---|---|
| <页面名> | <路由名> | <相对路径> | <XxxViewModel> | ⬜ 待建 | YYYY-MM-DD HH:mm:ss | YYYY-MM-DD HH:mm:ss | - |

## 数据
| 仓库 / 接口 | 所在模块 | 对应后端域 | 状态 | 首次记录 | 最近变更 | 备注 |
|---|---|---|---|---|---|---|---|
| <XxxRepository> | <模块名> | <业务域> | ⬜ 待建 | YYYY-MM-DD HH:mm:ss | YYYY-MM-DD HH:mm:ss | - |
```

状态：`⬜ 待建`、`🟡 进行中`、`✅ 完成`、`⛔ 已废弃`、`🗑️ 已删除`、`🔁 已改名/迁移`。

更新规则：

- 新增入口：追加新行，`首次记录` 与 `最近变更` 均填任务完成时间。
- 修改路径、路由、ViewModel 绑定或职责：更新原行并刷新 `最近变更`；旧值写入备注，格式如 `曾用路径：<旧路径>；详见 task-log YYYY-MM-DD HH:mm:ss`。
- 改名或迁移：优先更新同一行并置 `🔁 已改名/迁移`，在备注记录新名称 / 新路径与替代关系；只有无法判断新旧条目是同一实体时，才保留两行并互相注明。
- 删除或废弃：不删行，改为 `🗑️ 已删除` 或 `⛔ 已废弃`，在备注填写日期、原因和替代入口（如有）。
- INDEX 保存“当前生命周期与追溯指针”，不复制每次代码 diff；完整过程、原因和验证结果仍按 §10 追加到 task-log。
- 提交前对照 `main_pages.json` 检查页面注册与 INDEX：已注册页面不能缺少有效行，标记删除的页面不应仍在 `main_pages.json` 中。

---

## 5. 代码规范

### 5.1 分层与状态

- 页面只做组合与绑定；业务判断、数据转换、格式化放 ViewModel。
- 网络与键值存储统一走封装：不直接创建 http 请求，不散落调用 preferences 原始 API；经 Repository 与 `storage/` 访问。
- 页面状态放 ViewModel 的 `@Trace` 属性，页面用 `@Param` 接收 VM；`@Param` 只读，双向同步用 `@Event` + 父组件 `@Local`。
- 类属性内部变化必须 `@ObservedV2 + @Trace`；父子组件同为 V2，禁止 V1 / V2 混用。

### 5.2 类型、导入与命名

- 禁止 `any` / `unknown`、对象与数组解构、`obj["key"]`；对象字面量必须有 interface 或 class，箭头函数参数标类型。
- 导入统一 `@kit.*`，不写 `@ohos.xxx` 旧路径。
- 文件与主组件同名大驼峰：`<Name>Page.ets`、`<Name>Card.ets`；ViewModel 为 `<Page>ViewModel`；Repository / Model 分别加后缀。
- 方法变量小驼峰，常量全大写下划线；资源名统一小写加下划线并带项目前缀（如 `<前缀>_text_primary`）。
- 单文件不超过 300 行，组件层级不超过 5 层；提交信息遵循 Conventional Commits。

### 5.3 UI 与公共能力

- 颜色、字号、间距、文案全部走资源；字号用 `fp`，尺寸用 `vp`，禁止 `px` 与组件内字面量中文。
- 间距取 4 / 8 / 12 / 16 / 24vp 体系，圆角取 4 / 8 / 12vp 或圆形；具体色值与字号以设计 token 为准，不在本文硬编码品牌色。
- 弹框、Loading、图片预览、空态、Toast 优先复用 `commons/ui` 已有组件；不存在时先确认是否已有等价实现，同一模式出现第三次再抽取，并在 task-log 说明。
- 图片预览：多图传完整数组且初始角标与点击位置一致；头像、图标、装饰图、点击进入业务页的图片不接入；不确定就问。
- 页面必须有加载中、空数据、加载失败三态；超 20 条列表用 `List` / `Grid` + `LazyForEach`。

---

## 6. 环境与命令

### 6.1 执行环境

- 构建、`hvigorw test` / `onDeviceTest`、`hdc`、安装运行在已装 DevEco 且可连设备的 macOS / Windows 执行；`hvigorw test` 不支持 Linux。
- Linux 容器 / 云主机只做代码编辑、`node scripts/` 检查与文档；改完把待执行命令交还给本机。

### 6.2 常用命令（`<module>` 默认 `entry`）

```
ohpm install --all
hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
hvigorw clean --no-daemon
hdc list targets
hdc install -r <hap 路径>
hdc shell hilog -T <TAG>
hvigorw test -p module=<module> -p coverage=false --no-daemon
hvigorw onDeviceTest -p module=<module> -p coverage=false --no-daemon
codelinter -c ./code-linter.json5 .
```

### 6.3 测试与异常

- 有设备优先 `onDeviceTest`（`src/ohosTest`）；纯状态、转换、编码函数可放 `src/test` 跑 `test`。
- 新增测试文件必须在测试入口（如 `List.test.ets`）import 并调用，否则用例数为 0 且不报错。
- 不手拼 `aa test`；Runner 失败对照当前 SDK 的 TestRunner 定义，不靠降级、删测试、注释断言绕过。
- 结论只认 Hypium 的 `Tests run / Failure / Error / Pass / Ignore`；`BUILD SUCCESSFUL` 不算测试通过。
- 多设备先明确目标，不依赖自动选择；记录只写“真机 / 模拟器”，不写序列号。
- Previewer / IPC / 防火墙授权弹窗一律允许；卡在 daemon 时带 `--no-daemon` 重试；卡死重试不超过两次。异常记录“现象 / 排查 / 归属（环境、用例、命令）”。

---

## 7. 禁止事项与失败即停

禁止：

- 漏注册页面到 `main_pages.json`（运行时白屏）；新增 Ability / 权限不同步 `module.json5`。
- 改签名、`bundleName`、`versionCode/Name`、锁文件、`build/` 产物；擅自升级 SDK 或新增依赖 / 权限。
- 创建 §3 之外的顶层模块；业务模块横向依赖；为编译通过注释报错、放宽断言、跳过用例。
- `git push`、`git reset --hard`、删分支（除非用户明确要求）。

必须停下询问，禁止猜测：

- 接口字段与 Model 冲突且无权威定义；同名页面 / 组件无法确定目标；设计稿缺状态或交互。
- 所需资源、依赖、权限、SDK 版本不存在或未确认；模块名 / 目录 / 依赖方向对不上。
- 提示中的 `<占位>` 与实际工程不符。占位符禁止原样写入文件名、类名、资源名。

---

## 8. 验证与交付

### 8.1 门禁表

| 环节 | 门禁 | 方式 |
|---|---|---|
| 编译 | 通过 | `assembleHap`，贴结果或完整报错 |
| 架构 | 六条无违规 | `node scripts/check-arch.js` 退出码 0 |
| ViewModel 改动 | 有用例并通过 | `onDeviceTest` 优先，无设备用 `test` |
| 索引 | 已更新 | `docs/INDEX.md` 对应行 |
| 记录 | 已追加 | `docs/task-log.md` |

### 8.2 验证状态与测试结论

三态：**通过**（贴命令与关键输出）、**失败**（贴报错与处理）、**未执行**（选一个标准原因）：

- `无可用设备`：无目标、`Connect server failed`、未连接。
- `环境不支持`：Linux 跑 test、SDK / daemon / IPC 等环境故障。
- `无对应用例`：无测试、入口未注册导致 0 用例、仅脚手架用例。
- `无需用例`：仅资源 / 配置 / 文案 / 命名改动，须写明依据；不是掩盖缺失测试的借口。

测试结论必须含：总数与失败 / 忽略数、本次新增用例数、新增用例名（对应改动方法）、`test` 或 `onDeviceTest`。脚手架恒真断言（如 `assertEqual(1,1)`）按未覆盖处理；`Ignore>0` 必须说明原因。

ViewModel 测试用手写 Fake 实现 Repository 接口、记录入参，直接 new VM 断言；覆盖计数、按 id 查找、边界判断、枚举 / 参数映射、分页、清会话、纯函数编码等与本次改动相关的分支。断言具体到值，用例名描述行为；测试中的固定期望值允许字面量。

### 8.3 交付返回格式

回复第一段为文件清单，路径必须真实存在；没落盘的内容不算交付。

```
✅ 已产出 / 已修改
  - <相对路径>（新增 / 修改 / 删除 + 一句话说明）
  - docs/INDEX.md（<页面> 新增 / 更新一行）
  - docs/task-log.md（追加 1 条）

✅ 已验证
  - 构建：<命令与结果>
  - 测试：<命令，N 通过 / 0 失败；本次新增 M 个：用例名>

⚠️ 未验证
  - <页面 / 功能>：<无设备 或 待人工验证 + 可复制的安装命令或入口路径>
```

已验证与未验证分开列，为空写“无”；涉及页面、VM、Repository、路由、模块时必须有 INDEX 行。

### 8.4 上下文控制

源码超 500 行先 Grep 定位再带 offset / limit 读片段；引用本文件写“见 AGENTS.md §章节”，不整段复制。

---

## 9. 架构门禁 `scripts/check-arch.js`

纯 Node 脚本，不依赖 hdc / daemon / DevEco；同时识别单 `entry`、`features/*`、`modules/*` 布局。

- `node scripts/check-arch.js`：`0` 通过，`1` 有违规，`2` 未找到模块（按未执行记录）。
- 违规输出 `文件:行号 [规则]`；误报行尾加 `// arch-ignore` 并在 task-log 写理由。
- 六条断言：R1 废弃 router；R2 `any/unknown/as any`；R3 V1 装饰器；R4 字面色值；R5 业务模块互引；R6 `@Entry` 页面已注册 `main_pages.json`。
- 不用 ArkTS 测试扫源码（设备沙箱读不到工程文件），也不以人工目检替代脚本结论。

脚本缺失或无法执行时：

1. 若无法补建或补建后仍不能运行，验证状态记为“未执行”：Node 不可用写 `环境不支持`，无模块 / 无对应用例写 `无对应用例`，并说明具体原因；禁止在脚本未实际运行时声称架构检查通过。
2. 若 `scripts/check-arch.js` 缺失且 Node 可用，直接按本节 R1–R6 自动补建，并在交付清单与 task-log 注明“补建架构脚本”；若能取得团队初始化模板，优先复制模板，避免各会话实现不一致。脚本已存在但执行失败时先排查原因，不直接覆盖，防止丢失项目自定义规则。
3. 补建或修改后必须先用“干净工程退出 0、含违规样例退出 1、无模块退出 2”三类临时用例自测，再扫描真实工程；脚本变更同步写入 task-log。

---

## 10. 任务记录 `docs/task-log.md`

任何产生文件变更的操作都算任务（含单行、改名、配置、注释）；只读问答不记录。改完在同一次响应内写完，不等用户说结束。触发词：`记日志` / `记 task-log`；无变更时如实说明，不编造。

```
## YYYY-MM-DD HH:mm:ss <任务标题>

修改文件
- `<相对路径>` <新增/修改/删除>，<一句话说明>

变动内容
- 改了什么：<逻辑、行为、状态字段>
- 为什么改：<需求或问题来源>

验证方式
- 构建：<结果或失败原因>
- 测试：<命令 + 总数/通过/失败/忽略 + 新增数与用例名；未运行写 §8.2 原因>
- 页面：<入口与复现步骤；未验证写原因与待执行命令>
```

规则：

- 时间取完成时刻，24 小时制 UTC+8，补零；跨天起止写入变动内容。
- 当天且未提交的同任务记录可原地更新为最终版；已提交 / 跨天 / 跨会话的历史只追加“更正条”，不整体重写文件。
- 路径写相对仓库根完整路径，每个文件后有具体说明；变动不写“优化代码”这类空话。
- 多模块按模块分组；失败、未验证如实标注；结论与 §8 实际执行一致。
- `docs/task-log.md` 或 `docs/` 不存在时按 §12 自动创建。

---

## 11. 任务拆解表（复杂任务触发）

多子功能任务在 `docs/tasks/<短横线标识>.md` 建表；小改动直接记 task-log。

```
# <任务名>

- 发起时间：YYYY-MM-DD HH:mm:ss
- 目标：<完成后的可判定结果>

## 功能拆解
| # | 子任务 | 涉及文件 | 完成标准 | 状态 | 完成时间 |
|---|---|---|---|---|---|
| 1 | <动词开头> | `<路径>` | <可验证标准> | ⬜ 待做 | - |

## 阻塞与跳过
- 无
```

状态：`⬜ 待做`、`🟡 进行中`、`✅ 完成`、`⛔ 阻塞`、`⏭️ 跳过`。完成一项立即更新；`⛔/⏭️` 必须写原因与下一步；粒度 3–8 项、单项约半小时到两小时；全部完成后在 task-log 写总结并附表格路径；停在进行中超过一个工作日须记录卡点。

---

## 12. 文档与路径缺失自愈

以下路径是团队约定的唯一位置。执行任务时若缺失，直接创建父目录和最小模板，不需要逐次询问：

| 路径 | 何时创建 | 初始内容 |
|---|---|---|
| `docs/` | 首次需要写索引、日志或拆解表时 | 目录 |
| `docs/INDEX.md` | 首次新增 / 修改 / 删除页面、ViewModel、Repository、路由、模块时；或执行 `校准项目信息` 时 | 按 §4 的三张表创建，并全量登记扫描到的模块、页面、路由与数据入口；未确定项用 `-` 或 `⬜ 待建` |
| `docs/task-log.md` | 首次产生文件变更并需要记录时 | 一级标题 `# 任务日志` 加空行，然后按 §10 追加 |
| `docs/tasks/` | 首次处理复杂任务拆解时 | 目录；可放一个简短 README 说明用途 |
| `docs/tasks/<任务标识>.md` | 复杂任务确认需要拆解时 | 按 §11 模板创建，任务标识用小写英文、数字和短横线 |
| `scripts/check-arch.js` | 运行架构门禁且脚本缺失时 | 按 §9 自动补建并自测 |

自愈边界：

- 只创建缺失的目录和文件，不移动、不删除、不重命名已有文档；已存在的 `INDEX.md`、`task-log.md` 只能局部更新或追加，禁止整体覆盖。
- 若发现明显的非约定位置已有同类文件（如 `doc/`、`TASK_LOG.md`、`任务记录.md`），不要另建一份造成双份记录；先向用户说明差异，确认是迁移到约定路径还是继续沿用旧路径。
- 因自愈创建的文档属于本次文件变更，必须出现在交付清单中；若创建的是 `INDEX.md` 或拆解表，在对应 task-log 条目中说明“初始化文档路径”。创建 `task-log.md` 的同一次任务直接写入第一条日志，不再为“创建日志文件”单独递归记录。
- 不自动创建 `pages/`、`viewmodel/`、`repository/` 等源码目录；源码目录按实际功能和 §3 结构创建，避免生成空目录和无意义脚手架。

---

## 13. 首次接入与 `校准项目信息`

当用户发送 `校准项目信息`、`初始化 AGENTS` 或 `sync-agents` 时执行。普通开发对话不触发本流程。

### 13.1 执行步骤

1. **只读扫描**：不构建、不安装、不跑测试、不联网、不修改业务源码；先输出“正在读取哪些配置”。
2. **提取事实**：按下表读取，配置不存在或字段无法解析时标记 `<待确认>`，禁止根据包名、目录名或旧项目经验猜测。
3. **敏感信息隔离**：不读取、不输出、不写入签名密码、密钥、证书内容、`local.properties` 中的本机路径或任何 token；只记录“签名配置是否存在”。
4. **一次性确认**：把检测结果和阻塞问题合并询问，例如正式包名 / AGC、后端接口文档、模块拆分方式；用户未回答的内容保留占位。
5. **最小范围修改**：只更新 `AGENTS.md` 的标题、§0 项目信息、§3 实际模块布局说明；若 `docs/INDEX.md` 缺失，按 §4 全量初始化模块、页面与数据入口，若已存在则只补充缺失行并标记与代码不一致的条目，不删除历史行、不重写整张表；不重写其他章节的团队规则。
6. **记录与交付**：按 §10 追加 task-log，标题为 `校准 AGENTS 项目信息`；交付清单列出修改字段、待确认项和需要用户在本机执行的版本命令。

### 13.2 检测来源

| 信息 | 优先来源 |
|---|---|
| 产品名、bundleName、versionCode / versionName | `AppScope/app.json5`；应用名是资源引用时继续解析 `resources/base/element/string.json` |
| compileSdk / compatibleSdk / targetSdk、runtimeOS、products | 根目录 `build-profile.json5` |
| hvigor 版本 | `hvigor/hvigor-config.json5`、`hvigorw` 相关配置 |
| ohpm 依赖与版本 | `oh-package.json5`、`oh-package-lock.json5`（只汇总关键依赖，不贴整份锁文件） |
| 模块清单、targets、签名配置是否存在 | `build-profile.json5`、各模块 `src/main/module.json5` |
| Ability、权限、设备类型 | `entry/src/main/module.json5` 或实际入口模块的 `module.json5` |
| 已注册页面 | 各模块 `src/main/resources/base/profile/main_pages.json` |
| 模块布局 | `entry/`、`features/*/`、`modules/*/`、`commons/` 的实际目录与 `oh-package.json5` |
| 测试源集与入口 | `src/test/`、`src/ohosTest/`、`List.test.ets` 等测试入口 |
| 工程脚本与门禁 | `scripts/`、`code-linter.json5`、CI / git hook 配置是否存在 |

DevEco Studio 版本、本机 Node / hdc / 设备状态无法从仓库可靠获得时，不编造；在交付结果中给出可复制命令，由用户在配置好环境的 macOS / Windows 上执行后回填。

### 13.3 漂移处理

重复执行 `校准项目信息` 时：

- 对比当前 `AGENTS.md` 与扫描结果，只更新发生变化且属于事实字段的内容，并列出“旧值 → 新值 → 来源”。
- 若实际代码与规范冲突（例如仍存在 V1 装饰器、废弃 router、模块互相依赖、测试入口未注册），不擅自放宽规范，也不在校准流程中批量改业务代码；输出漂移清单，由用户决定先修代码还是调整规则。
- 用户自定义的规则、注释和历史记录必须保留；无法安全局部替换时，先给出差异，不整体覆盖 `AGENTS.md`。
- 校准完成的标准是：§0 无未说明来源的占位、模块布局与仓库一致、`docs/INDEX.md` 和 `docs/task-log.md` 已按 §12 存在；INDEX 已全量核对现有入口且保留删除 / 改名历史行；待用户确认项已明确列出。
