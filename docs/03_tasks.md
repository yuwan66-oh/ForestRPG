# 03 分阶段任务表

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
