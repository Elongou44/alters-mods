# The Alters — 发布材料包

三个 zip 已打包在 `alters-mods/release/` 下。每个包内的 `README.txt` 已经是  
中英双语，包含安装、适用范围、验证状态。本文档提供网页表单需要填写的文案。

---

## 一、上传前必做

### 1. 吊销泄露的 API key

访问 <https://www.nexusmods.com/settings/api-keys> ，找到对应的 key 点 **Revoke**，  
再重新生成一个。它已经以明文形式出现在对话记录里，等同于账号凭证泄露。

（另外说明：Nexus 的 API 没有上传接口，发布只能走网页表单，API key 帮不上忙。）

### 2. 验证状态（已实测）

| Mod                    | 本体  | DLC            |
| ---------------------- | --- | -------------- |
| Pylon Range 300%       | 已确认 | 已确认            |
| Flashlight No Drain    | 已确认 | 已确认            |
| DLC Storage Multiplier | 不适用 | 已确认（四个罐体容量均变化） |

三项功能都在游戏里跑过。两个脚本包是实测版本的精简重写：同样的类、  
同样的属性/结构体字段、同样的写入方式，另外各加了一道保护——读档过程中  
跳过写入（原版靠 worldSettle 静默期实现，精简版改为检测 Pawn 是否存在）。

发布前建议各装一次，确认控制台打印出预期日志即可，不需要重新做完整测试。

### 3. 准备截图

每个 mod 至少一张，N 网会拒绝无图的首投。

| Mod                 | 截图内容                |
| ------------------- | ------------------- |
| Pylon Range 300%    | 地图上两塔之间明显拉长的供电范围    |
| Flashlight No Drain | 手电点亮 + 电量条满格        |
| DLC Storage x15     | 罐体容量数字（如 3000/3000） |

---

## 二、Pylon Range 300%

**File**: `PylonRange300Fix-1.0.0.zip`（解压到 `Content\Paks\~mods\`）

**Title**

```
Pylon Range x3
```

**Short description**

```
Triples the power range of transport pylons. Same coverage with one third
of the poles. Plain asset replacement, no UE4SS required.
```

**Category**: Gameplay → Buildings  
**Tags**: `pylon` `power` `range` `quality of life` `no dependencies`

**Full description (copy everything in the block below)**

```
Triples the power range of the transport pylons - the poles that carry
electricity across the map. Vanilla range is 100 units; this pak sets it
to 300, so you need one third of the poles for the same coverage.

INSTALLATION
Extract the three files into:
...\The Alters\TheAlters\Content\Paks\~mods\
Create the ~mods folder if it does not exist. No UE4SS required.

SCOPE
Applies to the transport pylon blueprint, which is used across the whole
game, so it also applies on DLC maps.

GAME UPDATES
This replaces a cooked asset, so it is tied to the game build it was made
for. Zen assets are addressed by chunk IDs, and those change whenever the
game is patched. If an update breaks this mod, the pak needs to be rebuilt -
check back here for an updated file before reporting it as broken.

UNINSTALL
Delete the three files. Range returns to vanilla immediately.


【中文说明】

把传送塔的供电范围提升到 3 倍。原版 100 单位，本 pak 设为 300。

安装：把三个文件解压到 ...\The Alters\TheAlters\Content\Paks\~mods\
（没有该文件夹就新建）。不需要 UE4SS。

适用范围：改的是全游戏通用的传送塔蓝图，DLC 地图同样生效。

关于更新：替换的是已烘焙资产，与制作时的游戏版本绑定。游戏打补丁后
chunk id 会变，mod 可能失效，需要重新打包。反馈前请先看有没有更新文件。

卸载：删除三个文件即可。
```

---

## 三、Flashlight No Drain

**File**: `FlashlightNoDrain-1.0.0.zip`（解压到 `ue4ss\Mods\`）

**Title**

```
Flashlight No Drain
```

**Short description**

```
The flashlight battery never drains. Only the energy cost is changed -
light radius and brightness stay vanilla. Requires UE4SS.
```

**Category**: Gameplay → Tweaks  
**Tags**: `flashlight` `battery` `energy` `ue4ss` `quality of life`

**Full description (copy everything in the block below)**

```
Keeps the flashlight battery from draining. The battery bar stays full no
matter how long you keep the light on.

Only the energy cost per second is set to 0. Light radius, brightness,
battery capacity and everything else stay vanilla.

REQUIREMENTS
UE4SS (tested on v4.0.0). Without it the mod does nothing.

INSTALLATION
1. Install UE4SS into ...\The Alters\TheAlters\Binaries\Win64\
2. Extract this archive into ...\ue4ss\Mods\
   Result: ue4ss\Mods\FlashlightNoDrain\Scripts\main.lua
3. Open ue4ss\Mods\mods.txt and ADD one line at the end:
   FlashlightNoDrain : 1
   Do not replace the whole file - keep the other mods listed.
4. Start the game. The console prints:
   [NoDrain] Flashlight No Drain loaded

