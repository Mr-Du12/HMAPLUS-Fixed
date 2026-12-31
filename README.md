<div align="center">

# HMAPLUS-Fixed

### Hide My Applist 增强版 · 黑名单残留清理（WebUI 配置中心）

[![STAR](https://img.shields.io/github/stars/Mr-Du12/HMAPLUS-Fixed?style=flat&logo=github)](https://github.com/Mr-Du12/HMAPLUS-Fixed/stargazers)
[![FORK](https://img.shields.io/github/forks/Mr-Du12/HMAPLUS-Fixed?style=flat&logo=greasyfork&color=%2394E61A)](https://github.com/Mr-Du12/HMAPLUS-Fixed/forks)
[![RELEASE](https://img.shields.io/github/v/release/Mr-Du12/HMAPLUS-Fixed?style=flat&logo=android&color=3399ff)](https://github.com/Mr-Du12/HMAPLUS-Fixed/releases/latest)
[![DOWNLOAD](https://img.shields.io/github/downloads/Mr-Du12/HMAPLUS-Fixed/total?style=flat&color=FF4500)](https://github.com/Mr-Du12/HMAPLUS-Fixed/releases/latest)

</div>

#####

一个更省心的 [Hide My Applist](https://github.com/Dr-TSNG/Hide-My-Applist)（HMA）配套 Root 模块：自动读取 HMA 黑名单配置，清理黑名单应用残留在 `Android/data`、`Android/obb`、`Android/media` 下的目录；勾选指定应用后，它每次冷启动都会触发一次全量清理。自带图形化 WebUI 配置中心，支持 Magisk / KernelSU / APatch。

#####

这个项目的初衷是解决以下问题：

- HMA 只管“隐藏应用”，风险应用路径又可能被部分检测手段扫到；
- 旧版清理方式要手动跑脚本、翻日志，有没有清掉、清了多少全靠猜，对新手极不友好；
- 手动删除残留容易误删重要应用数据，缺少一个能和 HMA 黑名单联动、又带白名单保护的自动化清理工具；
- 想只清 `obb` 保留 `data` 这类细粒度需求，传统方案只能一刀切。

## 本项目的主要内容

- 读取 HMA `config.json` 中的黑名单（`isWhitelist:false` 分组），清理其 data / obb / media 残留目录；
- WebUI 双视图：「目录清理」管理白名单与名单，「自动清理」选择冷启动触发清理的应用；
- 应用级白名单：命中白名单的应用整体跳过清理（默认保护 MT 管理器）；
- 目录级白名单（实验）：data / obb / media 各自维护一份包名名单，只有被勾选的目录会保留，其余照常清理；
- 白名单、自动清理名单、目录白名单统一持久化到 `/data/adb/HMAPLUS/`，升级模块不丢配置；
- 配置一键导出 / 导入，换机可直接搬。

## 已实现：

### 目录清理

- [x] 图形化 WebUI，首页实时显示进程 PID、黑名单数、白名单数、累计清理项数
- [x] 原生应用图标 / 名称 / 包名列表，支持模糊搜索与全部 / 黑名单 / 白名单筛选
- [x] 勾选白名单后点击「保存并清理」即时生效，无需重启手机
- [x] 清理黑名单应用的 `Android/data`、`obb`、`media` 残留目录
- [x] 支持 `action.sh` 手动一键清理，管理器内可直接看到执行结果
- [x] 累计清理数量持久化，重启不丢失
- [x] 白名单保护，默认内置保护 `bin.mt.plus`（MT 管理器）

### 自动清理

- [x] 监听应用启动事件（`am_proc_start` / `am_proc_died` 事件轮询，2 秒一轮）
- [x] 勾选的应用每次冷启动触发一次全量清理；划掉后台再次打开会再清理一次
- [x] 只认主进程，`:子进程` 启停不触发，避免运行中反复清理
- [x] 单实例锁 + 队列，清理并发时不会互相踩

### 目录白名单（实验）

- [x] data / obb / media 三项分别维护包名名单
- [x] 名单内应用只跳过对应目录，其余目录照常清理
- [x] 页内可从黑名单应用中勾选，也可手动输入包名

### WebUI 与日志

- [x] 右上角「更多」菜单：主题切换 / 运行日志 / 目录白名单 / 更新 / 配置备份 / 关于 / 打赏
- [x] 三套主题：浅色、深色、Linear
- [x] 运行日志按 `[时间] [级别] [来源]` 展示，错误标红，支持长按复制日志路径
- [x] 配置文件导出 / 导入（`/sdcard/Download/HMAPLUS-config.json`）

### 兼容性

- [x] 兼容 Magisk / KernelSU / APatch
- [x] 升级模块不重置名单（配置存于 `/data/adb/HMAPLUS/`）
- [x] 卸载时清理历史版本遗留的 UID 内核模块与守护进程

## 待实现：

- [ ] 残留目录扫描结果预览（先看后清，更稳妥）
- [ ] 清理记录明细导出
- 更多功能与细节优化……

#####

## ⬇️ 下载

👉 [前往 Releases 下载最新模块包](https://github.com/Mr-Du12/HMAPLUS-Fixed/releases/latest)

## 📲 安装与使用

1. 下载 Releases Assets 中的模块 ZIP 包（`HMAPLUS-Fixed-V<版本>-Module.zip`）；
2. 在 Magisk / KernelSU / APatch 管理器中刷入模块，重启后生效；
3. 确保已安装 [Hide My Applist](https://github.com/Dr-TSNG/Hide-My-Applist) 本体，并在 App 内保存过至少一次配置（模块靠读取 HMA 的 `config.json` 工作）；
4. 在支持 WebUI 的管理器（KernelSU / APatch 管理器，或 Magisk 搭配 [KsuWebUI](https://github.com/5ec1cff/KsuWebUI)）中打开模块详情页，点「打开 WebUI」进入配置中心；
5. 「目录清理」页把重要应用加入白名单并保存；「自动清理」页勾选需要冷启动触发清理的应用；
6. 需要更细粒度控制时，进入「更多 → 目录白名单」，给对应目录单独指定要保留的包名。

## ⚠️ 注意事项

- 本模块清理的是黑名单应用在**外部存储**（`Android/data`、`obb`、`media`）下的目录，不会卸载应用，也不碰 `/data/data` 应用私有数据；
- 清理动作不可恢复，重要应用请务必在 WebUI 白名单中勾选保护；
- 「保存并清理」会立刻执行一次清理，不需要二次确认，操作前请确认名单；
- 历史版本内置的 UID 内核隐藏功能已移除，升级后不会再加载 `fgetpriority`；
- 本模块与 Hide My Applist 官方无直接关系，属于第三方增强清理辅助模块，使用中遇到问题请在本仓库 Issues 反馈。

## 仓库结构

```
build/HMAPLUS/      模块源码（刷入包内容）
.github/workflows/  tag 推送时自动构建并上传 Release 资产
changelog.md        累计更新日志
update.json         模块内更新检查指向的文件
```

## 特别鸣谢

原模块来自酷安 @小石不会搞机。历史版本曾集成 fgetpriority 内核模块，现已移除。
