# 02 素材路径清单

## 10.0 · 第七封信

本章新增 22 个 GLB、166 张运行时 PNG、9 道循环音轨、5 个短音效及对应的 202 份 `.import`。人物、场景、邮票和音乐都可以离线生成。已有原画由 `assets/raw/.gdignore` 隔离。场景导入仍通过 [cottage_import.gd](../scripts/cottage_import.gd) 处理像素材质。`docs/screenshots/v10` 中的截图用于阅读文档。

### 人物和纸面

| 文件 | 规格与用法 | 源脚本 |
| --- | --- | --- |
| `assets/characters/folk/ten_*.png` 中的十二位居民、装订师、煤球 | 432 × 72，每人六帧，含待机与动作变化 | [ten_folk.py](../tools/ten_folk.py) |
| `assets/characters/folk/ten_song0.png` 至 `ten_song5.png` | 864 × 72，六位乐手各十二帧，行走和演奏共用一张图 | [ten_band.py](../tools/ten_band.py) |
| `assets/characters/boss/ten_ray.png` | 2560 × 1536，每格 320 × 256。六行依次为巡航、施法、俯冲、晨曦、破防、风暴，每行八帧 | [ten_ray.py](../tools/ten_ray.py) |
| `assets/characters/folk/ten_little.png` | 384 × 40，八帧幼鳐，独立的旅伴轮廓 | [ten_ray.py](../tools/ten_ray.py) |
| `assets/ui/ten_cards.png` | 180 × 312，六地信笺风景 | [ten_cards.py](../tools/ten_cards.py) |
| `assets/ui/ten_levels.png` | 1024 × 6，每道乐谱对应一行强度值，用于节奏显示 | [score_company.py](../tools/score_company.py) |

邮票的图案、旋转后的镜面光路、棋盘与文字由游戏绘制。与落子有关的偏移量取自 [lamps.gd](../scripts/post/lamps.gd)，卡面与判定共用同一套形状。

### 地图与放映资料

[邮路图](mailmap.html)内嵌 `assets/ui/nine/mainland.png`、`assets/ui/ten_cards.png`、`assets/ui/lamp.png` 和 19 张居民图集。[页面模板](../tools/postal/atlas.html)、[排版](../tools/postal/atlas.css)与[交互](../tools/postal/atlas.js)保存在 `tools/postal/`。数字使用 Figtree，依 [SIL Open Font License](../tools/postal/OFL.txt) 随单页分发。中文用系统字体。[实走足迹](../tools/postal/footsteps.json)只保存公开测试路线上的时间和厘米坐标，不带玩家存档。

20 张[实机原图](screenshots/v10/)来自本章测试。正式影片与可单独开关声部的放映页存放于本机的 `checks/ten/`，不随 Git 分发。玩家直接打开邮路图就能使用，无需影片。

### 房间和道具

Blender 源文件和建模脚本位于 `blender/`，运行时均为 `assets/models/ten_*.glb`。下表省略 `ten_` 前缀。模型内嵌纹理导入后会生成 142 张带模型名前缀的 PNG。请一并跟踪贴图和导入侧文件。

| 建模脚本 | 保存的工程 | 导出的模型 |
| --- | --- | --- |
| [ten.py](../blender/ten.py) | `ten.blend` | post、letter、crane、kite、bell、beacon、spire、grove、mirror、moor、sled |
| [ten_flight.py](../blender/ten_flight.py) | `ten_compass.blend` | compass，夜航灯台的黄铜星盘 |
| [ten_archive.py](../blender/ten_archive.py) | `ten_archive.blend` | case、doorway、folio、iris、leaf、rose、tome |
| [ten_company.py](../blender/ten_company.py) | `ten_company.blend` | bandstand、score、note |

书库配套 [archive_sky.gdshader](../scripts/post/archive_sky.gdshader)，灯台使用 [night_sky.gdshader](../scripts/post/night_sky.gdshader)。查看远近景时同时检查舞台脚下阴影、护栏、悬空书页、琴台与岸边水面的相对高度。

### 乐曲和音效

所有文件位于 `assets/audio/journey/`。OGG 为 32 kHz 双声道，WAV 为 44.1 kHz 单声道。读入素材的实际采样率由引擎负责转换。

| 曲目 | 文件 | 循环或触发 |
| --- | --- | --- |
| 《云端有信》 | `ten_flight.ogg` 与 `ten_squall.ogg` | 64 秒，夜航战与变奏对齐 |
| 《灯落在第几页》 | `ten_pages.ogg` | 80 秒，书库五拍子与钟声 |
| 《风寄归帆》 | `ten_tune0.ogg` 至 `ten_tune5.ogg` | 每声部 2,048,000 个立体声采样帧，64 秒循环。顺序为短琴、竹笛、竖琴、弦琴、手鼓、雪铃 |
| 旧邮路 | `ten_drop.wav`、`ten_glass.wav`、`ten_stamp.wav`、`ten_wing.wav`、`ten_dawn.wav` | 对话、机关、投递与夜航演出 |

### 在开发副本重制

