# The Alters — Mods

我自己为 The Alters 制作的非官方模组集合。全部基于游戏版本 2026-12 制作。

所有 mod 都需要 [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) v4.0.0，
但只有脚本类 mod 需要，纯 pak 的那个不需要。

---

## Mods

| Mod | 类型 | 说明 | 前置 |
|---|---|---|---|
| **Flashlight No Drain** | UE4SS 脚本 | 手电电量不再消耗，其他参数保持原版 | UE4SS |
| **Radar Overlay** | UE4SS 脚本 + exe | 2D 雷达小地图，显示异常与 DLC 样本 | UE4SS |
| **DLC Storage Multiplier** | UE4SS 脚本 | DLC 四个储罐容量 ×5 / ×10 / ×15 / ×20 | UE4SS + DLC |
| **Pylon Range x3** | pak | 传送塔供电范围 ×3 | 无 |

`description_*.txt` 是每个 mod 的发布描述（中英一体），`PUBLISH.md` 是完整的发布文案与填写说明。

---

## 安装

通用步骤：

1. 安装 UE4SS 到 `...\The Alters\TheAlters\Binaries\Win64\`
2. 解压对应 zip 到 `...\ue4ss\Mods\`
3. 在 `ue4ss\Mods\mods.txt` **追加**一行（不要覆盖整个文件）：

```
FlashlightNoDrain : 1
RadarOverlay : 1
DLCStorageMultiplier : 1
```

4. `PylonRange300Fix` 是纯 pak，三个文件直接放到 `Content\Paks\~mods\`，不需要改 mods.txt。

每个 zip 内的 `README.txt` 有完整说明。

---

## 版权与署名

### 原创部分

以下三项为本人从零编写，无第三方代码或资产：

- `FlashlightNoDrain/`
- `RadarOverlay/`（exe 由 `radar.py` 用 PyInstaller 打包，源码随附）
- `DLCStorageMultiplier/`

以上三项采用 [MIT License](LICENSE)，可自由使用、修改、分发。

### 衍生作品

`PylonRange300Fix` 基于 **madcat2k4** 的 [Extended Pylon Range](https://www.nexusmods.com/thealters/mods/31)
（原 mod：+100% 范围）制作：

- 用 retoc 针对当前游戏版本重建了资产（原 mod 在新版本失效）
- 将范围数值改为 ×3

原 mod 页面未列出明确的衍生授权。**此作品不采用本仓库的 MIT License，
未经原作者许可不得再分发。**
已向原作者发送授权询问（见 `message_to_author.txt`），如获许可会更新此声明。

---

## 备注

- 不修改游戏原始文件，不写入存档
- 游戏更新后 pak 类 mod 可能失效（chunk id 变化），需要重新打包
- 脚本类 mod 通过运行时写入配置生效，删掉脚本即恢复原版

---

## Repository Structure

```
FlashlightNoDrain/          手电 mod 源码与发布包
RadarOverlay/               雷达 mod 源码、exe 与发布包
DLCStorageMultiplier/       仓储 mod 四档倍率发布包
PylonRange300Fix/           电塔 mod（衍生作品，见版权声明）
description_*.txt           中英双语发布描述
PUBLISH.md                  N 网发布文案与步骤
message_to_author.txt       给原作者的授权询问信
screenshots/                发布用截图
```
