# 任务日志

## 2026-12-18 16:52:33 将认证网络请求切换为 Axios

修改文件
- `entry/src/main/ets/model/AuthRepository.ets` 修改，注册与登录 POST 请求改用已声明的 `@ohos/axios`。
- `docs/INDEX.md` 修改，更新认证仓库网络实现及最近变更时间。
- `docs/task-log.md` 修改，追加本次请求库切换记录。

变动内容
- 改了什么：移除 ArkTS `@kit.NetworkKit` 直连请求，使用 Axios POST；保留 JSON 请求体、15 秒超时、字符串响应解析及非 2xx 响应消息处理。按编译器反馈补齐 Axios 泛型，并将响应类型修正为该版本支持的 `string`。
- 为什么改：按用户要求统一使用项目新增的 Axios 三方库。

验证方式
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功，33 tasks（19 executed，14 up-to-date）；修正后未再出现 Axios 类型错误，保留 ArkData 可能抛异常的既有警告。
- 测试：未执行；本次仅调整网络库调用签名，构建完成且无相关 ViewModel 行为变更。
- 架构：`node scripts/check-arch.js` 退出 0，扫描 1 个模块；`git diff --check` 无输出。
- 页面：未运行设备验证；待在设备上确认注册 / 登录响应及错误提示。

## 2026-12-18 11:56:37 校准 AGENTS 项目信息

修改文件
- `AGENTS.md` 修改，按配置回填显示名、bundleName、版本 / SDK 基线及单模块实际布局。
- `docs/INDEX.md` 新增，初始化模块与已注册页面索引。
- `docs/task-log.md` 新增，初始化任务日志并记录本次只读校准。

变动内容
- 改了什么：记录当前配置事实；确认 `entry` 单模块、`pages/Index` 页面及签名配置列表为空；补建索引与日志。
- 为什么改：执行 `校准项目信息`，同步工程现状与项目约束。
- 待确认：正式产品名、正式 bundleName / AGC 应用、后端接口文档、DevEco Studio 与 compileSdk。`build-profile.json5` 的产品配置引用 `default`，但签名配置列表为空。
- 漂移：`entry/src/main/ets/pages/Index.ets` 使用 V1 `@Component`，与规范要求 V2 不一致；校准流程不修改业务源码。架构脚本当前缺失。

验证方式
- 构建：未执行（校准流程规定只读扫描，不构建）。
- 测试：未执行（校准流程规定不跑测试）。
- 页面：只读确认 `pages/Index` 已在 `main_pages.json` 注册；未启动应用。
- 工具版本：`node -v` 为 `v24.21.0`；当前 PATH 未发现 `hvigorw`、`ohpm`、`hdc`。请在 DevEco 环境运行 `hvigorw --version`、`ohpm -v`、`hdc list targets` 并确认 DevEco Studio / compileSdk。

## 2026-12-18 12:04:29 添加网络及相册读取权限

修改文件
- `entry/src/main/module.json5` 修改，声明 `ohos.permission.INTERNET` 和 `ohos.permission.READ_IMAGEVIDEO`，并限定相册权限使用于 `EntryAbility` 前台。
- `entry/src/main/resources/base/element/string.json` 修改，新增相册读取权限用途说明资源。
- `docs/task-log.md` 修改，追加本次权限配置记录。

变动内容
- 改了什么：在 entry 模块声明网络权限和用户授权的相册媒体读取权限。
- 为什么改：按需求允许应用网络访问并读取相册图片 / 视频。
- 注意：`READ_IMAGEVIDEO` 是受限的用户授权权限，官方推荐普通用户选图场景使用 PhotoViewPicker；当前只添加权限声明，未实现运行时授权流程。

验证方式
- 构建：未执行（当前环境未发现 `hvigorw`；本次为权限与资源配置变更）。
- 测试：未执行（无需用例：仅权限声明与文案资源改动）。
- 架构：未执行（`scripts/check-arch.js` 当前缺失；本次不扩展架构脚本范围）。
- 页面：未运行应用；需在设备确认 `READ_IMAGEVIDEO` 权限申请 / 用户授权流程。

## 2026-12-18 12:08:13 更正：移除相册读取权限

修改文件
- `entry/src/main/module.json5` 修改，移除 `ohos.permission.READ_IMAGEVIDEO` 声明，保留网络权限。
- `entry/src/main/resources/base/element/string.json` 修改，删除对应权限用途文案。
- `docs/task-log.md` 修改，追加权限调整记录。

变动内容
- 改了什么：按用户确认移除受限相册权限；相册选图应通过系统 Picker 获取用户主动选择的图片。
- 为什么改：普通选图场景无需申请广泛相册读取权限。

