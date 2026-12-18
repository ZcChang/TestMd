# 轻记账 · 全局索引

更新时间：2026-12-18 16:52:33

> 已删除、废弃、改名的条目不物理删除；通过状态和备注保留追溯关系。详细改动过程见 `task-log.md`。

## 模块
| 模块 | 路径 | 职责 | 状态 | 首次记录 | 最近变更 | 备注 |
|---|---|---|---|---|---|---|
| entry | `entry/` | HarmonyOS 应用入口、对话记账、认证与个人中心 | 🟡 进行中 | - | 2026-12-18 15:41:32 | 单模块布局（暂定） |

## 页面与路由
| 页面 | 路由名 | 文件 | ViewModel | 状态 | 首次记录 | 最近变更 | 备注 |
|---|---|---|---|---|---|---|---|
| 对话记账首页 | `pages/Index` | `entry/src/main/ets/pages/Index.ets` | `AuthViewModel`、`ExpenseChatViewModel`、`MyViewModel` | 🟡 进行中 | - | 2026-12-18 15:41:32 | 页面由 `main_pages.json` 注册；源码暂未使用 Navigation / NavPathStack，见 task-log 2026-12-18 15:41:32 |

## 数据
| 仓库 / 接口 | 所在模块 | 对应后端域 | 状态 | 首次记录 | 最近变更 | 备注 |
|---|---|---|---|---|---|---|
| `ExpenseRepositoryPort` / `RdbExpenseRepository` | `entry` | 本地 ArkData 账本 | 🟡 进行中 | - | 2026-12-18 15:41:32 | - |
| `AuthRepositoryPort` / `HttpAuthRepository` | `entry` | Axios 服务端注册登录及本机加密 JWT 会话 | 🔁 已改名/迁移 | - | 2026-12-18 16:52:33 | 使用 `@ohos/axios`；原实现名 `LocalAuthRepository`；无正式接口文档，字段与端点待核对，见 task-log 2026-12-18 15:39:06 |
