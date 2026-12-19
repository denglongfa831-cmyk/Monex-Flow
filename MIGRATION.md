# MONEX Flow 迁移记录

第一阶段只复用图标和应用标识，保留订阅链接兼容性。下文旧功能均未接入。旧包根目录为 `Monex-Flow/`，ZIP 的 SHA-256 为 `cfca02718c1043705cd2f35846635845220fd4c0a43d1c8181fafd2b8545c5fc`。末尾索引按旧根目录给出完整相对路径和跨模块引用。新版路径相对本工程根目录。

## 工程边界和数据

- 旧版 `android/app/build.gradle.kts` 正式 ID 为 `com.moqiu.monexflow`，namespace 为 `com.follow.clash`。旧 `pubspec.yaml` 为 1.0.0+7，Gradle 会把 1.0.0 显示为 1.0。旧 `tool/build_monex_flow_android.sh` 使用分 ABI 构建，7 是源码基数。按 Flutter 3.50.2 的 ARM64 偏移 2 × 1000 推算为 2007，未核对旧成品。新工程保留正式 ID 和类命名空间，取消分包，采用 1.0.0+10008。必须比较真实安装包的签名链、最终 ID 和版本码才能判断覆盖可行性。
- 两版 `lib/common/path.dart` 都使用 database.sqlite 和 profiles/<文件名>.yaml，`lib/common/constant.dart` 保留 config。旧 `lib/common/migration.dart` 与新 `lib/database/migration.dart` 数据版本同为 1，升级标记 4 → 7，依次处理旧默认 hosts、默认颜色、状态卡。Drift 的 `lib/database/database.dart` 从 26 到 27 仅在缺列时增加 profiles.trustInbounds。新版另有 usage.sqlite。没有新增清空流程。用旧版副本实测订阅标签、选中 ID、远程更新、规则覆盖、脚本和配置解析，上游 v0.9.6 发布说明指出 Relay、部分 sing-shadowsocks2 专有加密方式和 Smart 组 LightGBM 选项会被跳过并警告，须逐订阅验证。保留 WebDAV 大小写敏感目录 /Monex Flow、monexflow://install-config 及原有链接校验。旧私有偏好 flow_display 和 smart_connect 目前不读写。
- 旧链路由 Go Mobile 导出到 Kotlin，依赖 core/Clash.Meta 和 Mihomo 全局状态。新版通过 android/core/jni/src/lib.rs、libcore_jni.so 与进程内 Concord C ABI 通信，CoreClient 持有 RPC 和订阅。Dart 的 lib/core/api/rpc_core_api.dart 使用相同方法语义。保留官方 TSNet 的 Go/cgo 构建，它与旧 Go 代理内核相互独立。不得复制旧 core、AAR、Mobile 导出或 go.mod。
- 新版 Android 使用 ServiceStateMachine 的 runLock、revision、control、Command 和 ServiceChannel 管理命令与回报，另有启动恢复和系统撤权。旧版 token 可表达所有权，但不能建立第二套启停状态。新版 lib/plugins/service.dart 的 com.follow.clash/service/observation 和 lib/manager/android_manager.dart 应作为 UI 同步入口。通信前缀取 namespace，Intent、权限和 Provider 用运行时包名或 applicationId。

## 第二阶段一　流体云和累计值