验证方式
- 构建：未执行（当前环境未发现 `hvigorw`；仅权限声明与文案资源调整）。
- 测试：未执行（无需用例：仅权限声明与文案资源改动）。
- 页面：未运行应用。

## 2026-12-18 12:13:36 补建架构检查脚本

修改文件
- `scripts/check-arch.js` 新增，提供 R1–R6 架构扫描，支持 `entry`、`features/*`、`modules/*` 布局及 `arch-ignore`。
- `docs/task-log.md` 修改，记录脚本自测与真实工程扫描结果。

变动内容
- 改了什么：补建纯 Node 架构检查脚本；覆盖废弃路由、any/unknown、V1 装饰器、字面色值、业务模块互引及页面注册检查。
- 为什么改：按项目 §9 补齐缺失门禁，避免之后无法执行架构检查。

验证方式
- 自测：临时干净工程退出 0；含 R1–R6 违规样例退出 1；无模块工程退出 2，均符合预期。
- 架构：`node scripts/check-arch.js` 退出 1。现有 `entry/src/main/ets/pages/Index.ets` 第 2 行 `@Component`、第 4 行 `@State` 命中 R3；未修改业务页面。
- 构建 / Hypium 测试：未执行（本任务新增 Node 检查脚本，无需构建或新增业务用例）。

## 2026-12-18 12:22:27 修复页面 V1 装饰器

修改文件
- `entry/src/main/ets/pages/Index.ets` 修改，将 `@Component` / `@State` 迁移为 `@ComponentV2` / `@Local`，保留点击状态行为。
- `docs/INDEX.md` 修改，更新索引时间。
- `docs/task-log.md` 修改，追加本次修复记录。

变动内容
- 改了什么：修复架构扫描发现的两处 R3 V1 装饰器违规。
- 为什么改：统一页面状态管理到 V2。

验证方式
- 架构：`node scripts/check-arch.js`，退出 0；扫描 1 个模块。
- 测试：未执行（无对应页面状态用例；本次仅替换等价状态装饰器）。
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功（Hvigor 6.26.8；33/33 tasks）；因未配置 signingConfigs，HAP 未签名。

## 2026-12-18 13:18:33 实现本地演示比价首页

修改文件
- `entry/src/main/ets/pages/Index.ets` 修改，提供搜索入口、演示报价列表与未知词提示。
- `entry/src/main/ets/viewmodel/SearchViewModel.ets` 新增，维护搜索状态并返回三类本地样例商品的四平台模拟报价，按价格升序排列。
- `entry/src/test/SearchViewModel.test.ets` 新增，覆盖搜索词修整、报价排序、未知关键词及样例选择。
- `entry/src/test/List.test.ets` 修改，将 SearchViewModel 用例注册到测试入口。
- `entry/src/main/resources/base/element/color.json` 修改，新增首页语义色彩资源。
- `entry/src/main/resources/base/element/float.json` 修改，新增字体、间距、圆角和控件尺寸资源。
- `entry/src/main/resources/base/element/string.json` 修改，新增首页、搜索与演示说明文案。
- `docs/INDEX.md` 修改，登记比价搜索首页与本地演示数据。
- `docs/task-log.md` 修改，追加本次实现记录。

变动内容
- 改了什么：首页可搜索蓝牙耳机、充电宝、咖啡并展示京东、淘宝、拼多多、抖音商城的模拟报价；其他关键词显示当前演示样例说明。界面明确注明数据非实时。
- 为什么改：先提供可演示的比价交互模型；当前工程没有平台授权 API 或后端接口文档，不能声称获取实时商品价格。

验证方式
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功，33 tasks（26 executed，7 up-to-date）。
- 测试：`hvigorw test -p module=entry -p coverage=false --no-daemon` 编译测试代码后停在 `Darwin` 阶段，等待约 70 秒后中止；Hypium 未生成 `Tests run / Failure / Error / Pass / Ignore` 报告，因此结果未执行确认，不能记为通过。新增 3 个用例：搜索修整与价格升序、未知关键词空结果、选择咖啡样例。
- 架构：`node scripts/check-arch.js` 退出 0，扫描 1 个模块；资源 JSON 解析通过；`git diff --check` 无输出。
- 页面：未在设备运行；待验证样例搜索、价格升序展示及非样例词空态。

## 2026-12-18 14:13:16 将比价原型改为本地对话记账

