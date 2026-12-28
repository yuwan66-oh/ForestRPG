<div align="center">

# 提灯旅人 · 苍林之歌

**第十章　第七封信**

单人 HD-2D 冒险　·　六地相连　·　十二封漂流信　·　四位首领　·　湖畔音乐会

[快速试玩](#快速试玩)　·　[本章手册](docs/06_story.md)　·　[随行地图](docs/mailmap.html)　·　[游玩指南](PLAY.md)　·　[成长手册](docs/05_growth.md)　·　[参与共创](#参与共创)

</div>

[![森荫镇，纸鸟掠过屋顶和灯下的邮筒](docs/screenshots/v10/cover.png)](docs/screenshots/v10/cover.png)

十年前的洪水里，邮差槐音送出过六封信。十年后，笺禾打开上锁的红邮筒，又摸到一封。寄信日期是涨水的那天，收件人的名字却被水洇掉了。

你要带着这封信去找当年的见证人。渔港有一支旧桨，高地有一架风车，雪岭的灯台上还有一尾在夜空游动的鳐鱼。等你知道了收件人是谁，就该由你决定，最后这封信要怎样送达。

**提灯旅人** 是用 Godot 4.7.2 制作的原创单人像素 RPG。六片旷野共用一块 272 × 218 米的大陆，过界时可以继续奔跑、跳跃和释放脉冲。第十章在原路上安放了 19 位新朋友、六地委托和一座藏在书里的图书馆。现在可以走进 5 座室内，挑战 4 位首领。原有 60 处发现、9 盏旅灯、6 条风铃赛道与四层星穹深渊仍有各自的进度。

| 森荫镇 · 收下旧信 | 云笺渡 · 跳上风里的纸船 |
|:---:|:---:|
| [![邮差笺禾](docs/screenshots/v10/postbox.png)](docs/screenshots/v10/postbox.png) | [![提灯显出浮舟](docs/screenshots/v10/skiff.png)](docs/screenshots/v10/skiff.png) |
| **无址书库 · 停摆的星钟** | **夜航灯台 · 折夜** |
| [![天窗下的装订师和浮书](docs/screenshots/v10/archive.png)](docs/screenshots/v10/archive.png) | [![折夜与旅人的星海对决](docs/screenshots/v10/flight.png)](docs/screenshots/v10/flight.png) |
| **邮路棋 · 每人四手** | **湖岸琴台 · 风寄归帆** |
| [![翻转蓝色和橙色的窗](docs/screenshots/v10/board.png)](docs/screenshots/v10/board.png) | [![六位乐手在湖边合奏](docs/screenshots/v10/concert.png)](docs/screenshots/v10/concert.png) |

<details>
<summary>看看邮路经过的原野和山脊</summary>

| 荧光林道 · 空中越界 | 霜星雪岭 · 古钟与冰湖 |
|:---:|:---:|
| [![携带脉冲跳进暮色](docs/screenshots/v9/crossing.png)](docs/screenshots/v9/crossing.png) | [![从冰湖看钟塔全貌](docs/screenshots/v9/ice_panorama.png)](docs/screenshots/v9/ice_panorama.png) |
| **微风高地 · 从观星台望向雪岭** | **苍苔秘谷 · 雾晶隘口** |
| [![隔山看见雪岭钟塔](docs/screenshots/v9/orrery.png)](docs/screenshots/v9/orrery.png) | [![花田、山石和荧光菇](docs/screenshots/v9/purple.png)](docs/screenshots/v9/purple.png) |

</details>

## 快速试玩

**Windows 免安装版**　完整解压 `Lantern-Traveler-10-Windows-x64.zip`，进入「提灯旅人 10」，双击 **提灯旅人 10.exe**。支持离线游玩，无需安装 Godot。默认 1280 × 720，使用 Vulkan。初次打开可[继承 9、8、7、6、5H 版旅程](PLAY.md#再次挑战与存档)。

**源码版**　用 Godot 4.7.2 stable 导入 [project.godot](project.godot)，等首次导入完成后按 F5，或在 Windows 双击 [Play.cmd](Play.cmd)。当前开发分支为 `feat/stage-10`。本地交付物与 Git 分开保管，公开版本以 [GitHub Releases](https://github.com/yuwan66-oh/ForestRPG/releases) 实际标签为准。

**第一次送信**　从森荫镇喷泉往左下走，在红邮筒前按 `E` 与笺禾说话。按 `L` 打开信册，选中下一站按 `E` 追踪。回到路上按 `H` 看整座大陆。遇到发亮的蜡印，靠近后按 `G`，再按 `E` 收信。老玩家选「继续旅程」，之前去过的地方、打赢的战斗都会有人记得。

**想随处走走**　镇里有人在找猫。桥边的雨铃会学着雨声响。收三封信就能去镇东南找藏书室，完成一份委托就能向那里的朋友讨教邮路棋。六地各有一位散步的乐手等你采风。打开信册按 `J`，听听自己已经写成的乐章。更多玩法见[邮路手册](docs/06_story.md)，解法折叠在最下方。

**随行地图**　用浏览器打开 [docs/mailmap.html](docs/mailmap.html)，可以找六地的乐手、漂流信笺和委托，按图钉只看一个地点。点「实走足迹」可拖动时间，看一趟从接信到回镇的旅程。可手动勾选，也可自行选取第九或十章存档对照。所有数据在当前标签页中处理，关闭后清空。GitHub 上可下载这一个 HTML 文件离线使用。

**离线放映**　在本机交付目录执行 `.\Play.cmd --showcase`。从十五段实机剪辑中选一个片段，翻阅二十张原图，或在页面上单独开关六件乐器，重奏游戏里的《风寄归帆》。影片用 60 FPS 固定步长录制。本机六地漫游与八处场景的[帧时间图](docs/screenshots/v10/timing.svg)和[完整测试记录](docs/04_progress.md#第十章验收记录)另列了两档画质的实时数据。第九章的[同路段帧时间曲线](docs/screenshots/v9/frame-time.png)和一镜到底放映页 `checks/nine/showcase.html` 依旧保留。

[![苍林全图与六地目的地](docs/screenshots/v9/mainland.png)](docs/screenshots/v9/mainland.png)

<details>
<summary>核对本地 10.0 Windows 包</summary>

在 ZIP 所在目录用 PowerShell 运行

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\Lantern-Traveler-10-Windows-x64.zip
```

本次 ZIP 的 SHA-256 为 `9fd8f20fbed88e1c30b231bc83bb4d509b17d572f6c1836338f180403e298e68`。EXE 已嵌入游戏资源和两套中文字体，未做代码签名。同目录的 `SHA256SUMS.txt` 列出了单文件与说明的校验值。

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

**解开星盘。** 打败苍林鹿神、月潮羽蛾、霜冠古鸮，升到 Lv.16，杖与披风都锻至 IV 阶。按 `Y` 查看条件，追踪森荫镇西桥北岸的入口。深渊让你用自己的装备、天赋与行囊副本挑战四层，记录同一趟的最少总回合。标题里的苍林连战仍使用三套预设，快慢按用时另算。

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
| 第七封信 | 野外 `L` 打开信册，`A / D` 翻页，上下选条目，`E` 追踪或装配，`B` 书签，`J` 乐谱 |
| 邮路棋 | 开局前 `F` 换票，`1–4` 选票，方向键选格，`E` 落子，`H` 提示 |
| 湖畔音乐会 | `1–6` 开关声部，空格全开或全关，`V` 隐藏界面，`P` 留影，`Esc` 离场 |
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

默认分支跟随已发布版本。若远端已有 `origin/feat/stage-10`，用 `git switch --track origin/feat/stage-10` 新建本地跟踪分支。已拿到 v10 工程的开发者可跳过克隆。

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

[共创回归脚本](checks/smoke.ps1) 会导入资源，检查标题、新旧地图、跳跃与落点阴影、通路、脉冲、双槽配装、古鸮战、成长、锻造、六境精英、河岸救援、旧档落点、发育节奏、深渊和材质，也检查送信、机关、棋局、书库、折夜和合奏。结尾应出现 `ForestRPG smoke PASS`。单独复测某项时，完成导入后可以执行

```powershell
& $env:GODOT_CONSOLE --headless --path . --fixed-fps 60 --script res://checks/frontier.gd
```

推荐用 Python 3.11 以上版本在工程外生成隔离副本。快速检查可以只跑第一行。下面各次测帧应顺序执行，关闭同时运行的录制、构建与其他测试。

```powershell
python -B checks/ten.py quick --prepare --headless ten_route ten_chambers ten_rules ten_archive ten_ensemble nine_walk nine_saves matte
python -B checks/ten.py campaign --full
python -B checks/ten.py pictures --display ten_route ten_steps ten_table ten_archive ten_ray ten_ensemble
python -B checks/ten.py my-route-high --real-time --disable-vsync --display nine_perf
python -B checks/ten.py my-route-standard --real-time --disable-vsync --display nine_perf --opts standard
python -B checks/ten.py my-scenes-high --real-time --disable-vsync --display ten_hotspots
python -B checks/ten.py my-scenes-standard --real-time --disable-vsync --display ten_hotspots --opts standard
```

[隔离入口](checks/ten.py)把工作副本与测试档放在同级 `ForestRPG-10-work`，报告写入 `checks/ten/<标签>/`。请给每次运行取一个新标签，保留往次结果。`--full` 共 68 项，包含从新档走到 60 个发现的 [seven_trek](checks/seven_trek.gd)、从 Lv.1 走到满级双传说和四层深渊的 [eight_journey](checks/eight_journey.gd)，以及从标题页到送信、回镇和读档的 [ten_journey](checks/ten_journey.gd)。前两条长路线都实际往返书库。可选的纯巡游练级测试为 `python -B checks/ten.py patrols --headless eight_grind`，换标签并在末尾加 `--opts merchant` 可复测行商路线。

常规回归结束后可运行 `python -B checks/ten.py encore --headless ten_afterword`。它从上一轮自然生成的 `journey10_final.cfg` 接续，分站验证六位棋友、书库、六位乐手及琴台。要在独立版内嵌资源复测，先跑 `mount ten_journey`，再跑 `mount ten_afterword`。

[连续漫游](checks/nine_walk.gd)在灯塔设置一次起点，逐步发送移动、冲刺、空格与脉冲输入，逐物理帧检查场景、遮罩和落点。[往返检查](checks/nine_paths.gd)则使用未配装的初始角色，沿 12 条道路分别走一个来回。各段之间只为下一个独立用例设置起点。[帧时间探针](checks/nine_perf.gd)统计整段实际渲染间隔，计入过界自动存档。[第十章分场景测帧](checks/ten_hotspots.gd)独立准备邮筒、信册、棋局、书库、乐谱、舞台、观景和折夜战，使用真实操作采样，截图读回与写盘安排在每段计时结束后。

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

### 第十章邮路与 Windows 独立版

先读[信册存档](scripts/post/mailbag.gd)和[居民坐标](scripts/post/roads.gd)，再看[情节](scripts/post/story.gd)、[递信交互](scripts/post/courier.gd)、[音乐会](scripts/post/orchestra.gd)及[信册界面](scripts/ui/letters.gd)。验收新机关时让角色亲自走到交互位置，同时回归旧路线和旧档。

室外运行入口是 [overworld.tscn](scenes/overworld.tscn)。先看 [世界坐标与混合权重](scripts/overworld/geography.gd)、[装配](scripts/overworld/world.gd)、[地貌烘焙](blender/continent.py) 和 [资产复现步骤](docs/02_assets.md)。不要直接在旧模板里新增跨区传送门。六区逻辑共享 [玩家](scripts/player.gd) 与 [镜头](scripts/follow.gd)。

成长仍由 [升级与战利品](scripts/growth/progression.gd)、[星辉天赋](scripts/growth/talents.gd)、[星铁锻造](scripts/growth/smith.gd) 和 [深渊规则](scripts/growth/zenith.gd) 驱动。[实战测试](checks/eight_balance.gd)与[发育节奏](checks/eight_pace.gd)可用于检查平衡性。

重建独立版需将 `LANTERN_VENDOR` 指向含[指定版本导出模板、字体和许可文件](tools/windows_seven.json)的本地目录。产物写入同级 `ForestRPG-Win64-10`，不包含原始图片、测试和开发工具。需要保留现有包时，**给每条命令都加同一个 `--candidate test10`**，选用新的小写名称。

```powershell
python -B tools/windows_ten.py build
python -B tools/windows_ten.py zip
python -B tools/windows_ten.py mount --full
python -B tools/windows_ten.py mount --display ten_cover ten_chambers ten_table ten_ray ten_archive ten_ensemble
python -B tools/windows_ten.py native fresh
```

`mount` 从 ZIP 解出的 EXE 直接加载内嵌资源，借助控制台运行外置测试。`native` 启动真实的解压程序，给每次测试分配独立的用户目录。原生测试需要 Windows 图形桌面和可用的音频输出。无参数的历史迁移验收还需要本机保留的各代验收档案，见 [第十章探针](tools/native_ten.py)和[旧档探针](tools/native_nine.py)。其他开发者可在隔离工程用 [nine_saves.gd](checks/nine_saves.gd) 复现 20 个新旧坐标案例。

**单独复测老玩家路线。** 用[旧档续章测试](checks/ten_veteran.gd)读取第九章独立版跑完第八章成长长线时留下的验收样本。在没有旧版验收目录的电脑上，直接用上面的 68 项回归即可。脚本只接受下述样本对应的 SHA-256，所有续写都在测试配置中完成。路线允许在独立测试点之间直接定位，交谈、交信、战斗和演奏均走游戏输入。

```powershell
$env:LANTERN_TEST_V9 = (Get-Item -LiteralPath '..\ForestRPG-Win64-9\work\mounted\eight_journey\LanternTraveler9\route8_ascended.cfg').FullName
python -B checks/ten.py my-old-trip --headless ten_veteran
python -B tools/windows_ten.py mount --display ten_veteran
```

### 复现随行地图

[生成器](checks/ten_atlas.py)直接读取游戏的六地坐标、纸面投影、居民和信笺。网页模板、Figtree 字体许可和一趟新档的实走轨迹在 [tools/postal](tools/postal/)。校对地图只需 Python。浏览器交互测试另需 Edge 和 Python Playwright。

```powershell
python -B checks/ten_atlas.py --check
python -B checks/ten_map_browser.py map-local
```

改动地点后执行 `python -B checks/ten_atlas.py` 并检查 `docs/mailmap.html` 的差异。主线路径变更时，用 `python -B checks/ten.py trace-new --headless ten_track` 实走。检查通过后，执行 `python -B checks/ten_atlas.py --trace checks/ten/trace-new/footprints.json` 更新足迹。

### 复现章节短片

安装 `requirements.txt`，让 `ffmpeg` 和 `ffprobe` 可从命令行调用。使用全新的片名，例如 `letter-run`。在 `ForestRPG-10-work` 所在磁盘预留至少 10 GiB 的录制空间。

```powershell
python -B checks/ten_movie.py letter-run
python -B checks/ten_gallery.py --film letter-run
.\Play.cmd --showcase
```

[影片脚本](checks/ten_movie.py)在镜头间准备相应进度，按原速保留指定区间的画面和同一时刻的游戏混音。确认 `CHAPTER FILM PASS` 并看完成片后，可清理本次录制的 `raw-letter-run` 中间序列。[放映页生成器](checks/ten_gallery.py)使用已提交的二十张原图和六道游戏音轨，输出 `checks/ten/showcase.html`。

本机用 `python -B checks/ten_pages.py my-screening --playback` 在 Edge 里检查离线页面、声部开关和整片播放，需要 Python Playwright。[启动检查](checks/ten_launch.py)的 `--windows` 模式需要 psutil。[交付机核对](checks/ten_acceptance.py)还需要本地分支、历代独立版、历史档案及本次全部验收数据。共创环境可直接运行上面的 `smoke.ps1` 或 `checks/ten.py`。

**从干净检出验证启动。** Windows 开发者在本地提交后可运行 `python -B checks/ten_checkout.py my-checkout`。它在工程外临时检出当前提交的跟踪文件，无缓存导入，再跑 39 项共创检查。最后比对原工程和检出副本的文件哈希，释放临时副本，日志与测试档另存。没有历史验收档案也能运行。

### 从哪里读起

第一次接手时，建议开发者或 AI 助手先读 01～04 四份文档，调数值时看成长手册，续写故事前看邮路手册。历史章节保留了当时的本机路径和验收记录。

| 文档 | 适合查找的内容 |
|---|---|
| [01 · 项目规范](docs/01_spec.md) | 画面尺寸、相机、碰撞、跳跃和渲染约束 |
| [02 · 素材清单](docs/02_assets.md) | 角色帧、建筑、地形、着色器、配乐及生成方法 |
| [03 · 任务表](docs/03_tasks.md) | 各阶段范围与验收项目 |
| [04 · 进度日志](docs/04_progress.md) | 已完成的迭代、问题和实测记录 |
| [05 · 成长手册](docs/05_growth.md) | 等级表、天赋效果、材料产地与试炼策略 |
| [06 · 邮路手册](docs/06_story.md) | 旧信与回信、隐藏书库、机关、邮路棋、六人合奏及折夜打法 |

修改地形先看 [geography.gd](scripts/overworld/geography.gd) 和 [atlas.gd](scripts/overland/atlas.gd)，新增探索点看 [survey.gd](scripts/overland/survey.gd)，跳跃手感在 [player.gd](scripts/player.gd)，战斗逻辑集中在 [scripts/battle](scripts/battle/)。

### 提交改动前

1. 从当前目标版本建分支，一次 PR 聚焦一项玩法或修复。附复现路径、验证命令和结果，画面改动请在 PR 中配图。
2. 保留资源旁的 `.import` 和脚本的 `.uid`。像素贴图使用 Nearest、无损压缩并关闭 Mipmaps，3D 材质粗糙度至少 0.95、镜面高光为 0。保留 `assets/raw/` 的原始输入。
3. 先看 `git diff` 再暂存。干净检出后运行 `.\Play.cmd --prepare` 应保持工作树整洁。
4. 引擎缓存、测试产物、离线相册和第三方参考仓库由 [.gitignore](.gitignore) 排除。新增测试脚本放在 `checks/` 顶层，生成图片和报告放在其子目录。

## 致谢

感谢 [cayden970207/nb3-pixel-character-craft](https://github.com/cayden970207/nb3-pixel-character-craft) 提供像素角色白模、序列帧提取与稳定流程的开源参考。第三方仓库独立维护，克隆本项目无需初始化子模块。Windows 包附带 Godot 与字体的许可说明。
