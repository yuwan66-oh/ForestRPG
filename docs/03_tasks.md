# 03 分阶段任务表

## 10.0 · 第七封信

开发分支 `feat/stage-10` 来自 `feat/stage-9` 的 `68affc2`。玩法入口见[邮路手册](06_story.md)，可在独立的测试档案中使用 [checks/ten.py](../checks/ten.py) 复测。下表列出关键场景和判定内容。

| 里程碑 | 旅人能做什么 | 主要验证 |
| --- | --- | --- |
| 旧邮路 | 从喷泉接信，在三条线索中自由选路。途中换目标，旧冒险可直接认领已完成的条件 | `ten_people`、`ten_route`、`ten_steps`，读档、对话、选择取消、地标距离、路径和落脚点 |
| 六地委托 | 追猫、准备食物、奏铃、跳纸船、转镜和照看霜狐，沿途收信与招募旅伴 | `ten_errands`、`ten_chambers`、`ten_collect`，替代交付、脉冲、重试、印记与重复领取 |
| 雪岭夜航 | 投递三枚印记，打断风暴，选择谁能听到旧信 | `ten_rules`、`ten_ray`、`ten_retry`，回合试算、姿态、音轨、失败重试、重战、两种结局与尾声 |
| 邮路棋与街谈 | 主动交谈、看见路人的回应、带四张邮票拜访六位棋友 | `ten_lamps`、`ten_table`、`ten_street`，棋形、合法落子、对手策略、首胜和遮挡 |
| 无址书库 | 以信开门，沿三列书堆取页、校钟、装订，带书签回镇 | `ten_shelves`、`ten_archive`，九次实跳、高台读档、归页和星墨灯色 |
| 故事长线 | 从标题页建立新旅程，经六地到雪岭，回镇读信后再次继续旅程 | `ten_cover`、`ten_journey`，连续游戏输入、跨区、战斗、通关和恢复 |
| 风寄归帆 | 寻找散步的乐手，录下六地的声音，合奏、静音、拍照 | `ten_promenade`、`ten_ensemble`，六条路线、演奏帧、采集与奖励、同拍开关和舞台视线 |
| 旧路线加测 | 第七章与第八章长线在原来所有条件满足后再走到书库，原路返回 | `seven_trek`、`eight_journey`、`nine_paths`、`nine_landings`、`nine_walk`、`nine_saves`，沿用原跳跃、战斗与探索断言 |
| 第九章旧档续玩 | 继承满级档，沿邮路避开已完成的条件，换印、交信、六地谱曲、合奏、五次存读 | [ten_veteran](../checks/ten_veteran.gd) 使用有固定校验值的历史样本，核对旅程、装备、钱袋与新结局 |
| 尾声后续玩 | 从本轮新档结局继续，赢遍六地、校钟、带星墨灯回镇、交错采风、奏完整曲 | [ten_afterword](../checks/ten_afterword.gd) 在独立测试点间定位，保留前程和奖励，源工程、包内无界面与渲染回放三方对照 |
| 离线邮路图 | 按人名、线索、地区与旅程查漏，沿实走路线回看旅途 | [轨迹](../checks/ten_track.gd)、[地图数据](../checks/ten_atlas.py)及[浏览器交互](../checks/ten_map_browser.py)，校验 51 个落点与本机测试存档 |
| 分场景测帧 | 两种画质各跑一次六地长线和八处独立场景，折夜战计到胜利 | [nine_perf](../checks/nine_perf.gd)、[ten_hotspots](../checks/ten_hotspots.gd)，逐帧复算均值与分位数 |
| 交付 | Windows x64、20 张截图、实机短片和可重奏的离线放映页 | [独立版](../tools/windows_ten.py)、[启动器](../checks/ten_launch.py)、[离线页面](../checks/ten_pages.py)、[整合核对](../checks/ten_acceptance.py) |

