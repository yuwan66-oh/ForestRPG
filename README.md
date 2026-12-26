<div align="center">

# 提灯旅人 · 苍林之歌

**第八章　星穹与炉火**

单人 HD-2D 像素冒险　·　六片旷野　·　三系天赋　·　四层深渊

[快速试玩](#快速试玩)　·　[游玩指南](PLAY.md)　·　[成长手册](docs/05_growth.md)　·　[六地手记](#六地手记)　·　[参与共创](#参与共创)

</div>

[![星穹深渊第四层，身披星穹守灯袍的旅人迎战星冠鹿神](docs/screenshots/v8/awakening.png)](docs/screenshots/v8/awakening.png)

从森荫镇出发的时候，你只有一盏木提灯和一件旧布篷。镇西的果壳骑士掉硬壳，过了南河桥的霞翅蜂掉蜂蜡。把它们带回河岸的炉子，第一件轻甲就有了着落。

在这款用 **Godot 4.7.2** 制作的单人 RPG 里，你可以专心练级，也可以边钓鱼、开箱、跑风铃赛道边变强。六地有 60 处发现、四处室内、三位首领和一场归帆灯会。等到西桥的星盘亮起，带上一路攒下的装备，试试几回合能走完四层深渊。

## 快速试玩

**拿到 Windows 包**　完整解压 `Lantern-Traveler-8-Windows-x64.zip`，进入「提灯旅人 8」，双击 **提灯旅人 8.exe**。可离线游玩，无需安装 Godot。默认画面 1280 × 720，建议使用支持 Vulkan 的显卡。8 版的独立存档目录可以[继承 7、6、5H 版记录](PLAY.md#再次挑战与存档)。

**拿到开发分支**　把 [project.godot](project.godot) 导入 Godot 4.7.2 stable，首次导入完成后按 **F5**。Windows 也可以双击 [Play.cmd](Play.cmd)。本机安装包、展映短片和玩家存档独立于 Git。

**随短片试配**　拿到完整本机交付目录后，运行 `.\Play.cmd --showcase`，可从开局、第一件轻甲一直看到 17 回合登顶。片长 83 秒。点击「逐镜看玩法」可挑一个操作重看，点「试配这一套」可把该章节的实际配装送进[离线手册](#离线配装手册)。MP4 另带可选的简体中文玩法字幕。

**版本范围**　本页对应 `feat/stage-8`。Windows ZIP 随本地交付提供。公开下载请以 [GitHub Releases](https://github.com/yuwan66-oh/ForestRPG/releases) 的实际标签为准。[v6.0](https://github.com/yuwan66-oh/ForestRPG/releases/tag/v6.0) 是四地冒险。

<details>
<summary>核对本地 8.0 Windows 包</summary>

在 ZIP 所在目录用 PowerShell 运行

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\Lantern-Traveler-8-Windows-x64.zip
```

本地包的 SHA-256 为 `379c41efd9246b27bb991a5c31f87feade7c731d597e692dc4bc20e6b6519be8`。EXE 已内嵌游戏资源与两套中文字体，未做代码签名。

</details>

## 从第一颗星到星穹守灯人

**第一次升级。** 按 `K` 追踪果壳骑士，靠近放 `G`，再碰触开战。按两次 `E` 增压，按 `3` 用光芒击破它。84 EXP 足够升到 Lv.2。等级提升会增加生命、魔力、物攻、法攻、防御和速度，回满 HP 与 MP，再给一点天赋。

喜欢先练级再打首领，可以看[六区刷怪与锻造路线](docs/05_growth.md#发育要打多少场)。在两次纯巡游兽实测中，常规路线 43 胜满级，第三场胜利后学会「行商」则只需 37 胜。两趟都能靠战利品把武器和披风打到 IV 阶。

| 初战 · Lv.2 | 六境猎记 · 追踪猎物与矿点 |
|:---:|:---:|
| [![首战得到经验和材料](docs/screenshots/v8/promotion.png)](docs/screenshots/v8/promotion.png) | [![查看秘谷怪物的掉落和等级](docs/screenshots/v8/bestiary.png)](docs/screenshots/v8/bestiary.png) |

**决定怎么花这 19 点。** 按 `T` 选晨曦剑杖、提灯秘术或旅者之心。三系共 18 颗星，每系终点至少要 9 点。先用旅者之心练级，再去旅店免费洗点，试试同时学会星陨连击和极光星爆。也能把点数留给一次免死。

| 星辉天赋树 · 分支与终点 | 提灯战技 · 估算破盾伤害 |
|:---:|:---:|
| [![三系天赋](docs/screenshots/v8/talents.png)](docs/screenshots/v8/talents.png) | [![战技菜单](docs/screenshots/v8/prowess.png)](docs/screenshots/v8/prowess.png) |

**带着材料回镇。** 每片旷野有两处可再生矿脉、两条巡游路线和一位守望精英。按 `F` 看五阶提灯杖与五阶披风，点材料就能追踪产地。靠近锤旗旁的炉火或湖畔旅商艾露即可开炉。双饰品和四级提灯继续生效。

| 南河桥头 · 星铁锻造工坊 | 苍林拂晓杖 · 属性与材料 |
|:---:|:---:|
| [![前往镇上的炉火](docs/screenshots/v8/foundry.png)](docs/screenshots/v8/foundry.png) | [![传说提灯杖配方](docs/screenshots/v8/legend.png)](docs/screenshots/v8/legend.png) |

**试试越级挑战。** 普通巡游兽可绕开，带冠精英要按 `E` 才会开战。首胜两枚守望辉晶。精英每三回合有一次重击，可以提前破盾。想再战，回路标或林道篝火处按 `U`。

| 雪冕狐王 · 地区等级 | 珀壳王蟹 · 精英战 |
|:---:|:---:|
| [![雪岭守望精英](docs/screenshots/v8/overland.png)](docs/screenshots/v8/overland.png) | [![湖畔精英战](docs/screenshots/v8/crab.png)](docs/screenshots/v8/crab.png) |

**解开星盘。** 打败三位首领，升到 Lv.16，杖与披风都锻至 IV 阶。按 `Y` 查看条件，追踪森荫镇西桥北岸的入口。深渊让你用自己的装备、天赋与行囊副本挑战四层，记录同一趟的最少总回合。标题里的苍林连战仍使用三套预设，快慢按用时另算。

| 星穹深渊 · 四层试炼 | 月之镜 · 轮转星印 |
|:---:|:---:|
| [![四层挑战的条件和规则](docs/screenshots/v8/grades.png)](docs/screenshots/v8/grades.png) | [![月蚀羽蛾的星印](docs/screenshots/v8/sigils.png)](docs/screenshots/v8/sigils.png) |

配方、升级曲线、产地和一条实测 17 回合的搭配见 [旅人成长手册](docs/05_growth.md)。[更多本章实机原图](docs/screenshots/v8/)

## 离线配装手册

想在洗点前先试一下，或算清锻造还差哪些材料，可以打开本地 `checks/eight/planner.html`。选择「行商练级」或「双星破阵」，试换装备，选一套设为对照。在「锻造清单」填入已锻阶级和库存即可看差额。配法可用短码分享。[使用示例](PLAY.md#先试一套配法)

手册单独分发，不读取游戏存档。仅需生成时使用 Godot 4.7.2 和 Python 3.11 以上版本。在仓库根目录运行以下命令

```powershell
python -B checks/eight.py tables --headless eight_tables
python -B checks/eight_planner.py
.\Play.cmd --planner
```

[离线页面验收](checks/eight_pages.py) 可选，使用已安装的 Microsoft Edge 和 Python Playwright。运行 `python -B checks/eight_pages.py --planner` 会通过本地文件路径检查方案码、手机布局、试穿、首击和缺料，不打开玩家存档。普通开发和试玩不需要浏览器自动化工具。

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

**老路也有新发现。** 每片旷野都有一条风铃路线、一组临时星阶和两条巡逻路线。选择绕行，或释放脉冲争取先手。击败鹿神和古鸮后，从标题进入「苍林连战试炼」，用三套预设之一依次挑战月潮羽蛾、苍林鹿神和霜冠古鸮。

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
| 成长 | `T` 天赋树，`F` 装备，`K` 猎记，`Y` 深渊。路标或林道篝火处按 `U` 刷新 |
| 锻造 | `1 / 2` 选杖或披风，方向键选阶，`Z` 素材清单，`R` 追踪缺料，`E` 确认 |
| 天赋战技 | 解锁后按 `9` 星陨连击、`0` 极光星爆，或在 `L` 战技栏选择 |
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

默认分支跟随已发布版本。若远端已有 `origin/feat/stage-8`，用 `git switch --track origin/feat/stage-8` 新建本地跟踪分支。已拿到 v8 工程的开发者可跳过克隆。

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

[共创回归脚本](checks/smoke.ps1) 会导入资源，检查标题、新旧地图、跳跃与落点阴影、通路、脉冲、双槽配装、古鸮战、成长、锻造、六境精英、河岸救援、旧档落点、发育节奏、深渊和材质。结尾应出现 `ForestRPG smoke PASS`。单独复测某项时，完成导入后可以执行

```powershell
& $env:GODOT_CONSOLE --headless --path . --fixed-fps 60 --script res://checks/frontier.gd
```

用 Python 3.11 以上版本在工程外建立隔离副本，运行 41 组测试、保存关键画面或测实时帧率

```powershell
python -B checks/eight.py check_story8 --prepare --full
python -B checks/eight.py check_play8 --display eight_journey
python -B checks/eight.py check_speed8 --display eight_perf --real-time
```

[测试入口](checks/eight.py) 将工作副本和测试存档放到同级 `ForestRPG-8-work`，报告写入本地 `checks/eight/<标签>/`。正常玩家存档独立。再次运行时请换一个标签，以免覆盖同名报告。最后一条需要独占图形负载，按每点 96 帧预热、4 秒连续采样执行。摄影和帧率测试分开运行。

同一套工程测试还可以单独测关闭垂直同步的表现。运行 `python -B checks/eight.py check_free8 --display eight_perf --real-time --disable-vsync`。这个可选参数只传给进程，游戏存档和项目配置不变。

要在浏览器里逐站查看实机画面、帧率和长帧，请在上面的 `check_speed8` 测试结束后执行下面的命令。若更换过测试标签，两处保持一致。可以给[帧率手记](checks/eight_benchbook.py)传入多个标签做对照。报告用相对路径读取本机截图，移动时保留所在目录结构。

```powershell
python -B checks/eight_benchbook.py check_speed8
Invoke-Item .\checks\eight\timings.html
```

[奖励专项](checks/eight_receipts.gd)覆盖钱包容量、矿脉、印记、古鸮首胜与再战。使用 `python -B checks/eight.py purse_demo --display eight_receipts` 可以查看结算与返回钟塔的几张对照图。

也可以单跑[只靠巡游兽的六地发育路线](checks/eight_grind.gd)。它从标题新档走到满级，按键使用引怪铃，核对每一场的经验与战利品，再花 405 林币打造两件 IV 阶装备。下面两次分别走普通路线和行商路线。

```powershell
python -B checks/eight.py patrols --headless eight_grind
python -B checks/eight.py trade --headless eight_grind --opts merchant
```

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

### 第八章模块与 Windows 独立版

- [升级与战利品](scripts/growth/progression.gd)、[星辉天赋](scripts/growth/talents.gd)、[星铁锻造](scripts/growth/smith.gd) 与[深渊规则](scripts/growth/zenith.gd) 在同一目录。全程输入脚本见 [eight_journey.gd](checks/eight_journey.gd)，另有[构筑与数值验证](checks/eight_balance.gd)和[发育节奏测试](checks/eight_pace.gd)。想比较配装可以看[首击威力、满级场次与试炼打法](docs/05_growth.md#发育要打多少场)。
- [星铁工坊、矿脉与星盘](blender/eight.blend) 由 [绘制纹理](blender/paint_eight.py) 与[无头建模](blender/eight.py) 生成。湖畔与雪岭的 [42 个模型](blender/seven.blend) 继续使用。详见 [02_assets](docs/02_assets.md)。
- 需要重建 Windows 包时，将 `LANTERN_VENDOR` 指向包含[指定版本导出模板、字体与许可文件](tools/windows_seven.json)的目录。在独立开发副本依次运行下面的命令。产物写入同级 `ForestRPG-Win64-8`，不包含原始图片、测试和编辑器工具。

```powershell
python -B tools/windows_eight.py build
python -B tools/windows_eight.py zip
python -B tools/windows_eight.py mount --full
```

如果同级目录已有一份要保留的安装包，可以在每条命令末尾都加 `--candidate test8`。构建、解压、截图和回归均写进 `ForestRPG-Win64-8/candidates/test8/`，现有 `release/` 文件不受影响。每轮选用一个未占用的短名称，以小写英文字母开头。

可用 `python -B tools/windows_eight.py native fresh growth ascent` 对解压后的进程执行独立窗口、键鼠、存档和音频验收。完整旧档测试还需原工作区的 5H、6 和 7 版验收样本，普通开发不依赖这些历史文件。

如需确认原生 EXE 能在通关后重登四层，先完成上面的 `mount --full`，再运行以下两条命令。此项额外测试需要 Windows 图形桌面、FFmpeg 与 ffprobe。

```powershell
python -B tools/windows_eight.py mount --display eight_tower
python -B tools/windows_eight.py native fourfold
```

[复战脚本](tools/native_eight.py)把第一次登顶时的存档复制到独立目录。它通过实际窗口识别回合界面，发出按键，逐回合核对血蓝与增压。再次登顶会验证 17 回合纪录、复战奖励与重启后的标题、行囊及星盘。此项通过 EXE 自带的 Movie Maker 校验四次开场战技和过关音效，不改 Windows 音量设置。成功后自动移除本次录制的临时 AVI。其他使用 WASAPI 的测试仍要求系统允许游戏进程发声。

### 实机复核与独立构建

完成 `mount --full` 后，还可以分开执行下面两项。它们直接打开刚解出的游戏窗口，给每次启动分配独立资料目录。若构建时使用了 `--candidate`，此处也使用同一个名称。

```powershell
python -B tools/startup_eight.py --rounds 8
python -B tools/frames_eight.py
```

[启动检查](tools/startup_eight.py)会交替使用空白目录和可挑战高难战的通关记录。八轮共 32 次启动，核对标题画面、存档与退出码。[独立版测帧](tools/frames_eight.py)会打开 10 个前后独立的游戏进程。请保留窗口可见，关闭其他图形负载。高、标准各五个地点，每个地点取最后连续 6 个整秒。需要看移动、技能和单帧耗时时，使用前面的 `eight_perf` 实时工程测试。

**重新构建时如何核对**　上面的 ZIP 哈希仅用于识别本次发布文件。两份独立导入缓存里的 Godot 场景可能具有不同的内部节点编号。[构建对照](checks/eight_exports.py)用于本项目未加密的 4.7.2 Windows 导出，可以运行 `python -B checks/eight_exports.py 第一份.exe 第二份.exe`，检查资源和场景实际变化。Python 3.11～3.13 做这项可选检查时需额外提供 `zstandard`。游戏和一般的开发回归不需要它。

[本机交付核查](checks/eight_acceptance.py)复核此版本的两轮构建、历史样本、截图、录像、音频与帧时间，依赖本机保留下来的验证材料。加 `--check-only` 可在验收机核对已交付文件，保留原报告。新检出的仓库可运行 `smoke.ps1` 和 `eight.py` 自行生成回归结果。

### 从哪里读起

第一次接手时，建议开发者或 AI 助手先读 01～04 四份文档，调数值或做配装时再看成长手册。历史章节保留了当时的本机路径和验收记录。

| 文档 | 适合查找的内容 |
|---|---|
| [01 · 项目规范](docs/01_spec.md) | 画面尺寸、相机、碰撞、跳跃和渲染约束 |
| [02 · 素材清单](docs/02_assets.md) | 角色帧、建筑、地形、着色器、配乐及生成方法 |
| [03 · 任务表](docs/03_tasks.md) | 各阶段范围与验收项目 |
| [04 · 进度日志](docs/04_progress.md) | 已完成的迭代、问题和实测记录 |
| [05 · 成长手册](docs/05_growth.md) | 等级表、天赋效果、材料产地与试炼策略 |

修改地形先看 [atlas.gd](scripts/overland/atlas.gd)，新增探索点看 [survey.gd](scripts/overland/survey.gd)，跳跃手感在 [player.gd](scripts/player.gd)，战斗逻辑集中在 [scripts/battle](scripts/battle/)。

### 提交改动前

1. 从当前目标版本建分支，一次 PR 聚焦一项玩法或修复。附复现路径、验证命令和结果，画面改动请在 PR 中配图。
2. 保留资源旁的 `.import` 和脚本的 `.uid`。像素贴图使用 Nearest、无损压缩并关闭 Mipmaps，3D 材质粗糙度至少 0.95、镜面高光为 0。保留 `assets/raw/` 的原始输入。
3. 先看 `git diff` 再暂存。8.0 已按 Godot 4.7.2 的导入结果统一面包坊和旅店的四份旧配置。干净检出后运行 `.\Play.cmd --prepare` 应保持工作树整洁。
4. 引擎缓存、测试产物、离线相册和第三方参考仓库由 [.gitignore](.gitignore) 排除。新增测试脚本放在 `checks/` 顶层，生成图片和报告放在其子目录。

## 致谢

感谢 [cayden970207/nb3-pixel-character-craft](https://github.com/cayden970207/nb3-pixel-character-craft) 提供像素角色白模、序列帧提取与稳定流程的开源参考。第三方仓库独立维护，克隆本项目无需初始化子模块。Windows 包附带 Godot 与字体的许可说明。
