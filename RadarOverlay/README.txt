================================================================
  The Alters - Expedition Radar (2D overlay map)
================================================================

ENGLISH
----------------------------------------------------------------

WHAT IT DOES
A small always-on-top radar map showing:
  - your position and facing direction (white arrow)
  - anomalies nearby (red dots)
  - DLC collectible samples nearby (green diamonds)
The map rotates with your view, zooms with the mouse wheel, and
lets you click the title bar to drag it anywhere.

REQUIREMENTS
- UE4SS (tested on v4.0.0)
- Windows. No Python installation needed.

INSTALLATION
1. Install UE4SS into:
   ...\The Alters\TheAlters\Binaries\Win64\

2. Extract this archive so the folder lands here:
   ...\The Alters\TheAlters\Binaries\Win64\ue4ss\Mods\RadarOverlay\

   You should end up with:
   RadarOverlay\Scripts\main.lua
   RadarOverlay\RadarOverlay.exe

3. Open ue4ss\Mods\mods.txt and ADD one line at the end:
   RadarOverlay : 1
   Do not replace the whole file - keep other mods listed.

4. Start the game and load a save. The radar window opens automatically.

CONTROLS
  F8            toggle mouse pass-through / edit mode
  Mouse wheel   zoom (in edit mode)
  Drag title    move window (in edit mode)
  Click mode    switch heading-up / north-up (in edit mode)
  Shift+click X quit completely

By default the window is mouse-transparent, so clicks pass through
to the game. Press F8 to make it interactive.

FILES (created automatically next to the exe)
  radar.txt       live data from the Lua script
  ui.json         window position and zoom
  trail.json      your travelled path

UNINSTALL
Remove the RadarOverlay folder and its line from mods.txt.
No game files are modified; no save data is touched.

NOTES
- If Windows Defender flags RadarOverlay.exe, add the folder to the
  exclusion list. The exe is an unmodified PyInstaller build of a
  small Python script; source code is included as radar.py.
- Only anomalies and samples in the currently loaded world appear.

VERSION 1.0.0


================================================================
  中文
================================================================

功能
一个始终置顶的 2D 雷达小地图，显示：
  - 你的位置和朝向（白色箭头）
  - 附近的异常（红点）
  - 附近的 DLC 采集样本（绿色菱形）
地图跟随视角旋转，滚轮缩放，标题栏可拖动。

前置要求
- UE4SS（v4.0.0 测试通过）
- Windows。不需要装 Python。

安装
1. UE4SS 装到：
   ...\The Alters\TheAlters\Binaries\Win64\

2. 把本压缩包解压到：
   ...\The Alters\TheAlters\Binaries\Win64\ue4ss\Mods\

   解压后应为：
   RadarOverlay\Scripts\main.lua
   RadarOverlay\RadarOverlay.exe

3. 打开 ue4ss\Mods\mods.txt，在末尾【追加】一行：
   RadarOverlay : 1
   不要整个文件覆盖，否则会把其他 mod 关掉

4. 启动游戏并载入存档，雷达窗口会自动打开。

操作
  F8            切换鼠标穿透 / 编辑模式
  滚轮          缩放（编辑模式下）
  拖动标题栏    移动窗口（编辑模式下）
  点击模式标签  切换朝向朝上 / 北向朝上（编辑模式下）
  Shift+点 ×    彻底退出

默认鼠标穿透，点击会穿过窗口传给游戏。按 F8 变成可交互。

自动生成的文件（在 exe 同目录）
  radar.txt       Lua 导出的实时数据
  ui.json         窗口位置和缩放
  trail.json      走过的路径

卸载
删除 RadarOverlay 文件夹，并从 mods.txt 移除对应行。
不修改任何游戏文件，不写存档。

注意
- 如果 Windows Defender 报毒，把该文件夹加入排除列表。
  exe 是用 PyInstaller 打包的一个小 Python 脚本，未做其他修改，
  源码 radar.py 已随包附上。
- 只显示当前已加载世界里的异常和样本。

版本 1.0.0