结果与本机证据位置见[第十章验收记录](04_progress.md#第十章验收记录)。后续增添对话时，先用旧旅程、新旅程两种进度触发同一人物，再检查两种送达方式和尾声。改动装配或战斗后需同时跑普通冒险、独立挑战、连战和深渊。


## 9.0 · 山海同途

开发线为 `feat/stage-8` → `feat/stage-9`。新的开发起点见[连续大陆规范](01_spec.md#连续大陆与局部坐标)，从零运行的指令见 [README](../README.md#参与共创)。本机记录见[进度日志](04_progress.md#山海同途)。

| 里程碑 | 核心交付 | 复测入口 |
| --- | --- | --- |
| 9A　地貌贯通 | 一份陆地、六组布景、共用玩家与相机。梳理水道、海岸、过坡和旧墙 | `nine_mesh.py`、`nine_rig`、`nine_survey`、`nine_paths` |
| 9B　高低差与远眺 | 跳石、跨区空中控制、冰面、六处星桥、灯塔与钟楼双向视线、遮挡 | `nine_landings`、`nine_sights`、`nine_veil` |
| 9C　跨区表现 | 实时光色、雾、节日天气、音乐混合与休眠。往返不反复弹地名，沿途可点亮九灯 | `nine_walk`、`nine_paths`、`seven_night`、`matte` |
| 9D　地图与回程 | 共用一张纸图、实时坐标、缩放拖动、任务方位、六地路标金光传送、四处室内 | `nine_atlas`、`seven_chart`、`interactions` |
| 9E　旅程继承 | v6、v7、v8 按场景原点换算，旧天赋和锻造进度保留。拒绝错位、无效数值和无支撑落点 | `nine_saves`、`eight_arrivals`、`eight_receipts` |
| 9F　长线玩法 | 正常触发巡游战、精英战、钓鱼与脉冲，走完 60 个发现、三位首领、六条赛道、星穹深渊与连战 | `seven_trek`、`eight_journey`、`seven_relay` 及 `--full` |
| 9G　性能与展示 | 六区连续跑动采集真实渲染间隔。独立录制含游戏原声的单次行程，交叉核对帧序与地名时间 | `nine_perf`、`nine_movie.py`、`nine_gallery.py` |
| 9H　独立版 | Windows x64 免安装包、校验值、解压程序挂载回归、隔离旧档原生启动 | `windows_nine.py build / zip / mount / native` |

**回归约定**　[隔离运行器](../checks/nine.py) 的 `--full` 覆盖 50 个用例。源码与解压后的内嵌包均需通过相同路线。跨界计数仅从灯塔出发起算，连续漫游不能借用传送、换场或落水回退。另行测试的室内访问和独立首领战允许转场，不能混入漫游计数。

**继续改图时**　先用 `nine_paths` 双向走过各交界，核实新模型的碰撞净空，尤其是秘谷西北跳石、观星台末级和雪岭南坡。再用 `nine_landings` 复测落点与计时，跑一遍 `nine_walk` 看地名、星桥和视线。更改环境与植被密度后还应在无其他 GPU 测试运行时单独复测两档画质。

## 8.0 · 星穹与炉火

从 `feat/stage-7` 的 `723d397` 新建 `feat/stage-8`。只做本地提交。开发和打包使用 Godot 4.7.2 stable，保留 7.0 的六张室外地图、四处室内、60 处发现、六条赛道、三位首领、灯会与标题连战。新矿点独立计时。

| 里程碑 | 可玩内容 | 回归重点与脚本 |
| --- | --- | --- |
| [x] 1　成长结算 · `9a68c6c` | Lv.1～20，六项属性，战斗和探索经验，升级特效与回满，旧档补发 | [成长](../checks/eight_growth.gd)覆盖各级阈值、跨级、满级、一次性奖励、旧记录读取和多次保存 |
| [x] 2　流派 · `9cbc1d1` | 三系 18 星、9 点抵达终点、19 点双修、旅店和营火重置、两招战技 | [天赋](../checks/eight_tree.gd)与[战技](../checks/eight_skills.gd)检查键鼠前置、重置、移动、灼烧、回蓝、免死和预估伤害 |
| [x] 3　铁匠 · `bc54fce` | 南河工坊与艾露代工，11 种素材、12 处矿、5 阶杖与 5 阶披风，造好可随时换回 | [锻造](../checks/eight_forge.gd)检查试穿、缺料、付款、词条、光晕、再生和读档 |
| [x] 4　六境猎记 · `d7ea05d` | 六区难度与等级色标，12 条巡游路线、6 位守望精英、引怪铃 | [猎记](../checks/eight_hunts.gd)检查出生位置、光环、震慑、重击预告、首胜与重刷 |
| [x] 5　星穹深渊 · `af0c591` | 西桥星盘、四层守关者、星印与钟盘、连战行囊、称号和最佳分段 | [试炼](../checks/eight_tower.gd)与[配装](../checks/eight_balance.gd)检查门槛、挑战失败、补给隔离、8 种策略和 36 个种子 |
| [x] 6　完整旅途 · `e264853` | 界面联动，配方追踪材料位置，旧目标与新旅程并存 | [引导](../checks/eight_guides.gd)与[实走](../checks/eight_journey.gd)按键鼠推进，Lv.1 到双传说与四层连战，最后重读记录 |
| [x] 7　实机与打包 · `e644fc8` / `c858c78` | 26 站双画质、南河救援、旧版进度继承、独立可执行文件和 ZIP | [帧率](../checks/eight_perf.gd)、[河岸](../checks/eight_bank.gd)、[素材复现](../checks/eight_art.py)、[原生进程](../tools/native_eight.py) |
| [x] 8　首开与发育复核 · `6e8b6cf` / `f9007a2` | 24 个碰到新障碍的旧存档落点，发育速度，合法加点组合，空缓存导入 | [阻塞落点](../checks/eight_arrivals.gd)、[数值对照](../checks/eight_pace.gd)、[首次启动](../checks/smoke.ps1) |
| [x] 9　离线配装 · `56808d7` | 试算等级、点星顺序、双饰品和锻造缺口，方案码可复用 | [游戏导表](../checks/eight_tables.gd)、[本地手册](../checks/eight_planner.py)、[浏览器验收](../checks/eight_pages.py)核对 7,518 次攻击与 2,245 种合法加点的往返 |
| [x] 10　解压版重登 · `6f2e0b0` | 从首登记录进入 EXE 再赢一趟四层连战，回镇并重启 | [独立版复战](../tools/native_eight.py)逐回合识图，核对 8 次音频事件、战利品、行囊与记录 |
| [x] 11　纯刷怪对照 · `cd7fb22` | 两条六地路线都打到 Lv.20 并打好两件 IV 阶装备 | [引怪线路](../checks/eight_grind.gd)逐场核对奖励、存档、账本与 6 次付款，另用图形版和包内资源复现 |
| [x] 12　旅途放映 · `8c5e3c7` / `c3bd439` | 新档成长实录、可关闭的中文玩法字幕和六章实际配装 | [章节](../checks/eight_chapters.py)、[展映](../checks/eight_gallery.py)与[播放验收](../checks/eight_pages.py)核对 4,983 帧、30 段剪辑和 6 次配装联动 |
| [x] 13　结算复核 · `a4517e4` / `fdf72bd` | 行商实收与返场等级一致，矿脉、印记兑换按剩余空间结算，独立目录保留前次发布 | [收支边界](../checks/eight_receipts.gd)覆盖 900 种兑换条件、28 组战利品结算、古鸮两战与战前探索提示。用[独立打包工具](../tools/windows_eight.py)再验包内资源 |
| [x] 14　启动与重导 · `8877d63` | 四种条件共 32 次启动、两份独立导入缓存、四份 EXE 内嵌资源对照 | [反复启动](../tools/startup_eight.py)隔离玩家目录。[导出对照](../checks/eight_exports.py)校验脚本、字体、贴图与场景，定位内部节点编号差异 |
| [x] 15　实机帧率手记 · `5515061` / `5e5f262` | 解压版直接采集五处机位、两种画质。手记按站点展示截图、每秒帧率和调试工程的长帧 | [原生测量](../tools/frames_eight.py)先加载实际冒险记录。[手记](../checks/eight_benchbook.py)在九种窗口宽度下验证图片、站点顺序与读数 |
| [x] 16　版本核验 · `c42d64a` / `b5d3779` | 同一条跑动与施法路线分别验证默认同步和关闭同步，独立版另测 5 处机位 | [交付检查](../checks/eight_acceptance.py)核对两套发布包、517 份通过记录、426 组帧率与画面，并保留五轮未达标的完整过程 |

### 开发复验顺序

每次给 `checks/eight.py` 选一个尚未用过的输出标签。测试报告存放在对应的 `checks/eight/<标签>/` 下。

1. **先验证可运行性。** 从提交检出的工程在本机指定 `GODOT_CONSOLE`。运行 `.\Play.cmd --prepare` 和 `pwsh -NoProfile -File .\checks\smoke.ps1`。检查导入和 23 项冒烟测试，核对 `git status --short`。
2. **验证成长规则和路线。** 执行 `python -B checks/eight.py check_story8 --prepare --full`，共 41 项。检查 6.0、7.0、8.0 内容，包含从标题出发的旧路线和完整成长路线。用 `python -B checks/eight.py check_play8 --display eight_journey` 观察整程画面。固定时钟不作为性能样本。
3. **检查性能。** 独占图形负载时执行 `python -B checks/eight.py check_speed8 --display eight_perf --real-time`。每站先预热 96 帧，再采集 4 秒，统计高、标准画质各 26 站。用新标签追加 `--disable-vsync` 可在相同路线关闭同步复验。分别查看最慢站点、长帧和 95 分位帧时间。
4. **独立交付。** 按 [第八章的 Windows 脚本](../tools/windows_eight.py)用同一份源码构建、压缩、解压。运行 `mount --full`、`mount --display` 和 `native` 三类测试，分别用无窗口模式、包内中文字体渲染和真正独立的 Windows 进程核对功能。需要历史样本的测试在本地验收机执行。
5. **发布前检查。** 逐一核查原图哈希、所有运行资源与 `.import`、`.uid` 文件，检查新增大文件、提交历史和引用。录像、二进制包、测试输出和存档不进入 Git。16 张精选截图在 [v8 图册](screenshots/v8/)，其余交付物详见[进度日志](04_progress.md#星穹与炉火)。

[游玩指南](../PLAY.md) · [数值与配装](05_growth.md) · [项目规范](01_spec.md) · [资源入口](02_assets.md) · [全套验证](../checks/eight.py)

## 7.0 · 晚潮与霜钟

开发分支 `feat/stage-7` 从 v6.0 的 `da2feae` 开出。前四片区域、两处室内、40 个既有探索点、旧战斗与存档始终纳入回归。下面的勾选表示本地验收完成，远端发布留待项目所有者确认。

| 进度 | 可玩内容和验收要点 | 代码与自动验证 |
| --- | --- | --- |
| [x] 地貌与材质 | 42 个三维部件、弯曲叶卡、夕阳水纹、雪岭遗迹 | `cf07c96` · `54856f7` · seven_art、matte |
| [x] 六地互通 | 镇南渔港、高地北雪岭、两座新室内、两条风铃赛道、冰面滑行 | `bddd987` · seven_maps、seven_views、seven_leaps |
| [x] 提灯探索 | 六地临时星阶、过期救援、古灯、隐藏壁画与宝匣、融冰和双钟 | `4bc3f5f` · seven_pulse、seven_rivers |
| [x] 生活与经济 | 四个钓点、十种风物、老渔夫来信、买卖与烹饪、旧记录兼容 | `fcc00ba` · seven_ledger、seven_fishing |
| [x] 战斗构筑 | 双饰品槽、四级提灯、引雷、守灯、料理和伤害预测 | `404dd81` · seven_build、battle_rules、advanced_rules |
| [x] 荒野巡逻 | 六地 12 条巡逻线、四种新敌人、震慑偷袭、印记委托与刷新 | `9236eb5` · seven_scouts、seven_hunt |
| [x] 古鸮 | 六组姿态、读钟消音、零点觉醒、破防虚弱、胜负重试与首胜 | `9e5b45e` · seven_owl |
| [x] 苍林连战 | 三种预设、补给继承、分段计时、最快纪录与旅程隔离 | `d6ac8a0` · seven_relay |
| [x] 世界地图 | 六地总图、地区手记、跨区指路、24 个服务定位点 | `fd7c6f0` · seven_chart |
| [x] 归帆灯会 | 读海图、登塔、入夜、三盏莲灯、烟火、夜钓与新曲 | `1c40b12` · seven_night |
| [x] 完整旅程 | 由标题新开，六地四室、六条赛道、60 个发现、四水钓获、全首领和继续旅程 | `2480121` · seven_trek |
| [x] Windows x64 | 内嵌资源与字体、旧档迁移、解压运行、独立包回归、原生音视频与性能实测 | `1e5a8a3` · check_pack_seven、run_windows_seven、seven_perf |

### 复验路线

1. **新工程**　用 [快速检查脚本](../checks/smoke.ps1) 验证本机引擎与关键功能。在工程目录执行 `python -B checks/seven.py acceptance --prepare --full`，用隔离目录跑全套。测试以退出码、通过标记、警告与错误扫描、材质计数共同判定。
2. **观察画面**　执行 `python -B checks/seven.py panorama --display seven_trek`。检查跳石阴影、冰眼与雪地、屋檐、高处露边、钓竿指针、商店文字、古鸮战预兆和六地完成页。旧旅程另跑 title、journey、reunion 和 stag。完整流程使用固定物理时钟，不能据此报告帧率。
3. **实机采样**　关闭占用 GPU 的录制、视频与其他游戏，执行 `python -B checks/seven.py framerate --display seven_perf --real-time`。记录两个档位各 19 个机位的帧时间、平均帧率和长帧，区分预热和采样。
4. **可分发版本**　使用 [Windows 打包工具](../tools/pack_seven.py) 指定的模板与字体，在工程外生成 ZIP。对解压后 EXE 的内嵌资源运行 [26 组回归](../tools/check_pack_seven.py)，再验证原生窗口、中文排版、实际声音、重启与继承。重新导出后旧哈希需重新计算。
5. **提交前**　检查原图哈希、全量导入文件、引用路径、Git 工作树和新增大文件。截图精选随文档提交。测试产物、录屏、缓存、打包文件和玩家存档留在版本库外。

[玩法指引](../PLAY.md) · [实机画廊](../README.md#六地手记) · [实测记录](04_progress.md) · [测试入口](../checks/seven.py)

## 6.0 · 风与潮的回声

从[标题](../scenes/title.tscn)开始单人冒险、继续旅程或直接挑战鹿神。第一次走大世界，建议先读[游玩指南](../PLAY.md)。完整验收和运行条件见[实测报告](../checks/six/acceptance.md)。

| 里程碑 | 玩家可以做什么 | 完成条件与证据 | 状态 |
| --- | --- | --- | --- |
| 6A 立体移动 | 原地跳、跑跳、空中转向，看影子落在下一阶 | [重力、冲刺、土狼时间、预输入和水面回退](../checks/six/release/physics_render.log)，[99 次指定着陆](../checks/six/release/jumps_render.log) | 通过 |
| 6B 镇与林道 | 过南河、逛果园、进工坊、沿林道东汊跳石过溪 | [地表与分支](../checks/six/release/regions_render.log)，[双向入口](../checks/six/release/links_render.log) | 通过 |
| 6C 高地和秘谷 | 跳上六层观星台、点三灯、踏三印、升沉桥 | [机关和收集](../checks/six/release/relics_render.log)，[峭壁与取景](../checks/six/release/vista_render.log) | 通过 |
| 6D 生态和秘守 | 追蛙、看飞鸟、听风与水声，挑战月潮羽蛾 | [生态与音轨](../checks/six/release/ecology_render.log)，[秘守战与掉落](../checks/six/release/moth_render.log) | 通过 |
| 6E 手记和重玩 | 选取地图目标、传送、四地风铃计时、长按退格返程、P 键抓拍 | [手记](../checks/six/release/atlas_render.log)，[键盘](../checks/six/release/keys_render.log)，[计时](../checks/six/release/bells_render.log) | 通过 |
| 6F 旧档兼容与通关 | 旧旅程继续冒险，重返林道，赢下鹿神战后凯旋 | [出生点](../checks/six/release/restore_render.log)，[通路](../checks/six/release/walkable.log)，[窄缝](../checks/six/release/clearance_render.log)，[全收集](../checks/six/release/trek.json)，[原回归](../checks/six/legacy/stage6.log) | 通过 |
| 6G 画质和性能 | 高与标准画质下跑图、进屋、遇敌 | [全场材质](../checks/six/release/matte.log)，[十处对照](../checks/six/benchmark/performance.json) | 通过 |
| 6H 发布 | 解压独立版游玩，看电影、听原声、查四地位置 | [独立版记录](../../ForestRPG-Win64-6/evidence/native-all.log)，[读档与备份](../../ForestRPG-Win64-6/evidence/postgame.json)，[录制质检](../checks/six/cinema/quality.json)，[离线图册](../showcase.html) | 通过 |

## 原型至阶段 5H

下表保留原型阶段的历史任务，阶段 5 的验收范围单列于后。

| 顺序 | 工作 | 通过条件 | 状态 |
| --- | --- | --- | --- |
| 0A | 规范、素材清单、任务与日志 | 四份文件可读，分工和路径明确 | 已完成 |
| 0B | 最小工程 | 主场景可启动，地面可见，俯角和过滤可核验 | 已完成 |
| 1A | 木屋样模 | Blender 渲染、Godot 导入、材质检查和截图 | 已完成 |
| 1B | 角色占位 | 两套方向键、翻转、待机和台阶阻挡通过 | 已完成 |
| 1C | 正式角色 | hero_walk_S.jpg 抠底、脚底对齐、切帧，替换后复验 | 已完成 |
| 2A | 小镇模块 | 三栋房屋、弯曲树冠、广场与道具，材质检查 | 已完成 |
| 2B | 布局与通行 | 碰撞、滑墙、北出口可达 | 已完成 |
| 2C | 镜头与氛围 | 跟随、防遮挡、雾、景深和辉光，截图复验 | 已完成 |
| 3 | 荧光林道 | 小镇双向切换、四向动画、桥面通行、营地与遗迹入口 | 已完成 |
| 4A | 苍林鹿神 | 抠底并保护苔藓、符文、悬浮叶片。纸片高度 5.30 米，呼吸、发光与暗影可见 | 已完成 |
| 4B | 古树遗迹 | 北侧石拱门触发淡入淡出，载入圆台、古树、方尖碑与残柱，材质复验通过 | 已完成 |
| 4C | 回合制指令 | 键盘和鼠标均可选技、增压和撤销。HP、MP、BP、预兆、行动顺序、翻牌和连击正确 | 已完成 |
| 4D | 破防与觉醒 | 顿帧、震屏、三维碎晶、跳过行动、双倍伤害、半血环绕特写与蓄力打断均通过 | 已完成 |
| 4E | 视听与结算 | 转焦、极光、15 个音效可用。胜负后都能重试或回到森荫镇，重试无残留 | 已完成 |
| 5 | 联调 | 从主场景步行至胜利，复测失败、重试、返镇及实机画面 | 阶段 4 验收时已通过 |

阶段 4 完成单场 Boss 战及上述路线联调。可在 [项目规范](01_spec.md) 查阅战斗规则，在 [进度日志](04_progress.md) 查看实机录像、截图和复验命令。

## 阶段 5 · 单人冒险扩展

此前任务表中的联调属于原型验收。阶段 5 另按下列里程碑跟踪。

| 编号 | 交付内容 | 状态 |
| --- | --- | --- |
| 5A | 场景配乐、觉醒变奏、分材质脚步与音量总线 | 已验收 |
| 5B | 活水、风吹草木、落叶和林间光束 | 已验收 |
| 5C | 实时标题、声音与画质设置 | 已验收 |
| 5D | 镇民、旅店、委托、宝箱与旅途菜单 | 已验收 |
| 5E | 篝火、可绕行巡逻敌人与热身战 | 已验收 |
| 5F | 战斗道具、奥义、凯旋和重玩 | 已验收 |
| 5G | 全路线、实机截图与展示片 | 已验收 |
| 5H | 苍林鹿神四动作、待机分区微动、命中与破防时序、原速实录 | 已验收 |

## 阶段 5 验收入口

- [游玩指南](../PLAY.md) 与[启动器](../Play.cmd)。
- [离线影集](../checks/journey/showcase.html) 可在本机播放展示片、完整实录和三首原声，按左右方向键翻阅原图。
- [24 项回归](../checks/journey/stag-release.log)、[全路线](../checks/journey/journey.json)、[材质](../checks/journey/materials.json)、[存档](../checks/journey/restart.log)、[性能](../checks/journey/performance.json)、[成片检查](../checks/journey/media_check.json) 和[交付校验](../checks/journey/release.log)。[原 23 项回归](../checks/journey/stage5-release.log)保留为加入动作前的基线。
- 主线实测从标题出发，完成小镇委托、3 个宝箱和旅店休整，打过萤孢灵，在篝火休整并击败鹿神。返镇领取「森荫守护者」，交还旧歌，旅途拾忆 6/6。另验绕行、败北、重试、独立试炼和高难挑战。

### 5H 验收明细

| 工作 | 验收依据 | 状态 |
| --- | --- | --- |
| 切格、绿幕、朝向与蹄底 | [透明图对照](../checks/stag/matte.png)及[像素记录](../checks/stag/matte.json)。四格的眼睛位置、两侧轮廓和蹄底均通过检查，荧光绿残留为 0 | 已通过 |
| 待机、打击与受击 | [画面位移](../checks/journey/stag_pixels.json)与[逐帧状态](../checks/journey/stag.json)。蹄底不动，胸腹、鹿角、离散叶片分区运动。响应近身攻击、远程法术、每段闪白和阻尼回弹 | 已通过 |
| 破防与觉醒 | 半血与破盾同击、打断蓄力、奥义六段追击、回盾起身、治疗占用追击回合、轻柔镜头和高难开局 | 已通过 |
| 环绕构图与实机流畅度 | 原速战斗和主线分别按帧检查树冠遮挡。另在开启高画质的窗口中实测[十个动作时段](../checks/stag/timing.json) | 已通过 |
| 胜负与隔离 | 胜利时本体、暗影与光晕消失。失败可重试，回镇正常，萤孢灵保持原六帧。无缓存副本完成 [12 项验证](../checks/journey/antler2_play.log) | 已通过 |
| 实机截图和录屏 | [顶角](../checks/journey/stag_attack.png) · [施法](../checks/journey/stag_cast.png) · [觉醒](../checks/journey/stag_roar.png) · [垂角](../checks/journey/stag_break.png) · [原速录像](../checks/journey/release/Lantern-Traveler-Stag.mp4) | 已通过 |

在开发工程根目录运行 `.\checks\regress.ps1 -Label stag-local -Visual stag,matte -Extended` 可复测动作、材质和基础路线。完整验收使用 `.\checks\regress.ps1 -Label local-all -Complete`。实机取图需要图形设备。
