================================================================
  The Alters - DLC Storage Multiplier
================================================================

ENGLISH
----------------------------------------------------------------

WHAT IT DOES
Raises the capacity of the four DLC storage tanks. The multiplier is a
single number at the top of the script - pick whichever you want.

  Tank                      Vanilla   x5     x10    x15    x20
  ----------------------------------------------------------------
  PhasedRapidium Tank         200     1000   2000   3000   4000
  Organics Tank               300     1500   3000   4500   6000
  Proxylium Tank              200     1000   2000   3000   4000
  Megafluid Tank              200     1000   2000   3000   4000

Default is x15. Capacity is written into the blueprint default object at
runtime, so tanks you already built update immediately - no rebuild, no
save editing.

The table above lists the BASE capacity this mod writes. The number shown
in game can be higher if that tank also has upgrade modules or other
capacity bonuses - for example Organics may read 4800 instead of 4500.
That is expected; the mod only sets the base value.

REQUIREMENTS
- UE4SS (tested on v4.0.0)
- The Alters DLC. Without it the four blueprint classes do not exist and
  the mod silently does nothing.

INSTALLATION
1. Install UE4SS into:
   ...\The Alters\TheAlters\Binaries\Win64\

2. Extract this archive into:
   ...\The Alters\TheAlters\Binaries\Win64\ue4ss\Mods\
   Result: ue4ss\Mods\DLCStorageMultiplier\Scripts\main.lua

3. Open ue4ss\Mods\mods.txt and ADD one line at the end:
   DLCStorageMultiplier : 1
   Do not replace the whole file - keep the other mods listed.

4. Start the game and load a save with DLC tanks built. Console prints:
   [StorageMul] DLC Storage Multiplier loaded (x15)
   [StorageMul] BP_Storage_RapidiumSoda_C  200 -> 3000
   [StorageMul] BP_Generator_DLC_C  300 -> 4500
   ...

CHOOSING A MULTIPLIER
Open Scripts\main.lua and edit line 20:

  local MULTIPLIER = 15

Any number works, including decimals (2.5 = x2.5). Save the file; the mod
reloads itself within a few seconds, no game restart needed.

Preset packages are also available on the mod page (x5 / x10 / x15 / x20).
They are identical except for that one number - install only one of them.
If you previously installed an older version named "DLCStoragesx15",
delete that folder first.

SCOPE / COMPATIBILITY
- Game: The Alters with DLC1. The four tanks listed above only.
- The base game's large / medium / small storages use different blueprints
  and are NOT touched by this mod.
- If you also run a pak that changes the same tanks, the runtime value from
  this mod wins while it is loaded.

VERIFICATION STATUS
- DLC save: confirmed working. All four tanks show the new capacity in game.
- Base game: not applicable, these four tanks only exist in the DLC.
- Values written are absolute, so switching multiplier mid-save works both
  ways (up and down).

UNINSTALL
Delete the DLCStorageMultiplier folder and remove its line from mods.txt.
Tanks return to vanilla capacity on the next game start. Resources already
stored above the vanilla cap are not deleted, but you cannot add more until
you are back under the limit.

VERSION 1.0.0


================================================================
  中文
================================================================

功能
提升 DLC 四个储罐的容量。倍率是脚本顶部的一个数字，想用多少改多少。

  储罐                        原版    ×5     ×10    ×15    ×20
  ----------------------------------------------------------------
  相位储罐（PhasedRapidium）   200    1000   2000   3000   4000
  有机物储罐（Organics）       300    1500   3000   4500   6000
  拟气储罐（Proxylium）        200    1000   2000   3000   4000
  巨流体储罐（Megafluid）      200    1000   2000   3000   4000

默认 ×15。容量写入蓝图默认对象，运行时生效，已建好的罐体立即更新，
不需要重建，也不需要改存档。

上表列的是本 mod 写入的**基础容量**。如果该罐体还装了升级模块或其他
容量加成，游戏内显示的数字会更高——例如有机物可能显示 4800 而不是 4500。
这是正常现象，mod 只负责设置基础值。

前置要求
- UE4SS（在 v4.0.0 上测试通过）。
- The Alters 的 DLC。没有 DLC 时这四个蓝图类不存在，mod 静默不生效。

安装
1. 把 UE4SS 装到：
   ...\The Alters\TheAlters\Binaries\Win64\

2. 把本压缩包解压到：
   ...\The Alters\TheAlters\Binaries\Win64\ue4ss\Mods\
   解压后路径应为：ue4ss\Mods\DLCStorageMultiplier\Scripts\main.lua

3. 打开 ue4ss\Mods\mods.txt，在末尾【追加】一行：
   DLCStorageMultiplier : 1
   不要整个文件覆盖。

4. 启动游戏并载入已建有 DLC 储罐的存档，控制台会打印：
   [StorageMul] DLC Storage Multiplier loaded (x15)
   [StorageMul] BP_Storage_RapidiumSoda_C  200 -> 3000
   ...

选择倍率
打开 Scripts\main.lua，改第 20 行：

  local MULTIPLIER = 15

任意数字都可以，支持小数（2.5 就是 ×2.5）。保存后 mod 会在几秒内
自动重载，不需要重启游戏。

mod 页面也提供预设包（×5 / ×10 / ×15 / ×20），除这一个数字外完全相同，
只装其中一个。如果你之前装过旧版本「DLCStoragesx15」，请先删掉那个文件夹。

适用范围与兼容性
- 游戏：The Alters + DLC1。只影响上面列出的四个罐体。
- 本体的大/中/小通用仓库用的是另一套蓝图，本 mod 不修改。
- 如果同时装了改同样罐体的 pak，本 mod 在运行时写入的值优先。

验证状态
- DLC 存档：已确认有效，四个罐体在游戏内均显示新容量。
- 本体游戏：不适用，这四个罐体只存在于 DLC。
- 写入的是绝对容量，所以中途换倍率双向都有效（调高、调低都行）。

卸载
删除 DLCStorageMultiplier 文件夹，并从 mods.txt 里删掉对应那一行。
下次启动游戏时罐体恢复原版容量。已存入的超额资源不会被删除，
但在降到上限以下之前无法继续放入。

版本 1.0.0