SCOPE
Base game, no DLC required. Modifies one property on P9ExplorationConfig;
if another mod edits the same property, whichever runs last wins.
Safe to enable or disable at any time. No save data is touched.

UNINSTALL
Delete the folder and remove its line from mods.txt.


【中文说明】

手电电量不再消耗，电量条保持满格。只把每秒耗电量设为 0，照明半径、
亮度、电池容量等其他参数全部保持原版。

前置：需要 UE4SS（v4.0.0 测试通过）。

安装：
1. UE4SS 装到 ...\The Alters\TheAlters\Binaries\Win64\
2. 本压缩包解压到 ...\ue4ss\Mods\
3. 在 ue4ss\Mods\mods.txt 末尾【追加】一行：FlashlightNoDrain : 1
   （不要整个文件覆盖）
4. 启动游戏，控制台出现 [NoDrain] Flashlight No Drain loaded

适用范围：本体游戏，不需要 DLC，任意存档可用。只改一个属性，与其他
改同一属性的 mod 冲突时后加载者生效。可随时启用停用，不写存档。

卸载：删除文件夹并从 mods.txt 移除对应行。
```

---

## 四、DLC Storage Multiplier

**文件**（同一 mod 的 4 个变体）：

```
DLCStorageMultiplier-x5-1.0.0.zip
DLCStorageMultiplier-x10-1.0.0.zip
DLCStorageMultiplier-x15-1.0.0.zip   <- 设为 main file
DLCStorageMultiplier-x20-1.0.0.zip
```

四个包除 `local MULTIPLIER = 15` 这一个数字外完全相同。装其中一个即可，  
不要同时装多个（会互相覆盖）。

**Title**

```
DLC Storage Multiplier
```

**Short description**

```
Raises the four DLC storage tanks to 5x, 10x, 15x or 20x capacity. Pick one,
or change a single number in the script. Requires UE4SS and the DLC.
```

**Category**: Gameplay → Buildings  
**Tags**: `storage` `capacity` `dlc` `ue4ss` `quality of life`

**Full description (copy everything in the block below)**

```
Raises the capacity of the four DLC storage tanks. The multiplier is a
single number at the top of the script - pick whichever you want.

  Tank                      Vanilla   x5     x10    x15    x20
  PhasedRapidium Tank         200     1000   2000   3000   4000
  Organics Tank               300     1500   3000   4500   6000
  Proxylium Tank              200     1000   2000   3000   4000
  Megafluid Tank              200     1000   2000   3000   4000

Capacity is written into the blueprint default object at runtime, so tanks
you already built update immediately - no rebuild, no save editing.

REQUIREMENTS
- UE4SS (tested on v4.0.0)
- The Alters DLC. Without it the four blueprint classes do not exist and
  the mod silently does nothing.

INSTALLATION
1. Install UE4SS into ...\The Alters\TheAlters\Binaries\Win64\
2. Extract one of the archives into ...\ue4ss\Mods\
   Result: ue4ss\Mods\DLCStorageMultiplier\Scripts\main.lua
3. Open ue4ss\Mods\mods.txt and ADD one line at the end:
   DLCStorageMultiplier : 1
   Do not replace the whole file - keep the other mods listed.
4. Start the game and load a save with DLC tanks built. Console prints:
   [StorageMul] DLC Storage Multiplier loaded (x15)
   [StorageMul] BP_Storage_RapidiumSoda_C  200 -> 3000

CHOOSING A MULTIPLIER
Either download the preset you want, or open Scripts\main.lua and edit:
   local MULTIPLIER = 15
Any number works, including decimals (2.5 = x2.5). Save the file; the mod
reloads within seconds, no game restart needed.
Install only one package. If you previously installed an older version
named "DLCStoragesx15", delete that folder first.

SCOPE
The four DLC tanks only. The base game's large / medium / small storages
use different blueprints and are not touched.

VERIFICATION STATUS
- DLC save: confirmed working, all four tanks show the new capacity.
- Values written are absolute, so switching multiplier mid-save works both
  ways (up and down).

UNINSTALL
Delete the folder and remove its line from mods.txt. Tanks return to vanilla
capacity on the next game start. Resources already stored above the vanilla
cap are not deleted, but you cannot add more until back under the limit.


【中文说明】

提升 DLC 四个储罐的容量。倍率是脚本顶部的一个数字，想用多少改多少。

  储罐                        原版    x5     x10    x15    x20
  相位储罐（PhasedRapidium）   200    1000   2000   3000   4000
  有机物储罐（Organics）       300    1500   3000   4500   6000
  拟气储罐（Proxylium）        200    1000   2000   3000   4000
  巨流体储罐（Megafluid）      200    1000   2000   3000   4000

容量写入蓝图默认对象，运行时生效。已建好的罐体立即更新，不需要重建，
也不需要改存档。

前置：UE4SS（v4.0.0）+ DLC。没有 DLC 时这四个蓝图类不存在，mod 静默无效。

安装：
1. UE4SS 装到 ...\The Alters\TheAlters\Binaries\Win64\
2. 选一个压缩包解压到 ...\ue4ss\Mods\
3. 在 ue4ss\Mods\mods.txt 末尾【追加】：DLCStorageMultiplier : 1
4. 启动游戏，载入已建有 DLC 储罐的存档