修改文件
- `entry/src/main/ets/pages/Index.ets` 修改，以聊天形式接收消费描述并显示今日支出。
- `entry/src/main/ets/viewmodel/SearchViewModel.ets` 删除，移除比价演示状态。
- `entry/src/main/ets/viewmodel/ExpenseChatViewModel.ets` 新增，协调解析、保存、确认回复和历史恢复。
- `entry/src/main/ets/model/ExpenseRecord.ets` 新增，定义草稿、持久化记录和聊天消息。
- `entry/src/main/ets/model/ExpenseParser.ets` 新增，解析金额、事项、分类及今天 / 昨天日期。
- `entry/src/main/ets/model/ExpenseRepository.ets` 新增，使用加密 ArkData RDB 保存和读取账目。
- `entry/src/test/SearchViewModel.test.ets` 删除；`entry/src/test/ExpenseChatViewModel.test.ets` 新增并由 `entry/src/test/List.test.ets` 注册；`entry/src/test/LocalUnit.test.ets` 新增解析用例。
- `entry/src/main/resources/base/element/color.json`、`entry/src/main/resources/base/element/float.json`、`entry/src/main/resources/base/element/string.json` 修改，提供记账对话所需语义资源。
- `entry/src/main/module.json5` 修改，移除不再需要的互联网权限。
- `docs/INDEX.md` 修改登记新页面与本地账本；`docs/tasks/local-expense-ledger.md` 新增任务拆解表；`docs/task-log.md` 追加本次记录。

变动内容
- 改了什么：用户可发送“今天午饭吃了牛肉面，花了 28 元”，应用提取事项、金额、分类与日期，存到本机加密关系数据库，并回复识别结果；打开应用时恢复最近 100 条记录并计算今日支出。未知金额只提示补充，不写入账本。
- 为什么改：按需求将应用从比价演示转成离线优先的自然语言对话记账原型。当前文本解析完全本地运行，不调用 AI 或网络服务。
- 任务拆解：`docs/tasks/local-expense-ledger.md`。

验证方式
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功，33 tasks（19 executed，14 up-to-date）；ArkTS 编译器提示 ArkData 调用可能抛异常，调用端已捕获。
- 测试：新增 4 个行为用例（提取消费事项 / 金额 / 分类及昨天日期；无金额不解析；Fake Repository 保存并更新今日合计；无金额消息不落库）。`hvigorw test -p module=entry -p coverage=false --no-daemon` 编译单测后停在 `Darwin`，等待 40 秒后中止，未得到 Hypium 统计；`hvigorw onDeviceTest -p module=entry -p coverage=false --no-daemon` 在设备连接阶段报 `Connect server failed`，未执行用例。设备状态按 §8.2 记为无可用测试设备。
- 架构：`node scripts/check-arch.js` 退出 0，扫描 1 个模块；资源 JSON 解析与 `git diff --check` 通过。
- 页面：待设备验证 ArkData 首次建库、重启恢复与聊天交互。

## 2026-12-18 14:59:47 增加记账与我的双模块

修改文件
- `entry/src/main/ets/pages/Index.ets` 修改，加入“记账 / 我的”底部模块切换。
- `entry/src/main/ets/view/MyPage.ets` 新增，展示用户资料、等级、设置、清理缓存和退出登录入口。
- `entry/src/main/ets/viewmodel/MyViewModel.ets` 新增，提供本地演示昵称、头像标识和等级。
- `entry/src/main/ets/viewmodel/ExpenseChatViewModel.ets` 修改，清理当前内存中的聊天展示缓存而保留账目。
- `entry/src/test/ExpenseChatViewModel.test.ets` 修改，新增清理展示缓存后本地账目仍保留的用例。
- `entry/src/main/resources/base/element/color.json`、`entry/src/main/resources/base/element/float.json`、`entry/src/main/resources/base/element/string.json` 修改，新增个人中心及确认弹窗资源。
- `docs/INDEX.md` 修改，更新首页 ViewModel 索引；`docs/tasks/my-account-module.md` 新增拆解表；`docs/task-log.md` 追加本记录。

变动内容
- 改了什么：应用底部可切换“记账”和“我的”。个人中心展示本地演示头像标识、昵称与 Lv.1 等级，并提供设置页、清理临时对话展示缓存和退出登录入口；清理后对话区为空，数据库账目与今日合计保留。
- 为什么改：按需求将应用组织为对话主模块与个人中心模块。
- 行为边界：清理缓存不会删除加密账本；退出登录入口说明当前版本未接入账号会话，因此不会伪造退出操作。资料与等级目前为本地演示值，尚未连接用户服务。
- 任务拆解：`docs/tasks/my-account-module.md`。

