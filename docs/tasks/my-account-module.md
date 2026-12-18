# 我的模块

- 发起时间：2026-12-18 14:41:40
- 目标：在对话记账之外提供“我的”模块，展示本地演示资料并提供设置、缓存清理和退出登录入口。

## 功能拆解
| # | 子任务 | 涉及文件 | 完成标准 | 状态 | 完成时间 |
|---|---|---|---|---|---|
| 1 | 增加底部双模块切换 | `entry/src/main/ets/pages/Index.ets` | 对话记账与我的页面可切换 | ✅ 完成 | 2026-12-18 14:41:40 |
| 2 | 展示头像、昵称和等级 | `entry/src/main/ets/view/MyPage.ets`、`entry/src/main/ets/viewmodel/MyViewModel.ets` | 展示本地演示用户资料 | ✅ 完成 | 2026-12-18 14:41:40 |
| 3 | 提供设置、清缓存和退出入口 | `entry/src/main/ets/view/MyPage.ets`、`ExpenseChatViewModel.ets` | 清理临时对话缓存但保留账目；退出登录如实提示未接入账号 | ✅ 完成 | 2026-12-18 14:41:40 |
| 4 | 更新测试与项目文档 | `entry/src/test/ExpenseChatViewModel.test.ets`、`docs/INDEX.md`、`docs/task-log.md` | 测试覆盖缓存保留账目，文档登记模块变更 | ✅ 完成 | 2026-12-18 14:41:40 |

## 阻塞与跳过
- 无
