================================================================
  The Alters - Flashlight No Drain
================================================================

ENGLISH
----------------------------------------------------------------

WHAT IT DOES
Keeps the flashlight battery from draining. The battery bar stays full
no matter how long you keep the light on.

Only the energy cost per second is set to 0. Light radius, brightness,
battery capacity and everything else stay vanilla.

REQUIREMENTS
UE4SS (Unreal Engine 4/5 Scripting System). Tested on v4.0.0.
Without it the mod does nothing.

INSTALLATION
1. Install UE4SS into:
   ...\The Alters\TheAlters\Binaries\Win64\
   You should end up with a "ue4ss" folder next to the game exe.

2. Extract this archive into:
   ...\The Alters\TheAlters\Binaries\Win64\ue4ss\Mods\
   Result: ue4ss\Mods\FlashlightNoDrain\Scripts\main.lua

3. Open ue4ss\Mods\mods.txt and ADD one line at the end:
   FlashlightNoDrain : 1
   Do not replace the whole file - keep the other mods listed.

4. Start the game. The UE4SS console prints:
   [NoDrain] Flashlight No Drain loaded
   [NoDrain] applied FlashlightEnergyCostPerSecond = 0.0 on N object(s)

SCOPE / COMPATIBILITY
- Game: The Alters, base game. No DLC required.
- Modifies one property on P9ExplorationConfig. Any other mod that edits
  the same property conflicts - whichever runs last wins.
- Safe to enable or disable at any time. No save data is touched.

VERIFICATION STATUS
- Base game and DLC: confirmed working, the battery never drops.
- This package is a trimmed rewrite of that tested build. Same class, same
  property, same write method, plus one extra guard that skips the write
  while a save is loading.

UNINSTALL
Delete the FlashlightNoDrain folder and remove its line from mods.txt.
The game returns to vanilla behaviour immediately.

VERSION 1.0.0


================================================================
  中文
================================================================

功能
手电电量不再消耗，电量条保持满格，无论开灯多久。

只把每秒耗电量设为 0。照明半径、亮度、电池容量等其他参数全部保持原版。

前置要求
需要 UE4SS（Unreal Engine 4/5 脚本系统），在 v4.0.0 上测试通过。
没有 UE4SS 时本 mod 不会生效。

安装
1. 把 UE4SS 装到：
   ...\The Alters\TheAlters\Binaries\Win64\
   装好后游戏 exe 旁边会出现一个 "ue4ss" 文件夹。

2. 把本压缩包解压到：
   ...\The Alters\TheAlters\Binaries\Win64\ue4ss\Mods\
   解压后路径应为：ue4ss\Mods\FlashlightNoDrain\Scripts\main.lua

3. 打开 ue4ss\Mods\mods.txt，在末尾【追加】一行：
   FlashlightNoDrain : 1
   不要整个文件覆盖，否则会把其他已启用的 mod 一起关掉。

4. 启动游戏，UE4SS 控制台会打印：
   [NoDrain] Flashlight No Drain loaded
   [NoDrain] applied FlashlightEnergyCostPerSecond = 0.0 on N object(s)

适用范围与兼容性
- 游戏：The Alters 本体，不需要 DLC，任意存档可用。
- 只修改 P9ExplorationConfig 上的一个属性。若其他 mod 也改同一属性，
  两者冲突，后加载的生效。
- 可随时启用或停用，不写入存档数据。

验证状态
- 本体游戏与 DLC：均已确认有效，电量不下降。
- 本包为实测版本的精简重写：同一个类、同一个属性、同样的写入方式，
  另外增加了一道保护——读档过程中跳过写入。

卸载
删除 FlashlightNoDrain 文件夹，并从 mods.txt 里删掉对应那一行。
游戏立即恢复原版行为。

版本 1.0.0