验证方式
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功，33 tasks（18 executed，15 up-to-date）；ArkTS 提示 ArkData / 对话框 Promise 可能抛异常。
- 测试：新增 1 个用例 `clears chat presentation without deleting expense records`；`hvigorw test -p module=entry -p coverage=false --no-daemon` 已编译测试代码，但停在 `Darwin` 阶段约 40 秒后中止，未得到 Hypium 统计，不能认定通过；on-device 用例未运行（无可用设备）。
- 架构：`node scripts/check-arch.js` 退出 0，扫描 1 个模块；三份资源 JSON 解析通过；`git diff --check` 无输出。
- 页面：未在设备运行；待验证双模块切换、设置页、清缓存后账目仍保留及退出提示。

## 2026-12-18 15:32:06 增加本地登录注册并调整底部导航

修改文件
- `entry/src/main/ets/model/AuthRepository.ets` 新增，使用加密 ArkData 数据库保存本地账户、PBKDF2 密码派生值及持久化登录会话。
- `entry/src/main/ets/viewmodel/AuthViewModel.ets` 新增，处理启动会话恢复、登录注册校验、错误状态与退出登录。
- `entry/src/main/ets/view/AuthPage.ets` 新增，提供登录与注册表单切换。
- `entry/src/main/ets/pages/Index.ets` 修改，启动时检查登录状态并控制进入首页；底部导航调整为全宽白底、图标与标签、顶部细分割线。
- `entry/src/main/ets/view/MyPage.ets` 修改，退出登录确认后清除本地会话。
- `entry/src/main/resources/base/element/float.json`、`entry/src/main/resources/base/element/string.json` 修改，增加认证文案与导航尺寸资源。
- `entry/src/test/AuthViewModel.test.ets` 新增，覆盖会话恢复、注册及错误凭据拒绝；`entry/src/test/List.test.ets` 修改并注册用例。
- `docs/INDEX.md` 修改，登记认证 ViewModel 与本地认证仓库；`docs/tasks/local-auth-pages.md` 新增任务拆解表；`docs/task-log.md` 追加本记录。

变动内容
- 改了什么：首次启动进入登录页；已有本地会话直接进入记账首页；未注册用户可切换注册，成功后持久化会话；“我的”模块退出登录后，下次启动重新要求登录。账户库启用 S4 加密，密码以随机盐 + PBKDF2 派生值保存，不存明文密码。
- 为什么改：按需求加入启动登录检测、登录和注册，并根据参考图优化底部双模块导航。
- 行为边界：当前为单设备本地演示认证，不连接账号服务器；不能跨设备同步或验证邮箱所有权，正式上线应接入受信任的服务端认证。SDK 提示 CryptoFramework 的随机数 / KDF 系统能力不一定适用于所有设备，需真机确认。
- 任务拆解：`docs/tasks/local-auth-pages.md`。

验证方式
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功，33 tasks（20 executed，13 up-to-date）；ArkTS 对 ArkData / CryptoFramework 调用提示可能抛异常，CryptoFramework 随机数及 KDF 提示设备能力不全。
- 测试：新增 3 个用例 `restores the saved sign-in session on startup`、`registers and signs in a local account`、`rejects invalid credentials without signing in`；`hvigorw test -p module=entry -p coverage=false --no-daemon` 完成测试编译后停在 `Darwin` 阶段约 40 秒，中止时未生成 Hypium 统计，因此未执行确认、不得记为通过。
- 架构：`node scripts/check-arch.js` 退出 0，扫描 1 个模块；资源 JSON 解析通过；`git diff --check` 无输出。
- 页面：未在设备运行；待验证首次注册、重启恢复会话、错误密码反馈、退出后重新登录和底部导航视觉。

## 2026-12-18 15:39:06 接入服务端注册与登录

修改文件
- `entry/src/main/ets/model/AuthRepository.ets` 修改，使用 HTTP POST 接入注册和登录端点，并在加密 ArkData 数据库保存 JWT 会话。
- `entry/src/main/ets/viewmodel/AuthViewModel.ets` 修改，增加必填用户名、邮箱校验、认证请求状态与成功 / 错误反馈。
- `entry/src/main/ets/view/AuthPage.ets` 修改，注册时展示必填用户名和邮箱字段，登录时使用用户名或邮箱。
- `entry/src/main/module.json5` 修改，声明 `ohos.permission.INTERNET`。
- `entry/src/main/resources/base/element/string.json` 修改，增加认证表单标签并更新服务端账户文案。
- `entry/src/test/AuthViewModel.test.ets` 修改，覆盖邮箱必填及认证状态；`entry/src/test/List.test.ets` 保持注册该测试入口。
- `docs/INDEX.md` 修改，更新认证仓库索引。

