# tools/crash/ — 本机蓝屏病历与急救脚本

**这里放的不是控制台应用的功能代码**，是这台机器（Lecoo Bellator N176）在
2026-11 那次连续蓝屏排查中沉淀下来的工具链与结论。
和 `tools/` 其他脚本的区别：那些验证"应用改得对不对"，这里处理"机器为什么蓝屏"。

病历正文：`crash-report-2026-11-04.md`（含符号级证据、被排除项、当前结论与更正记录）。

---

## 一、脚本索引

| 脚本 | 作用 | 风险 | 什么时候用 |
|---|---|---|---|
| `copy-dumps.bat` | UAC 自提权，把 `C:\Windows\Minidump\*.dmp` 与 `C:\Windows\MEMORY.DMP` 复制到脚本所在目录的 `dumps\` | 零（只读+复制） | 每次蓝屏后，分析前的第一步 |
| `dedicated-dump-setup.bat` | 配置 `DedicatedDumpFile`（`D:\dedicateddumpfile.sys`，8 GB），让**完整内核转储**能真正生成 | 低（只写 `CrashControl` 注册表，需重启生效） | 需要完整转储时。**本机当前就靠它** |
| `dedicated-dump-undo.bat` | 删除 `DedicatedDumpFile` / `DumpFileSize` / `IgnorePagefileSize`，`CrashDumpEnabled` 还原为 3 | 低 | 不再需要完整转储时。**不会自动删 `D:\dedicateddumpfile.sys`**，重启后手动删 |
| `verifier-off.bat` | `verifier /reset`，清空驱动验证器设置 | 零 | **任何时候怀疑验证器开着，先跑这个** |
| `verifier-on-special-pool.bat` | 开启 Driver Verifier 特殊池，只针对 `Ld9BoxNetLwf` / `Ld9BoxSup` / `BAPIDRV64`，`bootmode=resetonbootfail` | **中**（可能拖慢开机；已用 `resetonbootfail` 兜底） | **对本机当前问题不对症，不建议运行**，理由见 README 第四节 |
| `windows-os-update.bat` | 只安装 Windows 11 版本升级 / 系统累积更新，跳过 .NET、VS、PowerShell 和全部驱动。结束时把更新暂停写回 2045-12-08 | 低（会升级系统并重启；不改驱动校验） | 要抬 WDDM / 内核版本、又不想把暂停永久打开时。先看窗口里的 `[install]` / `[skip]` |

`legacy/` 里是已被取代或不该再用的东西，**只作存档，别双击**：

| 文件 | 为什么进 legacy |
|---|---|
| `enable-kernel-dump.bat` | 只改 `CrashDumpEnabled=2` 的旧方案。**前提错误**：本机页面文件只在 D 盘，启动卷没有 pagefile，所以完整转储仍会失败（`volmgr 161`）。已被 `dedicated-dump-setup.bat` 取代 |
| `restore-minidump.bat` | 与 `dedicated-dump-undo.bat` 功能重叠 |
| `paren-name-crash-sample.bat` | 文件名含半角括号导致双击闪退的**实证样本**，见第三节第 2 条 |

### 原编号 → 现文件名对照（从会话工作区迁来时改的名）

| 原名 | 现名 |
|---|---|
| `复制蓝屏转储.bat` | `copy-dumps.bat` |
| `7-修复内核转储.bat` | `dedicated-dump-setup.bat` |
| `8-撤销专用转储文件.bat` | `dedicated-dump-undo.bat` |
| `4-关闭驱动验证器.bat` | `verifier-off.bat` |
| `3-开启驱动验证器(特殊池).bat` | `verifier-on-special-pool.bat` |
| `5-开启内核内存转储.bat` | `legacy/enable-kernel-dump.bat` |
| `6-恢复小内存转储.bat` | `legacy/restore-minidump.bat` |

---

## 二、分析流程（别再从零手写解析器）

最小可用链路：**取转储 → `cdb.exe` + 微软符号服务器 → `!analyze -v`**。

```bat
:: cdb.exe 来自 WinDbg 的 MSIX 包，复制到普通目录再跑（直接在 WindowsApps 下跑符号会异常）
:: C:\Program Files\WindowsApps\Microsoft.WinDbg_*\amd64\  ->  <某普通目录>\cdb\
cdb.exe -z dumps\MEMORY.DMP -y "srv*https://msdl.microsoft.com/download/symbols" ^
        -c "!analyze -v; q" -logo out\an.txt
