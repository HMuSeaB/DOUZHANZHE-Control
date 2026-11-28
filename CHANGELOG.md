# Changelog

该项目所有重要变更均会记录在此文件中。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，
版本语义遵循 [Semantic Versioning](https://semver.org/spec/v2.0.0.html)。

## [2.1.5] — 2026-11-28

本次更新聚焦日常轻载温控与电源调度根因修复，解决均衡模式下核心长期禁止休止导致的轻载高温，并支持自定义风扇曲线开机/随软自动启用。

### 🚀 特性与修复

- **🌀 自定义风扇曲线随软件自动启用 (`autoStart`)**:
  - `FanCurveConfig`（`fan-curve.json`）新增 `autoStart` 持久化标志；点击【应用并启动】或切换「随软件启动」开关自动记忆状态，软件重启后自动拉起温控曲线，正常退出不会清空该配置，仅手动点击【停止】时取消；
  - 新增 `POST /api/fan-curve/auto-start` 接口，`/api/fan-curve/status` 同步返回 `autoStart`。
- **❄️ 修复均衡模式下 `CPMINCORES` 误锁 100% 核心不休止的高温隐患**:
  - 修正 `CpuPowerController` 中将 `CPMINCORES`（`0cc5b647-...`）当作 `SET_PROC_MAX_STATE` 使用的问题，正名分离真正的 `PROCTHROTTLEMAX`（`bc5038f7-...`）与 `SET_CORE_PARK_MIN`；
  - 在 `turboEnabled = true`（如均衡模式 `cfg-office`）恢复动态调频时允许性能核休止（`5%`），不再在每 60 秒 `ParameterGuard` 守护周期把全核焊死在 100% 唤醒状态，显著降低轻载待机与日常办公温度；锁频模式（`turboEnabled = false`）仍保持满核唤醒。
- **⚡ 新增 `PERFEPP` 处理器能源性能首选项控制**:
  - 支持 `GET /api/cpu/status` 回读 `eppPercent`、`POST /api/cpu/epp` 持久化调节（默认 `null`，不覆盖用户手动 `powercfg` 调优）。

## [2.1.4] — 2026-10-11

本次更新针对桌面硬件悬浮挂件 (Mini Overlay) 进行彻底排版与视觉重构，彻底解决字符挤压重叠与乱码方块问题，并新增多档显示尺寸自由切换。

### 🚀 特性与视觉升级

- **📐 桌面悬浮挂件尺寸全面拓宽与多档自由切换**:
  - 默认尺寸由 `286 x 78` 扩展至 `356 x 88`（宽度大幅扩充 25%），布局通透舒展，彻底告别局促紧凑感；
  - 右键菜单新增【📐 挂件显示尺寸】子菜单，支持三档即时切换：
    - **标准 (356 x 88)**：默认黄金尺寸，舒展通透；
    - **大屏 (400 x 98)**：适合高分辨率屏幕或大屏远距离监控；
    - **紧凑 (312 x 80)**：轻薄小巧，极简占地；
  - 挂件尺寸配置同步持久化存储到 `server/config/overlay-state.json`，重启永久记忆。
- **✨ 彻底根除字符重叠挤压 (动态流式测宽排版)**:
  - 彻底废除绝对固定 x 坐标，全面引入 `g.MeasureString()` 动态流式度量；
  - CPU 区域（温度 + 占用/频率）与 GPU 区域（温度 + 功耗）无论数值位数如何变化，元素间距自适应推移，永不发生相撞重叠。
- **🌀 自绘科技感矢量微风扇 & 彻底消灭 Emoji 方块乱码**:
  - 废弃不受 GDI+ 支持的 Unicode Emoji（`🌀`），改用极简自绘矢量风扇（微光外圆环 + 中心微轴点 + 3 片流线微叶片），并加入自转微动效（每次遥测刷新自转 45°）；
  - 模式文字移除 Emoji 符号，彻底消除 Windows 字符集缺失导致的黑方块 `▯` 乱码。
- **🛡️ 模式胶囊徽章动态贴合右边界**:
  - 模式胶囊根据文字测量宽度动态自适应计算，靠右严丝贴合，彻底避免右侧文字（如“办公均衡”）被窗口边缘裁切。

## [2.1.3] — 2026-10-11

本次更新带来原厂 Fn+F10 快捷键呼出支持、系统托盘右键菜单暗黑科技风重构以及桌面硬件挂件 (Mini Overlay) 赛博 HUD 视觉大升级。

### 🚀 特性与视觉革新

- **⌨️ 原厂快捷键 Fn+F10 (F10) 控制中心呼出与隐藏**:
  - 完美适配机械革命/同方原厂键盘逻辑：按 `Fn+F10`（或 FnLock 状态下按 F10）直接呼出或隐藏控制中心主窗口；
  - 智能切换：窗口处于后台或最小化时一键唤醒并置顶激活；在前台活跃时一键最小化至系统托盘；
  - API 与前端快捷键设置（设置面板）完整登记【主窗口显隐 (Fn+F10)】，支持用户自定义录制与改绑。
- **🎨 系统托盘右键菜单暗黑科技风重构 (Modern Dark Menu)**:
  - 编写全新 `ModernDarkMenuRenderer` 与 `DarkMenuColorTable`，彻底替换 WinForms 经典浅色白底、浅蓝粗糙框；
  - 采用深度太空蓝黑渐变背景（`#141A24` ~ `#0E1219`）、冷灰发光微边框（`#303846`）、科技蓝圆角高亮胶囊（`#26344C`）及晶莹象牙白文字；
  - 散热模式直切等子菜单与分割线浑然一体，与控制台主界面暗黑极客美学高度统一。
- **📊 桌面硬件挂件 (Mini Overlay) 赛博 HUD 视觉重构**:
  - **原生圆角 HUD 卡片**：启用原生 Win32 GDI 圆角剪裁（Radius = 14px），彻底告别生硬直角与杂色；
  - **双层微光边框与太空黑渐变**：外层冷灰微光边框 + 内层 1px 幽蓝光晕，搭配深邃微渐变背景；
  - **结构化微胶囊徽章 (Pills & Badges)**：
    - CPU/GPU 独立胶囊底色；
    - 温度三段智能变色（常态冰白、轻载暖黄、超温橙红）；
    - 激光导光分割线，两端渐隐微光；
    - 模式专属彩蛋胶囊徽章（`🛡️ 办公均衡` / `🔥 狂暴野兽` / `🌙 极致安静` / `⚔️ 满血斗战` / `⚡ TURBO 强冷`）；
  - **右键菜单统一**：透明度多级调节与隐藏挂件右键菜单全面适配暗黑科技主题。

## [2.1.2] — 2026-10-11

本次更新带来系统托盘快捷直切与桌面置顶悬浮窗体验升级，彻底对齐真实硬件数据契约，并支持多级透明度调节记忆。

### 🚀 特性与体验升级

- **📊 桌面硬件悬浮窗 (Mini Overlay) 契约全面对齐与真实化呈现**:
  - 彻底修复 `fanLargeRpm`、`fanSmallRpm` 真实风扇 RPM 读取，解决此前因字段错位导致的转速显示全 0 问题；
  - 对齐 `gpuPowerDrawW`，真实呈现显卡动态功耗；
  - 严谨映射 `thermalMode` 数值，精准展示“办公均衡”、“狂暴野兽”、“极致安静”、“满血斗战”当前运行模式；
  - CPU 数据展示升级：替换原本虚假不稳定的 0W，呈现更具参考意义的 `CPU核心温度 + 占用率% + 实时频率GHz`（例如 `CPU 54°C 15% 3.2G`）。
- **🎨 悬浮窗多级透明度调节与记忆持久化**:
  - 悬浮窗右键菜单新增【调节透明度】子菜单，支持 `100% (不透明)`、`85% (微透)`、`70% (半透)`、`50% (高透)` 即时调节；
  - 透明度设定与坐标一同自动保存至 `overlay-state.json`，重启或下次打开自动恢复；
  - 引入 `_fetching` 防重入异步并发锁，消除微延迟下的请求竞争。
- **💻 系统托盘性能模式快捷直切**:
  - Windows 任务栏右下角托盘图标右键菜单新增【💻 散热模式切换】子菜单，支持办公均衡、狂暴野兽、极致安静、满血斗战 4 档模式一键直切；
  - 切换即刻生效并联动 Windows 气泡通知提示，无需频繁唤醒主界面；
  - 托盘强冷与悬浮窗项显式标注全局热键（`Ctrl+Shift+F` 与 `Ctrl+Shift+O`）。
- **🛡️ 退出硬件保护单次幂等加固**:
  - `CleanupHardwareOnExit` 引入 `Interlocked.Exchange` 原子锁，消除多事件触发时的重复 WMI 写入开销。

## [2.1.1] — 2026-10-11

本次更新为稳定性与安全性关键补丁，彻底修复外壳端原生请求受同源守卫拦截致功能瘫痪的问题，并落地系统零干扰自适应降频与硬件固件安全恢复机制。

### 🛡️ 稳定性与关键修复

- **🚨 Shell 原生请求同源守卫拦截修复 (403 解锁)**:
  - 修复 `Form1.cs` 中快捷键与托盘模式切换 (`/api/overrides/switch`)、一键强冷 (`/api/fan/turbo`) 及退出关闭 (`/api/shutdown`) 因缺少 `Origin` 标头被 `LocalAccessGuard` 拦截为 403 Forbidden 的问题；
  - 修复 `MiniOverlayForm.cs`（桌面硬件悬浮窗）拉取 `/api/telemetry` 和 `/api/fan/turbo` 时因缺少 `Origin` 标头导致硬件温度/功耗显示全 0 的故障；
  - 原生客户端请求统一显式挂载回环 `Origin: http://127.0.0.1:<port>` 标头，确保守卫放行同时维护同源安全性。
- **🔄 风扇曲线模式恢复增强与生命周期安全**:
  - `FanCurveService` 状态变量升级为可空类型 `byte?`，彻底修复启动前为 office(0) 模式时退出无法恢复为原厂均衡模式的 Bug；
  - 严格限制未启用曲线时绝不篡改用户的运行模式，关闭曲线或退出应用时精准回退。
- **🔌 进程退出与异常终止固件控制权保底**:
  - 在 `Program.cs` 统一注册 `ProcessExit`、`ApplicationStopping` 与 `finally` 清理钩子，进程退出时无条件退出手动风扇模式，交还原厂 BIOS/EC PID 自动温控，杜绝手动锁定残留导致积热。
- **⚡ EC 总线客户端感知自适应休眠**:
  - `TelemetryBackgroundService` 引入活跃客户端感知：前台无界面常驻时自动降频至 2000ms 心跳，EC 硬件总线 IO 读写频率骤降 87.5%，杜绝日常后台常驻与 3A 游戏时争抢 LPC/EC 总线带宽。
- **🎯 强冷目标转速收敛至模具真实物理安全极限**:
  - 修正强冷盲写越界值被 EC 拒收的问题，大风扇安全收敛至模具物理极限 ~3000 RPM (EC 档位 30)，小风扇收敛至当前模式安全上限 (6900~7200 RPM)。

## [2.1.0] — 2026-10-11

正式脱离 `memory-fix` 预发布补丁序列，跃迁为 2.1.0 正式发布版。汇总深度重构优化、一键强冷、桌面硬件悬浮窗、硬件诊断自检、传感器动态联动与 CI/CD 自动化流水线。

### 🚀 重磅特性与功能增强

- **⚡ 全局一键强冷 (Turbo Fan)**:
  - 后端提供 `/api/fan/turbo` 接口，一键拉满双风扇极限物理安全转速（大风扇安全拉满 ~3000 RPM，小风扇模式极限 6900~7200 RPM）；
  - `ParameterGuard` 周期性持续守护强冷状态，防止 EC 固件超时回退；退出时无缝恢复当前模式设定；
  - `FanCurveService` 智能感知强冷状态，运行强冷时自动挂起曲线降速调节，退出后无缝恢复温控；
  - 屏幕底部联动青色高光 OSD 提示（`⚡ 强冷模式已开启` / `强冷模式已退出`）；
  - 支持全局热键 `Ctrl+Shift+F`（映射 `fan:turbo`），Windows 托盘右键菜单增加“`⚡ 一键强冷切换`”；
  - 风扇控制页顶部增加高能态控制卡片与实时满载徽标。
- **📊 硬件状态轻量悬浮窗 (Mini Overlay)**:
  - Shell 原生内置置顶 (`TopMost`)、无任务栏图标、半透明暗黑科技风监视窗；
  - 实时呈现 CPU 温度/功耗、GPU 温度/功耗、双风扇实时 RPM、当前性能模式及强冷状态；
  - 鼠标左键拖拽自由摆放，自动记忆坐标至 `overlay-state.json`；双击快速隐藏；
  - 支持全局热键 `Ctrl+Shift+O`（`overlay:toggle`）随时呼出/隐藏，托盘菜单支持一键切换。
- **🩺 底层驱动与硬件通道健康诊断 (Diagnostics Panel)**:
  - 后端新增 `/api/diagnostics/health` 端点，对 PawnIO 内核驱动、EC 0x66/0x62 端口通信延迟、WMI ACPI 固件接口、NVIDIA NVAPI 驱动通道、管理员特权等级进行端到端实时自检；
  - 系统信息面板增加高质感自检卡片，直观呈现各通道微光状态指示灯、通信往返延迟与详细健康结论，支持一键重新自检。
- **🍃 风扇曲线多点线性插值算法平滑**:
  - `FanCurveService` 彻底告别阶跃查表，升级为相邻控制点间的线性插值（Linear Interpolation）算法；转速随温度平滑过渡，消除了阶跃突变带来的“风扇突然抽风啸叫”。
- **系统面板零开销秒开**:
  - 优化 `SystemInfoPanel` 硬件数据缓存策略。已有本地完整缓存时挂载不发起任何网络请求，彻底消除切换 Tab 时在后台反复调起 PowerShell 跑 WMI 带来的 CPU 瞬时占用与卡顿；仅在用户点击刷新按钮时强制更新。
- **平台控制页传感器动态联动**:
  - `PlatformControl` 修复 CPU / GPU 传感器原始值始终定格不跳动的缺陷，联动实时遥测数据流并呈现摄氏度单位；纠正 GPU 传感器数据源文案为真实 NVIDIA 驱动直读。
- **支持 SemVer 完整版本检查更新**:
  - 修复后端 `/api/update/check` 遇预发布或连字符版本号时 `Version.TryParse` 失败导致更新检测瘫痪的问题，新增健壮的 SemVer 版本判定。

### 🛡️ 鲁棒性与并发安全修复

- **HAL 进程挂起与死锁消除**: 修复 `HardwareAbstractionLayer.GpuTemperature` 在 `nvidia-smi` 进程超时后未 Kill 并调用 ReadToEnd 导致的潜在读取死锁。
- **WebSocket 内存泄漏防护**: 修复 `useControlState.js` 卸载时 `_ws.close()` 触发异步 `onclose` 导致的 3 秒重连死循环。
- **配置写入原子锁闭环**: 修复 `WriteAutoStartOpts` 绕过原子锁裸写配置的问题，统一纳入 `JsonWrite` 安全管控。
- **风扇曲线并发安全**: 修复 `FanCurveService.LookupTarget` 缺乏快照保护与冗余排序优化。

### 🛠️ 工程与 CI/CD

- **ESLint 静态检查修复**: 为 `tools/` 自动化运维脚本配置 `globals.node` 并清理死变量，使 `pnpm run lint` 恢复 0 错误通过。
- **CI 打包流水线加固**: 优化 `.github/workflows/build.yml` 与 `build-installer.ps1`，移除可能损坏字符编码的无效正则替换，预建安装包目录，并在 CI 运行环境下自动跳过本地 Git 提交推送脚本 `sync-repos.ps1`。
- **开发手册校准**: 统一为标准的 `.\start-dev.ps1` 与 `pnpm` 操作体系。

## [2.0.1-memory-fix.9] — 2026-09-26

修一个自 2026-06-08 就存在的打包缺陷：**设置页的「开机自动启动」开关一直返回 500**。

### 🐛 修复

- **TaskScheduler 程序集版本冲突**: `Douzhanzhe.API.csproj` 引用 `TaskScheduler 2.12.2`
  （程序集版本 2.12.2.0），而 `Douzhanzhe.Shell.csproj` 引用的是 `2.11.0`（2.11.0.0）。
  打包时 Shell 的输出被合并进 `dist/publish/api`，**Shell 的 2.11.0 DLL 覆盖了 API 需要的
  2.12.2**，安装包因此只带 2.11.0.0。API 启动时按 2.12.2.0 请求该程序集 → 加载失败。
  现把 Shell 的引用对齐到 `2.12.2`。

### 📋 症状与影响

- `POST /api/auto-start` 返回 **HTTP 500** → 设置页里切换「开机自动启动」会失败。
  注意返回的不是代码里那个 `catch → { ok:false }`：`TaskService` 的**类型解析失败发生在
  JIT 编译期**，异常在进入方法内的 try 之前就抛出了，直接冒到全局异常处理器。
- `GET /api/auto-start` 表面正常（只读缓存立即返回），但它那个「后台查计划任务校验缓存」
  的任务同样永远失败，缓存值不会被纠正。
- 日志里 `[TaskScheduler] UnobservedTaskException: Could not load file or assembly
  'Microsoft.Win32.TaskScheduler, Version=2.12.2.0'` 自 2026-09-25 起累计出现数十次。
- **开机自启功能本身没坏** —— 计划任务由**安装器的 `schtasks` 通道**创建，不走 API，
  所以这个问题一直没暴露出来。

## [2.0.1-memory-fix.8] — 2026-09-25

同类缺陷排查：修完 `/api/fan/set-target` 后，发现其余调优端点全都有同一个毛病。

### 🐛 修复

- **11 个调优端点「被拒的请求仍会改硬件」**: `/api/control`、`/api/gpu/set`、`/api/smu/set`、
  `/api/fan/restore`、nvapi 三项、cpu 四项 —— 它们的写法都是**先动硬件、后持久化，
  且丢弃 `SavePerfOverrides` 的返回值**。于是传入未知配置 id 时硬件照样被改，值却没落盘：
  用户当下看到设置生效，重启或切模式后又默默恢复默认（正是最初报的那个症状）。
  现新增 `RejectUnknownMode` 前置守卫，在动硬件之前就拒绝未知 id 并返回 400。
  传 `mode=null`（= 用当前模式）仍合法，不受影响。

### 📋 说明

- 前端传的一直是 `settings.mode`（`cfg-*` 这类有效配置 id），所以该改动对正常使用
  **完全无副作用**；只在 mode id 无效时由「静默改硬件 + 静默丢失」变为「明确报 400」
- 回归套件新增 `[8]`：11 个端点逐一验证拒绝未知 mode，并反向验证合法 mode 不被误拦
- 顺带修好一个构建环境问题：`build-installer.ps1` 的 `dotnet clean -c Release` 会弄坏
  `obj/project.assets.json`，后续 `dotnet build` 报 `NETSDK1060`；需先 `dotnet restore`
  （且工具会话必须补齐 `ProgramFiles`/`APPDATA`/`LOCALAPPDATA` 等环境变量，
  否则 restore 也会报隐晦的 `Value cannot be null (Parameter 'path1')`）

## [2.0.1-memory-fix.7] — 2026-09-25

修掉两个"硬件写入路径"缺陷：被拒绝的请求照样改硬件、CPU 温度缺少上界校验。

### 🐛 修复

- **被拒的调速请求仍会写硬件**: `POST /api/fan/set-target` 旧实现先 `ApplyFanSpeed` 下发、后 `SavePerfOverrides` 校验。传入未知配置 id 时接口虽然返回 400，但硬件已经被写过了 —— 而且用的是 `FanRpmRange(null)` 的兜底区间 (0,4400)，**把模式钳位整个绕过去**。现改为先校验落盘、再下发硬件，并且下发复用钳位后的值，保证"硬件值 == 落盘值"（原先两处各自钳一次，存在漂移风险）。错误文案补上"也未下发硬件"，让前端能区分两种失败语义
- **CPU 温度缺上界校验**: `HardwareAbstractionLayer.CpuTemperature` 旧代码只判 `>0 && <128` 就返回，于是 100~127°C 的 EC 脏读会被当成合法摄氏度直接放行（与 25249 RPM 脏读同源的风险）。风扇路径早就有 `ReadValidatedFanRpm` 做物理上限守卫，温度路径没有。现对齐风扇路径：新增 115°C 合理上界、脏读丢弃并重试 3 次、超限日志带 30s 节流（250ms 轮询下不节流会刷爆日志）

### 📋 说明

- 两处缺陷都是在 fix.6 真机验证过程中发现的，均属"错误路径也能改硬件"这一类
- 验证方式：3101 开发实例 + `regression-api.js`（`[3b]` 检测项由 WARN 转为通过）；另用 `dotnet Douzhanzhe.API.dll` 以普通权限起实例，可跑通 HTTP 层与 `[FanEC]` 日志

## [2.0.1-memory-fix.6] — 2026-09-25

修复"手动调速过一会儿恢复默认"，加固风扇转速脏数据防护，并顺带修掉 4 处既有缺陷。

### 🐛 修复

- **手动调速被静默重置**: 风扇控制页滑块值原先只存在前端本地 state，初值取自当前模式默认值，且有一个 `useEffect([perfMode])` 在模式变化时重置 —— 游戏自动切换、热键切档、切配置、重开应用、切 Tab 重挂载都会冲掉用户设定。现在唯一权威源是后端 overrides（`overrides.X ?? 模式默认值`），拖动时防抖 250ms 写 `/api/fan/set-target`，并新增"恢复模式默认"按钮与"自定义"标记
- **风扇转速显示 25249 RPM（物理上限 4400）**: 16 位 RPM 由两次独立 EC 事务拼接，中间会被遥测轮询、风扇曲线 Tick、ParameterGuard 插入，可能拼出跨固件刷新的残缺值。现在同一把 EC 锁内成对读取（`DriverBridge.ReadEcPair`），并做上界校验 + 重试 3 次 + 回退 Last Known Good；前端超限时显示"—/读数无效"
- **模式钳位失效**: `FanRpmRange()` 只认性能模式裸名（`office`），而前端传的是配置 id（`cfg-office`），于是静默落到兜底区间 (0,4400,0,8200)，"可调范围随散热模式变化"实际从未生效
- **Shell 每 16 秒刷"重启后端"**: Shell 的原生 health check 不带 `Origin`/令牌，被同源守卫拒成 403，被误判为后端已死（实际后端一直活着，日志里已 2386 次）。`/api/health` 现豁免来源校验（该端点只回 `{ok, timestamp}`）
- **会话令牌多实例冲突**: 安装版(3100)与开发实例(3101)共用 `%LOCALAPPDATA%\Douzhanzhe Console`，都写 `session.token` 时后启动者会覆盖文件，导致先启动者对所有带令牌请求一律 403。现按端口隔离（`session-<port>.token`）
- **overrides 静默成功**: 传入未知配置 id 时值根本没落盘，接口却返回 `ok:true`、日志照打"✓ saved"。现校验 id 存在性，未知时返回 400 并打 `✗` 日志

### 🔧 其他

- `start-dev.ps1` 改用 `bin\build`（原指向 `bin\run` 里 8 月 29 日的陈旧二进制），并在启动前校验产物不比源码旧，避免静默起旧后端

### 📋 说明

- EC 事务仍未做 ACPI IBF/OBF 握手，WMI ACPI 通道与 0x62/0x66 端口事务也未互斥 —— 这两点是脏读的深层来源，改动面覆盖所有 EC 读写，留待实机验证后再动

## [2.0.1-memory-fix.5] — 2026-09-05

系统信息页内存卡片补全频率数据(额定 vs 实跑),为解锁 BIOS 调内存频率提供验证手段。

### ✨ 新增

- **内存频率显示**: 内存卡片频率行显示"实跑 · 额定"两值(WMI SMBIOS type 17: `Speed`=条体额定, `ConfiguredClockSpeed`=实跑),不一致时如"5200 MT/s · 额定 5600";解锁 BIOS 改到 5600 后应显示"5600 MT/s"即验证生效
- **采集补全**: `sysinfo-ext.ps1` 新增输出 memoryType(DDR4/DDR5 识别)、memorySlots、每条 partNumber 与 speedRated;修复前端 memorySpeed/memoryType 字段后端从未输出、频率行恒为"—"的问题

### 📋 说明

- 实机验证(Bellator N176 / R9 8940HX): 两条 16GB(镁光 + Sinker)额定 5600、实跑 5200,8940HX 官方支持 DDR5-5600,改频在规格内
- 本地缓存版本 bump(cache_ver 2→3),更新后首次打开系统信息页会强制重新拉取

## [2.0.1-memory-fix.4] — 2026-09-05

实机校准风扇曲线:钳位超限目标,避开固件接管的斗战档。

### 🔧 修复

- **风扇偏离告警根因处理**: 24h 实机日志统计证实 — 斗战档(ITSM=3)固件全权接管风扇,手动写入 163 样本 0 跟随;大风扇物理上限 ~3000 RPM(CPU 88°C 时 EC 自动模式也仅 2921)。曲线高温段目标(大扇 4000+)必然路由进斗战档且物理不可达,导致持续偏离告警
- **目标钳位**: 曲线目标按实机物理上限钳位(大扇 3000 / 小扇 7200 RPM),路由随之落在均衡/野兽档(手动可控区);钳位状态变化时记日志,`route-info` 新增 `curveClamped` 字段。降温后钳位自动解除
- **前端提示**: 风扇控制页说明文案同步实机校准结论(斗战档写入无效 + 物理上限)

### 📋 说明

- 散热能力无损:斗战档 EC 自动转速与大扇物理上限相同(~2920),钳位到野兽/均衡档手动控制不损失风量
- ITSM 防抢占重写(memory-fix.2)保留,均衡/野兽档下仍需对抗固件改写 0xE4

## [2.0.1-memory-fix.3] — 2026-09-05

修复从 memory-fix.1 升级后配置栏重复渲染的问题。

### 🔧 修复

- **配置栏重复**: memory-fix.1 以裸名(silent/office/beast/gaming)种内置档,v2.0.1 改用 `cfg-` 前缀后旧条目未回收,索引里两套内置并存 → 仪表盘出现 8 张模式卡片,且当前模式仍指旧档导致参数分叉。现 `EnsureInitialized` 一次性回收:cfg 侧未定制时继承旧档参数,已定制则仅注销旧条目;用户自建同名档不受影响
- **配套**: `PerformanceOverrides` 模型从 `Program.cs` 抽至独立文件;新增 4 个 ProfileService 单元测试

## [2.0.1-memory-fix.2] — 2026-09-04

合并上游 `feature/v2.0`(v2.0.1-pre.1)全部改动,保留 fork 内存修复;修复风扇 ITSM 被固件抢占问题。

### 🔧 修复

- **风扇 ITSM 被固件抢占**: 读回 0xE4 ≠ 路由模式时按 ~15s 冷却重写(原逻辑仅在目标变化时写,EC 固件高温时自行改走 gaming,39% 时间模式漂移得不到纠正,表现为风扇达不到目标转速触发偏离告警);连续 3 次以上被抢占记 Warning 日志;`route-info` 新增 `itsmConsecutiveMismatch` 诊断字段
- **CI 构建**: Node 20 → 22,适配上游合入的 jsdom 30(需 Node ≥22.13 的 `util.markAsUncloneable`)

### 🔀 合并

- **上游 v2.0.1-pre.1 合入**: 配置模型 `cfg-` 迁移(ProfileService 统一配置服务)、powerPlan 高亮修复、`useControlState` 重构与单元测试、HAL 调整、切换压测脚本(上游 2026-08-06 至 08-19 共 33 个提交)
- **WmiInterface 冲突裁决**: 上游以"每次调用新建 `ManagementObject` 并释放"方式修复泄漏,与 fork 方案(复用单例 + 释放参数 + 调用锁)意图相同;保留 fork 版本以维持更低的 COM 调用频率

### 🛠 工程

- **sync-repos.ps1**: push 目标改为跟随当前分支上游 remote(避免 fork 工作区误推上游),支持 `-PushRemote` 覆盖
- **依赖**: TaskScheduler 2.12.2;npm range 内刷新(vite 8.2.2 / eslint 10.9.1 等)
- **仓库清理**: 解跟踪 canvas-workspace.zip / 调试日志,补 ignore 规则

## [2.0.1-memory-fix.1] — 2026-08-29

Fork 实机测试版：修复 v2.0 长时间运行内存/句柄泄漏，并收紧 API 暴露面。

> 基于 `feature/v2.0`，供已安装用户在实机验证；上游正式版尚未合并。

### 🔧 修复

- **WMI 句柄泄漏**: `WmiInterface` 复用 `ManagementObject`，`CallMethod` 的 `inParams`/`outParams` 正确 `Dispose`，避免 COM 对象累积
- **遥测 WMI 风暴**: FnLock、散热模式、触控板锁、GPU 模式等慢变状态改为 2 秒缓存，COM 调用从约 16 次/秒降至约 2 次/秒
- **API 安全**: 新增 `LocalAccessGuard`，限制 `/api` 与 `/ws` 仅本机 WebView2/Shell 来源访问；移除 CORS；`AllowedHosts` 限回环
- **调试端点**: `ec-scan`、`wmi/cmd`、`fan/test-write` 等裸硬件端点默认关闭，需设置 `DZZ_UNSAFE_TOOLS=1` 才启用

### 🛠 工程

- **CI**: 分支与 PR 跑构建测试，仅 tag 触发打包发布
- **测试**: 前端参数钳位/风扇区间测试 + API `LocalAccessGuard`/`ApiProblem` 单元测试
- **构建**: 移除 MSBuild 构建后自动 git 提交 Target

## [2.0.1-memory-fix.6] — 2026-08-19

v2.0 第二个预发布版本：配置模型重构、模式切换正确性修复与测试覆盖

> 本版本相对 2.0.0-pre.1 主要是配置存储模型的统一重构与若干正确性修复，未引入大的新功能。
> 预发布版本可能存在不稳定，建议先在备用环境测试。

### 🛠 配置存储模型

- **统一配置服务（ProfileService）**: 用 `cfg-` 前缀 ID（cfg-silent / cfg-office / cfg-beast / cfg-gaming）替代旧的 `overrides-{mode}.json` 多文件方案，配置读写统一收敛到单一服务，减少文件碎片与状态不一致
- **配置同步/导入接口**: 新增 `POST /api/overrides/sync` 与 `POST /api/overrides/import`

### 🔧 修复

- **性能模式高亮错位**: `uxtuAdapter` 将 `cpuPowerPlan` 整数值归一成配置 id，修复切换 Tab 重新拉取后性能模式选中项不高亮的问题
- **CPU 控制**: 新增 `CpuPowerController.ApplyCpuAsync`，统一频率限制 / 睿频 / 核心数限制的应用入口

### ⚙️ 后端与硬件控制

- **后端重构**: `Program.cs` 路由注册与生命周期整理（519 处调整）
- **硬件探测与监控**: `HardwareDetector` / `HardwareAbstractionLayer` / `ProcessMonitorService` / `GameProfileService` / `WmiInterface` 等组件代码调整，涉及机型探测、进程监控与配置分流逻辑

### 🧪 测试与工具

- **单元测试**: 新增 `useControlState`、`uxtuAdapter` 扁平化等单元测试，可运行 `npm run test`
- **切换稳定性测试**: 新增 `server/tools/switch-stability-test.ps1`，用于模式切换稳定性压测
- **前端状态管理**: `useControlState` 大幅重构，统一各页面控制状态来源；`vitest` / `eslint` 配置同步更新

### 📋 注意事项

- 本版本为预发布版本，可能存在不稳定，建议先在备用环境测试
- 老版本既有功能（自定义风扇曲线、游戏自动切换、快捷键、应用内更新、自定义壁纸等）均已迁移保留

## [2.0.1-memory-fix.7] — 2026-08-06

v2.0 预发布版本：全新界面、架构迁移与稳定修复

> 本版本为 v2.0 首个预发布版本，包含自 1.6.10 以来的全部改进。
> 由于本次涉及底层架构迁移，为稳妥起见暂不自动推送，老用户可手动下载体验。

### 🎉 全新体验

- **全新界面**: 采用 Fluent 设计语言，融入毛玻璃质感，支持深浅色主题与自定义配色
- **Intel 机型支持（本次重点）**: 此前版本不支持 Intel 机型，本次新增 CPU 功耗控制（PL1/PL2）
- **平台控制**: 键盘灯、GPU 模式、FN 锁、大写/数字小键盘锁、触控板锁及 EC 传感器信息
- **系统信息**: 硬件配置卡片网格，支持手动刷新

### 🎮 游戏与快捷键

- **游戏自动切换**: 原有功能保留，重新设计游戏卡片墙，可与自定义配置搭配使用；支持 Steam / Epic 扫描导入
- **快捷键**: 原有功能保留；修复录制不生效、性能模式快捷键切换不触发的问题

### 🌀 风扇与散热

- **自定义风扇曲线**: 原有功能保留，支持预设模板与拖动控制点
- **手动调速**: 按模式限制安全转速范围，与曲线互斥
- **风扇偏离守护**: 转速偏离目标时自动检测与恢复

### 🛠 可靠性与数据

- **底层驱动架构迁移（PawnIO）**: 替换旧版硬件访问方案，提升系统稳定性，降低游戏反作弊冲突与蓝屏风险
- **配置体系升级**: 支持完全自定义的用户配置，可复制、可无限新增；非斗战者机型会自动隐藏不支持的性能模式切换与 EC 控制
- **备份与恢复**: 新增按分类导出/导入，跨机型导入将整份拒绝，避免错误配置
- **自定义壁纸**: 原有功能保留，新增模糊度调节
- **应用内更新**: 原有功能保留，正式版发布后将自动提示更新

### 🔧 修复

- **设置页**: 修复打开设置页崩溃的问题
- **风扇曲线**: 修复停止曲线后自定义参数被清空的问题
- **平台控制**: 修复 EC 传感器信息不显示的问题
- **配置持久化**: 修复 AMD 机型功耗/温度设置保存后重启丢失、配置写入异常导致文件损坏等问题
- **自定义壁纸**: 修复上传超限可能丢失现有壁纸的问题
- **游戏规则**: 修复操作失败时缺少错误提示的问题

### 📋 注意事项

- 老版本既有功能（自定义风扇曲线、游戏自动切换、快捷键、应用内更新、自定义壁纸等）均已迁移保留
- 预发布版本可能存在不稳定，建议先在备用环境测试
- 一键降压、多显示器 / DPI 专项优化将在后续版本提供

## [2.0.1-memory-fix.7] — 2026-06-22

快捷键系统数据驱动重构 + 模式切换快捷键自定义

### 重构

- **快捷键架构数据驱动化**: 从硬编码单体组件重构为通用 `HotkeyRow` + 动态渲染架构。后端 `GET/POST /api/hotkey` 统一管理所有快捷键配置，Shell 动态注册/注销热键，前端从 API 动态渲染。新增功能只需在 `DefaultHotkeys` 数组加一行
- **全局冲突检测**: Shell `RegisterHotkeysFromConfig` 实现内部互斥（自己的快捷键不重复）+ 外部冲突（`RegisterHotKey` 失败即标记），所有快捷键统一检测，冲突状态写入 `hotkey-status.json`
- **前端 HotkeyCard 重写**: 提取通用 `HotkeyRow` 组件（含录制、保存、冲突提示逻辑），循环渲染所有快捷键行，关屏行保留“执行”按钮和 3 秒倒计时

### 新增

- **模式切换快捷键**: Ctrl+Shift+1~4 对应均衡/野兽/安静/斗战四种性能模式，支持自定义键位，受全局开关控制
- **快捷键自定义**: 所有快捷键（包括模式切换）均支持录制自定义组合键

## [2.0.1-memory-fix.7] — 2026-06-22

EAC 反作弊兼容优化 + 诊断日志增强

### 新增

- **退出时自动卸载驱动**: 关闭控制台时自动停止 inpoutx64 和 WinRing0 内核驱动服务，防止 EAC 反作弊检测到残留驱动或内核冲突导致蓝屏
- **反作弊进程监控**: 自动检测 EasyAntiCheat、BattlEye 等反作弊进程的启动和退出，记录 `[EAC-MONITOR]` 日志
- **ParameterGuard 周期摘要**: 每轮参数守护完成后记录操作耗时、风扇守护状态、活跃游戏数等摘要
- **EC 直写日志**: 风扇 EC 寄存器直写操作 (0x5E/0x5A) 独立记录 `[FanEC]` 日志

### 技术细节

- 新增 `POST /api/shutdown` 端点，Shell 退出时通知 API 优雅关闭并停止驱动
- API 注册 `ApplicationStopping` 回调，兜底确保驱动被停止
- Shell `ExitApp` 三层防护: HTTP 通知 → 杀进程 → 直接 sc stop
- 新增 `ProcessMonitorService.ActiveGameCount` / `AntiCheatActive` 静态属性
- 反作弊进程检测独立于游戏规则，始终监控

## [2.0.1-memory-fix.7] — 2026-06-22

GPU 超频修复 (移除 KaronOC.dll 依赖) + 运行状态遥测日志

### 修复

- **GPU 频率偏移不生效**: 部分机型（如 RTX 5060 Laptop GPU）通过 KaronOC.dll 下发超频偏移无效，核心/显存频率无法调整。现在改用原生 NVAPI 直接 P/Invoke `nvapi64.dll`，采用与 UXTU/NvAPIWrapper 相同的最小化 V1 结构体方式下发 P-State 偏移，完全移除 KaronOC.dll 依赖
  > 技术细节: 使用 `NV_GPU_PERF_PSTATES20` V1/7316 结构体，`state_count=1, clock_count=2`，从零构造后直接调用 `GPU_SetPStates20`，不再先 `Get` 再 `Set`

### 新增

- **遥测快照日志**: ParameterGuard 每轮参数下发后 10 秒自动记录一条运行状态快照，包含 CPU 频率/温度、GPU 频率/显存/温度/功耗、风扇转速、NVAPI 偏移验证等完整数据。每 60 秒一条，方便回溯频率是否真正生效、是否被温度墙或功耗墙限制
- **超频偏移回读验证**: NVAPI 下发 P-State 偏移后自动回读驱动实际接受的值和当前运行频率，日志中同时显示请求值和实际值，可立即发现偏移是否被正确应用

### 移除

- **KaronOC.dll 依赖**: GPU 超频功能不再依赖第三方 KaronOC.dll，改为直接调用 `nvapi64.dll` 原生接口。减少外部依赖、提高兼容性

## [2.0.1-memory-fix.7] — 2026-06-21

各模式独立配置持久化 + 配置稳定性修复 + 混合模式外接显示器修复 + 风扇守护 + Shell 崩溃自动恢复

### 新增

- **各模式独立配置持久化**: 每个性能模式（安静/均衡/野兽/斗战）的自定义参数现在独立保存到后端配置文件，不再依赖浏览器 localStorage。重装系统、清除浏览器数据不会丢失设置，每个模式的功耗、频率、风扇、超频等参数各自记忆
  > ⚠️ 切换模式时界面会暂时锁定，需等待参数下发完成（约 3-5 秒）

### 修复

- **模式配置互相污染**: 快速切换模式或调节参数后切模式，会导致一个模式的设置（如功耗、频率）被错误写入另一个模式的配置文件。现在所有参数写入都会钉死到正确的模式文件
- **混合模式下外接显示器卡顿**: 混合模式（Optimus）下，程序每 60 秒下发 GPU 锁频命令干扰了显卡电源管理。现在混合模式下自动跳过 GPU 时钟锁定，NVAPI 超频偏移和温度墙不受影响
- **手动风扇转速不稳定**: 手动设置的风扇转速容易被 EC 固件覆盖。现在改用与自定义风扇曲线相同的写入方式（WMI + EC 寄存器直写），并增加 ParameterGuard 每 60 秒守护
  > ⚠️ EC 会根据当前温度墙和功耗设置自动调节风扇，实际转速可能低于设定值。例如斗战模式下需要将温度墙设为 95°C、长时功耗 90W、短时功耗 120W 并开启 CPU 压力测试，风扇才能达到目标转速 4300 RPM。低温度墙或低功耗设置下，EC 会主动限制风扇转速
- **后端崩溃后界面无法访问**: 后端进程异常退出后，界面卡在 `ERR_CONNECTION_REFUSED` 不会自动恢复。现在 Shell 每 8 秒检测后端健康状态，崩溃后自动重启并刷新界面
- **部分参数被意外重置**: 参数守护（ParameterGuard）在某些场景下会用默认值覆盖用户自定义设置（如超频偏移被重置为 0、睿频被意外开启）。现在只在配置文件中有对应值时才下发
- **游戏扫描无结果时弹窗无法关闭**: 扫描 Steam/Epic 游戏未发现新游戏时，弹窗没有关闭按钮导致界面卡死。现在无结果时显示关闭按钮
- **系统配置信息无法刷新**: BIOS 版本、电池容量等硬件信息只显示首次加载的缓存，升级 BIOS 或更换硬件后不会更新。现在"电脑配置"卡片右上角新增刷新按钮，支持手动拉取最新数据

### 改进

- **模式切换更可靠**: 切换模式时所有参数通过后端原子化完成（写入配置 → 切换硬件 → 返回确认），切换期间界面会短暂锁定防止误操作。相比之前版本切换可能稍慢，但确保每个模式的设置完整保存且不会互相干扰
- **GPU 面板智能禁用**: 混合模式下自动禁用核心频率/显存频率调节（这些在混合模式下无效），集显模式下禁用所有 GPU 控件
- **风扇曲线停止后自动恢复参数**: 关闭自定义风扇曲线后，之前被曲线覆盖的功耗、频率等参数会自动恢复

## [2.0.1-memory-fix.7] — 2026-06-18

修复部分用户 CPU 温度始终为 0 的问题（回退寄存器修正）

### 修复

- **CPU 温度 EC 回退寄存器修正**: 1.6.1 引入的 EC 回退使用了错误的寄存器地址 `0xE1`，在部分机器上仍然读不到温度。修正为 v1.4.8 验证过的 `0x1C`（IO 端口协议），并增加 `<128` 上界校验防止读到异常数据

## [1.6.0] — 2026-06-18

增强 CPU 温度读取诊断 + 三路回退

### 修复

- **CPU 温度三路回退**: LHM SMN → EC IO 端口协议 (0x62/0x66) → EC 物理内存映射，增加 EC IO 端口读路径
- **三路诊断日志**: 当三路均返回 0 时，打印每路的具体返回值，便于精确定位哪个环节失效

## [1.6.0] — 2026-06-18

修复部分用户 CPU 温度始终显示为 0 的问题

### 修复

- **CPU 温度读取双路径回退**: 当 LHM SMN 总线读取失败时，自动回退到 EC 寄存器 0xE1（物理内存映射），解决部分用户机器上 CPU 温度始终显示为 0 的问题
- **LHM 传感器诊断日志**: 启动时打印所有 CPU 温度传感器名称和数值，便于排查硬件兼容性问题

### 技术细节

- `CpuTemperature` 属性改为 LHM 优先、EC 兜底的双路径架构，与 `GpuTemperature` 的回退策略保持一致
- EC 回退值增加 `<128` 上界校验，防止读到异常数据

## [1.6.0] — 2026-06-18

游戏进程自动切换性能模式 + OSD 切换提示

### 新增

- **游戏自动切换**: 检测到游戏进程启动时自动切换到预设性能模式，游戏退出时恢复原模式。支持多开场景（如同时挂原神 + 明日方舟），以最高优先级模式为准
- **游戏管理 Tab**: 新增"游戏"标签页，支持手动添加游戏规则、全局开关、默认模式设置
- **Steam / Epic 游戏扫描**: 一键扫描已安装的 Steam 和 Epic 游戏，弹窗勾选后批量添加到规则列表，自动过滤工具类程序
- **主页状态指示**: 自动切换激活时，主页显示当前运行的游戏和目标模式
- **OSD 模式切换提示**: 切换性能模式时（手动或自动），屏幕底部居中显示 OSD 提示，带模式主题色胶囊边框（安静=绿、均衡=蓝、野兽=橙、斗战=红），2-3 秒后自动淡出

### 改进

- **添加游戏流程优化**: 对话框第一步改为浏览选择路径（自动提取进程名），游戏名称默认用文件名填充，去掉多余的进程名输入框
- **自定义风扇曲线跨模式保持**: 手动和自动切换模式时均保持自定义风扇曲线运行，仅"恢复默认"和用户手动关闭才停止

### 技术细节

- 使用 WMI `__InstanceCreationEvent`/`__InstanceDeletionEvent`（WITHIN 2 轮询）检测游戏进程启停
- 模式切换完全复用前端 dispatchFullMode 流程，后端不碰性能参数
- 3 秒延迟退出防止游戏重启时误恢复
- 休眠唤醒后自动重新订阅 WMI 事件
- OSD 使用 Win32 分层窗口（WS_EX_LAYERED）+ 逐像素 alpha，独立 STA 线程运行，"填外胶囊再填内胶囊"实现均匀 6px 边框
- 3 秒 OSD 冷却防止快速切换时重复弹出
- 新增 `/api/osd/show` API 端点，支持自定义 OSD 消息
- 游戏扫描通过 Steam `libraryfolders.vdf` + `appmanifest_*.acf` 和 Epic `Manifests/*.item` 自动发现已安装游戏，智能定位主 exe

## [1.6.4] — 2026-06-18

修复开机自启风扇转速归零 + 待机自动关机

### 修复

- **开机自启后风扇转速显示为 0（彻底修复）**: 1.5.0 的重试机制未能解决根本问题——inpoutx64.dll 在被首次加载时，如果驱动服务尚未运行，会将设备打开失败的结果永久缓存，之后即使服务启动了也无法恢复。现在在加载 DLL 之前先确保驱动服务已启动，彻底解决此问题
- **待机时自动关机**: 参数守护和遥测恢复机制在系统进入睡眠的过渡期间仍在下发 SMU 指令（功耗/降压等），干扰了正在下电的硬件导致关机。现在睡眠期间自动暂停所有硬件写入，唤醒后等系统稳定再恢复

### 改进

- **驱动初始化诊断**: Init() 增加详细日志（DLL 路径、设备打开状态、耗时），方便排查底层驱动加载问题
- **遥测冷启动预热**: 后台遥测服务启动后等待 2 秒再开始采集，避免驱动尚未就绪时触发 HealthWatchdog 误判

## [1.5.0] — 2026-06-17

遥测稳定性优化 + 模式切换参数同步修复

### 新增

- **遥测健康守护**: 后台持续监控传感器数据，发现温度/频率/功耗归零时自动恢复，解决长时间运行或休眠后遥测数据卡死在 0 的问题
- **参数自动重发**: 每 60 秒自动重新下发自定义参数（CPU 功耗/频率、GPU 频率、风扇转速等），防止系统或固件静默重置导致设置悄悄失效
- **CPU 温度读取优化**: 改用 LibreHardwareMonitor 直读 CPU 温度，修复部分场景下温度跳动或归零的问题
- **统一日志系统**: 所有模块共用一个日志文件（2MB 自动轮转），方便排查问题
- **日志导出**: 关于卡片新增"导出日志"按钮，一键导出日志文件，方便发给开发者排查问题
- **电源计划持久化**: 选择的电源计划（平衡/高性能/节能）会保存下来，重启后自动恢复

### 修复

- **切换模式后 SMU 和 CPU 设置没有保存**: 切换散热模式时，SMU 功耗/温度参数和 CPU 频率限制/睿频/核心数限制没有被写入配置文件（GPU、NVAPI、风扇不受影响，走的是独立保存通道）。原因是批量保存端点内部组件加载失败导致整个保存流程崩溃，现已修复
- **核心数限制数值存错**: 设置 8 核限制时被错误地存为 8%（应该是 50%），导致参数守护进程重新下发时核心数严重偏低。现已修正换算逻辑
- **睿频开关冲突**: 睿频同时被两条通道控制，可能互相覆盖导致状态不一致。现在统一由一条通道管理

### 改进

- **风扇转速读取**: 更快更稳定的读取方式，减少偶尔跳数
- **风扇偏差自动修复**: 检测到风扇转速偏离目标时，从仅记录升级为自动修复
- **底层通信稳定性**: EC 寄存器通信加超时保护，SMN 总线加互斥锁，减少硬件通信偶发异常
- **日志降噪**: ryzenadj 已知上游崩溃（参数已写入成功，仅退出码异常）不再刷屏日志

## [1.4.9] — 2026-06-14

修复设置丢失和模式切换残留问题

### 修复

- **CPU 功耗/频率设置重启后丢失**: 通过性能面板调整的 CPU 参数没有被写入配置文件，导致每次重启应用都要重新设置。现在这些设置会正确保存，重启后自动恢复
- **模式切换后 GPU 设置残留**: 从设过 GPU 频率的模式切到没设过的模式时，上一个模式的 GPU 频率锁没有解除，现在切换模式会自动清理不再需要的 GPU 设置

### 改进

- **启动更快**: 跳过了每次启动都探测显卡是否支持超频的步骤（目标机型固定，无需重复检测）
- **版本号自动同步**: 关于页面的版本号现在跟随 package.json 自动更新，不再需要手动改两处

## [1.4.7] — 2026-06-13

修复 CPU 遥测数据不准确

### 修复

- **CPU 占用率不准确**: `CpuUsage` 使用 `PerformanceCounter` 每次创建新实例导致采样不完整，且 `Sleep(200)` 阻塞遥测线程。改用 Win32 `GetSystemTimes` API 通过两次采样差值计算全核总占用率，无需阻塞，数据更准确
- **CPU 频率显示偏差**: `CpuFreq` 同样每次新建 `PerformanceCounter` 并 `Sleep(200)`，且基频硬编码为 2.4 GHz 导致频率值偏差。改为持久化 `PerformanceCounter` 实例（去掉 Sleep），启动时通过 WMI 自动检测真实基频

## [1.4.5] — 2026-06-13

提升进程与线程优先级，合并 SMU 命令为单次调用，加速启动恢复

### 新增

- **进程优先级提升**: 启动时将进程优先级设为 `High`，主线程优先级设为 `Highest`，防止游戏高负载时系统调度器延迟 HAL 线程执行，确保 EC 寄存器采样、风扇曲线控制等实时任务不被饿死
- **SMU 命令合并**: 启动/睡眠恢复时的 4 次串行 ryzenadj 调用（stapm、short power、temp、CO）合并为单次 `BatchApply` 调用，设置恢复耗时从 ~11 秒降至 ~3 秒

## [1.4.4] — 2026-06-13

代码质量审核修复 — 修复遥测缓存、硬件寄存器竞态、进程残留等问题

### 问题

- 遥测面板 CPU 频率刷新不稳定：缓存命中条件错误地依赖了磁盘刷新时间戳，导致缓存经常不命中，每次都走 200ms 的阻塞直读路径，遥测更新明显卡顿
- 底层驱动寄存器的"读-改-写"操作没有加锁：虽然目前只有一个调用点，但如果未来出现并发写入，会导致寄存器位丢失，硬件行为不可预测
- 睡眠恢复流程中恢复标志的设置不是原子操作：理论上两个线程可能同时进入恢复流程，导致驱动重复初始化
- 风扇曲线服务关闭时没有先停定时器：Timer 回调可能在服务 Dispose 之后仍然执行一次
- ryzenadj 子进程超时后没有被强制终止：如果 ryzenadj 卡住超过 15 秒，进程会一直残留
- HTML 页面语言标记为英文：屏幕阅读器会按英文发音朗读中文界面
- 安装后后端无法启动：`dotnet publish -r win-x64` 将 RID 专属 DLL 展平到根目录，但 `deps.json` 仍指向 `runtimes/win/lib/net8.0/` 路径，当 `runtimes/` 目录存在时（WebView2 创建），.NET 运行时优先走 RID 路径找不到文件直接抛 `FileNotFoundException`（涉及 SystemEvents、EventLog、PerformanceCounter、System.Management 等 6 个 DLL）

### 修复

- **CPU 频率缓存命中修复**: 将缓存检查的时间戳从磁盘刷新时间改为 CPU 频率读取时间，0.5 秒内的重复查询正确命中缓存，遥测热路径不再频繁阻塞
- **寄存器写入加锁**: 对底层驱动的位操作方法添加互斥锁，防止并发写入导致寄存器损坏
- **恢复标志原子化**: 睡眠恢复标志改为原子操作（`Interlocked.Exchange`），杜绝并发重入
- **风扇曲线 Timer 清理**: 服务 Dispose 时先停止定时器再恢复固件控制，避免回调在销毁后执行
- **ryzenadj 超时清理**: 子进程 15 秒超时后强制 Kill，防止残留进程占用资源
- **HTML 语言修正**: 页面语言属性从 `en` 改为 `zh-CN`
- **RID DLL 路径修复**: 构建脚本自动扫描 `deps.json` 的 `runtimeTargets`，将展平的 DLL 复制到正确的 `runtimes/win/lib/net8.0/` 路径，解决安装后后端无法启动的问题

### 改进

- **ESLint 配置**: 排除后端构建产物目录，lint 不再扫描压缩后的 React 产物报无意义错误
- **任务看板整理**: 核查历史审计任务，7 项已修复画勾、1 项废弃、新增 18 项审核发现、已完成项归入已完成分类
- **仓库清理**: 移除临时测试项目和旧构建产物备份，更新 `.gitignore` 规则

## [1.4.3] — 2026-06-13

睡眠恢复完整参数下发 — 修复唤醒后自定义参数未重新应用

### 问题

- 系统从睡眠恢复时，仅恢复了底层驱动和 NVAPI，但所有硬件控制参数（CPU 频率/功耗、SMU 功耗/温度、GPU 频率/显存、NVAPI 超频/功耗/温度、GPU 模式、固定风扇转速、自定义风扇曲线 ITSM 模式）均未重新下发，导致睡眠后 EC 重置回 BIOS 默认状态，所有自定义设置失效
- 固定风扇转速仅存储在浏览器 localStorage，服务端无持久化，睡眠后无法恢复

### 修复

- **完整参数恢复**: 提取 `RestoreAllPerfSettings()` 共享函数（启动 + 睡眠共用），睡眠唤醒后自动恢复 CPU 频率限制/睿频/核心限制、SMU 功耗/温度/CO、GPU 核心频率/显存/锁频、NVAPI 超频偏移/功耗/温度限制
- **GPU 模式恢复**: 睡眠恢复时从 `gpu-mode.json` 恢复混合/独显模式
- **风扇转速服务端持久化**: 新增 `FanOverrides` 类，`/api/fan/set-target` 保存固定风扇转速到 `performance-overrides.json`，`/api/fan/restore` 清除保存值
- **风扇曲线 ITSM 重发**: `FanCurveService.RecoverAfterSleep()` 在睡眠后立即重发 ITSM 模式 + 重置 ShouldWrite 状态，确保下一个 Tick 必定写入
- **异步执行**: `PowerModeChanged` 改为 `Task.Run` 异步执行，避免阻塞事件回调线程

### 改进

- **检查更新弹窗**: 点击关于卡片的“检查更新”按钮现在会弹出完整的更新对话框（显示更新日志 + 跳过/稍后/下载按钮），而不是仅显示 toast 通知

### 新增

- `Microsoft.Win32.SystemEvents` NuGet 包依赖（提供 `PowerModeChanged` 事件）

## [1.4.2] — 2026-06-13

睡眠/休眠恢复支持 — 修复系统唤醒后后端进程崩溃退出

### 问题

- 系统从 S3/S4 睡眠恢复时，`inpoutx64` 内核驱动状态丢失，但 `DriverBridge` 的 `_ecMap` 物理内存映射指针未失效。`TelemetryBackgroundService` 每 250ms 读取硬件时访问野指针，触发 `AccessViolationException`（.NET 8 无法被 try/catch 捕获），进程直接被 OS 杀死，前端所有 fetch 报 "Failed to fetch"

### 修复

- **DriverBridge 睡眠恢复**: 新增 `RecoverAfterSleep()` 方法，立即将 `_driverOk=false` + `_ecOk=false`（让遥测 Tick 安全返回 0），等 1.5s 驱动稳定后重新 `Init()`
- **PowerModeChanged 事件监听**: `Program.cs` 注册 `SystemEvents.PowerModeChanged`，系统唤醒时自动调用 `RecoverAfterSleep()` + `NvapiGpuController.Init()`
- **P/Invoke 异常保护**: `ReadPhys` / `ReadEc` / `WriteEc` / `WaitEcReady` / `ReadIo` / `WriteIo` 全部加 `SEHException` 捕获，驱动异常时自动降级为安全默认值
- **ReadPhys 多级降级**: EC 预映射区域访问加 `AccessViolationException` 捕获，失败时降级到 `GetPhysLong` 兆底路径
- **字段线程安全**: `_init` / `_driverOk` / `_ecMap` / `_ecOk` / `_recovering` 改为 `volatile`，确保跨线程可见性

### 新增

- `Microsoft.Win32.SystemEvents` NuGet 包依赖（提供 `PowerModeChanged` 事件）

## [1.4.1] — 2026-06-12

持久化修复 — 覆盖安装 / 重启后用户自定义参数不再丢失

### 修复

- **覆盖安装丢失前端配置**: 安装程序 (ISS) 在 `ssInstall` 阶段对整个 WebView2 用户数据目录执行 `DelTree`，导致 `%LOCALAPPDATA%\Douzhanzhe Console\WebView2\EBWebView\Default\Local Storage` 被删除，前端 overrides（`douzhanzhe_overrides_{mode}`）全部丢失。现改为仅清除 Cache / Code Cache / GPUCache / Service Worker / GrShaderCache / ShaderCache 六个缓存目录，保留 Local Storage 和 IndexedDB — `douzhanzhe-setup.iss`
- **Shell 启动缓存清理路径错误**: `Form1.cs` 中缓存目录路径缺少 `EBWebView\` 前缀（实际结构为 `userDataDir\EBWebView\Default\Cache` 而非 `userDataDir\Default\Cache`），`Directory.Exists` 始终返回 false，等于启动时从未清理缓存。现已补上正确前缀 — `Form1.cs` L97-98
- **`/api/uxtu/apply` SMU 参数不持久化**: 批量下发端点只调 `BatchApply()` 不调 `SavePerfOverrides()`，通过此端点下发的 SMU 四参数（stapm / short-power / temp / CO）不会写入 `performance-overrides.json`，重启后丢失。各独立端点已有持久化，唯独此批量端点遗漏。现已补上 — `Program.cs` L1057-1068
- **风扇曲线停止后参数未恢复**: `FanCurveService.Stop()` 通过 `SetThermalMode` 切回原模式触发 ACPI 链，SMU/CPU/GPU/NVAPI 全部回出厂预设，用户自定义参数一次性丢失。`handleStop()` 仅恢复风扇转速 override。现在 `Stop()` 完成后等 500ms（让固件完成模式切换），再调 `reapplyOverrides(mode, overrides)` 重发全部自定义参数 — `FanCurvePanel.jsx` L245-267
- **首页风扇卡片停止逻辑不一致**: `SortableDashboard` 首页停止按钮只恢复风扇转速（`/api/fan/set-target` 或 `/api/fan/restore`），未调 `reapplyOverrides`，SMU/GPU/NVAPI/CPU 参数全丢。现已对齐 `FanCurvePanel.handleStop` 行为：停曲线 → 等 500ms → `reapplyOverrides` — `SortableDashboard.jsx` L170-193

## [1.4.0] — 2026-06-12

FanCurveService 全面重构 — EC 直写 ITSM 路由方案、ryzenadj SMU 干扰根因修复、前端滑动条模式区间校正

### 核心发现

- **EC PID "锁定"的真凶**: ryzenadj `--max-cpuclk` 通过 PCI config space (0xCF8/0xCFC) 写 SMU 寄存器，干扰了 EC 内部 PID 控制回路，导致风扇忽略 EC 0x5E/0x5A 写入的目标值。移除 ryzenadj 频率路径后风扇曲线完全稳定（100+ ticks 无偏离）

### 新增

- **RouteMode 路由函数**: 根据目标大扇/小扇转速自动选择最优散热模式（安静→均衡→野兽→斗战），实现全范围曲线：大扇 1900-4400 RPM，小扇 1700-8200 RPM
- **大扇优先路由 + 小扇钳位**: RouteMode 第一轮找同时覆盖大扇和小扇的模式；无完美匹配时以大扇为准选模式，小扇 Math.Clamp 到该模式范围；兜底选最高模式
- **每 Tick 刷新手动模式**: SetFanManual(true) + SetFanSpeed + EC 寄存器每 5 秒刷新一次，持续声明手动模式控制权，防止 EC 固件定时器退回自动模式
- **ITSM 守护**: 每 tick 校验 ITSM 寄存器，自动修复 Fn 热键/AC 插拔/睡眠唤醒导致的外部偏离
- **路由状态 API**: 新增 `GET /api/fan-curve/route-info`，返回 currentItsm / routedMode / consecutiveDeviation / 温度信息
- **Debug 页风扇曲线监控**: ITSM 路由面板，2 秒轮询 route-info，实时显示曲线状态/路由模式/温度/风扇目标/EC 读回/影子寄存器/WMI 状态，运行日志含 hotspot 温度
- **WMI 写入验证**: 写入后读回 EC 0x5E/0x5A 确认生效，连续失败标记通道锁定

### 修复

- **CPU 频率双写**: 前端 overrides 同时含 cpuFreqLimitEnabled 和 SMU 参数时，后端 `/api/uxtu/apply` 会把频率也传给 ryzenadj（与 `/api/cpu/freq-limit` powercfg 路径重复），现后端移除 CPU 频率 ryzenadj 代码，频率限制仅走 powercfg
- **前端风扇滑动条不受模式限制**: `getFanRange()` 之前被改为忽略 mode 参数、永远返回全范围；现恢复 `FAN_RANGES` 按模式返回合法区间（如 silent 大扇 1900-2900、gaming 大扇 4000-4400）
- **风扇曲线启动不一致**: 首页"自定义"按钮和曲线 tab "应用"按钮行为不同（前者不加载 fan-curve.json）；现 `Start()` 每次启动前加载 fan-curve.json 统一行为
- **EC 偏离恢复副作用**: 旧的 SetThermalMode 切换恢复会触发 ACPI 链导致 ITSM 翻来翻去；现简化为仅记录偏离日志，不主动恢复
- **前端恢复检测死代码**: FanCurvePanel 的 `prevRecoveringRef` 检测和 `reapplyOverrides` 重发逻辑随恢复机制一并移除
- **`nul` 构建失败**: Windows 保留设备名 `nul` 导致 `git add -A` 报 `invalid path`；`.gitignore` 添加 `nul` / `__nul_temp__` 永久解决
- **TickCount 不重置**: 从服务启动而非曲线启动开始计数；现每次 `Start()` 重置 TickCount 和 ConsecutiveDeviation

### 移除

- **ryzenadj 频率路径**: `SmuController.SetCpuFreqLimit()`、`BatchApply` 的 `maxClkMhz` 参数、`GetCapabilities` 的 `cpuFreqLimit`、`/api/smu/set` 的 `cpu_freq_limit` 分支
- **custom 模式**: `thermalModeMap` 的 `custom: null`、`MODE_FAN_DEFAULTS.custom`、`custom-params.json` 配置文件
- **TelemetryPanel.jsx**: 已废弃且无引用的遥测面板组件
- **ReapplyParams**: 全量参数重发机制替换为前端稀疏 overrides
- **FAN_RANGES 误删恢复**: 之前被当作死代码清理的 `FAN_RANGES` 常量实际被 `getFanRange` 使用，已恢复

### 改动

- **FanCurveService.Stop()**: 从"仅停定时器"改为"恢复保存的散热模式 + SetFanManual(false) 交还固件控制"
- **FanCurvePanel**: 移除模式区间带和钳位警告，Y 轴改为全范围显示；恢复检测逻辑替换为连续偏离计数显示
- **Debug 页**: 抽取为独立 `wwwroot/debug.html`；recovery/recovering 字段替换为 consecutiveDeviation + hotspot 温度卡片
- **图标改版**: 重新设计 favicon.svg / logo.svg / logo.png，更新 Shell 应用图标

## [1.3.6] — 2026-06-09

### 重构

- **存储层**: 删除 `MODE_PRESETS` 常量，改用稀疏覆盖 (override) 模型；新增 `saveOverride` / `loadOverrides` / `clearOverrides` 存储函数
- **模式下发**: `dispatchFullMode` 改为 overrides 感知，空 overrides 仅发 `thermal_mode`；SMU 延迟重发改为条件化（仅在有 CPU SMU 字段时触发）
- **恢复默认**: 新增 `resetToFactoryDefaults` + `resetParams`，删除 4 处分组恢复预设按钮
- 新增 `MODE_FAN_DEFAULTS` 各模式风扇默认转速表

### 新增

- **检查更新**: 后端新增 `/api/update/check` 端点（GitHub Releases API），前端启动时自动弹窗 + 设置页手动检查按钮，支持跳过此版本 / 稍后提醒 / 前往下载
- **构建脚本版本号自动化**: `build-installer.ps1` 自动从 `package.json` 读取版本号，通过 ISCC `/dMyAppVersion=` 传入 Inno Setup，修复安装包版本长期卡在 1.3.2 的问题

### 修复

- **GPU 启动安全网**: 拒绝从 `gpu-mode.json` 恢复 iGPU-only (mode=2)，防止独显断电导致 HDMI/DP 无输出；固件状态不匹配时自动修正为混合模式
- **GPU 显存频率锁**: `SetMaxMemoryClock` 参数从 `maxMHz,maxMHz`（精确锁定，GPU 无法降频）还原为 `0,maxMHz`（仅设上限，空闲时自由降频到 9000MHz 以下）
- **GPU 锁频状态同步**: `toggleGpuLock` 写入 `gpuFreqLimitEnabled` / `gpuCoreFreqMhz` 到 overrides，前端锁定状态跟随模式参数下发；新增 useEffect 从 `uxtuParams` 反向同步
- **dGpuDirect 遥测同步**: SettingsPanel 独显直连开关自动跟随实际 GPU mode；移除遗留 `gpuOnly` EC 直写通路，统一走 WMI；集显模式切换增加确认弹窗
- **模式切换竞态**: `thermal_mode` 加 `await` + 500ms 延迟（修复风扇值被 EC 覆盖），GPU/NVAPI/CPU 非 EC 通道改为每次无条件重置再按需覆盖
- **SMU 重发取消**: 快速切模式时旧 SMU 重发定时器自动取消 + generation 计数器二次校验，防止旧闭包覆盖新模式值
- **resetToFactoryDefaults 补全**: 补充 GPU reset-clocks + NVAPI reset（之前缺失）；isEmpty 分支 overrides 为空时也执行非 EC 重置
- **CPU 锁频修正**: "关闭睿频"改用 `min=max=100%` + `boost=2` 实现锁频，不再使用 `boost=0`（会锁死在基础频率 2.4GHz）
- **系统信息编码**: osName 缓存版本号 + 自动清除旧版 GBK 乱码；API 响应头加 `charset=utf-8`
- **自定义背景刷新丢失**: 服务端 `bgOptsPath` 统一用 `configDir`；`Results.File(byte[])` 兼容 HEAD 请求；前端仅在 404 时清除 `hasImage`
- **CPU reset await**: isEmpty 路径四路 powercfg 改为 `Promise.all`，防止与后续手动操作竞争
- **睿频开关去抖**: 600ms 去抖 + 硬件命令失败自动回滚 UI
- **显存档位去抖**: 400ms 去抖，防止快速连点导致多个重试循环重叠
- **NVAPI 温度默认值对齐**: `gpuTempLimitC` 85→87，与 NVAPI 硬件重置值一致
- **GPU 锁频持久化**: `gpuFreqLocked` 写入 localStorage，组件卸载后不丢失
- **风扇曲线快捷启动**: 后端 `Start()` 改 nullable 参数，无参时复用已保存配置
- **build-installer.ps1 编码损坏**: UTF-8 多字节截断（构?/检?/复?/找?）导致 `sysinfo-ext.ps1` 复制失败，重写修复
- **paramsLoaded ref 追踪**: 模式切换 effect 用 `paramsLoadedRef` 消除 hooks 依赖数组违规
- 删除 PerformancePanel 中未使用的 `applySmuBatch` 死代码
