# MyApplication — 校园智慧生活 APP（HarmonyOS NEXT）

基于 HarmonyOS NEXT（API 24 / 6.1.1）的学生端应用，采用 **多模块（HAR）分层架构**：
公共基础模块 `common` 下沉可复用能力，业务按领域拆分为 `features/*` 模块，
`entry` 作为 HAP 入口只保留 Ability、主框架页与路由注册壳。

## 一、目录结构

```
MyApplication/
├── AppScope/                       # 应用级配置与资源（包名、版本、图标、标签）
├── common/                         # 公共基础模块（HAR，包名 @campus/common）
│   └── src/main/ets/
│       ├── components/             # 公共 UI 组件（BackButton / GlassTabBar / SegmentedTabBar）
│       ├── constants/              # 常量与枚举（AppConstants / ColorConstants / RouteConstants）
│       ├── database/               # 本地存储封装（PreferencesUtil）
│       ├── models/                 # 数据模型（CampusCard / Course / LostFound / News / QuickEntry / User）
│       ├── network/                # 网络请求封装（ApiConfig / HttpClient + api/*）
│       ├── router/                 # 路由管理（AppRouter）
│       ├── services/               # 公共服务（MockDataInitializer + mock 种子数据）
│       ├── utils/                  # 工具函数（CommonUtil / DateUtil / DebounceUtil / Logger）
│       ├── viewmodel/              # 公共状态管理（预留，暂无共享状态）
│       └── index.ets               # 统一导出（barrel）
├── features/                       # 业务功能模块（每个子目录均为一个 HAR）
│   ├── auth/                       # 认证登录：欢迎页 / 登录 / 首次登录强制改密
│   ├── home/                       # 首页：校园卡概览 / 今日课程 / 快捷入口 / 资讯预览
│   ├── news/                       # 校园资讯：列表 / 详情
│   ├── schedule/                   # 课表：周课表 / 课程详情 / 添加课程
│   ├── card/                       # 校园卡：卡面余额 / 充值 / 消费记录
│   ├── lostfound/                  # 失物招领：列表 / 详情 / 发布 / 我的发布
│   ├── profile/                    # 个人中心：资料展示 / 编辑资料
│   ├── settings/                   # 设置：通用设置 / 账号绑定
│   ├── academics/                  # 教务学习：成绩 / 考试 / 学习 / 图书馆 / 校历
│   └── campus/                     # 校园生活：活动 / 社团 / 广场 / 消息
├── entry/                          # 应用入口模块（HAP）
│   └── src/main/ets/
│       ├── entryability/           # EntryAbility
│       └── pages/                  # Index 主框架页 + 各业务路由壳
├── build-profile.json5             # 项目级构建配置（modules 列表）
├── oh-package.json5                # 项目级依赖配置
├── hvigorfile.ts                   # 项目级构建脚本
└── .gitignore
```

## 二、模块依赖规则

```
entry (HAP)  ──►  features/* (HAR)  ──►  common (HAR)
```

- `entry` 依赖全部 `features/*` 与 `common`；
- 每个 `features/*` 只依赖 `common`，**业务模块之间禁止互相依赖**；
- 跨模块引用一律走包名 `@campus/common`、`@campus/feature-xxx`，不写跨模块相对路径。

## 三、关于 entry 下的「路由壳」

`@ohos.router` 的跳转目标必须登记在 **本模块** 的 `main_pages.json` 中；而 HAR 模块的
`module.json5` 不允许声明 `pages` 字段（DevEco 的 module schema 对 `type: "har"` 的白名单
中不含 `pages`，只支持 Navigation 的 `routerMap`）。因此：

- **页面的真实实现放在 `features/*/src/main/ets/pages/`**；
- `entry` 侧保留一个极薄的 `@Entry` 路由壳（同路径、同名），内部渲染 feature 模块导出的页面组件，
  用于在 `main_pages.json` 中注册路由路径。

这样既满足模块化拆分，又保持 `router.pushUrl({ url: 'pages/card/CardPage' })` 等既有跳转路径
**完全不变**，无需改动各页面内的路由调用。

> 如果后续把路由统一改造为 `Navigation` + `NavPathStack`（`routerMap` 动态路由），
> 则可以把页面直接下沉到 feature 模块、去掉 entry 侧的路由壳。

## 四、构建

用 DevEco Studio 打开本目录即可；命令行构建：

```bash
hvigorw assembleHap -p product=default --no-daemon
```

产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`