1. 从旧 lib/views/tools.dart 的入口追到 flow_display.dart 和 flow_display_preview.dart。先移植 FlowDisplay.kt 的 FlowField、FlowPresentation、FlowDelayTone 及解析逻辑。capsule 允许图标，展开区按 order 和 visible 去重过滤，标题去控制字符并限制 32 个码点。FlowDisplayStore 把 Gson 配置写入 flow_display 的 notification 键，通过 StateFlow 分发配置、预览和临时反馈。AppPlugin 的 com.follow.clash/app 接收 flowDisplayGet、flowDisplaySet，返回 settings 和 API 36 能力。com.follow.clash/flowPreview 为 EventChannel，传 values、compactValues、delayTone。沿用取消监听、解绑和失败回退。只移植功能控件和七种 ARB 消息，用新版主题与组件承载。
2. 旧 ServiceStateMachine 用 SharedState 填充 NotificationParams，经 ServiceConfig.notificationParams → ServiceModules → NotificationModule。前台服务先 startForeground，VpnService 就绪经 vpnConnected 上报，连接后每 6 秒及状态变化时取样，组合实时配置和反馈，去重后发布。普通代理只展示速率。全量和仅代理各持一个 NotificationUsage，首样本建基线，分别累加上下行差值，回绕按新值，空值及负数无效，溢出饱和。时长用 elapsedRealtime。直接复用纯算法、Traffic 格式化和测试。
3. 新版从 android/core/src/main/java/com/follow/clash/core/Traffic.kt 的 CoreClient.watchTraffic 接入。当前 traffic.watch 以 1000 ms、onlyProxy、changesOnly 订阅，Kotlin 只取 up/down。对照 lib/core/api/dto.dart 的 TrafficSample 补取 totalUp/totalDown，先验证仅总量变化时的推送条件。重连或切换统计口径要重新取快照，不能用速率积分。android/service/src/main/java/com/follow/clash/service/TrafficMeter.kt 已实现关闭订阅、丢失重试与文本去重。保留新版 NotificationModule 熄屏停止和解锁恢复，恢复时用累计快照补差。优先复用订阅，不加后台轮询。
4. 旧 Core.getTraffic/getTotalTraffic → Mobile → core/mobile/mobile.go → core/lib.go → core/connection.go → statistic.DefaultManager.NowTraffic/TotalTraffic。另一路 core/hooks.go 登记 tracker，request_traffic.go 每秒按 ID 报 upload/download 变化，关闭尾报最多重试五次，关联 message.go 和 protocol.go。这是请求列表数据，不能用作通知总量。新版逐连接使用 connection.watch。
5. 旧 Core.getNotificationRoute 经 Mobile 到 notification_route_android.go，配置锁忙时无结果。直连返回 direct，全局从 GLOBAL 解析，规则模式排除禁用和直连拒绝目标，多目标或无目标显示 rules。notification_route.go 跟随 Selector、URLTest、Fallback，防环，负载均衡与 Relay 显示 strategy。输出 kind/group/node/delay，过滤 URL、控制字符和超长标签。只用 15 分钟内的有效历史值，1–119 ms 快，120–200 ms 中，超过 200 ms 慢。新版按 CoreClient.snapshot/watch 和 proxy.watch 的快照与增量维护选择链，复用 proxy.definition、proxy.select 和既有测速历史。检查模式、规则归属和历史时间是否齐全，缺字段时明确未知或规则分流，禁止把第一个节点当当前出口。必要时再评审 Concord 只读接口。Go 测试转为等价输入输出用例。
6. 旧断开按钮为不可变显式 PendingIntent → 私有 NotificationStopReceiver → 校验包名.notification.STOP → goAsync 与 8 秒等待 → ServiceState.handleStopAction。更换节点为包名.notification.PROXIES → MainActivity → LinkPlugin → monexflow://open-proxies → lib/common/link.dart → application.dart 打开节点页，并不直接随机切换。移植时区分内部动作和外部订阅，保留冷启动排队与单次消费。API 36 检查 POST_PROMOTED_NOTIFICATIONS、canPostPromotedNotifications 和 hasPromotableCharacteristics，失败退普通通知。保留公开版本脱敏、POST_NOTIFICATIONS、前台 specialUse、VPN 绑定和图标颜色资源。ROM 是否显示流体云须实测。

## 第二阶段二　磁贴与状态一致性