使用仓库根目录，Python 环境见 [README](../README.md#重制素材)。设置好 FFmpeg 和 Blender 5.3.1，先出人物与音乐，再导出模型并重新导入。已签收的项目和历史录制保留在原路径，重制工作放在新的副本中。

```powershell
python -B tools/ten_folk.py
python -B tools/ten_band.py
python -B tools/ten_cards.py
python -B tools/ten_ray.py
python -B tools/ten_sounds.py
python -B tools/score_ten.py
python -B tools/score_archive.py
python -B tools/score_company.py
foreach ($name in 'ten','ten_flight','ten_archive','ten_company') {
    & 'D:\Blender\blender.exe' --background --factory-startup --python-exit-code 1 --python "blender/$name.py"
    if ($LASTEXITCODE) { throw "Blender $name" }
}
.\Play.cmd --prepare
python -B checks/ten.py assets10 --prepare --headless matte ten_people ten_shelves ten_promenade ten_ensemble
```

把 `assets/` 下实际出现的导入文件与 Git 索引核对。影视展示使用 [ten_movie.gd](../checks/ten_movie.gd) 和 [ten_movie.py](../checks/ten_movie.py)，放映页使用 [ten_gallery.py](../checks/ten_gallery.py)。`--collect` 只在已有对应独立版渲染记录时使用。


## 9.0 · 山海同途

六地共用一个地形、材质和手记坐标系。所有生成脚本均读取仓库内相对路径。常规试玩只需要提交的运行时资源，无需本地重制资产。

| 内容 | 源文件与生成过程 | 运行时 |
| --- | --- | --- |
| 海岸、分水岭、溪流与大路 | [continent.py](../blender/continent.py) 从 `geography.gd` 与 `atlas.gd` 读取六地原点、范围和水道，定义 21 段道路折线与起伏。`nine.py` 烘焙为 [nine.blend](../blender/nine.blend) | [nine_land.glb](../assets/models/nine_land.glb) 含 45 块干地与岸壁。地面 74,288 个三角形同时构成碰撞。海面用 [tide.gdshader](../scripts/overworld/tide.gdshader) |
| 连续地表 | [paint_nine.py](../blender/paint_nine.py) 读取原六块地表，沿弯路与不规则边缘混色，用像素色块过渡。`blender/nine_art/IXEarth.png` 为 4352 × 3488，每米 16 像素 | `assets/models/nine_land_IXEarth.png`、`nine_land_SixBasalt.png`。脚步音色也从地表采样 |
| 红旗与石灯 | [nine_markers.py](../blender/nine_markers.py) 用木、岩、金边和色块纹理组装 [nine_markers.blend](../blender/nine_markers.blend) | `assets/models/nine_pennant.glb`、`nine_cairn.glb` 及同前缀的像素贴图 |
| 林带、花田和旅灯位置 | [plant_nine.py](../blender/plant_nine.py) 按地形与道路留白生成 [pass_data.gd](../scripts/overworld/pass_data.gd) | [passes.gd](../scripts/overworld/passes.gd) 额外布置 466 组林木、菌伞或晶簇，355 片花草，34 旗与 9 盏灯。复用真树干、弯曲叶卡和既有植被 |
| 手绘风格大陆图 | [paint_chart.py](../blender/paint_chart.py) 在同一个格网上画海岸、洼地、桥、道路、树木和地标 | [mainland.png](../assets/ui/nine/mainland.png) 为 792 × 478。地图纸张坐标 X −56～232、Z −123～113，包含外海留白。点位和人物由 [cartography.gd](../scripts/ui/cartography.gd) 叠加 |
| 声音 | 沿用六地原创循环、灯会变奏、风声、水滴与提灯音效 | `assets/audio/journey/` 中的 `meadow`、`dusk`、`six_meadowwind`、`six_nocturne`、`seven_amber`、`seven_polar`、`seven_lanterns`，由 [soundscape.gd](../scripts/overworld/soundscape.gd) 调配 |

### 在开发副本中重制地貌

Python 3.11 以上版本安装根目录 [requirements.txt](../requirements.txt)。Blender 5.3.1 使用自带的 Python。以下命令会改写派生贴图、模型、源场景和布景清单。改动原点或水道后整组重建，使用新的验收标签。

```powershell
python -B blender/paint_nine.py
python -B blender/plant_nine.py
python -B blender/paint_chart.py
& 'D:\Blender\blender.exe' --background --factory-startup --python-exit-code 1 --python blender/nine.py
& 'D:\Blender\blender.exe' --background --factory-startup --python-exit-code 1 --python blender/nine_markers.py
Copy-Item -LiteralPath blender/nine_art/IXEarth.png -Destination assets/models/nine_land_IXEarth.png
python -B checks/nine_mesh.py
python -B checks/nine.py rebuild9 --assets --prepare --headless nine_rig nine_paths nine_landings matte
python -B checks/nine.py views9 --display nine_sights nine_atlas nine_walk
```

在 Godot 里使用 [cottage_import.gd](../scripts/cottage_import.gd) 统一处理 GLB 材质。Blender 输出的纹理采样器固定为 `9728`，导入 PNG 禁用 mipmaps 与有损压缩。第九章新增 18 份 `.import`，包括 3 个模型与 15 张贴图。保留模型提取贴图、导入参数和脚本 UID。不得改写 `assets/raw/` 中的六张 JPG。

[第九章实机图](screenshots/v9/)保留 1280 × 720 原始帧。`frame-time.png` 是对应实测 CSV 的图表。开发机上的完整实录、时序、逐帧报告和页面保存在 `checks/nine/`，不进源码包。Windows 版内嵌资源、中文字体与授权说明由 [导出入口](../tools/windows_nine.py) 和 [打包脚本](../tools/pack_seven.py) 准备。

## 8.0 · 星穹与炉火

沿用四向旅人、鹿神原画与动作、羽蛾、古鸮和六地所有场景。新武器改变提灯的发光颜色与光晕，保留角色轮廓。六张原始 JPG 和 `assets/raw/.gdignore` 保持原样。所有下列运行时素材和 35 份新的导入配置随分支提交。

### 南河与西桥的三维模块

可编辑工程在 [eight.blend](../blender/eight.blend)。九张 32 × 32 像素图均已内嵌，并在 [eight_art](../blender/eight_art) 留有相对路径的可编辑副本。依次用 [paint_eight.py](../blender/paint_eight.py) 绘制贴图、用 Blender 5.3.1 无头运行 [eight.py](../blender/eight.py) 建模导出。

| 模型与用途 | 顶点 / 面 | Godot 入口 |
| --- | ---: | --- |
| [锻造工坊](../assets/models/eight_smith.glb)，南河桥头的锤旗、炉火与砧台 | 726 / 521 | [工坊与采集](../scripts/growth/foundry.gd) |
| [星铁矿脉](../assets/models/eight_seam.glb)，六地各两处，可再生 | 202 / 143 | [装备数据](../scripts/growth/smith.gd) |
| [深渊星盘](../assets/models/eight_dial.glb)，西桥北岸的入口 | 1,572 / 1,100 | [星盘](../scripts/growth/starchart.gd) 与[刻度着色器](../scripts/growth/starchart.gdshader) |

GLB 采样器的放大与缩小过滤均为 9728（Nearest）。Godot 导入后在 `assets/models/` 另有 18 张 `eight_*_VIII*.png`，同一张黄铜或玄武岩材质可以服务多个模型。三维材质粗糙度不低于 0.95，镜面反射强度 0。

### 角色、界面与声音

| 资源 | 制作方式与规格 | 游戏用途 |
| --- | --- | --- |
| `assets/characters/folk/eight_*.png` | [精英动画生成器](../tools/eight_watch.py)，每只 768 × 128，横排 6 帧 | Main 赤穗侯爵、ForestTrail 夜萤蜂后、Windward 晴空剑卫、Harbor 珀壳王蟹、Tidevault 月影灵狐、Ridge 雪冕狐王 |
| [守望光环](../scripts/growth/corona.gdshader) | 空间着色器生成刻纹、旋转菱星和呼吸光 | [光环节点](../scripts/growth/corona.gd) 使用区域配色 |
| [星群、装备、素材](../assets/ui/eight) | [像素图标生成器](../tools/eight_icons.py)，每格 32 × 32 | `stars.png` 18 节点、`equipment.png` 10 件装备、`materials.png` 11 种素材 |
| `assets/audio/journey/eight_*.wav` | [离线音效合成](../tools/eight_chimes.py)，44.1 kHz、16 位双声道 PCM | `rise` 升级、`node` 点星、`forge` 开炉、`ore` 采矿或换装、`summon` 引怪铃 |

[素材复验](../checks/eight_art.py) 会在工程外的工作副本里重制九张原贴图、三个 GLB、六张动画条、三张图标集和五段音效。26 份输出逐字节比较，另在 Blender 打开编辑库核实网格和内嵌像素。命令为 `python -B checks/eight_art.py`，本次复现使用 Blender 5.3.1、Pillow 11.1.0 与 NumPy 2.4.6。Blender 路径可用 `BLENDER` 指定。

### 实机原图与离线手册

[手册打包器](../checks/eight_planner.py)把 [HTML 模板](../tools/eight_manual.html)、[实机数值表](../checks/eight_tables.gd)和六张既有 PNG 合成 `checks/eight/planner.html`。只用提灯、旅人、饰品、天赋、装备和材料图标，保持原图字节和最近邻显示，不需要下载字体或图片。游戏、制表脚本和手册可分开使用。

[分支图册](screenshots/v8) 选自一次完整游玩和加载 Windows 包内资源的图形用例，均为原生 1280 × 720。运行 [eight_gallery.py](../checks/eight_gallery.py) 核对源文件并生成 36 图 ZIP，另选 16 张收进 Git。本地图片索引 `checks/eight/screens.json` 保留场景、来源与 SHA-256。运行游戏无需图片索引、影片或测试产物。

### Windows 字体、场景与验证目录

- 开发分支收录 831 份 `.import`。第八章新增 35 份。构建脚本在隔离的导出目录另做两份字体导入配置。Windows 版内嵌的 Noto Sans SC 与 Noto Serif SC 子集，均包含这次需要的 1,248 个码位，含 1,132 个汉字。禁用字体回退时也会逐字验证。
- 发布目录为 `../ForestRPG-Win64-8/release/`。本次独立验收目录为 `../ForestRPG-Win64-8/candidates/purse/`。[打包入口](../tools/windows_eight.py)的 `--candidate` 用于把构建、解压、图形输出与旧交付分开。送入构建的项目文件共 1,848 份，不收录原始图、编辑工具和测试存档。
- 原生程序内有 1,855 个资源条目，其中包括 624 份纹理、72 份编译脚本、15 份着色器、64 份采样音频与 17 份 Ogg。两次在新目录中首次导入时，12 份场景和 126 份模型生成的内部节点编号不同。详细对照见 [eight_exports.py](../checks/eight_exports.py)。保留同一份导入缓存重导时，EXE 校验值一致。
- 正式程序的图形测试在 `candidates/purse/evidence/mounted/` 下留有 10 组、135 张原始图。原生 Windows 程序的界面、操作记录、音频及存档验证在 `candidates/purse/evidence/native/`。以上目录均在工程之外。

### 逐站实机性能对照

[帧率手记生成器](../checks/eight_benchbook.py)读取每次测试目录中的 `performance.json` 与 `bench_*.png`，使用[页面模板](../tools/eight_benchbook.html)生成 `checks/eight/timings.html`。例如运行 `python -B checks/eight_benchbook.py check_speed8`。可以给出多个完整标签。每次测试需包含全部 26 站、两档画质。页面可同时展示通过和未达标的完整轮次，支持方向键、排序和原图查看。读取的都是本机相对路径。

交付用的 `checks/eight/performance.html` 还包含独立版 10 次启动预热后的原始画面。原图保存在工程同级的 `ForestRPG-Win64-8/candidates/purse/evidence/performance/`。若要在验收机复核，先生成 `acceptance.json`，再执行 `python -B checks/eight_benchbook.py --delivery --test`。浏览器检查另需 Edge 与 Python Playwright，页面本身能离线打开。

### 影片与成长记录

[录像路线](../checks/eight_movie.gd)从空旅程开始，给完整玩法脚本加上摄像时点。[收录与剪辑](../checks/eight_cinema.py)按同一局的实机时间选镜头，沿用游戏内的音乐和音效。七处静态菜单有最近邻放大镜头。全片保留 60 帧原速。[六章与玩法字幕](../checks/eight_chapters.py)根据镜头帧号生成，MP4 内字幕默认关闭。

[本地展映页生成器](../checks/eight_album.py)读取实录的六个成长节点。饰品和提灯数据取自隔离的验证存档。页面只带面板、配装码和时间索引，运行时不需要存档。[浏览器脚本](../checks/eight_pages.py)覆盖本地文件播放、章节选择、原图翻页和试算跳转。

* `checks/eight/Lantern-Traveler-8.mp4`　实机短片，H.264、1280 × 720、立体声 AAC、83.05 秒。
* `checks/eight/Lantern-Traveler-8-Screenshots.zip`　36 张实机原图。
* `checks/eight/showcase.html`　展映与图册，保留原目录的相对位置。`checks/eight/planner.html` 可单独使用。
* `checks/eight/cinema/`　录制日志、时间索引、混音测量、`guide.srt` 字幕与逐帧对照数据。

这些输出只在本次交付目录生成。Git 保留程序、图册和复验办法。

## 7.0 · 晚潮与霜钟

工程用 [Blender 5.3.1 编辑库](../blender/seven.blend) 保存 42 个新增模块和 26 张内嵌像素贴图，按用途排成六组。游戏加载 `assets/models/seven_*.glb`，地图在场景运行时组合。鹿神、四向旅人及 `assets/raw/` 中的 6 张原始 JPG 和 `.gdignore` 均保持原样。

### 三维模块与场景

下表列出主要模型名，均以 `seven_` 开头。场景布局在 [expanse.gd](../scripts/overland/expanse.gd)，室内配置见 [shelter.gd](../scripts/overland/shelter.gd)。

| 入口 | 代表模型或材质 | 交互与表现 |
| --- | --- | --- |
| [渔港](../scenes/harbor.tscn) | harbor、jetty、dory、cutter、market_red、market_sea、maple、reeds、gull | 船身起伏、金橙水纹、落叶、市集与钓点 |
| 海岬 | cape_bank、cape_step、cape_cliff、beacon_base、beacon、lotus、lantern | 灯塔、阶梯、归帆灯会与莲灯 |
| [守灯人的小屋](../scenes/watchroom.tscn) | keeper、chart、barrels | 读航海图，解开夜景线索 |
| [雪岭](../scenes/ridge.tscn) | ridge、massif、pine、frost_bank、frost_step、frost_cliff、seal、crystal | 轻滑冰面、冰钓、雪松、薄冰墙 |
| [雪松驿站](../scenes/snow_inn.tscn) | lodge 与既有室内家具 | 暖炉、休整与炭火料理 |
| [钟塔战场](../scripts/seven/clock_roof.gd) | toll、clock、minute、hour、ruin、escapement、zodiac | 分离指针、双钟与主钟、悬空星盘 |
| 提灯探索 | starstep、relief_sail、relief_owl | 临时支撑面和两幅记忆壁画 |

[黄昏水面](../scripts/overland/sunset.gdshader)、[脉冲波纹](../scripts/overland/pulse.gdshader)、[鱼群与冰眼](../scripts/seven/shoal.gdshader) 和 [星空](../scripts/seven/clocksky.gdshader) 使用独立着色器。玻璃与水面亮纹通过色彩和发光绘制。GLB 导入继续使用 [cottage_import.gd](../scripts/cottage_import.gd) 统一哑光与最近邻。

### 角色与图鉴

| 文件 | 尺寸和分帧 | 绘制工具 |
| --- | --- | --- |
| `assets/characters/folk/seven_fisher.png`、`seven_trader.png` | 每人 6 格，每格 72 × 72 | [paint_fishing.py](../tools/paint_fishing.py) |
| `assets/characters/folk/seven_{acorn,bee,crab,fox}.png` | 各 6 格，每格 96 × 96 | [paint_critters.py](../tools/paint_critters.py) |
| [霜冠古鸮](../assets/characters/boss/seven_owl.png) | 整张 2816 × 1608，8 列 × 6 行，单格 352 × 268，48 帧 | [paint_owl.py](../tools/paint_owl.py) |
| `assets/ui/seven/specimens.png`、`pins.png` | 320 × 80 风物册、440 × 40 饰品与物件 | [paint_fishing.py](../tools/paint_fishing.py) |
| `assets/ui/seven/Harbor.png`、`Ridge.png` | 两张 352 × 239 地区图 | [paint_atlas.py](../tools/paint_atlas.py) 加 `--seven` |
| [六地手绘总图](../assets/ui/seven/world.png) | 396 × 239，路径、标记与定位由界面叠加 | [paint_chart.py](../tools/paint_chart.py) |

### 声音与导入

新增音频位于 `assets/audio/journey/`。用 [score_seven.py](../tools/score_seven.py) 合成两段地区循环和古鸮战的同步声部，用 [score_lanterns.py](../tools/score_lanterns.py) 合成夜港曲和烟火声。五份 OGG 都是 32 kHz。琥珀湖畔 `seven_amber` 68.571 秒，雪岭 `seven_polar` 66.667 秒，归帆灯会 `seven_lanterns` 60 秒。钟塔的 `seven_hours` 与 `seven_strike` 都是 1,920,000 帧，保持同起点、同长度以支持觉醒叠奏。另有 13 个 WAV，覆盖抛竿、收线、成交、料理、脉冲、薄冰、三座古钟、古鸮与烟火等。

素材已随库提供。下列命令仅供开发者在另建的开发副本中重制，使用 [requirements.txt](../requirements.txt) 与本机 Blender。首次重建 GLB 后用隔离副本生成导入参数，确认变更再提交。

```powershell
python -B blender/paint_seven.py
& 'D:\Blender\blender.exe' --background --factory-startup --python-exit-code 2 --python blender/seven.py
python -B tools/paint_atlas.py --seven
python -B tools/paint_chart.py
python -B tools/paint_fishing.py
python -B tools/paint_critters.py
python -B tools/paint_owl.py
python -B tools/score_seven.py
python -B tools/score_lanterns.py
python -B checks/seven.py retexture --prepare --assets
python -B checks/seven.py recheck --prepare --suite --display seven_art seven_maps
```

本版增加 267 份 `.import`，含 42 个 GLB、195 个从模型提取的 PNG、12 个角色及界面 PNG、18 个音频。全库 796 份导入文件、71 份 UID。GLB 相邻的像素贴图参与导入，须与 GLB 一起保留。文档中的 [15 张实机图](screenshots/v7/) 由上级 `.gdignore` 隔离。30 图原图包、MP4、回归输出、导出程序与第三方模板单独留在本地。

## 6.0 · 风与潮的回声

本节路径均相对开发工程。原始 JPG 和此前生成的角色、鹿神、橡树、建筑、音轨原样保留。四向旅人继续使用 S、N、E 三套序列及 E 的水平镜像。贴图只在模型与精灵生成环节写出，运行时不访问 `assets/raw/`。

### 可进入的场景与模块

| 文件 | 用途 |
| --- | --- |
| [main.tscn](../main.tscn)、[forest_trail.tscn](../scenes/forest_trail.tscn) | 扩建镇与林道。标题实景保留原中心构图。原分支 [hearth_inn.tscn](../scenes/hearth_inn.tscn) 与 [boss_arena.tscn](../scenes/boss_arena.tscn) 继续使用 |
| [windward.tscn](../scenes/windward.tscn)、[tidevault.tscn](../scenes/tidevault.tscn)、[bakehouse.tscn](../scenes/bakehouse.tscn) | 微风高地、苍苔秘谷、麦香工坊。分别由 `scripts/overland/wild.gd` 和 `bakery.gd` 装配 |
| [atlas.gd](../scripts/overland/atlas.gd)、[landscape.gd](../scripts/overland/landscape.gd)、[valley.gd](../scripts/overland/valley.gd) | 地图数据、碰撞面、风车、树木、岩壁、浅滩、光束、崖下远景与飞鸟 |
| [survey.gd](../scripts/overland/survey.gd)、[excursions.gd](../scripts/overland/excursions.gd)、[bells.gd](../scripts/overland/bells.gd) | 全图 40 个探索点、护符和机关、四组风铃计时 |

### Blender 真 3D

新增 46 个 `assets/models/six_*.glb`，下列名称省略 `six_` 和扩展名。纹理来源为 [blender/frontier_art](../blender/frontier_art/)，建模源文件是 [frontier.blend](../blender/frontier.blend)。植物之间共享批次。树冠复用 [oak.glb](../assets/models/oak.glb) 的弯曲叶卡。

| 系列 | 模型 |
| --- | --- |
| 地表与岩层 | `vale`、`stream`、`breeze`、`grotto` 使用 2048² 像素地表，另有 `crag`、`butte`、`scar` |
| 三级地貌材质 | `field`、`moss`、`sun` 分别搭配 `_step`、`_bank`、`_cliff`、`_stone`，共 12 个平台模块 |
| 通路和工坊 | `span`、`pier`、`stump`、`crate`、`mill`、`rotor`、`oven`、`bread`、`loaves` |
| 机关和地标 | `sign`、`chimes`、`beacon`、`rune`、`orrery`、`vault`、`ember` |
| 植被、飞鸟和晶簇 | `orchard`、`corn`、`daisy`、`sunny`、`poppy`、`bells`、`parasols`、`swift`、`wing`、`beryl`、`amethyst` |

### 2D 像素与手记

| 路径 | 说明 |
| --- | --- |
| [luna.png](../assets/characters/frontier/luna.png) | 8 列 × 3 行、24 帧独立像素羽蛾。[战斗脚本](../scripts/battle/moth.gd)负责飞舞、蓄势、破防和觉醒，沿用角色纸片的最近邻与脚下阴影 |
| `assets/characters/frontier/{chipmunk,frog,butterfly}.png` | [野生动物](../scripts/overland/wildlife.gd)共 24 个松鼠与蛙活动点，四区各 25 只蝴蝶。动物无实体阻挡 |
| `assets/ui/frontier/{Main,ForestTrail,Windward,Tidevault}.png` | 四张手记底图。地点图标、指针和路线由 [cartography.gd](../scripts/ui/cartography.gd) 与 [atlas_menu.gd](../scripts/ui/atlas_menu.gd) 根据游玩进度绘制 |
| `scripts/overland/{landing,chalk}.gdshader` | 起跳落点环与计时路线圆环。玩家头灯、屋后透明和遮挡金色轮廓沿用原系统 |

### 原创音频

新增文件均在 `assets/audio/journey/`。连续音轨为 32 kHz 立体声 Ogg，导入时循环。音量和边界采样见 [music.json](../checks/six/music.json)。

| 文件 | 听到的位置 |
| --- | --- |
| `six_meadowwind.ogg`，60 s | 微风高地，风车与麦田 |
| `six_nocturne.ogg`，64 s | 苍苔秘谷，岩壁与水光 |
| `six_luna.ogg`、`six_eclipse.ogg`，各 60 s | 羽蛾战的基础层和绯月层，AudioStreamSynchronized 同步 |
| `six_wind.ogg`、`six_drops.ogg`，各 24 s | 风、虫鸣、溪水与滴声 |
| `leap.wav`、`rescue.wav`、`land_{timber,grass,slate,earth}.wav` | 起跳、救援、四类地表落地 |
| `six_{chipmunk,frog,butterfly}.wav` | 松鼠、青蛙、萤蝶的短音 |

### 实机输出与离线合集

- [28 张实机原图](../checks/six/gallery/)与[截图清单](../checks/six/gallery/index.json)逐张对应本轮验收输出。每项注明拍摄方式、来源文件和校验值。[截图压缩包](../checks/six/Lantern-Traveler-6-Screenshots.zip)保留原 PNG。
- [探索实录](../checks/six/Lantern-Traveler-6.mp4)为 60 FPS、H.264 与双声道 AAC。分段、混音和解码记录在 [cinema](../checks/six/cinema/)。[图册生成器](../checks/six/fieldguide.py)从游戏地点表和[模板](../tools/showcase6.html)生成[工程首页](../showcase.html)与[验收目录入口](../checks/six/showcase.html)。
- [独立版构建脚本](../tools/pack_six.py)与[合集打包脚本](../checks/six/collector.py)共用同一份已验证的游戏程序。合集附带离线图册、28 张截图、四张底图、提灯图标、四地原声和影片。包体与校验值见[交付清单](../checks/six/SHA256SUMS.txt)。

### 在开发副本重制第六阶段资源

下列命令会重写相应生成物。直接游玩、日常测试和查看相册都不需要运行。Blender 5.3.1 无头导出使用当前项目的导入脚本，首次生成后锁定新增资源的导入设置，再由 Godot 4.7.2 导入一次。

```powershell
python -B -X utf8 blender/paint_frontier.py
& 'D:\Blender\blender.exe' --background --python blender/frontier.py
python -B -X utf8 tools/paint_atlas.py
python -B -X utf8 tools/paint_wildlife.py
python -B -X utf8 tools/score_frontier.py
python -B -X utf8 tools/frontier_foley.py
.\Play.cmd --prepare
python -B -X utf8 tools/lock_frontier.py
.\Play.cmd --prepare
```

## 阶段 1–5H 资产与来源

以下路径相对项目根目录。森荫镇、炉火旅店、荧光林道、古树遗迹、主角四向动画、四位镇民、萤孢灵及苍林鹿神均已接入。可运行项目包只包含游戏成品及其脚本，保留在开发工程中的原图、Blender 源文件、生成工具和验证资料均不参与游戏运行。

| 类型 | 路径 | 来源与用途 |
| --- | --- | --- |
| 木屋源文件 | blender/build.py、blender/cottage_sample.blend、blender/overview.png | Blender 5.3.1 无头生成，8 张 32 × 32 PNG 已打包 |
| 木屋样模 | assets/models/cottage_sample.glb | 贴图内嵌，Godot 解出同目录 PNG，scripts/cottage_import.gd 固定材质参数 |
| 临时角色 | assets/sprites/hero/placeholder_idle.png、placeholder_stride.png | 历史占位，主场景已解除引用 |
| 首个正式输入 | assets/raw/hero_walk_S.jpg | 已处理 2880 × 1440，2 行 × 4 列，保留已有 hero_ref.jpg |
| 原图 | assets/raw/hero_walk_S.jpg、hero_walk_N.jpg、hero_walk_E.jpg、boss_stag.jpg、boss_stag_actions.jpg | 用户提供的 JPG，原样保留 |
| 2D 主角 | assets/characters/hero/walk_S_01.png 至 walk_S_08.png | 72 × 72 透明帧，按行读取，脚底 y=63（从 0 计） |
| 动画 | assets/characters/hero/hero.tres | idle 使用第 3 帧，walk 为 9 FPS 循环，节点 offset=(0,28) |
| 2D 怪物 | assets/characters/boss/stag_master.png、stag.png、stag_attack.png、stag_cast.png、stag_roar.png、stag_break.png | 高分辨率待机母图保留在工程中，运行时同一个 Sprite3D 切换五张透明图 |
| 3D 房屋 | assets/models/cottage_sample.glb、inn.glb、bakery.glb | Blender 无头脚本，民居、旅店、面包坊 |
| 3D 地形 | assets/models/town_ground.glb、glen.glb | 小镇与林道地表已完成 |
| 3D 树 | assets/models/oak.glb、shrub.glb、wildflowers.glb | 树木、灌丛和野花 |
| 3D 像素贴图 | assets/textures/ 下按模型同名分目录 | GLB 优先内嵌贴图，外置贴图使用该目录 |

## 交接流程

1. 首批原图建议用 hero/idle_01.png 这类命名，单帧或规则网格均可。保持机位、光向和比例一致，纯色背景避开主体颜色，留足边距，不带文字和地面投影。
2. 在 tools/ 中使用离线脚本抠底、切帧、按脚底锚点对齐。主角用 tools/build_hero.py 输出到 assets/characters/hero/。鹿神原版待机由 tools/build_stag.py 制作，新增四动作只运行 tools/build_stag_actions.py。四动作使用统一画布，以各图的承重蹄底对齐原版待机。检查残边、裁切和脚底抖动。
3. Blender 使用米制，模型落地，应用缩放，导出带像素贴图的 GLB。按 [规范](01_spec.md) 检查材质、比例、朝向与过滤。房屋、树、地形均使用三维模型。

assets/raw/.gdignore 让引擎跳过原图目录，外部脚本仍可读取原图。运行场景只引用成品。




## 阶段 2 模块

assets/models/ 下另有 fountain.glb、lantern.glb、rail.glb、notice.glb，分别为喷泉、路灯、栅栏、告示牌。地表含草纹、环形广场和道路。树冠有 291 张曲面叶卡，每张为 4 × 4 个四边形，使用 3 张 48 × 48 透明像素贴图。生成源为 blender/paint.py、town_parts.py、town.py，贴图在 blender/textures/。GLB 内嵌贴图，保留 Godot 解出的同目录 PNG 和 .import 设置。

场景装配见 scripts/village.gd。静态模型由固定种子在编辑器和运行时创建。镜头及遮挡见 scripts/follow.gd 和 scripts/locator.gdshader。重新导入后确认 PNG 无损且关闭 mipmaps，所有 GLB 使用 scripts/cottage_import.gd。


## 阶段 3 林道素材

- assets/raw/hero_walk_N.jpg 与 hero_walk_E.jpg 均为 2880 × 1440。tools/build_hero.py 统一生成 S、N、E 三组 walk_方向_01 至 08 透明 PNG 和 hero.tres，路径为 assets/characters/hero/。N 第 8 帧原图缺失提灯和手杖，导出时从 N 第 1 帧补齐。西向用 E 水平翻转，持杖侧同步翻转。
- assets/models/ 新增 glen.glb、footbridge.glb、log.glb、boulder.glb、caps.glb、hearth.glb、flame.glb、tent.glb、relic.glb。复用 oak、shrub、lantern。blender/glen.py 生成地表，blender/trail.py 通过 parts_io.py 生成模型，沿用 scripts/cottage_import.gd。
- scenes/forest_trail.tscn 使用 scripts/trail.gd 布景。scripts/gate.gd 连接触发区，scripts/travel.gd 为项目自动加载的转场层。中文标题使用系统字体。

## 阶段 4 古树遗迹素材

| 路径 | 内容和用途 |
| --- | --- |
| [tools/build_stag.py](../tools/build_stag.py) | 以 2336 × 1752 的 boss_stag.jpg 为输入，四边连通抠图、封闭绿幕清理、轮廓去绿、最近邻缩放 |
| [stag_master.png](../assets/characters/boss/stag_master.png) · [stag.png](../assets/characters/boss/stag.png) | 裁边后各侧留 6 px 的透明母图，成品 421 × 551 px。运行时只载入后者 |
| [抠图对照](../checks/stag_matte.png) · [检测数据](../checks/stag_matte.json) | 深浅底检查悬浮叶片、鹿角间隙、青色纹样和 JPG 绿边，记录原图哈希 |
| blender/paint_arena.py · blender/textures/Sigil.png | 768 × 768 石板马赛克、放射状金纹、裂隙和苔藓 |
| blender/textures/ArenaStone.png、Stone.png | 祭坛的冷灰石材和小镇的暖灰石材分别保存。导出的 GLB 各自内嵌对应贴图 |
| [blender/arena.py](../blender/arena.py) | 调用 parts_io.py、town_parts.py 无头生成下列 6 个带贴图的 GLB |
| assets/models/sanctum.glb、underwood.glb | 圆形阶梯石台与外围地表 |
| assets/models/elderheart.glb、stele.glb、broken_pillar.glb、votive.glb | 巨树、悬晶方尖碑、残柱、火盆。外围复用 oak、shrub、caps、boulder |
| [tools/build_cues.py](../tools/build_cues.py) · assets/audio/ | 用固定种子、正弦波、噪声与回声合成 15 个 24 kHz、16 位、单声道 PCM WAV，无外部采样或 API |
| [scenes/boss_arena.tscn](../scenes/boss_arena.tscn) | 角色、相机、环境和 HUD 节点。scripts/battle/stage.gd 在运行时装配遗迹、光源和漂浮光点 |
| scripts/battle/ | rules.gd 处理数值，arena.gd 串联行动，hud.gd 绘制界面并处理点击和按键，camera.gd 运镜，effects.gd 播放声音和三维特效，haze.gdshader 与 aurora.gdshader 绘制光晕、暗影及极光 |

音效文件以 .wav 结尾。select 用于菜单，boost1、boost2、boost3 逐级升调。impact、flame、radiance、hurt、heal 对应攻击、受击与治疗。reveal、shatter、charge、awaken、victory、defeat 对应翻牌、碎晶、蓄力、觉醒与两种结算。

### 重新生成

在项目根目录执行以下命令会覆盖对应的生成文件。现有成品可直接运行。Python 需要 NumPy、Pillow 和 SciPy，建模使用 Blender 自带的 Python。替换原图后先复核尺寸、绿幕和保护色区域。

```powershell
Set-Location -LiteralPath 'D:\Codex work\ForestRPG'
python tools/build_stag.py
python tools/build_cues.py
python blender/paint_arena.py
& 'D:\Blender\blender.exe' --background --factory-startup --python-exit-code 1 --python blender/arena.py
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --headless --import
```

保留 assets/models/ 下的 GLB 和 PNG 导入配置。所有新 GLB 通过 scripts/cottage_import.gd 统一材质，像素图关闭 mipmaps。导入后运行 [阶段 4 回归](04_progress.md) 检查贴图和实际材质。

## 阶段 5 · 音频与声场

- [tools/compose.py](../tools/compose.py) 在项目根目录运行 `python tools/compose.py`，需要 Python、NumPy、SciPy、SoundFile 和 FFmpeg。输出在 assets/audio/journey/。全部由波形和噪声合成。
- meadow.ogg 是 64 秒三拍子竖琴与木管，dusk.ogg 是 90 秒暮色钟声与持续音，antlers.ogg 与 crown.ogg 是 60 秒同步战斗主部与觉醒声部。立体声、32 kHz，首尾环接。brook.ogg 和 fireplace.ogg 是近水和炉火环境声。
- slate、grass、earth、timber 各有三种脚步 WAV。其余短音包括翻页、文字、拾取、开门、休息和奥义。[声场脚本](../scripts/score.gd) 与 [合成检测数据](../checks/journey/music.json)。

[blender/weather.py](../blender/weather.py) 生成 amberleaf.glb 与 glint.glb。运行时 [weather.gd](../scripts/weather.gd) 用 MultiMesh 实例化折面落叶和水珠。water.gdshader、sunshaft.gdshader 与 wick.gdshader 分别处理活水、光束和提灯微光。Blender 导入后执行 `python tools/lock_pixels.py` 并重新运行 Godot --headless --import，固定新增资源的像素导入参数。

[scenes/title.tscn](../scenes/title.tscn) 实例化 main.tscn。scripts/ui/ink.gd 管理字形、灯徽、枝叶和金属线框，title.gd 控制标题镜头，settings.gd 用于标题和旅途中的设置。系统字体使用华文中宋、宋体、微软雅黑等回退。

[tools/draw_folk.py](../tools/draw_folk.py) 输出 assets/characters/folk/ 下 elder、baker、host、bard、spirit 五张横向六帧纸片，以及 assets/ui/ 中的像素图标。先执行 `python blender/paint_inn.py`，再用 Blender 无头运行 [blender/inn.py](../blender/inn.py)，得到 hall、fireside、wick、counter、oak_table、coffer、chest_lid 共 7 个 GLB。按 5B 的步骤固定导入配置。

[Journey](../scripts/journey.gd) 管理跨场景状态。[field.gd](../scripts/ui/field.gd) 根据当前地图实例化纸片、交互点和箱子。[pack.gd](../scripts/ui/pack.gd) 和 [chart.gd](../scripts/ui/chart.gd) 绘制行囊及按坐标标示旅人位置的手记。旅店内显示门外方位。

[patrol.gd](../scripts/patrol.gd) 使用 spirit.png 的 6 帧待机并沿椭圆巡逻。林间遭遇复用 [boss_arena.tscn](../scenes/boss_arena.tscn)，由 [stage.gd](../scripts/battle/stage.gd) 选择林道地表的干燥区域，加上像素树、蘑菇、路灯和倒木。

[dawn.gd](../scripts/battle/dawn.gd) 将金色日轮与六道剑光对准三维位置绘制。战斗脚本 [rules.gd](../scripts/battle/rules.gd)、[arena.gd](../scripts/battle/arena.gd)、[hud.gd](../scripts/battle/hud.gd) 依次负责资源及伤害、演出和键鼠输入。胜利鸟鸣 songbirds.wav 由 compose.py 的 songbirds 生成。

### 运行、验证与发行

- [tools/album.py](../tools/album.py) 接收合成器压缩前的四路原始声部，导出三首独立试听曲和播放列表。使用与游戏相同的随机种子。试听版在战歌第 17 小节进入变奏，游戏按实际血量触发。检查声部一致性、采样数、任意定位和解码精度，见 [album.json](../checks/journey/album.json)。
- [checks/portable.py](../checks/portable.py) 从开发工程复制项目设置、主场景、其他场景、脚本、成品资产、导入参数、[启动器](../Play.cmd) 和 [操作说明](../PLAY.md)。测试脚本仅添加到检查用的临时目录。项目包不带引擎、不带导入缓存。
- [checks/journey.gd](../checks/journey.gd) 回放完整旅程，实机 PNG 位于 checks/journey/。[checks/rgb.gd](../checks/rgb.gd) 录制同步无损画面，[checks/stems.gd](../checks/stems.gd) 在输出到主声道前读取音乐和音效。二者仅用于录制。[checks/reel.py](../checks/reel.py) 生成 MP4，[checks/media_test.py](../checks/media_test.py) 验证时间戳、声音与画面。
- [checks/release.py](../checks/release.py) 直接归档 30 张未经修图的实机原始 PNG，并检查归档、受保护素材、项目文件一致性和输出文件。发行物位于 [checks/journey/release](../checks/journey/release)。

### 交付复验工具

- [clean.ps1](../checks/clean.ps1) 通过 Play.cmd 在隔离目录首次导入并运行 12 项检查。加 `-Package` 后由 portable.py 归档。包内有四向主角和鹿神的成品、独立启动器与操作说明，不包含原始绿幕和建模源文件。
- [restart.ps1](../checks/restart.ps1) 配合 [restart.gd](../checks/restart.gd) 在测试副本中启动四个独立进程。使用全新临时用户目录验证写入、续玩、备份恢复与再次续玩。完成后移除测试配置。
- [perf.gd](../checks/perf.gd) 使用系统计时器采集窗口实际帧时间，不带固定帧率或录制参数。从标题到遗迹，在每个场景按精细、标准、流畅三档分别测量。每档预热 55 帧后开始计时，期间包含广场行走、旅店行走、木桥通行或提灯烈焰等动作，截图在测量结束后写出。
- [showcase.py](../checks/showcase.py) 使用 [页面模板](../checks/showcase.template.html)、实机截帧索引和剪辑表生成[离线影集](../checks/journey/showcase.html)。影集读取相对路径下的原图和 release/ 内的实际文件。无需服务器，无在线字体和网络脚本。单独携带时可直接取用两段 MP4 和三个 ZIP。
- [showcase_test.py](../checks/showcase_test.py) 借助本机 Edge 与 Python Playwright，断网验证章节定位、三段视频播放、30 张原图、键盘翻页、下载链接和 5 种窗口宽度。玩家不需要安装测试依赖。

[离线影集的原声区](../checks/journey/showcase.html#album) 直接播放 checks/journey/audio-master/ 内的三首 24 位 FLAC。与原声 ZIP 内的音轨逐字节一致。选择曲目会暂停影片，播放影片会暂停配乐。当前曲目结束后继续播放下一首。

## 5H · 鹿神四动作素材

[四动作原图](../assets/raw/boss_stag_actions.jpg)为 2336 × 1752 的 JPG。先按 2 行 2 列切为 1168 × 876，再逐格调用原 [build_stag.py](../tools/build_stag.py) 的 key 函数。[build_stag_actions.py](../tools/build_stag_actions.py)额外处理外圈 4 像素内的暗绿压缩边，只改边缘的过量绿色分量，保留透明度。青绿色和金色高亮分别检查，独立飘叶不随背景删除。外圈连通处理后，对鹿角围成的封闭高荧光区另作处理。

| 输入格 | 运行贴图 | 朝向处理 | 可见主体高度 | Sprite3D 偏移 (px) |
| --- | --- | --- | --- | --- |
| 原版 | [stag.png](../assets/characters/boss/stag.png) | 原版正面 | 547 px · 5.30 m | (3.5, 273.5) |
| 左上 | [stag_attack.png](../assets/characters/boss/stag_attack.png) | 保持向右 | 450 px · 4.36 m | (0.25, 273.5) |
| 右上 | [stag_cast.png](../assets/characters/boss/stag_cast.png) | 离线水平镜像向右 | 541 px · 5.24 m | (0, 273.5) |
| 左下 | [stag_roar.png](../assets/characters/boss/stag_roar.png) | 保持向右 | 547 px · 5.30 m | (0.25, 273.5) |
| 右下 | [stag_break.png](../assets/characters/boss/stag_break.png) | 离线水平镜像向右 | 470 px · 4.55 m | (0, 273.5) |

四张动作图共用 897 × 591 透明画布和 547/812 的最近邻缩放比。以主体最外侧两只承重蹄的中心取中点，以连通主体最下缘为 y=569。破防图下方的落叶保留在画布内，不参与定位。待机图为 421 × 551，蹄底中心为 (207, 549)。运行时补偿每张图的亚像素偏移，所有姿态共用同一世界原点，朝向不再二次翻转。

- [stag_wind.png](../assets/sprites/stag_wind.png) 是单通道运动遮罩。它标出待机图的 62 个离散区域，共 3717 像素。着色器仍从原来的 stag.png 读取全部颜色。
- [深浅底对照](../checks/stag/matte.png)和[像素统计](../checks/stag/matte.json)记录原图哈希、蹄底、包围盒、尺寸、绿幕残留及保护色数量。[保护清单](../checks/journey/protected.json)含本次新增 JPG 与原版待机图。
- [战斗测试](../checks/stag.gd)负责按键回放与动作取帧，[像素验证](../checks/stag_pixels.py)比较实机画面。原速录像用 [stag_clip.gd](../checks/stag_clip.gd) 和 [stag_clip.py](../checks/stag_clip.py)生成，取前六回合，保留游戏内 BGM 和音效。
- [视线检测](../checks/sightlines.gd)读取橡树叶卡的顶点，检查相机到角色的视线。[成片检测](../checks/orbit_pixels.py)解码三版录像，核对环绕时的亮度、局部细节和青绿符文。[实时采样](../checks/stag_perf.gd)按十个动作时段记录帧耗时。

### 只重建四动作与遮罩

保留原版待机与原始 JPG。工程根目录下需要 Python、Pillow、NumPy、SciPy 与 Godot 4.7.2。重建后先让 Godot 写入导入元数据，再锁定这五张新贴图的导入选项。

```powershell
python -B -X utf8 tools/build_stag_actions.py
$godot = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
& $godot --path . --headless --import
python -B -X utf8 tools/lock_pixels.py --stag
& $godot --path . --headless --import
python -B -X utf8 tools/build_stag_actions.py --check
```

最后一行单独运行时只读现有文件，在内存中重新计算并逐像素比较。
