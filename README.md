<div align="center">

# 提灯旅人 · 苍林之歌

**第九章　山海同途**

单人 HD-2D 冒险　·　六地相连　·　九盏旅灯　·　三系天赋　·　四层深渊

[快速试玩](#快速试玩)　·　[游玩指南](PLAY.md)　·　[成长手册](docs/05_growth.md)　·　[六地手记](#六地手记)　·　[参与共创](#参与共创)

</div>

[![站在海岬灯塔上，越过船帆和红枫，远处能看到森荫镇与风车](docs/screenshots/v9/lighthouse.png)](docs/screenshots/v9/lighthouse.png)

站在渔港灯塔上，能望见森荫镇的屋顶。顺着河向北走，过了喷泉，树影渐渐变蓝。林道东边有座木桥，从那里能走到风车脚下，再沿山脊去听雪岭的古钟。

这是一款用 **Godot 4.7.2** 制作的单人像素 RPG。六片旷野共用一块 **272 × 218 米** 的大陆。过界时可以继续跑、跳和放提灯脉冲，天空、天气和音乐跟着脚步改变。可走的地方包括西侧果园小径、南岸岬角和北侧山脊。还有 60 处发现、9 盏新旅灯、4 座室内、6 条风铃赛道、3 位首领与四层星穹深渊。

| 荧光林道 · 空中越界 | 霜星雪岭 · 古钟与冰湖 |
|:---:|:---:|
| [![携带脉冲跳进暮色](docs/screenshots/v9/crossing.png)](docs/screenshots/v9/crossing.png) | [![从冰湖看钟塔全貌](docs/screenshots/v9/ice_panorama.png)](docs/screenshots/v9/ice_panorama.png) |
| **微风高地 · 从观星台望向雪岭** | **苍苔秘谷 · 雾晶隘口** |
| [![隔山看见雪岭钟塔](docs/screenshots/v9/orrery.png)](docs/screenshots/v9/orrery.png) | [![花田、山石和荧光菇](docs/screenshots/v9/purple.png)](docs/screenshots/v9/purple.png) |

## 快速试玩

**Windows 免安装版**　完整解压 `Lantern-Traveler-9-Windows-x64.zip`，进入「提灯旅人 9」，双击 **提灯旅人 9.exe**。支持离线游玩，无需安装 Godot。默认 1280 × 720，使用 Vulkan。初次打开可[继承 8、7、6、5H 版旅程](PLAY.md#再次挑战与存档)。

**源码版**　用 Godot 4.7.2 stable 导入 [project.godot](project.godot)，等首次导入完成后按 F5，或在 Windows 双击 [Play.cmd](Play.cmd)。当前开发分支为 `feat/stage-9`。本地交付物与 Git 分开保管，公开版本以 [GitHub Releases](https://github.com/yuwan66-oh/ForestRPG/releases) 实际标签为准。

**先试一条短途**　从喷泉旁出发，按住 `Shift + W` 向北，看到两面红旗就按 `G`，接着按空格起跳。落地时回头看看镇口的草地。按 `H` 找到下一盏引路灯，按 `M` 放大当前位置。滚轮或 `+ / -` 调整缩放，鼠标可拖动地图，`Home` 复位。路标、篝火与已点亮的星盘可用 `R` 传送。

**一镜到底**　在完整本机交付目录执行 `.\Play.cmd --showcase`，可离线观看《山海同途》，沿地图跟随旅人，选地名或帧时间曲线回看经过的路段。实录从灯塔走到冰湖，途中穿过六地，跳跃 11 次。影片为 60 FPS 固定步长录制。在 Intel Arc Graphics 上以 1280 × 720 关闭垂直同步、沿原路线单独实测，精细档平均 **125.32 FPS**、标准档 **140.99 FPS**。查看[帧时间曲线](docs/screenshots/v9/frame-time.png)和[逐区耗时](docs/04_progress.md#六地漫游的实测帧时间)。

[![苍林全图与六地目的地](docs/screenshots/v9/mainland.png)](docs/screenshots/v9/mainland.png)

<details>
<summary>核对本地 9.0 Windows 包</summary>

在 ZIP 所在目录用 PowerShell 运行

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\Lantern-Traveler-9-Windows-x64.zip
```

本次 ZIP 的 SHA-256 为 `0f3413c30459e14ee0a1ac36a4f1cb141f38f0f333726786f9337381178f67e0`。EXE 已嵌入游戏资源和两套中文字体，未做代码签名。同目录的 `SHA256SUMS.txt` 列出了单文件与说明的校验值。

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

配方、升级曲线、产地和一条实测 17 回合的搭配见 [旅人成长手册](docs/05_growth.md)。[第八章成长实机图](docs/screenshots/v8/)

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
| [![大陆全图与探索进度](docs/screenshots/v9/mainland.png)](docs/screenshots/v9/mainland.png) | [![连战的逐光、焰心与长青配装](docs/screenshots/v7/relay.png)](docs/screenshots/v7/relay.png) |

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
| 手记 | `H` 大陆全图，`M` 当地手记，滚轮缩放、拖动平移，`R` 路标传送，长按退格返回本区路标 |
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

默认分支跟随已发布版本。若远端已有 `origin/feat/stage-9`，用 `git switch --track origin/feat/stage-9` 新建本地跟踪分支。已拿到 v9 工程的开发者可跳过克隆。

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

推荐用 Python 3.11 以上版本在工程外生成隔离副本。快速检查可以只跑第一行。下面各次测帧应顺序执行，关闭同时运行的录制、构建与其他测试。

```powershell
python -B checks/nine.py quick --prepare --headless nine_rig nine_walk nine_paths nine_atlas nine_saves nine_landings matte
python -B checks/nine.py campaign --full
python -B checks/nine.py pictures --display nine_sights nine_atlas nine_rig
python -B checks/nine.py timing-high --real-time --disable-vsync --display nine_perf
python -B checks/nine.py timing-standard --real-time --disable-vsync --display nine_perf --opts standard
```

[隔离入口](checks/nine.py)复用七、八章的检查，工作副本与测试档案放在同级 `ForestRPG-9-work`，报告写入 `checks/nine/<标签>/`。`--full` 共 50 项，包含从新档走到 60 个发现的 [seven_trek](checks/seven_trek.gd) 和从 Lv.1 走到满级双传说、四层深渊的 [eight_journey](checks/eight_journey.gd)。请使用新标签保留往次结果。可选的纯巡游练级测试为 `python -B checks/nine.py patrols --headless eight_grind`。在命令末尾加 `--opts merchant` 并换标签可复测行商路线。单独核对地形边缘可运行 `python -B checks/nine_mesh.py`。

[连续漫游](checks/nine_walk.gd)在灯塔设置一次起点，逐步发送移动、冲刺、空格与脉冲输入，逐物理帧检查场景、遮罩和落点。[往返检查](checks/nine_paths.gd)则使用未配装的初始角色，沿 12 条道路分别走一个来回。各段之间只为下一个独立用例设置起点。[帧时间探针](checks/nine_perf.gd)统计整段实际渲染间隔，计入过界自动存档。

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

### 第九章地形与 Windows 独立版

室外运行入口是 [overworld.tscn](scenes/overworld.tscn)。先看 [世界坐标与混合权重](scripts/overworld/geography.gd)、[装配](scripts/overworld/world.gd)、[地貌烘焙](blender/continent.py) 和 [资产复现步骤](docs/02_assets.md)。不要直接在旧模板里新增跨区传送门。六区逻辑共享 [玩家](scripts/player.gd) 与 [镜头](scripts/follow.gd)。

成长仍由 [升级与战利品](scripts/growth/progression.gd)、[星辉天赋](scripts/growth/talents.gd)、[星铁锻造](scripts/growth/smith.gd) 和 [深渊规则](scripts/growth/zenith.gd) 驱动。[实战测试](checks/eight_balance.gd)与[发育节奏](checks/eight_pace.gd)可用于检查平衡性。

重建独立版需将 `LANTERN_VENDOR` 指向含[指定版本导出模板、字体和许可文件](tools/windows_seven.json)的本地目录。产物写入同级 `ForestRPG-Win64-9`，不包含原始图片、测试和开发工具。需要保留现有包时，**给每条命令都加同一个 `--candidate test9`**，选用新的小写名称。

```powershell
python -B tools/windows_nine.py build
python -B tools/windows_nine.py zip
python -B tools/windows_nine.py mount --full
python -B tools/windows_nine.py mount --display nine_sights nine_atlas
python -B tools/windows_nine.py native fresh
```

`mount` 从 ZIP 解出的 EXE 直接加载内嵌资源，借助控制台运行外置测试。`native` 启动真实的解压程序，给每次测试分配独立的用户目录。原生测试需要 Windows 图形桌面和可用的音频输出。无参数的历史迁移验收还需要本机保留的各代验收档案，见 [native_nine.py](tools/native_nine.py)。其他开发者可在隔离工程用 [nine_saves.gd](checks/nine_saves.gd) 复现 20 个新旧坐标案例。

### 复现一镜到底

在已完成两档实时测帧的工程里，安装 `requirements.txt`，让 `ffmpeg` 和 `ffprobe` 可从命令行调用。使用一个全新的片名，例如 `river-run`。在 `ForestRPG-9-work` 所在磁盘预留至少 8 GiB 的录制空间。

```powershell
python -B checks/nine_movie.py river-run
python -B checks/nine_gallery.py --film river-run
.\Play.cmd --showcase
```

[影片脚本](checks/nine_movie.py)只裁去场景初始化和结束后的帧，按原速连续编码一段画面与同一时间的混音。输出包括视频、路线、完整性与声轨核对报告。确认 `ONE TAKE PASS` 并看完成片后，可清理本次生成的 `raw-river-run` 中间序列。本地离线页由 [nine_gallery.py](checks/nine_gallery.py) 生成，放在 `checks/nine/showcase.html`。历史相册仍在 `checks/eight/showcase.html`。

本机交付的放映页可用 [nine_pages.py](checks/nine_pages.py) 做离线验收。它使用 Microsoft Edge 和 Python Playwright，检查地名、曲线与整段播放。交付机完整性清单由 [nine_acceptance.py](checks/nine_acceptance.py) 核对，需要本地分支、历史测试档和保留的全部验收数据。

### 从哪里读起

第一次接手时，建议开发者或 AI 助手先读 01～04 四份文档，调数值或做配装时再看成长手册。历史章节保留了当时的本机路径和验收记录。

| 文档 | 适合查找的内容 |
|---|---|
| [01 · 项目规范](docs/01_spec.md) | 画面尺寸、相机、碰撞、跳跃和渲染约束 |
| [02 · 素材清单](docs/02_assets.md) | 角色帧、建筑、地形、着色器、配乐及生成方法 |
| [03 · 任务表](docs/03_tasks.md) | 各阶段范围与验收项目 |
| [04 · 进度日志](docs/04_progress.md) | 已完成的迭代、问题和实测记录 |
| [05 · 成长手册](docs/05_growth.md) | 等级表、天赋效果、材料产地与试炼策略 |

修改地形先看 [geography.gd](scripts/overworld/geography.gd) 和 [atlas.gd](scripts/overland/atlas.gd)，新增探索点看 [survey.gd](scripts/overland/survey.gd)，跳跃手感在 [player.gd](scripts/player.gd)，战斗逻辑集中在 [scripts/battle](scripts/battle/)。

### 提交改动前

1. 从当前目标版本建分支，一次 PR 聚焦一项玩法或修复。附复现路径、验证命令和结果，画面改动请在 PR 中配图。
2. 保留资源旁的 `.import` 和脚本的 `.uid`。像素贴图使用 Nearest、无损压缩并关闭 Mipmaps，3D 材质粗糙度至少 0.95、镜面高光为 0。保留 `assets/raw/` 的原始输入。
3. 先看 `git diff` 再暂存。干净检出后运行 `.\Play.cmd --prepare` 应保持工作树整洁。
4. 引擎缓存、测试产物、离线相册和第三方参考仓库由 [.gitignore](.gitignore) 排除。新增测试脚本放在 `checks/` 顶层，生成图片和报告放在其子目录。

## 致谢

感谢 [cayden970207/nb3-pixel-character-craft](https://github.com/cayden970207/nb3-pixel-character-craft) 提供像素角色白模、序列帧提取与稳定流程的开源参考。第三方仓库独立维护，克隆本项目无需初始化子模块。Windows 包附带 Godot 与字体的许可说明。
