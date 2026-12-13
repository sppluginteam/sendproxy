# SendProxy Manager

Fork of Afronanny's [SendProxy Manager extension](https://forums.alliedmods.net/showthread.php?t=169795).

This fork builds for **Counter-Strike: Source**, **Day of Defeat: Source** and
**Half-Life 2: Deathmatch**, on **Windows and Linux**, in both **32-bit and
64-bit** flavours, against **SourceMod 1.12 / 1.13** and **Metamod:Source
1.12 / 2.0**.

## Changes

* Removed the broken auto-updater.
* Added AMBuild scripts (x86 + x64, css + dods + hl2dm).
* Uses SDKHooks instead of gamedata for entity destruction tracking.
* Fixed gamerules proxy unhook using the wrong hook array.
* Fixed iteration while unhooking on entity death/client disconnect.
* Null-safe edict/ServerClass lookups and null-terminated string proxies.
* `sv_parallel_packentities` is now optional (older mods do not have it).
* GitHub Actions builds and publishes per-game / per-SM-version packages.
* Gamedata is optional: the extension works without it most of the time.

## Install

Copy the contents of a release zip into the server's `addons/` directory:

```
addons/sourcemod/extensions/sendproxy.ext.2.<game>.dll|.so       # 32-bit
addons/sourcemod/extensions/x64/sendproxy.ext.2.<game>.dll|.so   # 64-bit
addons/sourcemod/extensions/sendproxy.autoload
addons/sourcemod/scripting/include/sendproxy.inc
```

The autoload marker makes SourceMod load the extension automatically. Delete
it if you want to control loading with `sm plugins` / `sm ext` manually.

## Gamedata (optional)

`gamedata/sendproxy.txt` is **optional**. Most of the time this extension does
not depend on gamedata at all: entity destruction is tracked through SDKHooks,
not through the `UpdateOnRemove` offset. The file is shipped only for
compatibility with plugins/tools that expect it and for the `GameRulesProxy`
class name used by gamerules hooks. If it is missing, the extension falls back
to `sdktools.games` and then to built-in engine-specific class names, so the
extension still loads and works.

See [README_zh.md](README_zh.md) for the Chinese documentation.

## Building locally

Dependencies (check out into `deps/` next to this repo, or pass the paths via
`SM_PATH`, `MMS_PATH`, `HL2_ROOT`):

* `sourcemod` (`1.12-dev` for 1.12, `master` for 1.13)
* `mmsource` (`1.12-dev` for 1.12, `master` for 2.0)
* `hl2sdk-css`, `hl2sdk-dods`, `hl2sdk-hl2dm` (branches `css`, `dods`, `hl2dm`)
* Python 3 with `ambuild` installed

Then:

```
build.bat          # Windows (cmd)
./build.sh         # Linux
```

Both scripts build x86 and x64, then stage the result into `dist/`. Set
`SENDPROXY_SDKS` to a comma-separated subset (e.g. `css,dods`) to build only
some games. The 64-bit binaries are placed in `extensions/x64/`, which is
where SourceMod looks for them on 64-bit servers.

For a single architecture use `extension/configure.py --arch=x86|x64` and run
`ambuild` from the build directory.

## Releases

The CI workflow builds four configurations (Windows/Linux × SM 1.12/1.13).
On a `v*` tag it publishes:

* `SendProxy-<version>-css-sm1.12-windows.zip`, `...-linux.zip`
* `SendProxy-<version>-dods-sm1.12-windows.zip`, `...-linux.zip`
* `SendProxy-<version>-hl2dm-sm1.12-windows.zip`, `...-linux.zip`
* the same six archives for `sm1.13`
* a source archive
