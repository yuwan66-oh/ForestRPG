# 04 进度日志

最新本地版本为 [9.0 · 山海同途](#山海同途)，开发分支为 `feat/stage-9`。[第八章](#星穹与炉火)保留在 `feat/stage-8`。入口见 [Play.cmd](../Play.cmd)、[游玩指南](../PLAY.md)与[成长手册](05_growth.md)。[第七章](#晚潮与霜钟)保留在 `feat/stage-7`。历史日志保留原貌。本地的[阶段 6 全程实测](../checks/six/acceptance.md)、[第六章离线图册](../showcase.html) 和[原阶段 5 全路线](../checks/journey/journey.json) 分开保存，未随源码分发的日志在 GitHub 上无法打开。

## 0A 环境与规划

- 控制台版本 4.7.2.stable.official.ed1daf0bf，图形版与控制台版均位于 D:\Godot。
- 建立 [项目规范](01_spec.md)、[素材路径](02_assets.md)、[任务表](03_tasks.md) 和本日志。原图入口为 assets/raw/。
- 当前无正式素材。后续记录每步的验证命令、结果和遗留问题。

## 0B 最小工程

- project.godot 指向 res://main.tscn。场景由地面、相机、环境和平行光组成，无游戏脚本。
- 无窗口启动通过。另用项目外临时脚本读取实际渲染帧，Vulkan Forward+ 输出 1280 × 720，中心为绿色地面，顶部为蓝灰背景。相机 X = -29°，原点位于视锥内，Canvas 和地面均为最近邻，粗糙度 1.0，高光 0。
- PowerShell 复验命令依次为版本检查、无窗口启动、图形窗口运行 60 帧。最后一条去掉 --quit-after 60 可持续预览。

```powershell
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --version
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path 'D:\Codex work\ForestRPG' --quit-after 3
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --quit-after 60
```

下一步等待角色样图与首个 Blender 模型。尚未实现移动、碰撞、战斗和素材处理脚本。

## 1A 森林木屋

Blender 5.3.1 以 Python 无头建模。正面导出为 +Z，场景中绕 Y 轴旋转 -15°，相机高度从 8 调至 10.05 米，俯角保持 -29°。调整平行光照亮正面。初次修改导入配置时出现两次 f.is_null()，再次导入无报错。Godot 实测 8 个表面粗糙度 1、高光 0、Nearest。见 [总览](../blender/overview.png) 和 [木屋截图](../checks/house.png)。

## 1B 玩家占位

固定相机测试区，XZ 平面移动速度 3.2 米/秒，WASD 或方向键。水平翻转，纵向保留上次朝向。墙体和台阶使用简化碰撞，屋后会被遮挡。模拟 8 个键通过，松开恢复待机。见 [待机](../checks/player.png) 和 [左移](../checks/left.png)。截图路径由后续验证复用，当前为 1C 正式角色。

从项目目录运行。第一条仅用于重新生成样模，会覆盖生成文件。第二条导入资源，后两条分别截图并验证。

```powershell
& 'D:\Blender\blender.exe' --background --factory-startup --python-exit-code 1 --python blender/build.py
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --headless --import
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/verify.gd -- --house
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/verify.gd --fixed-fps 60
```

## 1C 正式主角 S 向行走

- 原图 assets/raw/hero_walk_S.jpg 为 RGB JPEG，2880 × 1440，单格 720 × 720。处理前后 SHA-256 一致。用 Pillow、NumPy、SciPy 处理，无需联网。
- 从每格边界连通扩展，要求 G ≥ 165 且 G − max(R,B) ≥ 85。封闭荧光绿用 215 / 155 的更高阈值，轮廓内 4 个原图像素范围轻度去绿。原图深绿色保护检查通过。
- 排除手杖后取双靴中心的跨帧中位数，最低点逐帧对齐，最近邻取样。8 帧可见范围均为 y=2…63，高 62 px，脚底纵向极差 0 px。满高 1.9375 米。第 3 帧双脚高度差最小，选作待机。只有 S 向，左右沿用镜像，纵向无背面素材。
- [逐帧检查](../checks/hero_frames.png) 未见披风穿孔和明显绿边。输出荧光绿检测为 0。前四帧各有一个封闭透明像素，位于提灯挂环处。
- Godot 4.7.2 验证 PASS，实测 walk 0…7 循环回 0，9 FPS。移动、翻转、停止、碰撞和房屋材质检查均通过。查看 [待机](../checks/player.png) 与 [左移](../checks/left.png)。

在项目根目录重建和验证，首条会重新写入 8 帧、SpriteFrames 和预览图。

```powershell
python tools/build_hero.py
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --headless --import
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/verify.gd --fixed-fps 60
```

## 2 森林小镇

- 2A 复用原木屋，新建 10 种 GLB。首次批量重导贴图遇到文件校验错误，再次导入通过。检查 [模块](../checks/modules.png) 后降低顶部叶卡倾角，增加外围小叶簇。最终场景 1648 个模型表面实例通过材质检查。
- 2B [布局](../checks/layout.png) 含民居、石木旅店、面包坊、喷泉、路灯、栅栏、告示牌和林带。110 棵树均配置碰撞，抽测树干与喷泉，三栋后墙阻挡及沿墙滑出通过。由广场北缘直行到 Z=-13.7，镜头目标停止在 -10。
- 2C [全景](../checks/town.png)、[广场](../checks/plaza.png)、[屋后](../checks/behind.png)、[树冠](../checks/canopy.png)、[金边](../checks/grove.png)、[北出口](../checks/north.png)。相机四角投影覆盖地形。三栋淡出及恢复均通过。修正旧验证脚本对无光照描边读取粗糙度的错误，分别检查提示着色器和场景表面。主角动画、按键、台阶检查通过。
- 喷泉水流为静态造型，建筑内部、林道切换和战斗未接入。历史 player.png 和 left.png 由回归测试更新为当前场景。

在项目根目录运行以下检查。前两条只用于重建资产，会覆盖生成文件。

```powershell
python blender/paint.py
& D:\Blender\blender.exe --background --factory-startup --python-exit-code 1 --python blender/town.py
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --headless --import
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/modules.gd
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --headless --script res://checks/routes.gd --fixed-fps 60
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/verify.gd --fixed-fps 60
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/town.gd --fixed-fps 60
```

## 3 荧光林道

新增暮色林道与北口双向切换。首轮发现出生点受小镇边界限制，已修正场景属性加载顺序。重新导入消除了批量修改贴图时的文件校验错误。测试使用实际按键动作穿过两个触发区，检查淡入淡出、移动恢复和出生点。两场景分别检查 1648 和 1120 个模型表面实例，三组角色共 24 帧脚底、方向及帧序验证通过。

从南口持续向北过桥，终点 Z 约 -17.09。溪流两岸、护栏、树干和小镇碰撞通过。溪水为静态纹理，篝火和萤火虫动态。Boss 祭坛待阶段 4。

[入林](../checks/ForestTrail.png) · [木桥](../checks/bridge.png) · [营地](../checks/camp.png) · [遗迹](../checks/arch.png) · [返镇](../checks/Main.png) · [N 向](../checks/hero_N.png) · [E 向](../checks/hero_E.png)

```powershell
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/trail.gd --fixed-fps 60
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --headless --script res://checks/through.gd --fixed-fps 60
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/verify.gd --fixed-fps 60
```

## 4 古树遗迹与苍林鹿神 · 2026-12-19

已打通森荫镇 → 荧光林道 → 古树遗迹 → 战斗结算 → 重新挑战或返回森荫镇。Godot 4.7.2 stable 在 Vulkan Forward+ 下实测。 [51.57 秒实机录像](../checks/arena/stag_battle.mp4) 从拱门前起步，展示一场完整的胜利战斗。由自动化输入驱动，使用 Godot Movie Maker 录制，1280 × 720、60 FPS、含游戏音效。

### 4A 纸片与抠图

输入 assets/raw/boss_stag.jpg，RGB JPEG，2336 × 1752。原图 SHA-256 在处理前后一致。四边连通区同时要求 G ≥ 183 和 G − max(R,B) ≥ 109。鹿角间的封闭绿幕用 225 / 167 的高阈值定位，再在同一绿幕范围内扩展。只去掉 11 个小于 12 原图像素的孤立碎点，保留 68 个连通分量。轮廓内 4 px 轻度去绿，成品可见像素中 G > 180 且绿差 > 75 的数量为 0。

检查 [深浅底对照](../checks/stag_matte.png) 和 [检测数据](../checks/stag_matte.json)，苔藓、青绿符文与分离的绿叶、金叶均可辨认。最近邻缩至 421 × 551，运行时可见高度实测 5.30 米。素材是一张正面图，待机、施法和受击由纸片位移、呼吸、光效及镜头配合表现。

### 4B 场景和资源

Blender 5.3.1 无头导出 6 个新 GLB。分开保存祭坛和城镇的石材源贴图。独立目录重建的 6 个 GLB、石板纹样、2 张鹿神 PNG 与 15 个 WAV 共 24 个文件均与交付成品逐字节相同。另用剔除 .godot 缓存、原图和制作脚本的项目副本，完成首次导入与第二条战斗路线测试。重建方法见 [素材清单](02_assets.md)。

主角沿林道中线北行，在 Z 约 −16.03 处走入 AltarGate。阶段 3 记录的 −17.09 是门后的保底碰撞位置，仍用碰撞探测覆盖。淡出至全黑后切换，淡入后解锁输入。复验场景中的 590 个模型表面实例，粗糙度 ≥ 0.95、金属度 0、高光 0、过滤 Nearest、底色贴图存在。另查双角色、漂浮光点、碎晶材质和 15 个音效资源。

### 4C 至 4E 战斗与路线验收

| 检查 | 实测结果 |
| --- | --- |
| 主路线 | 从主场景绕过喷泉步行到北口，穿林过桥触发拱门。第 10 回合获胜，剩余 93 HP、9 MP。鼠标重试后仅用普通攻击直至战败，键盘选择返镇，落在广场 (0.55, 0, 3.6) |
| 弱点与增压 | 依次使用普通攻击、提灯烈焰、圣辉祷言，三张牌各首次命中时翻开。测试键盘、点击、BP 上限、撤销、满血治疗、出招时重复输入 |
| 破防 | 第 4 回合敲击破盾，鹿神跳过行动。检测到顿帧、震屏及 62 枚 3D 碎晶，结算时无残留。第 5 回合用 3 BP 圣辉祷言，4 × 77 × 2 = 616，鹿神 HP 从 1357 降到 741 |
| 觉醒 | 主路线触发一次环绕特写和极光，确认天空、环境光、景深、标题和镜头角度。第 6 回合用 3 BP 火焰打断蓄力，旅人 HP 维持 134 |
| 另一条路线 | 先战败，按 R 重试。让星陨森潮命中，旅人 HP 从 134 降至 52。增压治疗后第 9 回合获胜，点击返回镇上 |
| 规则与回归 | 300 组固定种子对战及边界用例共 17,896 次断言，0 失败。四向行走、林道切换、树干、木桥和门后碰撞均通过 |

两条实机测试路线都通过输入事件及移动动作推进，不修改 HP、护盾、BP 或回合。独立规则测试另行构造临界状态，覆盖恰好半血、连击中途破盾、MP 不足和致命一击。

[祭坛全景](../checks/arena/panorama.png) · [增压金边](../checks/arena/boost.png) · [破防碎晶](../checks/arena/break.png) · [二阶段极光](../checks/arena/awakening.png)

[初始界面](../checks/arena/arena.png) · [弱点全开](../checks/arena/revealed.png) · [星陨森潮](../checks/arena/starfall.png) · [胜利](../checks/arena/victory.png) · [战败](../checks/arena/defeat.png) · [返镇](../checks/arena/home.png)

[图形运行记录](../checks/arena/render.log) · [主路线数据](../checks/arena/results_rendered.json) · [无窗口数据](../checks/arena/results_headless.json) · [另一路线数据](../checks/arena/alternate.json)

### 游玩和复验

在 PowerShell 中先设置两条路径，按需选择下面的命令。前两个启动命令分别从小镇和祭坛开始，关闭游戏窗口后可执行下一条。按键与技能见 [规范](01_spec.md)。

```powershell
$godot = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
$game = 'D:\Codex work\ForestRPG'
& $godot --path $game
& $godot --path $game res://scenes/boss_arena.tscn
```

以下命令依次执行纯规则、过桥进门、无窗口完整路线、图形完整路线、图形备选路线和无 HUD 全景截图。图形验证会更新 checks/arena/ 中对应的 PNG。省略 --full 可从拱门前开始，保留触发区和战斗测试。

```powershell
$godot = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
$game = 'D:\Codex work\ForestRPG'
& $godot --path $game --headless --script res://checks/battle_rules.gd
& $godot --path $game --headless --script res://checks/through.gd --fixed-fps 60
& $godot --path $game --headless --script res://checks/battle.gd --fixed-fps 60 -- --full
& $godot --path $game --script res://checks/battle.gd --fixed-fps 60 -- --full
& $godot --path $game --script res://checks/battle.gd --fixed-fps 60 -- --full --alternate
& $godot --path $game --script res://checks/arena_view.gd --fixed-fps 60
```

## 5 单人冒险扩展 · 2026-12-19

工程无 Git。阶段 4 脚本和文档已保留在 checks/journey/phase4_sources.zip。每轮通过 [regress.ps1](../checks/regress.ps1) 复核原图、主角和鹿神共 33 项 SHA-256，另查全部资产 PNG 的无损与 mipmaps 设置，并运行原有图形、碰撞、林道、战斗规则和整场回归。自动化使用 PowerShell 7。

### 5A 配乐与脚步

原始基线通过。长音轨用 FFmpeg 编码避开本机 SoundFile 写入长 Vorbis 时的栈溢出。实测两条战斗音轨各 1,920,000 个采样帧，Movie Maker 录制后与主部及高潮声部交叉相关，觉醒后两者偏移量相同。关闭时先淡出并给混音器时间清空声音队列，复测退出无资源泄漏。检查了广场和林道实机图，原有纸片与地表保持一致。复验命令为 `./checks/regress.ps1 -Label 5A -Visual audio`。见 [5A 日志](../checks/journey/5A.log)。

### 5B 活水和风

首轮检查发现溪流高光密度过高，已缩短亮纹并降低强度。给旅人补了脚下软影和随朝向移动的灯光。检查 [泉水](../checks/journey/spring.png) 和 [溪流](../checks/journey/river.png)。动态验证比对前后帧的水滴、叶片和树干碰撞位置，切换画质并检查体积雾。复验 `./checks/regress.ps1 -Label 5B -Visual weather` 通过，见 [5B 日志](../checks/journey/5B.log)。

### 5C 标题与选项

默认启动改为实时标题 [提灯旅人 · 苍林之歌](../checks/journey/title.png)。检查了 [设置](../checks/journey/settings.png) 的字宽和点击区域。自动化以键盘打开画质与音量，再用鼠标切换，测试直达战斗、回到标题、开始冒险和锁定背景角色。复验 `./checks/regress.ps1 -Label 5C -Visual title` 通过，见 [5C 日志](../checks/journey/5C.log)。

### 5D1 与 5D2 美术、旅店和宝箱

逐帧检查修复了萤孢灵画布上沿过窄的问题。在实景中比对 [角色比例](../checks/journey/cast.png)，全部待机帧及脚底通过。首轮批量导入时出现文件校验错误，复跑两次导入正常。修复了室内场景资源文本中小数的写法。降低柜台高度与窗户亮度，调整左侧宝箱位置以避开前景树冠。实测 [室内](../checks/journey/inn.png)、[火炉](../checks/journey/hearth.png)、[宝箱](../checks/journey/coffer.png)、[开盖](../checks/journey/loot.png)。见 [5D1 回归](../checks/journey/5D1.log) 和 [5D2 回归](../checks/journey/5D2.log)。

### 5D3 至 5D5 交互与记录

[交谈](../checks/journey/elder.png)、[开箱](../checks/journey/east.png)、[旅店休整](../checks/journey/tea.png)、[篝火](../checks/journey/embers.png)、[行囊](../checks/journey/pack.png)、[林道手记](../checks/journey/trail_map.png)。实机检查修正了开箱前树冠挡镜头、头像纹理偶现白块、交谈重叠、标点孤行和切页后提示滞留。用正常键鼠输入复测补给上限、空背包、归还残页、跨场景记忆和标题续玩。测试存档使用独立临时文件，分别验证最新记录和上次备份，不读写玩家正式记录。见 [交互](../checks/journey/5D3.log)、[菜单](../checks/journey/5D4.log)、[磁盘备份](../checks/journey/5D5.log)。

### 5E 林间遭遇

[巡逻](../checks/journey/patrol.png)、[热身战](../checks/journey/warm.png)、[奖励](../checks/journey/gift.png)、[战后营地](../checks/journey/camp.png)。实测直走绕开、向西碰触开战、暂停巡逻、破防、消耗、回到桥北、休整和祝福继承。四回合测试结束后 HP 184、MP 44，篝火后回满。复看发现近景右缘露出半个旅人，已调整相机构图、精灵比例和跳字位置。[完整回归](../checks/journey/5E.log) 含另一条 Boss 路线。[取景复验](../checks/journey/5E2.log) 对应 `./checks/regress.ps1 -Label 5E2 -Visual warm`。

### 5F1 战斗道具，5F2 奥义

[5F1 记录](../checks/journey/5F1.log) 覆盖满血满魔误触、空库存、BP 撤销、消耗品判定、败北重试与倍速。调整 [道具弹窗](../checks/journey/battle_items.png) 位置以露出旅人。[5F2 记录](../checks/journey/5F2.log) 实测 0 至 4 盾六段伤害、六段中途破盾、半血觉醒、一次输入锁和物品抵挡重击。绘制时跳过趋近零宽的斩击四边形，避免三角剖分错误。放大特写发现日轮遮住眼睛，已让它往灯外展开，见 [复验](../checks/journey/5F2b.log)、[奥义](../checks/journey/ultimate.png) 和 [末段会心](../checks/journey/critical.png)。

### 5F3 归宁和试炼

普通战 10 回合、高难 11 回合实机取胜，后者剩 91 HP 和 2 MP。复验开场护盾、觉醒配乐、返镇授予称号、四位镇民的后日谈、最快回合记录与试炼隔离。比较时以回到标题后写入的最新游戏时长为准，试炼前后冒险快照逐项相同。见 [5F3 记录](../checks/journey/5F3.log)、[归宁](../checks/journey/sunlit.png)、[凯旋](../checks/journey/parade.png)、[授勋](../checks/journey/post_elder_2.png) 与 [高难挑战](../checks/journey/hard.png)。

### 5G1 至 5G3 全路线和独立复验

完整路线使用 [journey.gd](../checks/journey.gd) 读取项目设置中的实际标题入口。移动通过动作输入，按键与点击经过引擎事件队列。整条旅程没有传送到检查点、直接设定血量、赋予物品或改动回合数。

- 先在森荫镇接下委托、获得两块面包、打开东西两箱、使用行囊和地图、到炉火旅店休整，再听洛笛讲述旧歌。
- 北上过桥，主动靠近萤孢灵。热身战用 3 回合，结束剩 205 HP、29 MP，吃星露草后为 53 MP。篝火回满，第三只箱子拾齐残页。
- 石拱门后用普通、烈焰、祷言、普通依次拆盾，第 5 回合用六段奥义打出 672 伤害。服用面包后承受减伤后的 70 点星陨重击。第 9 回合胜利，剩余 117 HP、8 MP、3 块面包、2 株星露草。返镇获称号、交还旧歌，手记 6/6。
- [折返测试](../checks/journey/5G3.log) 从镇北往返、再一次入林，全程绕过巡逻。开箱状态和残页不重置，旧歌单独使开场 BP 变成 2。另验两种加成叠至 3。
- [初次图形回归](../checks/journey/5G1.log) 和 [材质审计](../checks/journey/5G2.log) 后，已显式关闭小镇与林道太阳光的镜面贡献。审计覆盖 35 个 GLB、各场景及战斗临时效果，累计 9,221 次标准材质检查、86 次无光照材质检查、22 个纸片实例和 163 个光源，0 项违规。计数包括实例与重复场景，见 [materials.json](../checks/journey/materials.json)。
- 检查逐帧录像发现热身战返回后的最初一秒奖励提示与场景名相叠。上移奖励面板后，加入首帧矩形相交断言，并复核 [修正后的画面](../checks/journey/journey_reentry.png)。
- [完整回归](../checks/journey/stage5-final.log) 运行 23 项脚本或路线。原战斗规则 17,896 项断言，新增 900 场固定种子混合指令测试 113,253 项断言。两组共 131,149 项断言，0 失败。测试覆盖不同初始资源与难度，胜负次数仅为分支覆盖，不能当作玩家胜率。核对 33 项受保护文件和 206 张像素 PNG 的导入配置。
- [干净环境导入](../checks/journey/clean2_import.log) 使用无原图、无 .godot 缓存的副本，从 Play.cmd --prepare 完成首次导入。[副本复验](../checks/journey/clean2_play.log) 覆盖双向行走、战斗、最新转场、存档、热身战和完整冒险。

### 5G4 至 5G6 · 结算动画与存档恢复

- [热身战与旧版回归](../checks/journey/5G4.log) 复测了战利品提示与场景名同时出现的情况，见[桥北第一帧](../checks/journey/reentry.png)。
- 第一轮成片的[逐帧检查](../checks/journey/result_hold_before.json) 检出热身战和鹿神的结算画面连续静止约 0.93 秒与 1.38 秒。为两种结算加入随场景变化的徽章、光点、微幅运镜和选中标识。固定文字和按钮的位置。保留原有的 400 毫秒停帧检查阈值，重新实机录制。
- [5G5 回归](../checks/journey/5G5.log) 复查 [萤孢灵的赠礼](../checks/journey/gift.png)、[鹿神结算](../checks/journey/victory.png)、[高难结算](../checks/journey/hard_victory.png)、两条战斗路线、城镇碰撞和全部材质。
- 使用最终工程重新[首次导入](../checks/journey/clean3_import.log) 并跑完[独立副本的 11 项检查](../checks/journey/clean3_play.log)。打包的 643 个文件均由项目根目录取材，按文件逐一比对。通过[四次独立启动](../checks/journey/restart.log) 复测正式读写路径。接委托、补给、打开东箱后关闭，引擎再次启动时恢复到护符箱旁，背包有两块面包。将测试档版本标为无效，下一次从 .bak 恢复，随后再次启动可以直接继续。背景音乐 7、音效 9、标准画质和轻柔镜头也完整保留。

### 5G7 · 发行版回归与复验

[发行版回归](../checks/journey/stage5-release.log) 在最后一轮 HUD 改动后重新运行全部 23 项。包括双向地图、NPC、行囊、补给、战斗结算、受保护文件、碰撞和材质等。图形模式完整路线仍为 8,470 个时间步，见 [journey.json](../checks/journey/journey.json)。两组战斗断言合计 131,149 项，0 项失败。全套日志无脚本错误、引擎错误、警告和退出泄漏。早期的 audio.log 和 score.log 记录了开发时的退出问题，修正与复验见 5A。

#### 从项目启动

以下命令使用 PowerShell 7。在开发目录双击 [Play.cmd](../Play.cmd) 也能启动。新解压的工程第一次运行会导入成品资源。首次导入后直接执行第三行即可。

```powershell
Set-Location -LiteralPath 'D:\Codex work\ForestRPG'
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path . --headless --import
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path .
```

#### 开发副本验收

下列命令在开发项目目录执行。游戏包只包含游玩所需文件。实机路线会更新检查目录的同名截帧，不使用玩家存档。运行实时帧时间检查时请先关掉录像和转码进程。

```powershell
$godot = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
& $godot --path . --fixed-fps 60 --script res://checks/journey.gd
.\checks\regress.ps1 -Label verifyall -Complete
& $godot --path . --script res://checks/perf.gd
$name = 'trial' + (Get-Date -Format 'yyyyMMddHHmmss')
.\checks\clean.ps1 -Name $name
.\checks\restart.ps1 -Name $name
```

#### 重录和取景

制作工具需要本机的 FFmpeg、FFprobe、Python、NumPy、SciPy、Pillow 和 SoundFile。影集的浏览器复验另需 Playwright 和 Edge。以下为重新生成相同交付名的流程，会覆盖录制中间文件、影片、截图包和校验清单。备有存档的正式游戏不受影响。生成工程包时在上述 clean.ps1 命令末尾加 `-Package`。重新制作试听音轨可先运行 `python -B -X utf8 tools/album.py`。

```powershell
$godot = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
$folder = New-Item -ItemType Directory -Force -Path .\checks\journey\reel
$movie = Join-Path $folder.FullName 'timer.avi'
& $godot --path . --fixed-fps 60 --disable-vsync --write-movie $movie --script res://checks/journey.gd -- --movie --rgb 2>&1 | Tee-Object -FilePath .\checks\journey\capture_rgb.log
python -B -X utf8 checks/reel.py --rgb
python -B -X utf8 checks/media_test.py
python -B -X utf8 checks/release.py --stills
python -B -X utf8 checks/showcase.py
python -B -X utf8 checks/showcase_test.py
python -B -X utf8 checks/release.py
```

checks/release.py 的完整检查会读取本阶段存下来的回归、首次导入、存档、帧时间和媒体报告。新开分支时可单独复跑上述项目测试。逐帧对照需要录制当次的无损母版与音轨，交付中保留检查结果。用 `python -B -X utf8 checks/reel.py --rgb --check` 可单独复查成片帧数、时长、尺寸和编码。

### 本机窗口实测

在 Intel(R) Arc(TM) Graphics、Vulkan Forward+、1280 × 720 下单独启动 Godot，用系统微秒时钟读取处理帧间隔。每个场景与档位重新加载，预热 55 帧，计时约 3.4 秒，结束后再写实机图。合计采集 9,477 个间隔，最长 15.00 ms。未覆盖资源加载、场景切换、磁盘写入或长时间温度变化。该结果只说明本机短时运行表现，不代表录制速度或其他机器的帧率。见[原始数据](../checks/journey/performance.json)和[窗口测试日志](../checks/journey/performance.log)。

| 场景 | 精细平均 FPS | 标准平均 FPS | 流畅平均 FPS | 精细第 95 百分位帧时间 |
| --- | ---: | ---: | ---: | ---: |
| [实时标题](../checks/journey/timing_2_Title.png) | 108.36 | 127.55 | 247.22 | 11.82 ms |
| [森荫镇](../checks/journey/timing_2_Main.png) | 110.34 | 117.56 | 249.44 | 11.91 ms |
| [炉火旅店](../checks/journey/timing_2_HearthInn.png) | 225.05 | 241.47 | 249.98 | 7.08 ms |
| [荧光林道](../checks/journey/timing_2_ForestTrail.png) | 129.76 | 159.40 | 250.28 | 10.00 ms |
| [古树遗迹](../checks/journey/timing_2_BossArena.png) | 152.42 | 164.94 | 251.20 | 9.13 ms |

### 2026-12-19 · 阶段 5G 首次交付

本节数字记录首次发布。链接指向随版本更新的文件。加入四动作后的统计与复验命令见文末 5H。

[离线影集](../checks/journey/showcase.html) 可以在本地打开。浏览器用断网模式验证，展示片设 13 个章节，完整版另加旧歌结尾。可试听三首原声，声音互斥，支持定位到第三首的觉醒变奏。已检查 320、390、910、1,280 和 1,920 像素窗口宽度，见[浏览器验收](../checks/journey/output/playwright/test.json)。

| 文件 | 说明 |
| --- | --- |
| [游戏项目包](../checks/journey/release/ForestRPG-Godot.zip) | 解压后双击 Play.cmd。需要本机 Godot 4.7.2，启动器使用本项目约定的 Windows 路径 |
| [实机展示片](../checks/journey/release/Lantern-Traveler.mp4) | 89.48 秒，5,369 帧。探索段有剪辑，从石拱门到授勋保留连续画面 |
| [完整旅程](../checks/journey/release/Lantern-Traveler-Full.mp4) | 141.47 秒，8,488 帧。从标题到归还旧歌，包含查看手记和游戏声音淡出 |
| [实机 PNG](../checks/journey/release/Lantern-Traveler-Stills.zip) | 24 张 1,280 × 720 实机截图，逐张核对尺寸、内容差异和全白区域。白色像素最高占比 0.6942%，见[截图清单](../checks/journey/stills.json) |
| [原声专辑](../checks/journey/release/Lantern-Traveler-Music.zip) | 3 首 24 位、32 kHz 双声道 FLAC 与一份 UTF-8 播放列表，曲长依次 64、90 和 60 秒 |

[正式录制日志](../checks/journey/capture_rgb.log) 记录音乐和音效两路各 6,775,296 个立体声采样帧，采集丢失数为 0。[录制回放](../checks/journey/take_rgb.json) 与图形回归的输入、事件帧、12 次行动、任务标记及结束状态一致。两场战斗按实机 F 键在 1× 与 1.65× 间切换。展示片保留游戏的音乐和效果音，探索段按剪辑位置对齐音效，并对相邻乐段交叉淡化。完整旅程使用游戏原始立体声混音。

[剪辑与编码记录](../checks/journey/reel.json) 和[成片复验](../checks/journey/media_check.json) 表明两片均为 H.264，1280 × 720，60 FPS，AAC 48 kHz 立体声。逐帧检查合计 13,857 帧。未检出连续 400 毫秒停帧、120 毫秒黑屏或 800 毫秒异常静音。对照每片 26 个关键时刻的无损画面，缩至 480 × 270 后最小峰值信噪比 33.85 dB。每隔 9 秒比较一次编码前后的音频，所有抽样偏移均为 0 个采样点，最低相关系数 0.99845。短片与长片响度分别为 −18.5 和 −19.3 LUFS，真峰值均为 −1.5 dBTP。另复看了[热身结算](../checks/journey/frame36.4.jpg)和[鹿神结算](../checks/journey/frame79.22.jpg)连续画面。

[五份文件的 SHA-256 清单](../checks/journey/release/SHA256SUMS.txt)与[交付检查日志](../checks/journey/release.log)一同保留。录制用 PNG 序列、未压缩音轨、无损视频母版及测试副本文件在检查完成后已清理。重新录制时按前文命令生成。

## 5H 苍林鹿神四动作 · 2026-12-19

### 素材与姿态

读取用户提供的 [boss_stag_actions.jpg](../assets/raw/boss_stag_actions.jpg)，原文件 SHA-256 为 `c325a51fa78c3b3ede51935cac7626cee89d1e5415d9a19acebf090fc6f53b71`。沿用四边连通绿幕和封闭空隙清理，减少 JPEG 轮廓的暗绿溢色。用绿通道大于 180 且超出红蓝两通道最大值 75 以上判定可见荧光绿，四张图各为 0。镜像施法与虚弱格。复验每张图的双蹄、眼睛位置、对侧轮廓、青绿符文及金叶。原始图和待机图均未重写。[像素记录](../checks/stag/matte.json)与[深浅底检查图](../checks/stag/matte.png)保留在工程内。

按蹄底重算了原待机图与新四姿态的对齐偏移。两次实机取帧中，两蹄分别位移 (0, 0)，胸腹 (0, 3)，左右角尖 (0, 1) 与 (0, 2)，两片金叶 (−4, −8) 与 (−6, −5)，单位为屏幕像素，向下为正。[取帧对照数据](../checks/journey/stag_pixels.json)使用局部归一化相关匹配。不同运行中会因粒子掠过导致亚区最佳匹配点相差一像素。

### 实机画面

| 看点 | 实机截图 | 复查内容 |
| --- | --- | --- |
| 近战 | [顶角蓄势](../checks/journey/stag_attack.png) · [冲刺](../checks/journey/stag_lunge.png) · [命中](../checks/journey/stag_contact.png) | 重心后移、向右冲刺，在提灯前命中顿帧 |
| 施法 | [落叶风刃](../checks/journey/stag_wind.png) · [星陨森潮](../checks/journey/stag_cast.png) | 角尖聚光、抬蹄、魔法飞向旅人 |
| 觉醒 | [左侧起镜](../checks/journey/stag_orbit_left.png) · [扫回](../checks/journey/stag_orbit_sweep.png) · [咆哮](../checks/journey/stag_roar.png) · [蓄力预兆](../checks/journey/stag_charged.png) | 镜头横越极光与气浪，蓄力期间保持预警姿态 |
| 眩晕 | [碎晶](../checks/journey/stag_shards.png) · [虚弱](../checks/journey/stag_break.png) · [追击窗口](../checks/journey/stag_weak.png) | 破防首帧垂角，下一轮仍为 0 盾、符文黯淡 |
| 恢复 | [奥义后起身](../checks/journey/stag_rise.png) · [治疗后起身](../checks/journey/stag_heal_rise.png) | 回满护盾后再昂首，跨过半血则接觉醒 |

### 挑图与纠偏

1. 旧移动验证退出时仍在播放 earth2.wav。详细日志显示音频实例未释放。接入 Score.finish，保留遇到警告就失败的回归规则，重复运行确认无残留。
2. 最早的 BREAK 横幅遮住鹿脸，施法和起身时的蹄尖也被底部菜单遮到。将鹿神的破防提示移到左侧，调整伤害数字，给蓄势、昂首、追击结算及回盾分别取景。探索镜头仍为 −29°。
3. 在离线影集点选「觉醒咆哮」时，发现最左侧的环绕会短暂穿过树冠。对原速片逐帧检查，旧取景第 1304 至 1325 帧被挡。按最大叶卡半径计算，左前方橡树冠幅约 12.76 米，向外移 5.8 米并略微调整相邻几棵。保留 −28° 至 +32° 的环绕和原有弯曲叶片模型。
4. [视线测试](../checks/sightlines.gd)以橡树顶点求保守的水平半径，每帧抽查镜头至两位角色中心及两侧的线段。动作回放覆盖 2730 帧，最小间距约 0.69 米。主线另测 2162 帧，最小间距约 0.68 米。反查实机纹理、亮度、符文与编码视频，避免只看单张截图。

### 在开发工程复验

```powershell
Set-Location -LiteralPath 'D:\Codex work\ForestRPG'
$godot = 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe'
python -B -X utf8 tools/build_stag_actions.py --check
& $godot --path . --fixed-fps 60 --script res://checks/stag.gd
python -B -X utf8 checks/stag_pixels.py
.\checks\regress.ps1 -Label local-all -Complete
```

`checks/stag.gd` 用真实按键从普通挑战开始，按 1、2、3、1、Q，按 I 或 5 开包再用 1 补给。随后才载入专用边界状态，检查恰好半血同时破盾、打断蓄力、治疗后的回盾、轻柔镜头、高难和热身隔离。主线 [journey.gd](../checks/journey.gd)从标题开始，背包、战斗、位置和委托进展全部来自游玩输入。

### 原速录像复现

开发机需要 FFmpeg 与 FFprobe 在 PATH 中，并安装 NumPy、SciPy、SoundFile、Pillow。游戏运行无需这些工具。下列命令会更新录像、音轨和检查结果。

```powershell
$film = Join-Path (Get-Location) 'checks\stag\film'
New-Item -ItemType Directory -Force -Path $film | Out-Null
& $godot --path . --fixed-fps 60 --disable-vsync --write-movie (Join-Path $film 'timer.avi') --script res://checks/stag_clip.gd -- --movie --rgb 2>&1 | Tee-Object -FilePath checks\stag\capture.log
python -B -X utf8 checks/stag_clip.py
python -B -X utf8 checks/orbit_pixels.py --clip-only
```

[原速鹿神战](../checks/journey/release/Lantern-Traveler-Stag.mp4)从独立挑战开场录到星陨后的第七回合待机，保留前六次玩家操作与敌方响应。时长 31.47 秒，1888 帧，1280 × 720、60 FPS。两路采集各 1501184 个立体声采样帧，丢失 0。[成片分析](../checks/stag/clip.json)校验 17 个动作时刻、帧率、立体声、异常停帧和音画同步。

### 5H 回归与实机计时

- [完整回归](../checks/journey/stag-release.log)在 Godot 4.7.2 通过 24 项检查。小镇与林道碰撞、双向转场、炉火旅店、委托、热身、主线、鹿神战、败北与重试均已覆盖。两组战斗规则合计 131149 次断言，失败 0。再用[全新导入](../checks/journey/antler2_import.log)的副本跑完 [12 项回放](../checks/journey/antler2_play.log)。上述日志中没有报错和警告。
- [动作记录](../checks/journey/stag.json)覆盖 19 次受击、109 帧弹性回摆和 804 帧零护盾，零护盾时始终使用垂角图。含连续追击、解除眩晕和半血觉醒的交界。
- [材质记录](../checks/journey/materials.json)包含 35 个模型、9304 项标准材质检查、92 项无光照材质检查与 26 个纸片，违规 0。211 张 PNG 均无损导入、关闭 Mipmaps。34 份受保护文件的 SHA-256 一致，其中包括原版 stag.png 和 assets/raw/ 下的全部文件。
- [五处场景、三档画质](../checks/journey/performance.json)计时均完成。另在 Intel Arc Graphics 上用高画质、1280 × 720 窗口、原速战斗单独运行[实时测试](../checks/stag/timing.json)。六回合采到 4195 帧，平均 160.56 FPS，中位 6.00 ms，第 95 百分位 7.37 ms，最慢 28.17 ms。设计中的命中顿帧仍然渲染了 39 帧。结果仅反映本次开发机采样。

复现实机计时时关闭其他录制进程，使用游戏的实时时钟。

```powershell
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path 'D:\Codex work\ForestRPG' --script res://checks/stag_perf.gd
```

### 5H 影集与交付

从[离线影集的鹿神实战](../checks/journey/showcase.html#stag)可定位 12 个动作时刻。选择「半速播放」放慢动作，点「上一帧」或「下一帧」会暂停并收起遮挡技能栏的进度条。重新播放或移入画面会恢复原生控件。切换到其他影片时速度恢复为 1 倍。

| 片段 | 时长与帧数 | 取景 |
| --- | --- | --- |
| [鹿神实战](../checks/journey/release/Lantern-Traveler-Stag.mp4) | 31.47 秒，1888 帧 | 约 3.43 秒顶角、3.77 秒命中、14.35 秒垂角、21 秒起身、22.92 秒咆哮、28.67 秒星陨施法 |
| [实机展示](../checks/journey/release/Lantern-Traveler.mp4) | 89.73 秒，5384 帧 | 石拱门至授勋连续播放，探索片段有剪辑 |
| [完整旅程](../checks/journey/release/Lantern-Traveler-Full.mp4) | 141.72 秒，8503 帧 | 标题、四名村民、开箱、休整、林道、热身、篝火、九回合鹿神战、授勋、旧歌与手记 |

- 早先一次采集出现逻辑结束但画面少 20 帧的情况，该条素材已弃用。[编码脚本](../checks/reel.py)加入严格帧数检测。Godot 4.7.2 在本工程按 60 Hz 采集，末次逻辑计数后保留 18 帧给声音淡出和缓冲清空。用旧记录做反例，确认编码前就能拦下缺帧。最终[录制日志](../checks/journey/capture_rgb.log)的计数为 8485 + 18 = 8503 帧。两路采集各 6787584 个立体声采样帧，丢失 0。游戏事件和 12 回合数据与独立主线回放逐条相同。
- [成片记录](../checks/journey/reel.json)、[主线音画验证](../checks/journey/media_check.json)和[鹿神实战验证](../checks/stag/clip.json)合计 15775 帧，均为 1280 × 720、60 FPS、48 kHz 双声道。未发现异常定格、黑屏或长静音。编码前后音频共抽检 30 段，偏移均为 0 个采样点。每版主线对比 26 个时刻，鹿神实战另比对 17 个时刻。
- [环绕检查](../checks/stag/orbit.json)对每版连续解码 122 帧，均未检出遮挡。保留[原速](../checks/stag/stag_sweep.jpg)、[展示片](../checks/stag/preview_sweep.jpg)和[完整旅程](../checks/stag/full_sweep.jpg)的镜头对照。[离线浏览器检查](../checks/journey/output/playwright/test.json)覆盖 320 至 1920 像素宽、三部影片、三首原声、30 张图及半速切换。读取实际解码回调，确认从第 226 帧前进至第 227 帧再退回，第 1 帧和末帧不越界。
- [游戏工程包](../checks/journey/release/ForestRPG-Godot.zip)内含 657 份运行文件与游玩说明，需本机安装 Godot 4.7.2。原始 JPG、开发脚本和测试缓存留在开发工程。[30 张实机图](../checks/journey/release/Lantern-Traveler-Stills.zip)均为原尺寸 PNG，另附[原声](../checks/journey/release/Lantern-Traveler-Music.zip)。[发布校验](../checks/journey/release.log)通过，六份文件的 [SHA-256 清单](../checks/journey/release/SHA256SUMS.txt)已更新。

### 本次录制的本地文件

自动审批策略拦截了临时文件清理，四个目录仍在开发工程内，共 7,040,298,460 字节。下列文件都在 Godot 忽略的 checks 目录中，不参与游戏导入或打包。

| 路径 | 说明 |
| --- | --- |
| [checks/journey/reel](../checks/journey/reel/) | 最终全程录像的无损 RGB、计时 AVI、音轨和剪辑用 WAV，约 5.71 GB |
| [checks/stag/film](../checks/stag/film/) | 六回合原速素材和音轨，约 1.27 GB |
| [antler1](../checks/journey/antler1/) 与 [antler2](../checks/journey/antler2/) | 两次隔离导入的测试副本，合计约 57 MB。实际开发使用工程根目录的 project.godot |

成片可直接从 [release](../checks/journey/release/) 打开。开发工程根目录执行 `python -B -X utf8 checks/reel.py --rgb --check` 可复核两版主线的音视频流，执行 `python -B -X utf8 checks/release.py` 可重新校验六份交付文件并更新清单。

## 阶段 6 · 风与潮的回声

### 6A　落脚的手感

为可行走地面、垂直障碍与危险面分层，物理角色独立求解重力和水平移动。平地净跳高实测 1.493 m。等高跳跃中影子最小缩至原来的约 61%，保留贴地圆环供判断方向。站在箱顶原地跳、沿阶梯连续起跳、从跳石落水再按住前进键，都有独立回归。拉回期间锁住持续的坠落方向，防止第一次救援后立即二次落水。

### 6B　回到熟悉的镇子

保留喷泉、民居、四位镇民、旅店与原路口，拆除旧活动范围边界。补齐果园、麦田、磨坊、河岸与可进入的麦香工坊。荧光林道拥有东西林地、断崖、荧菇、河岸营地和东侧双石捷径，原木桥依旧可走。现场检查站位和提示后，调整遮挡、几处树根、南岸石块与高处宝箱接近范围。

### 6C　两条通往秘谷的路

从镇东进入微风高地，沿三处风灯和北方六层石阶寻找星盘。从高地或林道都可进入苍苔秘谷，先用跳石到北岸，三枚潮印全亮后中间沉桥升起。往返进入后沿用已解锁的通道，机关、地图、照明与战斗奖励读取同一份旅程状态。崖下村庄是观景远景。四区首尾相连，过门仍使用原有的短暂黑场淡变。

### 6D 至 6E　自由路线与成长

新区域使用两首循环配乐，水边、风场与洞内有独立声景。增加小动物、月潮羽蛾、八枚灯芯碎片和烘焙。世界手记按区域列出探索进度，标记可以跨地图导航。路标传送、拍照和四条风铃连跳计时均可用键盘操作。误入死角时可以长按退格键回路标。起跑、取消和结算分别检测，记录只取个人最好成绩。

### 6F　边缘与旧存档

审图发现大视野下靠近南缘会被近处巨石与树冠挡住。降低外圈岩石并淡化遮挡植物，保留 −29° 俯角。复查四区普通及观景四角，以及 12 张远机位。网格初筛的八处狭缝另用实际胶囊行走，八处均能自行离开。旧档站位如果落入新搭木箱、喷泉或水面，按实地支撑面重新选取可站立位置。十种读档案例均在落位后稳定站立，没有触发连续救援。

### 6G　完整回归

在独立的用户目录与工程镜像执行测试，原素材、5H 素材包和发布包使用事前的散列清单核对。[全旅程](../checks/six/release/trek.json)从选择开始冒险到回镇授勋，步行和跑动累计约 1,327 m，另完成 93 跳、18 次场景到达、40 处发现、四场风铃计时、三场战斗，穿插一次回标题再读档。全程脚本通过真实移动和交互输入到达目标。用于测极端情况的专用脚本会设置测试起点，两类记录分开保存。旧版完整套件、标准材质审计、两档实机性能及独立版验证范围见[验收记录](../checks/six/acceptance.md)。

最后再用发布资源走完全收集路线，导出旅程后在两份解压游戏之间完成三次独立启动。确认 40 处发现、四条风铃成绩、森荫守护者称号、快捷标记和回合记录保留，再用无效主档验证备份可恢复。见[跨包实测](../../ForestRPG-Win64-6/evidence/postgame.json)。

### 6H　交付

[实机影片](../checks/six/Lantern-Traveler-6.mp4)取自另一轮完整旅程，在最后一轮边缘遮挡和旧档定位微调前录制。保留 20 个原速片段及游戏音效，按区域重排游戏原声。成片二次解码后，清理本次 7 个中间文件，实测释放约 14.03 GiB，保留[清理记录](../checks/six/cinema/cleanup.json)。[新版图册](../showcase.html)可以直接播放实录、切换地点、听原声、浏览 28 张 PNG。[原 5H 图册](../checks/journey/showcase.html)保持原路径。

从工程目录运行以下命令会在相邻的 `ForestRPG-6-work` 中导入隔离镜像，输出到新的 `checks/six/recheck`。图形测试需要本机桌面和支持 Forward+ 的显卡。更多命令见[验收记录](../checks/six/acceptance.md)。

```powershell
python -B -X utf8 checks/six/run.py recheck --audit --prepare --quick --headless six/physics six/jumps six/regions six/links six/relics six/atlas six/moth six/keys six/bells six/vista six/walkable six/clearance six/restore six/trek --display six/trek six/physics six/jumps six/regions six/links six/relics six/ecology six/atlas six/moth six/keys six/bells six/vista six/panoramas six/clearance six/restore
```

## 晚潮与霜钟

2026-12-26 · 阶段 7.0 本地候选版。由 v6.0 的 `da2feae` 开出 `feat/stage-7`。没有改写 main，没有推送或创建远端 Release。文档以[游玩指引](../PLAY.md)、[规范](01_spec.md)、[素材来源](02_assets.md)和[里程碑对照](03_tasks.md)为准。15 张新图在 [docs/screenshots/v7](screenshots/v7/)。此前章节和旧版交付各自保留。

### 从南河出发

镇南沿河通往琥珀湖畔，守灯人小屋的航海图藏着两条去往灯塔的路。愿意慢慢走就从西侧长桥到对岸，东栈桥可以用 G 照出会消失的石阶。读图、上灯塔看海，之后在港口按 N 就能点亮三座码头的莲灯、听夜曲或夜钓。高地北上可去霜星雪岭。西钟前先熔开冰墙，跳上东西两侧钟台，最后在主钟台敲响第三声。古鸮的钟声可用预告中的属性打断。

港口的两位新朋友将两条路线串起来。老渔夫苇叔的「四水来信」引导旅人回访镇南与荧光林道。艾露收鱼、卖补给和饰品、强化提灯。八件饰品两两组合，原冒险奖励保留。新怪加入六地巡逻，完成「季节来客」记得回镇交印记。鹿神与古鸮都已击败，标题会解锁三位首领共用补给的苍林连战。

### 工程与实机复测

- **环境**　Godot 4.7.2 stable（ed1daf0bf），Windows x64、Vulkan Forward+，Blender 5.3.1。隔离工程和测试存档位于相邻的 `ForestRPG-7-work`。逐一核对 6 张原始 JPG 以及 `assets/raw/.gdignore` 的 SHA-256。纯 Git 副本再执行鹿神四动作像素检查，四帧荧光绿残留计数均为 0。重建编辑模型库后，26 张模型源纹理和 42 个导出 GLB 与验收版本逐字节一致。
- **既有内容**　标题、新开、旧存档、两座旧室内、城镇和野外路线、旧版跳跃、穿行、庆功、鹿神四动作、羽蛾与高难挑战均纳入回归。四张旧地图共实跳 99 个落点，无失败。规则组分别通过 17,896 和 113,253 项检查。
- **地形**　渔港与雪岭分别检查 4 个边角、92 / 101 棵树和 15 / 19 个高台。复核冰面松键滑行、冰水分界、落地环与星阶消失后的救援。跑完整段渔港、雪岭的临时星阶分别还剩 5.62、6.07 秒。导航核对 36 组起止区域、24 个服务点与 60 个发现。
- **战斗**　384 个巡逻采样点检查脚底与碰撞。四种巡逻怪均可抢先进入战斗，验证再战与印记收益。配装预测与结算核对 5,600 组，钟声打断和技能结算核对 1,260 组。三套连战预设分别用 21、22、26 回合通关。快速测试的计时不作为玩家成绩。
- **画面**　597 张导入 PNG 均无损、关闭 Mipmaps。材质回归遍历 123 个模型，29,512 次标准材质访问、398 个朝向镜头的精灵、1,770 个批量绘制对象、40 处粒子、869 盏光源。运行材质违规 0 项。
- **全程**　从标题新开到六区四室、通关后回镇并继续旅程，穿行记录和事件序列在无窗口测试、有画面测试、解压版内嵌包三者间一致。除执行耗时外，三份旅程 JSON 逐字段一致。每趟 46,631 个物理步，累计记录 2,400.21 米直线路段、134 次跳跃、39 次场景切换。收齐 60 个探索点、6 条风铃赛道、24 次钓获、十种风物，完成商店强化和双槽配装。四次先手战、萤孢灵、月潮羽蛾、苍林鹿神与霜冠古鸮共八场战斗。
- **构建**　26 组自动化分别在工程和解压后 EXE 的内嵌游戏资源上运行。工程最终复跑另含 3 组图形用例，解压资源另跑 8 组图形用例。原生 Windows 进程单独测 9 类场景，覆盖全新启动、重开、继承、港口、雪岭、主钟、挑战和连战。最终验收日志扫描为 0 报错、0 警告。开发时排错和剪辑初稿记录单独保留。

### 本机实时帧率

使用 Intel(R) Arc(TM) Graphics，1280 × 720 窗口、Forward+，引擎报告 VSync 模式 1。Godot 调试工程按真实时间运行，关闭固定帧率与录制。每档 19 个站点，每站预热 96 帧后计 4 秒，采样窗内不截图，场景加载另记。均值为各站平均 FPS 的等权平均，范围两端是站点均值，P95 为各站 P95 中的最大值。仅代表本机这些机位的渲染表现。

| 画质 | 采样帧数 | 平均 FPS | 站点 FPS 范围 | 最差站点 P95 | 最长一帧 | 超过 50 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 高 | 11,085 | 145.70 | 114.68 – 179.24 | 11.612 ms | 18.108 ms | 0 |
| 标准 | 12,175 | 160.04 | 129.12 – 195.16 | 11.309 ms | 14.957 ms | 0 |

| 机位 | 高 FPS | 标准 FPS |
| --- | ---: | ---: |
| 森荫镇广场 | 114.68 | 129.12 |
| 琥珀湖畔栈桥 | 136.80 | 154.87 |
| 归帆灯会 | 140.88 | 157.91 |
| 霜星冰湖 | 141.57 | 159.99 |
| 古钟台 | 139.68 | 157.64 |
| 霜冠古鸮 | 156.93 | 167.34 |

### 分发与影像

相邻的 `ForestRPG-Win64-7/release` 内有解压目录、ZIP 与 SHA256SUMS.txt。未签名的 Windows x64 EXE 内嵌 PCK，解压后即可独立运行。构建清单对照 1,748 个运行时输入文件。两种随包中文字体分别覆盖 1,144 个所需码位，缺字 0。原生进程录得 48 kHz 立体声。分段相关值为港口 0.9627、雪岭 0.9600、钟塔 0.9972，也检出脉冲、起跳与石板落地。5H、v6 主档、损坏主档回退到备份和已有 v7 存档保护分别在隔离目录验证。

本地 `checks/seven/` 保存 [验收摘要](../checks/seven/acceptance.md)、[校验数据](../checks/seven/acceptance.json)、[离线展映](../checks/seven/showcase.html)、[短片](../checks/seven/Lantern-Traveler-7.mp4) 和 [30 张原图](../checks/seven/Lantern-Traveler-7-Screenshots.zip)。本节的本地链接只在保留验收产物的机器上可用。共创仓库随附 [15 张精选原图](screenshots/v7/)。

- 另录完整一趟，结尾返回灯塔。Movie Maker 输出 52,464 帧，按时间轴保留 9,211 帧无损 RGB。两条游戏音轨均未丢样。27 个原速片段合成 89.05 秒短片。音乐按场景衔接，音效按实际画面同步。最终 H.264 1280 × 720、60 FPS、5,343 帧，AAC 双声道 48 kHz。全片复解无异常停帧、长黑屏或静音段，响度 −15.6 LUFS，真峰值 −0.7 dBTP。
- 复看所有片段和切点，缩短了商店、配装、总图的静止停留，提前切出雪岭宝箱刚开始打字的画面。浏览器复核 7 个章节、4 首原声选听、15 张图和窄屏布局。
- 仅清理本次录制目录的 6 份临时影音文件。合计 7,963,075,053 字节，操作前后 D 盘可用空间增加 7,963,082,752 字节，约 7.42 GiB。保留取帧表、成片、原图包和 [清理清单](../checks/seven/cinema/cleanup.json)。

### 本机复验

以下命令从工程根目录运行。前四条需要工程、引擎、PowerShell 7 和 Python 3.11 以上版本。后两条还会读取已生成的 Windows 包和本次本地交付凭据。更换代码后应重新构建，避免把不同版本的证据混用。

```powershell
pwsh -NoProfile -File .\checks\smoke.ps1
python -B checks/seven.py acceptance --prepare --full --display seven_maps seven_owl seven_night
python -B checks/seven.py panorama --display seven_trek
python -B checks/seven.py framerate --display seven_perf --real-time
python -B tools/check_pack_seven.py --full
python -B checks/seven_acceptance.py
```

素材与成片脚本分开。生成新影片时，先用 `python -B checks/seven.py rehearsal --headless seven_movie` 建时间轴。准备好 FFmpeg、ffprobe 和足够的临时空间，依次执行 `checks/seven_capture.py` 与 `checks/seven_cut.py`。从解压包图形回归和 panorama 中选图的脚本为 `checks/seven_gallery.py`，组装离线展映页的是 `checks/seven_album.py`。这些工具会生成同名输出，重制请另建工作副本。

## 星穹与炉火

第八章从 `feat/stage-7` 的 `723d397` 分出，使用 Godot 4.7.2 stable 与 Blender 5.3.1。原六区四室、六条风铃路线、十种风物、60 处发现、提灯脉冲、归帆灯会、三场首领战和标题连战全部保留。以下开发记录按验收顺序排列。源码中的测试脚本可以重新运行。大体积输出和 Windows 文件校验清单留在验收机，路径均以工程根目录为起点。

### 从镇西第一战到星穹守灯人

1. **升级与探索**　经验写入冒险记录。到达新等级会回满生命和魔力，每级有 1 点天赋。支持一次结算跨越多级，满级后保留掉落。新游戏第一战专测 0 → 84 EXP，对照面板从 220 / 60 变为 236 / 63。旧记录补发按来源去重，保留旧有当前血量与魔力。
2. **点星与试装**　晨曦剑杖、提灯秘术、旅者之心各有 6 颗星。19 点最多够解锁两招终点战技。按 T 入树，旅店、驿站与篝火旁可洗点。按 F 看装备增减，材料缺口能追踪到地图。南河桥头与湖畔可逐阶锻造，两条线从初始到传说共 735 林币。
3. **六境猎记**　区域按 1～4、5～9、10～14 级分三档。增加 6 位守望精英，全图合计 12 路可刷巡游兽、12 处再生矿、11 种材料。猎记、地图、配方定位及高低等级色标共用同一份资料。按 U 在路标或林道篝火立即召回本区敌人。
4. **星穹深渊**　胜过三位冒险首领、Lv.16 且武器与披风都锻至 IV 阶，在森荫镇西桥星盘挑战四层。依次应对风之槛、月之镜、雪之钟与星之冕。整趟共用背包副本，不动出发前的补给。只在全通后结算和写入整趟最佳分段。旧连战的计时仍独立。
5. **实走验收**　[键鼠路线](../checks/eight_journey.gd)从空档标题出发，不注入进度。镇内探索升至 Lv.6，跑完六区到 Lv.18，击败珀壳王蟹升到 Lv.20。全程约 3,005.4 米、72 次进场、134 跳、24 次钓获、60 处发现、21 场战斗。完成八次锻造，在旅店洗点，拿双传说和两招战技进塔，四层用 3、3、4、7 回合。重读仍是「星穹守灯人」，总成绩 17 回合。
6. **实机交叉核对**　源码无窗口、Vulkan 实机、解压版内嵌资源三次路线均为 60,444 个固定步。把执行耗时与「寻宝」额外掉落逐项分开后核对存档、钱包、战斗指令、伤害和位置。南河另测半空存档、落水救援与安全点回退。录制走独立固定时钟，停留更久方便阅读菜单。

### 平衡与兼容

- 同一只普通鹿神、相同四点护盾，单发圣辉祷言 77 → 317，第一击受到伤害 26 → 12。两端分别用开局构筑和满级双传说双修，不带饰品、料理、增压或提灯强化。只算 60 处发现、六区风铃和十种风物，基础经验共 3,038，可到 Lv.13。只刷普通巡游兽，按分区等级换区约 43 胜满级，Lv.3 点行商则约 37 胜。
- 构筑遍历 2,744 种加点，2,245 种在预算内，12 种能双修。逐一查存读、技能和 22,450 次装备预览。按建议等级下限，仅穿初始装备的角色使用弱点和一次增压，12 条巡游路线分别需 2～5 回合。深渊用 8 种打法各跑 36 个种子，包含只靠增压普攻无法通关的对照。结果和具体配装见[成长手册](05_growth.md)。
- 旧记录落点按最坏情况测试。人为把旧档保存位置放进新增建筑、矿脉与星盘内部，10 个格式一与 14 个格式二的落点均能就近回退到 0.96 米外，随后可以跳跃、行走和保存。Windows 独立版在新目录没有记录时才读取以前的存档。用 5H、6、7 的历史样本和 6、7 的备份验收，7 版样本首次补算至 Lv.17、5,473 EXP、16 点天赋，读回不重复发放。
- 首轮真实时钟在本机 Intel Arc Graphics、1280 × 720、Forward+ 的调试工程测量。高和标准各 26 站，每站预热 96 帧，测 4 秒，剔除切场与截图。站点均值分别为 153.62 与 168.87 FPS，最慢站点为森荫镇广场，分别为 113.56 与 130.21 FPS。共采集 33,566 帧，没有超过 50 毫秒的帧。详见 `checks/eight/framerate/performance.json`。

### 交付与可复现性

- [素材重制](../checks/eight_art.py)在隔离目录按生成脚本复现 26 个文件，逐字节一致。工坊、矿石和星盘的 Blender 编辑库另验网格与 9 张内嵌纹理。全项目检查 624 张无损 PNG、126 个模型、29,676 次标准材质访问和 469 次着色器材质访问。违规 0 项。6 张原始 JPG 与 `assets/raw/.gdignore` 均与第七章一致。
- 首轮独立版目录 `../ForestRPG-Win64-8/release/`。压缩包、单文件 EXE 和 SHA-256 清单均保留。Godot 在首次导入时会去掉四个旧图块导入配置末尾的空行，修正后干净检出的工程可直接导入，22 组冒烟通过，工作区仍干净。沿用同一份导入缓存，修正前、修正后及独立检出源码重导的 EXE 字节一致。第八章打包工具显式传入暂存目录，复核第七章正式文件校验和未变。
- 首轮源码与解压后的内嵌资源各运行 40 组回归，内嵌资源另跑 9 组图形用例。14 个 Windows 原生启动与输入用例覆盖首开、迁移、地图、连战、升级、点星、锻造和深渊。两个字体子集各覆盖 1,245 个所需码位，含 1,129 个汉字。用进程音频回录与实际音源比对背景乐、脚步、脉冲、点星和锻造音效。
- [离线配装手册](../checks/eight_planner.py)使用引擎计算的 4,000 行面板、3,200 行伤害和 7,518 次攻击对照。支持六份示例、方案码、两套属性对比和锻造缺口。按 9 种窗口宽度实测 27 页，2,245 种有效加点往返一致，499 种超支全部拒绝。只在页面中计算，不读取游戏存档。用 `.\Play.cmd --planner` 打开本机生成的手册，或按 [README](../README.md) 复现。

### 独立版复战

[四层实机验收](../tools/native_eight.py)使用键鼠路线在第一次登顶后留下的记录，复制到全新目录。解压后的 EXE 按屏幕上的指令栏和增压格推进。17 回合的血量与魔力条和首次旅程的差异都在 1 像素内。四层分段再次为 3、3、4、7。复战获得 160 林币、8 星辉和 2 枚守望辉晶，没有再发首胜奖励。两次登顶、17 回合最佳成绩、双传说和剩余补给均正确。重新启动另一个进程，逐步识别标题、城镇、星盘、行囊和返回标题的画面，避免固定等待时间造成的错拍。

音频证据分开记录。首开、渔港、雪岭、钟塔、成长和初次进入深渊分别保留游戏进程的 WASAPI 回录，共六段。复战试录发现 Windows 已把该测试进程设为静音，保留原系统设置。诊断时开启 `--verbose` 还显示了本机第三方 Vulkan 覆盖层清单缺失，以及驱动自动把 RGB8 转为 RGBA8 的提示，未改动系统或驱动。静音试录和详细诊断单独保留，不作通过依据。

首轮最终复战使用解压版内置 Movie Maker 录制输出给系统之前的 48 kHz 立体声。按实际帧位置检查四次首回合战技与四次过关音效，共八个音频事件，全部匹配。保留 `../ForestRPG-Win64-8/evidence/native/1226_233218/` 内的画面、音轨、时点和读档记录。脚本在复验通过后仅清理该次生成的临时 AVI。

### 一盏灯的两条练级路

在[纯巡游验证](../checks/eight_grind.gd)里，新档从标题出发，只打普通巡游兽，经过六区时不用精英、赛道、委托、垂钓、探索奖励或补给来加快练级。普通路线 43 胜、85 回合、36 次引怪，行商路线在第三场胜利后点亮「厚绒 → 行商」，37 胜、73 回合、30 次引怪。两边都能用实得的素材和 405 林币锻造两件四阶装备。逐战累加经验、金币、掉落和锻造开支，最终分别剩 1,188 和 1,273 林币。对照可看 `checks/eight/grind_merchant/` 和 `checks/eight/purse_merchant/`。

冒险路线则深入每个角落，打精英也钓鱼、跑赛道。最后一次洗点取回 19 点，学会双战技，获得称号「星穹守灯人」时六项属性为 738 / 132 / 310 / 317 / 127 / 57。用 `LT8-2055463-02345689AB7` 在配装手册中还原这套构筑。标题连战及独立高难战仍有自己的成绩与补给。

### 成长短片与可交互配装

- [成片](../checks/eight/Lantern-Traveler-8.mp4)来自一次连续冒险的 30 段实录，1280 × 720、60 fps、83.05 秒，48 kHz 双声道。附六个中文章节和 30 条可关闭的玩法字幕。七处静态界面用录制画面做最近邻特写。对应的 [36 张原图](../checks/eight/Lantern-Traveler-8-Screenshots.zip)中有 16 张放在[版本图库](screenshots/v8/)。
- [画面对照](../checks/eight/cinema/fidelity.json)逐帧复核 4,983 帧，SSIM 均值 0.98609、最低 0.96113。音乐和游戏音效均保留，响度 −15.3 LUFS，真峰值 −0.6 dBTP。最终奖励提示修正后，重新执行了相同的 66,587 步，[780 个录制时点](../checks/eight/purse_src/feature.json)全部吻合。既有影片和图集保留本次修正前的实录，古鸮结算等改动在下方另附最新实机图。
- [离线展映](../checks/eight/showcase.html)允许逐镜跳转。每章可点「试配这一套」打开同一时间的角色装备、饰品、提灯与加点。Edge 实测九种窗口宽度，六次试配、六次章节跳转与三十处逐镜定位，顺序播放 4,983 帧、丢帧 0。两个页面均无外网请求。手册本身可单独拷走。

### 钱包和返场提示复核

在雪岭敲第三口钟后立即挑战古鸮，旧的探索提示可能盖住刚升到的新等级。已改用结算后的等级和经验，旧提示只显示本次探索所获。带行商打古鸮首胜实收 194 林币、12 星辉与 722 EXP，[战后](../checks/eight/purse_view/pouch.png)与[返回雪岭](../checks/eight/purse_view/chime.png)均显示 Lv.18、25 / 743，刚才的探索另记 151 EXP。[第二战](../checks/eight/purse_view/chime_again.png)实收 113 林币和 4 星辉。

[专项回归](../checks/eight_receipts.gd)还枚举了 900 种钱包与印记容量、28 种战利品与剩余空间组合。兑换只扣能完整付清的份数。背包已满时矿点保留，剩一格时只显示实收数量。另验重复兑换、收入入账和返回原地图后的存档。

### Windows 最终复验与可追溯性

1. **把旧版与候选版分开。** 准备导出时发现一处旧工具的默认参数仍指向第七章暂存目录，首次操作触及该副本的三份 `.godot` 缓存。工具现已显式传入第八章目录，第七章正式包校验值保持不变。奖励修正后使用 `--candidate purse` 创建单独候选目录，首轮 8.0 包另留在 `../ForestRPG-Win64-8/candidates/initial/release/`。旧版正式发布文件、验证日志、原画和玩家记录未用作写入目标。
2. **从输入到独立程序。** 最新版用 1,848 份运行输入，全量嵌入 x64 EXE，包含 Noto Sans SC 和 Noto Serif SC 字体子集。两个字体各覆盖 1,248 个码位，其中汉字 1,132 个。无字体回退的实机用例通过。两份新缓存[独立构建](../checks/eight/source_purse/assets.json)都含 1,855 项资源，1,717 份逐字节相同。解压后，其余 138 份场景只在 355 个 Godot 内部 `node_ids` 整数上有差异。EXE 长度相差 64 字节。各自复用同一份缓存重导，可重复得到各自的哈希。两份程序均未签名。
3. **源码、包内资源与图形输出。** 源码与从 ZIP 解压的内嵌资源各跑 41 组，包含新增的收支测试。整趟旅程在 Vulkan 窗口中保留 [136 张实机图](../checks/eight/purse_trek/)，包内另有十项图形用例、135 张图。三次冒险对照完整固定步与所有战斗指令。[鹿神动作](../checks/eight/art_readonly/actions.log)重新从原图只读计算，四种姿态与原 PNG 像素一致，蹄底基线均为 569，荧光绿残留为零。
4. **调查启动异常。** 一轮旧档测试后启动高难战时，Windows 进程启动约 1.37 秒后退出，当时尚未进入标题，退出码为 `0xc0000374`。当时另有无窗口测试运行。已单列这次未完成批次的[原始操作记录](../../ForestRPG-Win64-8/candidates/purse/evidence/native/1227_004859/hard/actions.json)。未找到对应的系统应用事件或本地崩溃转储，无法确定根因。未调整系统或驱动。随后相同 EXE 在四种启动条件下分别连续复测 8 轮，[32 次启动](../../ForestRPG-Win64-8/candidates/purse/evidence/startup/1227_010206/result.json)均正常进入标题并退出。
5. **按原顺序再打一遍。** [完整 Windows 用例](../../ForestRPG-Win64-8/candidates/purse/evidence/native/1227_012950/result.json)覆盖 14 类操作，19 个进程均正常退出。留档 122 张图片，121 张取自游戏窗口，1 张为游戏内拍照。五份历史档后直接进入觉醒鹿神与苍林连战，没有复现启动异常。六组进程回录有声，已对照背景音乐与关键音效。最终[再打四层](../../ForestRPG-Win64-8/candidates/purse/evidence/native/1227_012950/fourfold/repeat.json)同样用时 17 回合，[重启读档](../../ForestRPG-Win64-8/candidates/purse/evidence/native/1227_012950/fourfold_again/twice.png)核对登顶 2 次与最佳分段。首胜和复战奖励分别入账。

### 本机图形性能与最终交付

同一台 Intel Arc Graphics 以 1280 × 720、Forward+ 测量移动战斗和固定机位两种场景。计时用实时时钟，采样期间不截图。[完整验收报告](../checks/eight/acceptance.md)另列每处帧率、95 分位耗时、启动与场景证据。[六境帧率手记](../checks/eight/performance.html)可用方向键切换地点和画质，逐张对照实机画面。

| 测量范围 | 高画质 | 标准画质 |
| --- | ---: | ---: |
| 工程默认同步，26 站平均 FPS | 119.81 | 119.78 |
| 默认同步，最慢站点 FPS | 118.24（锻造工坊） | 115.52（锻造工坊） |
| 默认同步，最差站点 P95 帧时间 | 9.782 ms | 11.083 ms |
| 工程关闭垂直同步，26 站平均 FPS | 175.47 | 202.13 |
| 关闭同步，最差站点 P95 帧时间 | 9.725 ms | 8.822 ms |
| 解压版关闭同步，5 处各取 6 秒的均值 | 163.13 FPS | 169.17 FPS |
| 解压版，最低一秒 | 117 FPS | 119 FPS |

调试工程包含六区与四室的跑跳、脉冲、三位首领、精英和深渊战技。每站预热 96 帧并测量 4 秒。默认同步的 24,948 帧均在 50 毫秒以内。关闭垂直同步测量相同路线，共 39,298 帧。仅标准画质有 1 帧超过 50 毫秒，耗时 61.807 毫秒。每轮各 52 组样本，全部通过原定标准。

解压版测量关闭垂直同步，依次启动十个独立进程。森荫镇、琥珀湖畔、雪岭取人物站定后的画面，古鸮和深渊第一层取首轮选择指令时的画面。两种测法的负载不同，结果仅供本机参考。

另外 5 轮未通过全部性能指标，原始数据已保留。一次在西桥星盘短时降到 47.93 FPS，另一次在高地观景台测得 12.47 FPS，后一次截图前约四秒内，其他进程合计占用了同一图形引擎约 50%～59% 的时间。无法仅凭监测值断定每次波动的原因。复测使用同一源码、同一行走与施法脚本，所有地点均按原有门槛逐项通过。没有从未通过的轮次挑选成绩。建议关闭不需要的图形负载再作对比。

[帧率手记验收](../checks/eight/output/playwright/performance.json)逐项校验 426 组机位、画质和读数。用 Edge 在 320 至 1,440 像素的九种窗口宽度下检查文字排布、数值显示与截图。未产生外网请求。

最终检查 517 份通过记录，报错 0、警告 0、材质违规 0。首轮和奖励修正前后的测试可分开追溯。此前失败的诊断日志单独留档。本机如需只读重验，运行 `python -B checks/eight_acceptance.py --check-only`。

- [Windows 64 位独立版](../../ForestRPG-Win64-8/release/Lantern-Traveler-8-Windows-x64.zip)，67,980,185 字节，SHA-256 为 `379c41efd9246b27bb991a5c31f87feade7c731d597e692dc4bc20e6b6519be8`。完整解压后双击 `提灯旅人 8.exe`。[校验清单](../../ForestRPG-Win64-8/release/SHA256SUMS.txt)覆盖 ZIP 和全部 7 个内含文件。
- 录制结束后合计清除 30 个可再生中间文件，按文件长度合计 13,884,831,559 字节，约 12.93 GiB。首批 27 个清理时实测可用空间净增 11.58 GiB，后续临时 AVI 自动清理只记录字节数。正式成片、音轨、验证日志、原图与发布包保留。
- 仅本地开发分支 `feat/stage-8` 收录代码、脚本、文档、精选截图和导入配置。未推送、未发布线上版本。其他机器用 [README](../README.md#参与共创) 的独立复验步骤。

## 山海同途

2026-12-27　Godot 4.7.2 stable（ed1daf0bf）、Blender 5.3.1、Windows x64。以 `feat/stage-8` 的 `3f622c1` 为起点创建本地 `feat/stage-9`。旧版分支、六张 JPG、旧版发布包与验收档保留。启动、存档和按键见 [PLAY](../PLAY.md)，数值仍按[成长手册](05_growth.md)。

### 走过整片大陆

在 [海岬灯塔](screenshots/v9/lighthouse.png) 出发，向东北落到码头，用提灯点出水面的星阶。红枫坡通向森荫镇，穿过喷泉和林道后沿东桥去微风高地，翻过雾晶隘口下到秘谷，在双月山脊转向西北。最后在冰湖按 `V`，从塔阶一直看见[完整的古钟](screenshots/v9/ice_panorama.png)。

- 室外共用 `Overworld`。六地兼容旧局部物件与逻辑，地面和物理统一到世界坐标。之前返回室外要重建地图的巡游遭遇也改成保留现场。点亮九盏路灯，分别给出沿途故事和奖励，收集进度单列。
- 初轮跑图发现沿高地与雪岭的界线奔跑会反复出现同一地名。给归属加回差，混光和配乐继续跟着真实位置。将遮挡查询按附近树组筛选，保留刚离开视野且仍待恢复的树。高处按屏幕方向行走，跳起时不因离地高度突然转头。
- 为避开接缝旁的碰撞，微调观星台末级、雪岭宝物与秘谷西北挡路的山石。第一次远眺冰湖只拍到部分钟楼，最后增加一段湖面位置驱动的取景距离，保持 −29°。对灯塔望镇、观星台望钟楼、钟楼回望风车做了实体地标视锥检查和审图。
- 三角网格审计直接读取交付的 `nine_land.glb`。37,144 个 1 米干地格、74,288 个三角面、110,213 条共用边，其中 1,988 条跨网格块。边缘顶点高度和 UV 一致，意外开口 0。六个路标都位于同一片连通干地，港湾西南角另有 1 格近岸礁石。最大三角面坡度 36.71°。复查命令为 `python -B checks/nine_mesh.py`。
- 室外坐标同时保存世界值和局部值。修掉高差平移再反算引起的浮点微差。加载时检查脚下实体与人物空间。旧档的原文件与新版校验后的备份按哈希复核。原生验收解析器兼容 Godot 的 String 和 StringName 两种键。标题初次进场时改为等画面稳定后再执行测试按键，避免误拍到允许的标题转场。

### 验收记录

| 检查 | 结果 |
| --- | --- |
| 源码与交付包 | `checks/nine/full-nine/` 和 `ForestRPG-Win64-9/evidence/mounted/` 各通过 50 / 50 项。解压的 EXE 另跑标题、远眺、地图、跨区跳跃、六地行程 5 项有画面回归。`Play.cmd --prepare` 与 `checks/smoke.ps1` 在隔离目录通过。`Play.cmd --standalone` 打开交付目录中的 EXE，窗口标题正确，关闭后返回 0 |
| 灯塔到冰湖 | 538.55 米、5,044 次物理更新、11 次起跳、2 次空中跨区、5 条入境地名。场景切换、黑幕、传送、落水回退与野外遭遇均为 0。起点定位一次，途中由移动输入、跑跳和提灯驱动 |
| 备用道路 | 初始旅人分 12 条路径各走一个来回，共 1,500.18 米、29 次区域变化。无重载、黑幕和回退。六区均验证了休眠与唤醒，点亮全部 9 盏旅灯 |
| 平台与水面 | 原 99 处、湖畔 15 处、雪岭 18 处，共 132 处平台接近与落脚。计入赛道与星桥共 182 跳，偏离目标 0 次。六区刻意落水各一次，全部回到实地 |
| 完整旅程 | `seven_trek` 跑完 2,654 米、60 个发现、6 条风铃和 8 战。`eight_journey` 走了 3,256 米、134 跳、21 战，三系成长、六只守望、四处室内、三位首领与两件 V 阶装备齐全。最终 Lv.20、7,391 EXP，深渊 3 + 3 + 4 + 7 = 17 回合。长线日志中的抵达数含室内、试炼与返回，不等于室外切场次数 |
| 存档与传送 | 16 组旧室外坐标、4 处室内、过渡斜坡、异常值拒绝、六区多轮精度回读。核对六处同场传送与追踪。独立版从 v8 钟楼 `(0.04, 5.76, −22.87)` 恢复到 `(88.04, 11.26, −98.87)` |
| 视听 | 129 个模型，39,180 次标准材质检查、2,758 次 MultiMesh 检查，无违规。639 张像素 PNG 均无损且关闭 mipmaps。两套内嵌中文字体各 1,255 个必需字符，缺字 0 |
| 独立运行 | 在 15 个原生用例中共启动 23 次从 ZIP 解出的未改动 EXE，环境路径仅含系统目录，进度与音频独立采集。复查新档、旧主档、备份、反复读档、按键跨区、港口、雪岭、古鸮、高难鹿神和标题连战。校验配乐、脉冲、跳跃与落地音，无削波。记录 114 张原生截图 |
| 额外练级复验 | 不采矿、不做任务，两次穿过六区，只靠巡游战利品。常规配置 43 胜，第三战后点「行商」的配置 37 胜，均达到等级上限并锻出 IV 阶杖与披风 |

### 六地漫游的实测帧时间

使用 Intel Arc Graphics、Vulkan Forward+、1280 × 720 窗口，实际时间、关闭垂直同步。两档顺序运行。计入移动起点到冰面滑停间的所有渲染帧与 5 次测试存档。精细档开启 SSAO 与体积雾。影片和测帧分别执行。

| 画质 | 渲染帧 | 平均 FPS | P50 / ms | P95 / ms | P99 / ms | 全程最长 / ms | 超过 16.67 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 精细 | 10,532 | 125.32 | 7.74 | 11.77 | 13.71 | 18.40 | 13 |
| 标准 | 11,849 | 140.99 | 6.87 | 10.54 | 12.59 | 17.33 | 3 |

下表把入境第一帧和每次入境前后各一秒内的最慢帧分开列出。单位均为毫秒。

| 入境 | 精细首帧 | 精细区间最慢 | 标准首帧 | 标准区间最慢 |
| --- | ---: | ---: | ---: | ---: |
| 森荫镇 | 9.96 | 12.05 | 14.33 | 14.36 |
| 荧光林道 | 17.05 | 17.23 | 14.21 | 17.33 |
| 微风高地 | 11.63 | 12.85 | 11.31 | 14.95 |
| 苍苔秘谷 | 12.52 | 14.62 | 14.18 | 14.18 |
| 霜星雪岭 | 12.63 | 12.63 | 12.69 | 12.69 |

两个档位都达到第九章的验收预算。两次共 22,381 帧，其中 16 帧超过 60 Hz 的单帧预算。五个交界里最慢一帧为 17.33 毫秒，全程最慢为 18.40 毫秒。不同设备、驱动、后台负载和首次着色器编译会影响体验。

[![帧时间实测图](screenshots/v9/frame-time.png)](screenshots/v9/frame-time.png)

### 实录与交付

- [六地一镜](../checks/nine/showcase/one-take.mp4) 长 89.15 秒，1280 × 720、60 FPS、H.264、5,349 帧。以 Lv.5 及「厚绒、行商、逐风」按合法成长数值行走。在 60 Hz 固定步长下用连续方向输入和按键复现同一次实机行程。去掉开场初始化和结尾空余帧，中途无拼接、倍速和跳点。画面开头与结尾使用游戏自己的 `V` 远眺。
- 游戏混音为 48 kHz 双声道 AAC，音画各 89.15 秒。完整解码未检出黑帧、持续 0.32 秒的定格或 0.30 秒的静音。依次匹配到港口、镇、林道、高地、秘谷和雪岭原曲，相关系数最小 0.6955，另检出提灯声。全片综合响度 −20.5 LUFS，峰值 −7.8 dBFS。视频 SHA-256 为 `84a1a5325770ca36309238ed81fcb74de28c83532b3e74291c283bf680d232af`。
- [本机离线放映页](../checks/nine/showcase.html) 可按地名和帧时间曲线跳转，地图金线跟随视频里真实采样点。在 Microsoft Edge 离线模式下检查 12 种窗口宽度、6 处时间跳转和键鼠操作。两次从头播放均按原速解码 5,349 帧，0 次跳转、0 外部请求。浏览器分别记录 0 帧、1 帧未显示。FFmpeg 完整解码两条流时未发现损坏。目录还保留 [24 帧行程总览](../checks/nine/showcase/overview.png)、[音画检查](../checks/nine/showcase/proof.json)与[完整验收清单](../checks/nine/acceptance.json)。这些本机文件不进入 Git，仓库内有[精选截图](screenshots/v9/)与生成脚本。
- 清理工作限于本次录制的 5,560 张无损 PNG 与混音 WAV，共 4,943,560,363 字节。逐批核对文件及成片哈希，保留清单、验证日志和最终影片，录制临时目录为空。该数值为文件长度之和，系统同时读写时磁盘空闲变化会有差异。
- [Windows 免安装包](../../ForestRPG-Win64-9/release/Lantern-Traveler-9-Windows-x64.zip)与[校验清单](../../ForestRPG-Win64-9/release/SHA256SUMS.txt)位于开发机工程同级 `ForestRPG-Win64-9\release\`，可执行文件为 `提灯旅人 9\提灯旅人 9.exe`。压缩包内共 7 个文件，含未签名的 x86-64 EXE、游玩说明与五份许可及来源说明。核对 1,905 项运行时输入、解压前后文件、ZIP CRC 与 SHA-256。压缩包未推送，仓库内不包含程序、压缩包或影片。

| 文件 | 字节 | SHA-256 |
| --- | ---: | --- |
| `提灯旅人 9.exe` | 146,727,728 | `a82566c1860a555dae161ec4120d73f4c3a0d9427ad0909e5375510f253962e2` |
| `Lantern-Traveler-9-Windows-x64.zip` | 74,516,246 | `0f3413c30459e14ee0a1ac36a4f1cb141f38f0f333726786f9337381178f67e0` |
