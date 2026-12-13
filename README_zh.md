# SendProxy Manager（中文说明）

本项目是 Afronanny 的 [SendProxy Manager 扩展](https://forums.alliedmods.net/showthread.php?t=169795) 的分支。

支持 **Counter-Strike: Source (css)**、**Day of Defeat: Source (dods)**、
**Half-Life 2: Deathmatch (hl2dm)**，支持 **Windows / Linux**、**32 位 / 64 位**，
并兼容 **SourceMod 1.12 / 1.13** 与 **Metamod:Source 1.12 / 2.0**。

## 主要改动

* 移除了失效的自动更新器。
* 添加 AMBuild 构建脚本（x86 + x64，css + dods + hl2dm）。
* 实体销毁改由 SDKHooks 处理，不再依赖 gamedata。
* 修复 gamerules 反钩子误用另一个钩子数组的问题。
* 修复实体销毁/客户端断开时遍历删除元素跳过下一项的问题。
* 对 edict / ServerClass 做空指针检查，字符串代理强制结尾。
* `sv_parallel_packentities` 不存在时只警告，不再导致加载失败。
* GitHub Actions 构建并按游戏 / SourceMod 版本发布安装包。
* **gamedata 是可选的**：扩展大多数时候不依赖它（见下文）。

## 安装

把发布包的内容复制到服务器的 `addons/` 目录：

```
addons/sourcemod/extensions/sendproxy.ext.2.<game>.dll|.so       # 32 位
addons/sourcemod/extensions/x64/sendproxy.ext.2.<game>.dll|.so   # 64 位
addons/sourcemod/extensions/sendproxy.autoload
addons/sourcemod/scripting/include/sendproxy.inc
```

`sendproxy.autoload` 是零字节文件，SourceMod 会自动加载扩展；如需手动控制加载，删除它即可。

## gamedata（可选）

`gamedata/sendproxy.txt` **不是必需的**。扩展大多数时候不依赖 gamedata：
实体销毁通过 SDKHooks 的 `OnEntityDestroyed` 回调处理，而不是通过
`UpdateOnRemove` 偏移。这个文件只是为了兼容期望它的插件/工具，以及为
gamerules 钩子提供 `GameRulesProxy` 类名。

即使没有这个文件，扩展也会回退到 `sdktools.games`，再回退到按编译目标
内置的类名，因此仍可正常加载和工作。

文件内 `UpdateOnRemove` 的 windows / windows64 / linux / linux64 数值已用
当前 css / dods / hl2dm 服务端二进制核实；csgo / tf 沿用原版数值，未验证。

## 本地构建

依赖（放在仓库旁的 `deps/` 目录，或通过 `SM_PATH`、`MMS_PATH`、`HL2_ROOT` 指定路径）：

* `sourcemod`（1.12 用 `1.12-dev`，1.13 用 `master`）
* `mmsource`（1.12 用 `1.12-dev`，2.0 用 `master`）
* `hl2sdk-css`、`hl2sdk-dods`、`hl2sdk-hl2dm`（分支分别为 `css`、`dods`、`hl2dm`）
* Python 3 + `ambuild`

然后执行：

```
build.bat          # Windows（cmd）
./build.sh         # Linux
```

两个脚本都会一次性构建 x86 与 x64，并把结果汇总到 `dist/`。设置
`SENDPROXY_SDKS`（例如 `css,dods`）可只构建部分游戏。64 位二进制放在
`extensions/x64/`，这是 SourceMod 在 64 位服务器上查找的位置。

只构建单一架构时，使用 `extension/configure.py --arch=x86|x64`，然后在构建目录执行 `ambuild`。

## CI 与发布

CI 构建四种组合（Windows / Linux × SM 1.12 / 1.13）。推送 `v*` 标签时发布：

* `SendProxy-<版本>-css-sm1.12-windows.zip` / `...-linux.zip`
* `SendProxy-<版本>-dods-sm1.12-windows.zip` / `...-linux.zip`
* `SendProxy-<版本>-hl2dm-sm1.12-windows.zip` / `...-linux.zip`
* 同样的六个 `sm1.13` 包
* 源码包