```

`analyze/` 下的脚本只在"没有 cdb / 只想快速看头部"时用：

| 脚本 | 作用 |
|---|---|
| `analyze/dump-header.py` | 手工解析 `PAGEDU64` + `TRIAGE_DUMP64` 头，秒出 bugcheck 码与四个参数，无需符号 |
| `analyze/pe-index.py` | 建 `SizeOfImage → 文件路径` 索引，用于把崩溃地址归到具体驱动 |
| `analyze/recheck.py` | **只读**复核：验证器注册表、开机时间、Minidump 列表、服务 `Start`、ACLOS 日志 |
| `analyze/newdrivers.py` | 列出近期新增/改动的 `.sys`、重点目录时间、DriverStore、卸载项 |
| `analyze/try-copy-dump.py` | 测试能否不经 UAC 直读 `C:\Windows\Minidump`（结论：不能） |
| `analyze/gen/*.py` | 生成上面那些 `.bat` 的生成器。**改脚本要走生成器**，手改容易把编码写坏 |

`pe_sizes*.json` 那类索引缓存不入库（机器特定、可重新生成）。

---

## 三、三条必须遵守的坑（都实测踩过）

### 1. `.bat` 必须是 GB18030 + CRLF + 无 BOM，并加 `chcp 936`

UTF-8 写入 → cmd 按 ANSI(GBK) 解释 → 中文全乱码。
`.gitattributes` 已有 `*.bat text eol=crlf`，换行不用操心，**编码仍然要自己保证**：

```python
txt.replace('\r\n', '\n').replace('\n', '\r\n').encode('gb18030')
```

### 2. `.bat` 文件名不要用半角括号 `()`

文件名带 `(` `)` 时，只要 `%~f0` / `%~dp0` 在 `if (...)` 或 `for (...)` 块内被展开，
路径里的 `)` 会**提前闭合括号块**，cmd 解析失败 → **双击后窗口一闪而过、无任何报错、什么都不执行**。
实证样本：`legacy/paren-name-crash-sample.bat`。

提权写法改用 `goto`，不要用 `if (...)` 包 `Start-Process`：

```bat
net session >nul 2>&1
if "%errorlevel%"=="0" goto :ADMIN
powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
exit /b
:ADMIN
```

### 3. 自提权脚本一定要写运行日志

闪退后什么都看不到，没日志等于瞎猜。本项目的写法：

```bat
set "RUNLOG=%~dp0run.log"
echo step1 >> "%RUNLOG%"
```

---

## 四、本机当前诊断结论（2026-11-07 更新版）

> **先读这条**：本节曾停在「第十次崩溃之前」。第十次（`0x133`）拿到完整转储后，
> 结论从「内核 pool tracker 竞态」升级为「**BIOS/EC 的 SMI 行为**」——
> 前者只能解释一部分崩溃，后者能解释全部 10 次。详见病历**第十五节**。

### 已确证的事实

* 10 次崩溃**分散在内核三个互不相干的地方**：安全令牌 SID 哈希（`SepSidInTokenSidHash`）、
  池跟踪表遍历（`ExpGetPoolTagInfoTarget+0x1c5`）、GPU 调度器自旋锁
  （`dxgmms2!VidSchiSubmitCommandPacketToQueue`，`dwm.exe`）。
  → 这不是「某个模块有 bug」的形状，是「**内核在任意时刻被外力打断/拖住**」的形状。
* 空闲路径崩溃（`KiIdleLoop → KiRetireDpcList → KiExecuteAllDpcs`）占多数
  → 直接解释「人一离开电脑就崩、人在旁边看着就还好」。
* **不是**第三方驱动在自己代码里崩；**不是** ACE / 显卡硬件 / 磁盘 / 页面文件 / 雷电筛选器。
* **不是**已证实的内存条故障：`0x00800000` 曾被误判为位线污染，`ln` 核对后收回。
  → **不要因为这份病历去拆机换内存。**
* 真正的 `PoolTrackTable` 内容完好（`UMDu`/`Wfra`/`IW2d`/...），坏的是遍历时用到的指针/槽位。
* `0x133` 的锁持有者**不在崩溃栈上**，参数3 只是看门狗自己的剖切数据块
  （`nt!KeDpcWatchdogProfileGlobalTriageBlock`），**无法从参数点名凶手**——唯一有效证据是那条栈。

### 当前假设：SMI / EC 不同步

ACPI 事件 15 的原话是「**BIOS 可能试图在没有与操作系统同步的情况下访问 EC**」——
**这就是 SMI 的定义**。SMM 对 Windows 完全不可见，表现正是「某个 DPC / 自旋锁持有者
毫无理由地卡了几秒」，且空闲进 C-state 时最敏感。系统自己在日志里把这层机制点名了。

### 附带发现（真实存在，但不是致因）

* **`ParameterGuard` 每天约 1440 次无条件重放电源方案**：`server/api/Program.cs:471`
  的 `RestoreCpuAndPowerPlan` 没有「值未变则跳过」判断，`PeriodicTimer(60s)` 每轮整套重放。
  实测 `UserModePowerService` 每小时整 240 条、每分钟 4 条，与调用链逐条对应。
  **待修**：加判空跳过，或把间隔放到 5–10 分钟；`RestoreGpuAndNvapi` 每轮的
  `NVAPI thermal → 85°C` 一并纳入同样判断。
* **WDDM 与显卡驱动版本错配**（已消除）：崩溃时 `dxgmms2.sys` 是 `10.0.26100.7462`（2025/12/11），
  而 `nvlddmkm.sys` 是 `32.0.15.9247`（2026/4/27），差 4.5 个月。

### 动作状态

| 动作 | 状态 |
|---|---|
| **刷 BIOS `N176DRLKV2727.exe`**（首要动作） | **尚未做**，本机仍是 `N176DRLKV2424` |
| 打 Windows 系统更新、抬 WDDM 消除错配 | **已完成 2026-11-07**：升到 25H2 / `26200.9711`，`dxgmms2.sys` 时间戳变为 2026/11/6 |
| `ParameterGuard` 加「值未变则跳过」 | **待做** |
| `mdsched.exe` 排除内存 | 未做（非必要，结论不支持内存故障） |
| 把 WER hash 反馈给 Microsoft / 联想 | 未做 |

**观察期**：2026-11-07 10:27 开机后至 20:00 **零 1001 / 零 41 事件**。
若刷 BIOS 后仍崩，再用 `xperf`/WPR 抓 ISR/DPC 时长反推 SMI（SMM 对 OS 不可见）。

* **Driver Verifier 特殊池对本机不对症**：它只监控驱动自己申请的池块，
  而这次坏在 nt 静态数据区 / pool tracker 指针上。`verifier-on-special-pool.bat` 保留但别跑。

---

## 五、绝对不要提交的东西

| 路径 | 大小 | 原因 |
|---|---|---|
| `dumps/`（`*.dmp`、`MEMORY.DMP`） | 单份 4 GB | 转储含完整内核内存，且体积极大 |
| `cdb/` | ~200 MB | 调试器副本，用 WinDbg 自带的即可 |
| `symbols/` | 视缓存 | 符号缓存 |
| `*.reg`（`crashcontrol_backup*.reg` 等） | 小 | 系统配置快照，机器特定 |

`.gitignore` 已针对 `*.dmp` / `dumps/` / `cdb/` / `symbols/` 加了排除规则。
**迁移脚本时只迁脚本，不要顺手 `cp -r` 整个会话目录。**
