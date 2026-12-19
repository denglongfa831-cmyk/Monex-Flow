# MONEX Flow 1.0.0 第一阶段开发总结

作者 MoQiu，目标 Android arm64-v8a。工作分支 monex-stage1 基于官方 v0.9.6 提交 dc3f620159197a3bfeb99f6d70185266d314de42。旧版独立解压，源码不参与新工程构建。

## 已完成

- 正式 applicationId 为 com.moqiu.monexflow，版本 1.0.0+10008。旧源码基数为 7，旧脚本启用 ABI 分包。按 Flutter 3.50.2 规则推算旧 ARM64 为 2007，实际发布值未知。新版本号留出余量，不做 ABI 分包。签名和 .dev 回退结构保留。
- 从旧版原样复制桌面、圆形、TV、自适应、通知单色、启动和内部图标，同时保留高清母版。Android 名称、VPN 会话、磁贴、通知渠道显示名、应用标题与七种语言文案采用 MONEX Flow。保留内部类名、通道、协议、上游归属、通知渠道 ID 和兼容性常量。
- 保留官方布局、主题、动画、代理和数据层。原关于入口改为独立开源协议，展示上游归属、GPL 说明和 Flutter 许可证，保留原图标连点开发者入口。停用启动更新及 Android 原版下载入口，保留订阅和资源更新。公告按指定中文原文使用现有单按钮弹窗，在免责声明、内核初始化和启动记录后显示，仅确认成功才写入 monex.welcome.read。旧版升级后如无这个新标志也会提示一次。
- 恢复旧版订阅 scheme 和 WebDAV 目录大小写。保留上游 Drift 26 → 27 和配置升级逻辑。Concord 与 prism_ui 保持锁定提交，Rust API、Gradle、JNI、TSNet 和打包脚本统一指向 ARM64。未正式移植二、三阶段功能。
- CHANGELOG.md 列出逐文件修改，MIGRATION.md 提供 128 条旧版路径、通信与测试映射，BUILD.md 供 MoMo 接手。

## 实际检查

1. Git 远端标签、HEAD、两个 gitlink 与子模块检出一致。旧 ZIP 通过 unzip 完整性检查，另对 2725 个解压文件逐一比对内容。
2. 通过 git diff --check、Node 对 site/assets/app.js 的语法检查、Tree-sitter 对 39 个变动 Dart、6 个 Kotlin 和 2 个 Gradle Kotlin DSL 文件的语法解析。扫描变动 Dart 的本地路径、原关于页引用，解析 21 个 Android XML、相关 YAML、TOML 与七个 ARB，核对 ARB 键与显示文本及本地化 Dart 中的品牌数量。无 Flutter SDK，本地化输出按 ARB 差异脚本同步，需用 flutter gen-l10n 复核。
3. 源码断言核对正式包名、版本、Manifest 相对类路径、Provider、动态权限、图标资源引用和 ARM64 构建链。23 个图标相关文件与旧版逐字节相同，图片可解码。核对首次公告读写条件及更新入口。对比官方基线，lib/core、数据库、首页、节点、订阅目录、JNI 源码及 pubspec.lock 无差异。未引入旧 core 工程，Concord 自带的兼容性代码、TSNet 和原协议按上游保留。
4. 新增或调整公告存储、链接、许可证、图标、版本身份、导出、WebDAV、更新与打包测试。环境缺 Flutter、Dart、Cargo、Gradle 和 Android 构建链。flutter pub get、flutter analyze --no-fatal-infos 和 flutter test 调用均因找不到 flutter 未启动。没有执行 Gradle、Rust 测试或 APK、AAB 打包。语法检查无法验证类型、插件注册、资源合并和原生链接。

## 待验证及后续

需核对旧 APK 签名、实际版本和新包最终 Manifest，并在有备份的设备上验证旧订阅、规则兼容性、VPN 与通知授权、公告持久化、系统图标裁切、主题和启动竞态。未验证覆盖安装、编译或运行。第二阶段优先复用旧流体云模型与测试，补齐 traffic.watch 的累计字段和 proxy.watch 路由映射，再接磁贴。第三阶段在同一服务状态机中适配智能连接所有权。
