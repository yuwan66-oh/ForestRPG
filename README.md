<div align="center">

# 提灯旅人 · 苍林之歌

**第七章　晚潮与霜钟**

单人 HD-2D 像素冒险　·　六片旷野　·　四处炉火与居所　·　三位守护者

[快速试玩](#快速试玩)　·　[玩家手册](PLAY.md)　·　[六地手记](#六地手记)　·　[参与共创](#参与共创)

</div>

[![琥珀湖畔的落日，渔船在木栈桥两侧摇晃，远处是条纹篷的市集](docs/screenshots/v7/harbor.png)](docs/screenshots/v7/harbor.png)

从前，老渔夫只要听一听水声，就知道来船要停在哪一座码头。如今他想给远方的孙女写一封信，信里要装下四种水声。

你可以带着钓竿去找答案。也可以翻过风车山，试试提灯能不能唤醒雪原上停摆的钟。一路遇到的石阶有些只能存在九秒，穿过它们，可能找到一只旧宝箱，或一片能望见整座渔港的高地。

《提灯旅人》是用 **Godot 4.7.2** 制作的单人 RPG Demo。四向像素旅人在真正的三维地形上奔跑、跳跃、滑行。六地共 **60 个探索点**，可以从新档自由选路，也可以带着 v6 的记录继续出发。

## 快速试玩

**已有 v7.0 免安装包**　完整解压 `Lantern-Traveler-7-Windows-x64.zip`，打开「提灯旅人 7」，双击 **提灯旅人 7.exe**。推荐 Windows x64、支持 Vulkan 的显卡。默认画面 1280 × 720，可离线运行。旧版存档详见[迁移说明](PLAY.md#再次挑战与存档)。

**拿到本分支源码**　用 Godot 4.7.2 stable 导入 [project.godot](project.godot)，等待首次资源导入完成，按 **F5**。Windows 也可以双击 [Play.cmd](Play.cmd)。玩家存档、导出包和录像均独立于 Git。

**公开版本**　[GitHub Releases](https://github.com/yuwan66-oh/ForestRPG/releases) 中的 [v6.0 免安装包](https://github.com/yuwan66-oh/ForestRPG/releases/tag/v6.0) 保留四地冒险。第七章目前在 `feat/stage-7` 分支验收，v7.0 发布包待确认后上传。

<details>
<summary>核对本地 v7.0 Windows 包</summary>

在 ZIP 所在目录用 PowerShell 运行

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\Lantern-Traveler-7-Windows-x64.zip
```

本次候选包的 SHA-256 为 `05b5fa95e47286e48f6accb58c458b71b41cff8720907f8c3b0e53ae1bb8647a`。EXE 已内嵌游戏资源与两套中文字体，未做代码签名。

</details>

## 六地手记

**往南走，先听水声。** 沿森荫镇南桥进入琥珀湖畔，去守灯人的小屋读海图。上东栈桥按 `G`，趁星光还在时奔跑起跳。想慢慢看景，也可以走西长桥。到南岸沿石阶攀上古灯塔，按 `E` 看落日。

| 星光浮桥 · 等脚下的金环落稳 | 落日栈桥 · 收线时看准金格 |
|:---:|:---:|
| [![跳向脉冲唤醒的第一块星石](docs/screenshots/v7/bridge.png)](docs/screenshots/v7/bridge.png) | [![老渔夫身旁的钓鱼小游戏](docs/screenshots/v7/fishing.png)](docs/screenshots/v7/fishing.png) |

**四处水域，十种风物。** 钓获会留下图鉴与长度纪录。可把鱼卖给旅商艾露换林币，也可以在篝火边烤来吃。等九种鱼和一件古物都入册，记得再找老渔夫。

| 琥珀集市 · 林币与星辉 | 旅途行囊 · 两个饰品槽 |
|:---:|:---:|
| [![市集出售八种不同特性的饰品](docs/screenshots/v7/shop.png)](docs/screenshots/v7/shop.png) | [![装入破防回魔的月纹坠和提升暴击的琥珀护符](docs/screenshots/v7/gear.png)](docs/screenshots/v7/gear.png) |

**往北走，再听钟声。** 从微风高地北口踏上霜星雪岭，过冰湖前先在雪松驿站歇脚。在西塔融冰、敲响双钟，沿六层高台登顶。这里每隔几回合就会响起古鸮的钟声，听清它的预告，再决定引雷、打断还是守灯反击。

| 霜星雪岭 · 古钟塔 | 霜冠古鸮 · 子夜 |
|:---:|:---:|
| [![雪松林上方的古钟塔和石台](docs/screenshots/v7/ridge.png)](docs/screenshots/v7/ridge.png) | [![古鸮第二阶段，钟塔化为紫色星空](docs/screenshots/v7/owl.png)](docs/screenshots/v7/owl.png) |

**老路也有新发现。** 每片旷野都有一条风铃路线、一组临时星阶和两条新巡逻路线。选择绕行，或释放脉冲争取先手。击败鹿神和古鸮后，从标题进入「苍林连战试炼」，用三套预设之一依次挑战月潮羽蛾、苍林鹿神和霜冠古鸮。

| 六地路线 · 24 个可追踪地点 | 苍林连战 · 三场共用补给 |
|:---:|:---:|
| [![六地世界地图与完整探索记录](docs/screenshots/v7/atlas.png)](docs/screenshots/v7/atlas.png) | [![连战的逐光、焰心与长青配装](docs/screenshots/v7/relay.png)](docs/screenshots/v7/relay.png) |

<details>
<summary>回看 v6.0 的起点、四地与两位守护者</summary>

| [标题页](docs/screenshots/01-title.png) | [森荫镇](docs/screenshots/02-town.png) | [荧光林道](docs/screenshots/03-crossing.png) |
|:---:|:---:|:---:|
| ![标题](docs/screenshots/01-title.png) | ![镇南桥](docs/screenshots/02-town.png) | ![林道跳石](docs/screenshots/03-crossing.png) |
| [微风高地](docs/screenshots/04-observatory.png) | [苍林鹿神](docs/screenshots/05-stag.png) | [月潮羽蛾](docs/screenshots/06-moth.png) |
| ![晴空观星台](docs/screenshots/04-observatory.png) | ![鹿神觉醒](docs/screenshots/05-stag.png) | ![月下秘谷](docs/screenshots/06-moth.png) |

</details>

## 操作速查

| 场合 | 键位 |
| --- | --- |
| 移动与互动 | `WASD` / 方向键移动，`Shift` 奔跑，`Space` 跳跃，`E` 互动 |
| 探索 | `G` 脉冲，`C` 风铃连跳，`V` 观景，`P` 拍照，`N` 切换已解锁的归帆灯会 |
| 手记 | `H` 六地总图，`M` 地区地图，`R` 路标传送，长按退格返回本区路标 |
| 行囊 | `Tab` / `Esc` 行囊与设置，`B` 双槽装配，`J` 风物图鉴 |
| 钓鱼与烹饪 | 在鱼影旁按 `E` 抛竿，见叹号提竿，指针入金格后收线。炉边按 `Q` 烹饪 |
| 战斗 | `1–4` 基础指令，`E` 增压，`I` 道具，`X` 烤鱼，满 BP 按 `Q` 施放圣辉斩，`F` 切换速度 |
| 强化提灯 | 二级开放 `7` 引雷，三级开放 `8` 守灯，`L` 打开战技栏。战斗菜单支持鼠标 |

[![旅人在海岬看归帆灯会的烟花](docs/screenshots/v7/regatta.png)](docs/screenshots/v7/regatta.png)

完整路线、钓鱼技巧、配装建议、解谜提示与存档位置见 [PLAY.md](PLAY.md)。

## 参与共创

### 用 Godot 打开工程

```shell
git clone https://github.com/yuwan66-oh/ForestRPG.git
cd ForestRPG
git branch -a
```

默认分支跟随已发布版本。若远端已有 `origin/feat/stage-7`，用 `git switch --track origin/feat/stage-7` 新建本地跟踪分支。已拿到 v7 工程的开发者可跳过克隆。

用 **Godot 4.7.2 stable** 导入根目录的 [project.godot](project.godot)，等首次资源导入完成，按 **F5** 启动标题页。游戏用 Forward+ 渲染，资源已随仓库提供。工程版需要系统安装中文字体，例如微软雅黑或 Noto Sans CJK SC。

Windows 上也可以在项目根目录使用 [Play.cmd](Play.cmd)。下面两个环境变量分别指向图形版和控制台版，路径按本机安装位置修改。未设置时启动器会在 `D:\Godot` 查找。

```powershell
$env:GODOT = 'C:\Godot\Godot_v4.7.2-stable_win64.exe'
$env:GODOT_CONSOLE = 'C:\Godot\Godot_v4.7.2-stable_win64_console.exe'
.\Play.cmd --prepare
.\Play.cmd
```

### 跑一次回归

在上述 PowerShell 会话执行。需要 **PowerShell 7**，也可用 `-Engine` 显式指定控制台程序。

```powershell
pwsh -NoProfile -File .\checks\smoke.ps1
```

[共创回归脚本](checks/smoke.ps1) 会导入资源，检查标题、新旧地图、跳跃与落点阴影、通路、脉冲、双槽配装、古鸮战和材质。结尾应出现 `ForestRPG smoke PASS`。单独复测某项时，完成导入后可以执行

```powershell
& $env:GODOT_CONSOLE --headless --path . --fixed-fps 60 --script res://checks/frontier.gd
```

用 Python 3.11 以上版本在工程外建立隔离副本，运行 26 组测试、保存关键画面或测实时帧率

```powershell
python -B checks/seven.py acceptance --prepare --full
python -B checks/seven.py panorama --display seven_trek
python -B checks/seven.py framerate --display seven_perf --real-time
```

[测试入口](checks/seven.py) 将工作副本和测试存档放到同级 `ForestRPG-7-work`，报告写入本地 `checks/seven/<标签>/`。正常玩家存档独立。最后一条需要独占图形负载，按每点 96 帧预热、4 秒连续采样执行。摄影和帧率测试分开运行。

### 重制素材

日常游玩和编辑场景不需要安装素材工具。建议为重制工作单开分支，使用 Python 3.12 和独立虚拟环境。

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -B -X utf8 tools/build_stag_actions.py --check
```

- [requirements.txt](requirements.txt) 包含 Pillow、NumPy、SciPy、SoundFile、fontTools 和 [jpeglib](https://pypi.org/project/jpeglib/)。Pillow 固定在 11.1.0 以保持镇民轮廓一致，角色工具按 IJG 9e 解码 JPG。上面的鹿神检查会对比四个动作的像素和脚底锚点，不重写原图。
- 场景模型使用 **Blender 5.3.1** 的内置 Python，`bpy` 和 `mathutils` 随 Blender 提供。在开发副本中用 `& 'D:\Blender\blender.exe' --background --python blender/frontier.py` 重制高地与秘谷模型，路径换成本机安装位置。完整顺序见[素材清单](docs/02_assets.md)。
- 重制部分配乐需要把 FFmpeg 放入 `PATH`。历史录制、Windows 导出和真机验收工具另需原工作区的录制资料、字体及导出模板。上面的共创回归独立运行。

### v7 模块与独立版

- [42 个模型的编辑库](blender/seven.blend) 由 [纹理脚本](blender/paint_seven.py) 和 [无头建模脚本](blender/seven.py) 生成。先在开发副本运行 `python -B blender/paint_seven.py`，再运行 `& 'D:\Blender\blender.exe' --background --factory-startup --python-exit-code 2 --python blender/seven.py`。解包与像素导入规范见 [02_assets](docs/02_assets.md)。
- [Windows 导出脚本](tools/pack_seven.py) 在相邻的 `ForestRPG-Win64-7` 内组装发行版。将 `LANTERN_VENDOR` 指向包含[指定导出模板、字体及许可文件](tools/windows_seven.json)的目录。先运行 `python -B tools/pack_seven.py`，再加 `--zip` 打包，最后运行 `python -B tools/check_pack_seven.py --full` 核验解压包里的资源。普通开发和试玩无需准备这套发布环境。
- [提灯能力](scripts/overland/pulse.gd) 负责临时实体与机关。[行囊账本](scripts/seven/ledger.gd) 记录货币、图鉴和装备。[战斗规则](scripts/battle/rules.gd) 计算预览和结算。[试炼](scripts/seven/relay.gd) 单独管理计时与补给。

### 从哪里读起

第一次接手时，建议开发者或 AI 助手先读四份文档，按最新阶段的规则核对代码。历史章节保留了当时的本机路径和验收记录。

| 文档 | 适合查找的内容 |
|---|---|
| [01 · 项目规范](docs/01_spec.md) | 画面尺寸、相机、碰撞、跳跃和渲染约束 |
| [02 · 素材清单](docs/02_assets.md) | 角色帧、建筑、地形、着色器、配乐及生成方法 |
| [03 · 任务表](docs/03_tasks.md) | 各阶段范围与验收项目 |
| [04 · 进度日志](docs/04_progress.md) | 已完成的迭代、问题和实测记录 |

修改地形先看 [atlas.gd](scripts/overland/atlas.gd)，新增探索点看 [survey.gd](scripts/overland/survey.gd)，跳跃手感在 [player.gd](scripts/player.gd)，战斗逻辑集中在 [scripts/battle](scripts/battle/)。

### 提交改动前

1. 从当前目标版本建分支，一次 PR 聚焦一项玩法或修复。附复现路径、验证命令和结果，画面改动请在 PR 中配图。
2. 保留资源旁的 `.import` 和脚本的 `.uid`。像素贴图使用 Nearest、无损压缩并关闭 Mipmaps，3D 材质粗糙度至少 0.95、镜面高光为 0。保留 `assets/raw/` 的原始输入。
3. 先看 `git diff` 再暂存。Godot 4.7.2 首次导入可能移除 `bakery_Tile`、`bakery_Wood`、`inn_Tile`、`inn_Wood` 四份 PNG 导入配置末尾的空行，纯空行变化无需随功能提交。
4. 引擎缓存、测试产物、离线相册和第三方参考仓库由 [.gitignore](.gitignore) 排除。新增测试脚本放在 `checks/` 顶层，生成图片和报告放在其子目录。

## 致谢

感谢 [cayden970207/nb3-pixel-character-craft](https://github.com/cayden970207/nb3-pixel-character-craft) 提供像素角色白模、序列帧提取与稳定流程的开源参考。第三方仓库独立维护，克隆本项目无需初始化子模块。Windows 包附带 Godot 与字体的许可说明。
