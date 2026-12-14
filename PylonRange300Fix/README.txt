================================================================
  The Alters - Pylon Range 300%
================================================================

ENGLISH
----------------------------------------------------------------

WHAT IT DOES
Triples the power range of the transport pylons - the poles that carry
electricity across the map. Same coverage with one third of the poles.

Vanilla range is 100 units. This pak sets it to 300.

INSTALLATION
Extract the three files into:
  ...\The Alters\TheAlters\Content\Paks\~mods\

  PylonRange300Fix_P.pak
  PylonRange300Fix_P.utoc
  PylonRange300Fix_P.ucas

Create the "~mods" folder if it does not exist.
No UE4SS required. This is a plain asset replacement.

SCOPE / COMPATIBILITY
- Game: The Alters, base game. No DLC required.
- Applies to the transport pylon blueprint, which is used across the whole
  game, so it also applies on DLC maps.
- Does not conflict with mods that change other assets. If another mod also
  replaces the pylon blueprint, only one can win - remove one of them.

IMPORTANT - GAME UPDATES
This replaces a cooked asset, so it is tied to the game build it was made
for. Zen assets are addressed by chunk IDs, and those change whenever the
game is patched. If a game update breaks this mod (pylons back to vanilla
range), the pak needs to be rebuilt. Check the mod page for an updated
file before reporting it as broken.

VERIFICATION STATUS
- Base game: confirmed working, pylon range visibly tripled.
- DLC maps: confirmed working.

UNINSTALL
Delete the three files. The game returns to vanilla range immediately.

VERSION 1.0.0


================================================================
  中文
================================================================

功能
把传送塔（在地图上输送电力的电线杆）的供电范围提升到 3 倍。
同样的覆盖面积，只需要三分之一的塔。

原版范围是 100 单位，本 pak 设为 300。

安装
把三个文件解压到：
  ...\The Alters\TheAlters\Content\Paks\~mods\

  PylonRange300Fix_P.pak
  PylonRange300Fix_P.utoc
  PylonRange300Fix_P.ucas

没有 "~mods" 文件夹就自己新建一个。
不需要 UE4SS，这是纯资产替换。

适用范围与兼容性
- 游戏：The Alters 本体，不需要 DLC。
- 改的是传送塔蓝图，全游戏通用，因此在 DLC 地图上同样生效。
- 与其他改不同资产的 mod 不冲突。若另一个 mod 也替换了传送塔蓝图，
  只能有一个生效，需要删掉其中一个。

重要：关于游戏更新
本 mod 替换的是已烘焙资产，与制作时的游戏版本绑定。Zen 资产靠 chunk id
寻址，游戏每次打补丁这些 id 都会变。如果某次更新后 mod 失效（塔恢复原版
范围），需要针对新版本重新打包。反馈问题前请先看 mod 页面有没有更新文件。

验证状态
- 本体游戏：已确认有效，游戏内范围明显变长。
- DLC 地图：已确认有效。

卸载
删除那三个文件，游戏立即恢复原版范围。

版本 1.0.0