旧 TileService 监听 ServiceState.runState，STARTING/STOPPING 禁点，API 29 起显示四态副标题。点击用 QuickAction.TOGGLE 和 QuickActionActivity 收起面板，API 34 起使用 PendingIntent，停止监听取消协程。Activity 将意图交给 ServiceState。旧 MainActivity 注册 TilePlugin，ServiceStateHost 的 TileGateway 经 com.follow.clash/tile 的 start 交给 tile.dart、tile_manager.dart 和 setupAction.setRunning；已连接时跳过。新版已有 TileService、BIND_QUICK_SETTINGS_TILE、QuickActionActivity、ServiceState.handleToggleAction 和服务观察链，已无独立 TilePlugin、TileManager。复用旧标签、副标题、过渡态保护与测试意图，保留新版 Dispatchers.Main 避免锁内调用系统。只有确认现有通道无法表达事件时才适配旧桥。验证冷启动、权限拒绝、连续点击、断开与磁贴竞态、进程重连和系统撤权。

## 第三阶段　智能连接

1. 移植 SmartConnectSettings、SmartConnectCycle 和 SmartConnectBridge，保留 smart_connect 中 enabled、packages、seconds、noticeAcknowledged。默认 30 秒，-1 永不断开，0 立即，最大 31536000 秒。smart_connect.dart 通过 AppPlugin 的 smartConnectGet、smartConnectSet、smartConnectApps、smartConnectAccessibility、smartConnectPermissions 读写及打开系统设置。桥查询 MAIN/LAUNCHER，排除自身并去重，检查应用可见性 QUERY_ALL_PACKAGES 和厂商 GET_INSTALLED_APPS。Settings.Secure 与服务 running 流区分 disabled、running、unavailable，smartConnectServiceChanged 触发刷新。VpnService.prepare 只检查授权，自动启动不得拉起授权窗口。保留首次披露、选择列表和生命周期刷新。
2. 合入旧 Manifest 的受 BIND_ACCESSIBILITY_SERVICE 保护的服务及元数据，资源为 smart_connect_accessibility.xml 和中英文 smart_connect.xml。只监听 typeWindowStateChanged，80 ms，不读取窗口内容。SmartConnectService 验证 Activity，排除系统界面、权限和安装器。命中立即 ENTER，离开延迟 300 ms 确认，目标间切换去重，熄屏重新判断。设置监听处理禁用和改时，释放 receiver、监听和协程。
3. 旧 requestAutomaticStart 返回 token 和结果，成功才 reportAutomaticStart。RunIntentArbiter 的引用身份和 requestIfCurrent CAS 确保 stopAutomaticRun 只停止自有会话。新 common 已有同名类但方法不同，按新版 revision 和锁补齐所有权比较，手动、磁贴、重入、系统撤权和重启使过期回调失效。旧 ServicePlugin.notifyAutomaticStart → automaticStarted → service.dart → AndroidManager → SetupAction.adoptAutomaticRun 仅认领运行时间。新版用服务观察回报对齐，避免重复启动。
4. 复用 FlowFeedbackTimeline、FlowTiming、AutomaticDisconnect。在 uptimeMillis 截止时间上调度，临时提醒由 showTemporaryDisplay 返回句柄并在 finally 关闭。成功帧 1 秒，末 10 秒向上取整倒计时，停止优先，过期 owner 不得覆盖新帧。连接与断开用 flow_connected_check 和 flow_disconnected，临时断开通知 ID 34。旧源码能确认通知反馈和 UI 状态认领，未确认有独立可直接复用的连接成功动画组件。第三阶段先核对实际动画触发点，不移植旧首页。
5. 先跑纯模型和状态机测试，再测 Dart 选择、预览、链接、磁贴，最后用真机做无障碍断连、切后台、锁屏、手动接管、延时重入和 ROM 降级。旧 FlowDisplayTest、NotificationUsageTest、TrafficTest 优先原样复用，FlowFeedbackTest、RunIntentArbiterTest 对齐 token。ServiceStateMachineTest 的 automaticRunCanOnlyStopItsOwnSession 和 automaticRunDoesNotPromptForVpnPermission 必须保留。旧 Tile 和 ServicePlugin 测试迁移断言到新版观察通道，Go 测试只作行为基准。未找到独立 SmartConnectCycle JVM 测试，需要补齐。

## 旧版源码、资源和测试索引

同一路径表示新版也有对应文件，不代表接口或内容相同。生成的多语言 Dart 以 ARB 为准。