选择倍率：直接下载想要的预设包，或改 Scripts\main.lua 里的
local MULTIPLIER = 15（支持小数）。保存后几秒内自动重载。
只装一个包；如果之前装过旧版 DLCStoragesx15，请先删掉那个文件夹。

适用范围：仅四个 DLC 罐体。本体的大/中/小通用仓库不修改。

卸载：删除文件夹并从 mods.txt 移除对应行，下次启动恢复原版容量。
```

## 五、Radar Overlay

**File**: `RadarOverlay-1.0.0.zip` (extract into `ue4ss\Mods\`)

**Title**
```
Radar Overlay
```

**Short description**
```
A 2D radar overlay showing your facing, anomalies and DLC collectibles.
Mouse pass-through, zoomable. UE4SS required, no Python needed.
```

**Category**：Gameplay → Map / Tweaks
**Tags**：`radar` `map` `anomaly` `overlay` `ue4ss` `quality of life`

**Full description (copy everything in the block below)**
```
A 2D radar overlay for The Alters. A small always-on-top map shows your
position and facing (white arrow), nearby anomalies (red dots) and DLC
collectible samples (green diamonds). The map rotates with your view.

REQUIREMENTS
- UE4SS (tested on v4.0.0)
- Windows. No Python installation needed.

INSTALLATION
1. Install UE4SS into:
   ...\The Alters\TheAlters\Binaries\Win64\
2. Extract this archive into:
   ...\The Alters\TheAlters\Binaries\Win64\ue4ss\Mods\
   You should get:
   RadarOverlay\Scripts\main.lua
   RadarOverlay\RadarOverlay.exe
3. Open ue4ss\Mods\mods.txt and ADD one line at the end:
   RadarOverlay : 1
   Do not replace the whole file - keep other mods listed.
4. Start the game and load a save. The radar opens automatically.

CONTROLS
   F8            toggle mouse pass-through / edit mode
   Mouse wheel   zoom (edit mode)
   Drag title    move window (edit mode)
   Click mode    heading-up / north-up toggle
   Shift+click X quit completely

Mouse pass-through is on by default - all clicks go to the game.
Press F8 to interact with the window.

NOTES
- If Windows Defender flags RadarOverlay.exe, add the folder to exclusions.
  The exe is an unmodified PyInstaller build and radar.py is included.
- Only anomalies and samples in the loaded world are shown.
- No game files modified, no save data touched.

UNINSTALL
Delete the RadarOverlay folder and remove its line from mods.txt.


【中文说明】

一个 2D 雷达小地图叠加层：白色箭头显示你的位置和朝向，红点是附近
的异常，绿色菱形是 DLC 采集样本。地图跟随视角旋转，滚轮缩放。

前置要求
- UE4SS（v4.0.0 测试通过）
- Windows，不需要装 Python

安装
1. UE4SS 装到 ...\The Alters\TheAlters\Binaries\Win64\
2. 本压缩包解压到 ...\ue4ss\Mods\
   解压后应有：
   RadarOverlay\Scripts\main.lua
   RadarOverlay\RadarOverlay.exe
3. 在 ue4ss\Mods\mods.txt 末尾【追加】一行：
   RadarOverlay : 1
   不要覆盖整个文件
4. 启动游戏并载入存档，雷达窗口自动打开

操作
   F8            切换鼠标穿透 / 编辑模式
   滚轮          缩放（编辑模式下）
   拖动标题栏    移动窗口（编辑模式下）
   点击模式标签  切换朝向朝上 / 北向朝上
   Shift + 点 ×  彻底退出

默认鼠标穿透，点击会传给游戏。按 F8 才能操作窗口。

注意
- 杀毒软件可能误报 exe。该 exe 是未修改的 PyInstaller 构建，
  源码 radar.py 随包附上，可自行检查。加入白名单即可。
- 只显示当前已加载世界里的异常和样本。
- 不修改游戏文件，不写存档。

卸载
删除 RadarOverlay 文件夹，并从 mods.txt 移除对应行。
```

## 六、上传步骤

1. 打开 <https://www.nexusmods.com/games/thealters>
2. 右上角 **Add mod**（首次需先同意 mod author 条款）
3. 填 Title、Category、Short description
4. **Upload file** → 选对应 zip
5. 粘贴 Full description（英文 + 中文两段）
6. 加标签、上传截图
7. 提交，等待审核

首投通常几小时到一天。审核主要查：是否包含他人文件、是否与描述相符。

---

## 七、建议的发布顺序

先发 **Pylon Range 300%** 和 **Flashlight No Drain**。

理由：这两个风险最低（一个是纯资产替换、一个只改一个浮点数），  
依赖最少（前者零依赖），验证最充分。先拿到反馈和评分，再发需要 DLC 的  
仓储 mod——它的受众更窄，但反馈会更精准。

三个不要同一时间发。分开可以避免"一个出问题牵连其他"的印象。
