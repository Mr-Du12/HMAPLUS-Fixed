# HMAPLUS-Fixed 仓库规范

单人维护的 Android 模块仓库（KernelSU / Magisk）。目标：版本可追溯、包名不打架、日志能看懂、发布不手滑。

## 1. 分支与提交

- 只保留 `main`，所有改动直接提交，不建 dev / feature 分支。
- 禁止 `git push --force` 到 `main`。
- commit message 一行中文，动词开头，说清"改了什么"：
  - ✅ `新增目录白名单页`
  - ✅ `修复白名单页显示全量应用`
  - ✅ `删除 UID 过滤功能`
  - ❌ `update` / `修改一下` / `fix`
- 一次提交只做一件事，别把"改版本号 + 改功能 + 打包"混在一起。

## 2. 版本号

- 格式：`V<major>.<minor>`，两位小数，如 `V1.80`。
- 递增规则：
  - 新功能：`minor + 0.1`（`1.80` → `1.90`）
  - 仅修 bug：`minor + 0.01`（`1.80` → `1.81`）
- `versionCode` 每次构建都 `+1`，不复用、不回退。
- 版本号只在 `module.prop` 里维护；tag、包名、日志、`update.json` 全部跟它对齐。

## 3. 打包与产物

- 包名固定：`HMAPLUS-Fixed-V<version>-Module.zip`，例如 `HMAPLUS-Fixed-V1.80-Module.zip`。
- 不再加主题/临时后缀（`-NewUI`、`-HideUninstalled`、`-Fix2` 这类一律不用）。
- 同一版本多次调试：改 `versionCode` 重新打包，不发布。
- 打包产物不进仓库：`.gitignore` 挡掉 `*.zip`，只挂 GitHub Releases。
- 发布资产就是那个 zip，链接给 Releases 下载地址，不放网盘以外的临时路径。

## 4. Tag 与 Release

- tag：`v1.80`（全小写，去掉 `module.prop` 里的 `V` 前缀）。
- Release 标题：`V1.80`，和 tag 对应。
- Release 正文：取 `changelog.md` 中该版本的段落，不另写一份。
- 发布顺序（固定流程）：
  1. 改 `module.prop` 的 `version` / `versionCode`
  2. 打包
  3. 冒烟检查（见第 7 节）
  4. 写 `changelog.md` 草案，交本人确认
  5. 确认后才打 tag、发 Release、更新 `update.json`

## 5. 更新日志（简约）

- 结构：一句话概述 + 分类清单，分类固定为 **新增 / 修复 / 优化**，空分类不写。
- 每条一句话，整段不超过 6 条。
- 只写用户能感知的变化；内部重构不写，除非影响使用行为。
- 必须本人确认后才发布：不得自行补全、改写、润色用户提供的日志文本。
- 新版本追加到 `changelog.md` 最上方，旧版本不删不改。

示例：

```markdown
## V1.81

修好白名单页显示全量应用的问题，清理范围设置更名并重做界面。

### 修复
- 目录白名单页只列 HMA 黑名单应用，不再混入无关应用

### 优化
- 清理范围改为目录白名单，去掉用不到的三项开关
```

## 6. 文件与目录命名

- 模块根脚本全小写，维持现状：`service.sh`、`clean.sh`、`appinfo.sh`、`customize.sh`、`uninstall.sh`、`action.sh`。
- WebUI 资源在 `webroot/`：页面统一 `index.html`，数据文件按现有习惯命名为 `<用途>_<范围>.json`（如 `WhiteList_web.json`、`scope_skip.json`），不新造风格。
- 运行期数据分两处：`webroot/`（WebUI 可读）与 `/data/adb/HMAPLUS/`（持久化，升级不丢），文件名两处保持一致。
- 日志文件固定 `hmaplusa_log.txt`，路径不随意改，文档里同步说明。

## 7. 提交前检查（必须）

- `sh -n` 跑一遍所有 `.sh`。
- 页面 JS 抽出来 `node --check`。
- HTML 标签配平、无重复 id。
- 动了清理逻辑：用 `/tmp` 假目录模拟跑一遍 `clean.sh full` / `pkg`，确认白名单和目录白名单都生效。
- 更新 `changelog.md`，确认版本号三处一致（`module.prop`、包名、tag）。

## 8. 禁止事项

- 不擅自发布、不擅自推 tag、不擅自改已有 Release。
- 不擅自"补全"或改写用户提供的更新日志文本。
- 不把 zip、日志、本地缓存提交进仓库。
- 不在同一版本号上重复发布不同内容的包。