| 旧工程相对路径 | 新版同路径 |
|---|---|
| `android/app/build.gradle.kts` | 有 |
| `android/app/src/debug/AndroidManifest.xml` | 有 |
| `android/app/src/main/AndroidManifest.xml` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/Ext.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/MainActivity.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/NotificationStopReceiver.kt` | 无 |
| `android/app/src/main/kotlin/com/follow/clash/QuickActionActivity.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/ServiceBroadcastReceiver.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/ServiceController.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/ServiceState.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/ServiceStateHost.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/ServiceStateMachine.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/SmartConnectBridge.kt` | 无 |
| `android/app/src/main/kotlin/com/follow/clash/SmartConnectCycle.kt` | 无 |
| `android/app/src/main/kotlin/com/follow/clash/SmartConnectService.kt` | 无 |
| `android/app/src/main/kotlin/com/follow/clash/SmartConnectSettings.kt` | 无 |
| `android/app/src/main/kotlin/com/follow/clash/TileService.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/models/State.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/plugins/AppPlugin.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/plugins/LinkPlugin.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/plugins/ServicePlugin.kt` | 有 |
| `android/app/src/main/kotlin/com/follow/clash/plugins/TilePlugin.kt` | 无 |
| `android/app/src/main/res/drawable-nodpi/monex_flow_foreground.png` | 有 |
| `android/app/src/main/res/drawable-nodpi/monex_flow_monochrome.png` | 无 |
| `android/app/src/main/res/drawable-nodpi/monex_flow_themed.png` | 有 |
| `android/app/src/main/res/drawable/monex_flow_background.xml` | 有 |
| `android/app/src/main/res/values-zh/smart_connect.xml` | 无 |
| `android/app/src/main/res/values/smart_connect.xml` | 无 |
| `android/app/src/main/res/xml/smart_connect_accessibility.xml` | 无 |
| `android/build.gradle.kts` | 有 |
| `android/common/build.gradle.kts` | 有 |
| `android/common/src/main/AndroidManifest.xml` | 有 |
| `android/common/src/main/java/com/follow/clash/common/BroadcastLease.kt` | 有 |
| `android/common/src/main/java/com/follow/clash/common/Components.kt` | 有 |
| `android/common/src/main/java/com/follow/clash/common/Enums.kt` | 有 |
| `android/common/src/main/java/com/follow/clash/common/Ext.kt` | 有 |
| `android/common/src/main/java/com/follow/clash/common/GlobalState.kt` | 有 |
| `android/common/src/main/java/com/follow/clash/common/RunIntentArbiter.kt` | 有 |
| `android/common/src/main/res/values-zh/monex_flow_strings.xml` | 无 |
| `android/common/src/main/res/values/monex_flow_strings.xml` | 无 |
| `android/core/build.gradle.kts` | 有 |
| `android/core/src/main/AndroidManifest.xml` | 有 |
| `android/core/src/main/java/com/follow/clash/core/Core.kt` | 有 |
| `android/service/build.gradle.kts` | 有 |
| `android/service/src/main/AndroidManifest.xml` | 有 |
| `android/service/src/main/java/com/follow/clash/service/FlowDisplayStore.kt` | 无 |
| `android/service/src/main/java/com/follow/clash/service/ProxyService.kt` | 有 |
| `android/service/src/main/java/com/follow/clash/service/ServiceConfig.kt` | 有 |
| `android/service/src/main/java/com/follow/clash/service/VpnService.kt` | 有 |
| `android/service/src/main/java/com/follow/clash/service/models/FlowDisplay.kt` | 无 |
| `android/service/src/main/java/com/follow/clash/service/models/FlowFeedback.kt` | 无 |
| `android/service/src/main/java/com/follow/clash/service/models/NotificationParams.kt` | 有 |
| `android/service/src/main/java/com/follow/clash/service/models/NotificationUsage.kt` | 无 |
| `android/service/src/main/java/com/follow/clash/service/models/Traffic.kt` | 有 |
| `android/service/src/main/java/com/follow/clash/service/models/VpnOptions.kt` | 有 |
| `android/service/src/main/java/com/follow/clash/service/modules/NotificationModule.kt` | 有 |
| `android/service/src/main/java/com/follow/clash/service/modules/ServiceModules.kt` | 有 |
| `android/service/src/main/res/drawable-nodpi/monex_flow_monochrome.png` | 有 |
| `android/service/src/main/res/drawable/flow_connected_check.xml` | 无 |
| `android/service/src/main/res/drawable/flow_disconnected.xml` | 无 |
| `android/service/src/main/res/values-night/flow_colors.xml` | 无 |
| `android/service/src/main/res/values-zh/monex_flow_strings.xml` | 无 |
| `android/service/src/main/res/values/flow_colors.xml` | 无 |
| `android/service/src/main/res/values/monex_flow_strings.xml` | 无 |
| `android/tests/app/ServiceStateMachineTest.kt` | 有 |
| `android/tests/app/SharedStateTest.kt` | 有 |
| `android/tests/common/RunIntentArbiterTest.kt` | 有 |
| `android/tests/service/FlowDisplayTest.kt` | 无 |
| `android/tests/service/FlowFeedbackTest.kt` | 无 |
| `android/tests/service/NotificationUsageTest.kt` | 无 |
| `android/tests/service/ServiceConfigTest.kt` | 有 |
| `android/tests/service/TrafficTest.kt` | 有 |
| `android/tests/service/VpnOptionsTest.kt` | 有 |
| `arb/intl_en.arb` | 有 |
| `arb/intl_es.arb` | 有 |
| `arb/intl_fr.arb` | 有 |
| `arb/intl_ja.arb` | 有 |
| `arb/intl_ko.arb` | 有 |
| `arb/intl_ru.arb` | 有 |
| `arb/intl_zh.arb` | 有 |
| `core/Clash.Meta/go.mod` | 无 |
| `core/config.go` | 无 |
| `core/connection.go` | 无 |
| `core/connection_test.go` | 无 |
| `core/go.mod` | 无 |
| `core/hooks.go` | 无 |
| `core/lib.go` | 无 |
| `core/message.go` | 无 |
| `core/message_test.go` | 无 |
| `core/method.go` | 无 |
| `core/mobile/mobile.go` | 无 |
| `core/notification_route.go` | 无 |
| `core/notification_route_android.go` | 无 |
| `core/notification_route_test.go` | 无 |
| `core/protocol.go` | 无 |
| `core/request_traffic.go` | 无 |
| `core/request_traffic_test.go` | 无 |
| `lib/application.dart` | 有 |
| `lib/common/constant.dart` | 有 |
| `lib/common/link.dart` | 有 |
| `lib/common/preferences.dart` | 有 |
| `lib/common/protocol.dart` | 有 |
| `lib/manager/android_manager.dart` | 有 |
| `lib/manager/tile_manager.dart` | 无 |
| `lib/models/common.dart` | 有 |
| `lib/models/config.dart` | 有 |
| `lib/plugins/app.dart` | 有 |
| `lib/plugins/service.dart` | 有 |
| `lib/plugins/tile.dart` | 无 |
| `lib/providers/actions/setup.dart` | 有 |
| `lib/providers/state/system.dart` | 有 |
| `lib/views/config/general.dart` | 有 |
| `lib/views/flow_display.dart` | 无 |
| `lib/views/smart_connect.dart` | 无 |
| `lib/views/tools.dart` | 有 |
| `lib/widgets/flow_display_preview.dart` | 无 |
| `pubspec.yaml` | 有 |
| `test/application_test.dart` | 有 |
| `test/common/link_test.dart` | 有 |
| `test/manager/android_manager_test.dart` | 有 |
| `test/manager/tile_manager_test.dart` | 无 |
| `test/plugins/app_test.dart` | 有 |
| `test/plugins/service_test.dart` | 有 |
| `test/plugins/tile_test.dart` | 无 |
| `test/providers/state_derived_test.dart` | 有 |
| `test/views/flow_display_view_test.dart` | 无 |
| `test/views/smart_connect_view_test.dart` | 无 |
| `test/widgets/uncovered_views_test.dart` | 有 |