变动内容
- 改了什么：注册向 `/api/auth/register` 发送 `username`、`email`、`password`；登录向 `/api/auth/login` 发送 `usernameOrEmail`、`password`。成功后保存服务端 JWT，注册响应未含 token 时提示用户转去登录；退出登录清除本机会话。
- 为什么改：将原本只在本机校验的登录注册流程接入用户提供的服务端接口；注册邮箱为必填项。
- 接口约定：登录字段 `usernameOrEmail` 及响应字段 `success/message/token` 按当前对话提供的信息推定，需与服务端 DTO / 实际响应核对；如字段不同需同步调整。
- 安全边界：当前按用户确认使用 HTTP，密码与 token 会以明文经过网络链路；仅可用于测试账号，正式使用前应改为 HTTPS。

验证方式
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功，33 tasks（27 executed，6 up-to-date）；ArkTS 输出 ArkData 调用可能抛异常的既有 / 同类警告。
- 架构：`node scripts/check-arch.js` 退出 0，扫描 1 个模块；`git diff --check` 无输出。
- 测试：`hvigorw test -p module=entry -p coverage=false --no-daemon` 编译测试代码后停在 `Darwin` 阶段，等待约 45 秒后中断；Hypium 未产生 `Tests run / Failure / Error / Pass / Ignore`，因此未执行确认。新增用例：`requires email during registration`；更新用例：`registers and signs in an account with required email`。
- 页面：未连接设备验证；待在设备上确认服务端实际字段 / 响应、注册成功及错误提示、登录后进入首页、重启恢复会话与退出登录。

## 2026-12-18 15:41:32 校准 AGENTS 项目信息

修改文件
- `AGENTS.md` 修改，确认产品名“轻记账”、正式包名 `com.chang.testmd`、当前单 `entry` 模块策略及后端现状；回填已从工程配置确认的 SDK / 应用版本信息，保留无法由仓库确认的本机版本占位，并记录路由规范与源码现状漂移。
- `docs/INDEX.md` 修改，按累计索引格式登记现有模块、页面与数据入口；更新认证仓库名称 / 生命周期，并记录路由及接口文档现状。
- `docs/task-log.md` 修改，追加本次校准记录。

变动内容
- 改了什么：按只读扫描及用户确认校准 §0、§3 与全局索引；确认单模块暂时维持，用户确认没有正式后端接口文档。扫描发现认证代码已实现 HTTP 注册 / 登录，接口契约缺乏权威来源；不在校准任务中改业务代码。AGC 上架计划暂未确认。
- 为什么改：用户请求“校准项目”，并确认产品名、包名、模块策略、后端文档状态及路由漂移处理。
- 保留项：DevEco Studio、hvigor、ohpm、Node 版本需用户在本机执行 `hvigorw --version`、`ohpm -v`、`node -v` 后回填；compileSdk 配置未提供。签名配置只记录存在性，不读取或记录签名敏感信息。

验证方式
- 构建：未执行；本任务按 §13 只读扫描校准，不构建。
- 测试：未执行；本任务按 §13 只读扫描校准，不运行测试。
- 页面：未验证；本次未修改业务源码。
- 架构：未运行；本任务按 §13 不执行代码门禁；已记录 Navigation / NavPathStack 规范与当前源码不一致，待另行决定是否修复。

## 2026-12-18 15:51:04 持久化登录接口完整响应

修改文件
- `entry/src/main/ets/model/AuthRepository.ets` 修改，登录成功时将原始响应 JSON 与 JWT、账号标识一起保存至加密 ArkData 数据库；退出登录时同步清除响应缓存。
- `entry/src/test/AuthViewModel.test.ets` 修改，Fake 认证结果补齐响应 JSON 字段。
- `docs/task-log.md` 追加本记录。

变动内容
- 改了什么：新增 `remote_auth_payload` 持久化表保存服务端完整响应 JSON，避免仅保留 token 丢失其它服务端返回字段；认证会话仍保存在 S4 加密数据库。
- 为什么改：按用户补充要求，在登录成功后将接口返回数据保存到本地。

验证方式
- 构建：`DEVECO_SDK_HOME=/Applications/DevEco-Studio.app/Contents/sdk /Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon` 成功，33 tasks（17 executed，16 up-to-date）。
- 测试：`hvigorw test -p module=entry -p coverage=false --no-daemon` 的 `UnitTestArkTS` 编译完成，Runner 停在 `Darwin` 阶段约 40 秒后中断；Hypium 未产生统计，未执行确认。
- 页面：未运行设备验证；登录响应持久化路径经构建确认，数据库读写行为仍待真机联调。
