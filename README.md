<div align="center">

# 提灯旅人 · 苍林之歌

**ForestRPG　·　v6.0　风与潮的回声**

[下载 Windows x64 免安装版](https://github.com/yuwan66-oh/ForestRPG/releases/download/v6.0/Lantern-Traveler-6-Windows-x64.zip)　·　[查看发布说明](https://github.com/yuwan66-oh/ForestRPG/releases/tag/v6.0)　·　[参与共创](#参与共创)

</div>

[![标题页，提灯旅人站在森荫镇的喷泉边](docs/screenshots/01-title.png)](docs/screenshots/01-title.png)

昨夜，喷泉里的月亮碎成两半。一半挂在北方的鹿角上，另一半沉入谷底。

《提灯旅人》是一款用 **Godot 4.7.2** 制作的单人 HD-2D 像素 RPG Demo。背上提灯，从森荫镇出发。向北可以沿着荧光林道追寻鹿神，向东可以翻过风车丘陵，在秘谷深处唤醒月潮羽蛾。两条路都能走，途中找到的宝物会改变下一场战斗。

## 快速试玩

1. 在 [v6.0 Release](https://github.com/yuwan66-oh/ForestRPG/releases/tag/v6.0) 下载 **[Lantern-Traveler-6-Windows-x64.zip](https://github.com/yuwan66-oh/ForestRPG/releases/download/v6.0/Lantern-Traveler-6-Windows-x64.zip)**。名为 `Source code` 的两个附件是开发源码。
2. 完整解压，打开 **提灯旅人 6** 文件夹，双击 **提灯旅人.exe**。可离线游玩，无需安装 Godot、Python 或 Blender。
3. 选「开始冒险」，在喷泉西边找榛伯。只想试试战斗，可以选「直接挑战苍林鹿神」，独立挑战会保留原冒险存档。

Windows 64 位，默认窗口 1280 × 720，建议使用支持 Vulkan 的显卡。独立版存档在 `%APPDATA%\LanternTraveler6\`，工程版在 `%APPDATA%\Godot\app_userdata\ForestRPG\`，两者分开保存。

<details>
<summary>校验下载文件</summary>

在 ZIP 所在目录打开 PowerShell，运行

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\Lantern-Traveler-6-Windows-x64.zip
```

v6.0 附件的 SHA-256 为 `1ce09cbdef1f05276b1938820029da8bc155617a0eb36d52fdbcd40871075d26`。

</details>

## 沿风与潮走一圈

[![扩建后的森荫镇，从南河木桥望向广场、旅店与面包坊](docs/screenshots/02-town.png)](docs/screenshots/02-town.png)

**森荫镇 · 南河木桥**　回镇时可以从桥边绕进果园，捡苹果、采麦子，再去麦香工坊亲手烤一份果包。旅店的炉火、广场的喷泉和路边的旅人都在等你。

| 荧光林道 · 跳石过溪 | 微风高地 · 晴空观星台 |
|:---:|:---:|
| [![跨过浅溪，落点环投射在下一块石墩上](docs/screenshots/03-crossing.png)](docs/screenshots/03-crossing.png) | [![山崖上的星盘、花海与远处风车](docs/screenshots/04-observatory.png)](docs/screenshots/04-observatory.png) |
| 空中可以收步。观察脚下的影子和金环，找准下一块落脚石。 | 点亮三座风灯，爬上六层石阶，拨动星盘。下场战斗会多一颗 BP。 |

| 古树遗迹 · 苍林鹿神 | 苍苔秘谷 · 月潮羽蛾 |
|:---:|:---:|
| [![鹿神仰首咆哮，青紫极光笼罩祭坛](docs/screenshots/05-stag.png)](docs/screenshots/05-stag.png) | [![秘谷深处的月潮羽蛾与战斗指令栏](docs/screenshots/06-moth.png)](docs/screenshots/06-moth.png) |
| 认准鹿角的动作。低头是突袭，昂首是施法，咆哮预示觉醒或蓄力。 | 踏亮三枚潮印，等沉桥升起。战胜这位可选守护者，带回月纱坠。 |

- **四地自由探索**　40 个探索点、四条风铃连跳路线，两处可进入的室内场景。用手记标记宝箱、灯台和机关，在路标间快速传送。
- **立体像素世界**　四向像素角色行走在真实的 3D 地形上。固定 −29° 俯角、弯曲叶卡、屋后淡化、遮挡金边与脚下投影共同提示距离和高度。
- **单人回合战**　用敲击、火焰和光芒试探弱点，逐段削盾。破防能打断蓄力，趁双倍伤害窗口释放六段「晨曦提灯 · 圣辉斩」。通关后可挑战觉醒鹿神。

## 操作速查

| 场合 | 按键 | 操作 |
|---|---|---|
| 探索 | `WASD` / 方向键 · `Shift` · `Space` | 移动、按住奔跑、跳跃。落地前可预输入下一跳 |
| 互动 | `E` / 点击提示 | 交谈、拾取、开箱、休整、进出房间 |
| 行囊与世界手记 | `Tab` / `Esc` · `M` | 查看任务、使用道具。手记中用方向键选地点，按 `E` 标记 |
| 探索辅助 | `R` · 长按 `Backspace` | 在路标或篝火旁传送。室外站稳后长按退格键返回本区路标 |
| 风铃与留影 | `C` · `V` · `P` | 查看或参加连跳、拉远观景、保存无界面照片 |
| 战斗 | 方向键 + `Enter` / 鼠标 · `1–4` | 选择指令，或直接使用普通攻击、提灯烈焰、圣辉祷言、森息治愈 |
| 战斗资源 | `E` · `Esc` / 右键 · `I` / `5` | 每次预留 1 BP 增压，最多 3 颗。取消增压或打开道具栏 |
| 奥义与速度 | `Q` / `6` · `F` | 满 5 BP 释放奥义，切换 1× / 1.65× 速度 |

更多路线、存档和战斗提示见 [PLAY.md](PLAY.md)。其中的实录、离线图册与历史验收链接用于原开发工作区，GitHub 试玩包请从上方 Release 获取。

## 参与共创

### 用 Godot 打开工程

```shell
git clone https://github.com/yuwan66-oh/ForestRPG.git
cd ForestRPG
```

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

[共创回归脚本](checks/smoke.ps1) 会导入资源，检查标题、四地跳跃与落点阴影、地图通路、战斗规则和全场景材质。结尾应出现 `ForestRPG smoke PASS`。单独复测某项时，完成导入后可以执行

```powershell
& $env:GODOT_CONSOLE --headless --path . --fixed-fps 60 --script res://checks/frontier.gd
```

### 重制素材

日常游玩和编辑场景不需要安装素材工具。建议为重制工作单开分支，使用 Python 3.12 和独立虚拟环境。

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -B -X utf8 tools/build_stag_actions.py --check
```

- [requirements.txt](requirements.txt) 包含 Pillow、NumPy、SciPy、SoundFile、fontTools 和 [jpeglib](https://pypi.org/project/jpeglib/)。Pillow 固定在 11.1.0 以保持镇民轮廓一致，角色工具按 IJG 9e 解码 JPG。上面的鹿神检查会对比四个动作的像素和脚底锚点，不重写原图。
- 场景模型使用 **Blender 5.3.1** 的内置 Python，`bpy` 和 `mathutils` 随 Blender 提供。在开发副本中用 `& 'C:\Blender\blender.exe' --background --python blender/frontier.py` 重制高地与秘谷模型，路径换成本机安装位置。完整顺序见[素材清单](docs/02_assets.md)。
- 重制部分配乐需要把 FFmpeg 放入 `PATH`。历史录制、Windows 导出和真机验收工具另需原工作区的录制资料、字体及导出模板。上面的共创回归独立运行。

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

1. 从 `main` 建分支，一次 PR 聚焦一项玩法或修复。附复现路径、验证命令和结果，画面改动请在 PR 中配图。
2. 保留资源旁的 `.import` 和脚本的 `.uid`。像素贴图使用 Nearest、无损压缩并关闭 Mipmaps，3D 材质粗糙度至少 0.95、镜面高光为 0。保留 `assets/raw/` 的原始输入。
3. 先看 `git diff` 再暂存。Godot 4.7.2 首次导入可能移除 `bakery_Tile`、`bakery_Wood`、`inn_Tile`、`inn_Wood` 四份 PNG 导入配置末尾的空行，纯空行变化无需随功能提交。
4. 引擎缓存、测试产物、离线相册和第三方参考仓库由 [.gitignore](.gitignore) 排除。新增测试脚本放在 `checks/` 顶层，生成图片和报告放在其子目录。

## 致谢

感谢 [cayden970207/nb3-pixel-character-craft](https://github.com/cayden970207/nb3-pixel-character-craft) 提供像素角色白模、序列帧提取与稳定流程的开源参考。第三方仓库独立维护，克隆本项目无需初始化子模块。Windows 包附带 Godot 与字体的许可说明。
