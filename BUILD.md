# MONEX Flow 1.0.0 第一阶段构建交接

供 MoMo 后续使用。本阶段没有运行 APK、AAB 构建命令。下列版本按源码和 CI 读取，未在本机联调。

## 来源

| 项目 | 锁定版本 |
|---|---|
| https://github.com/concord-net/FlClash | v0.9.6，dc3f620159197a3bfeb99f6d70185266d314de42，chore(release): v0.9.6 |
| https://github.com/concord-net/concord | 1a5fa60285bc2a864a5cd539c55a81f13b31eba0 |
| https://github.com/chen08209/prism_ui | be311026e8951345a39a9152559aa924fd9dc021 |

交付 ZIP 自带锁定子模块的构建源码，无需 Git 即可按下方 Flutter 命令构建。请勿用原仓库替换整个目录。在带 gitlink 的开发仓库中可运行下列命令，避免默认 SSH 端口限制。不要加 --remote。

```sh
git -c url.https://github.com/.insteadOf=git@github.com: submodule update --init --recursive
git submodule status --recursive
```

ZIP 不含 Git 元数据和签名。Concord 的第三方测试目录有公开的密码学样例，ZIP 排除了独立的私钥和 PKCS#12 测试文件。它们不参与 Android 构建。若要运行这些上游库自身的测试，可在独立空目录获取原始锁定版本，按需取回测试数据。工作区的原始子模块保持干净。

```sh
git clone --no-checkout https://github.com/concord-net/concord.git concord-reference
git -C concord-reference checkout --detach 1a5fa60285bc2a864a5cd539c55a81f13b31eba0
git clone --no-checkout https://github.com/chen08209/prism_ui.git prism-reference
git -C prism-reference checkout --detach be311026e8951345a39a9152559aa924fd9dc021
```

## 环境

- CI 使用 Flutter 3.50.2。Dart 随 SDK，pubspec 声明 >=3.10.0，锁文件实际要求 >=3.14.0 且 <4.0.0。保留 pubspec.lock、本地插件和生成代码。使用 Flutter SDK 对应的 Android 工具链，禁止随意升级依赖。
- JDK 17、Gradle 9.8.0、Android Gradle Plugin 9.4.1、Kotlin 插件声明 2.4.20，保留内置 Kotlin 和新 DSL。compileSdk / targetSdk 37，应用 minSdk 继续取 flutter.minSdkVersion，核对 Flutter 3.50.2 FlutterExtension.kt 为 24，原生模块 24。NDK r28c 即 28.2.13676358。
- rustup、Cargo、Rust 1.100.0、aarch64-linux-android、Go 1.27.3、NDK clang、libclang、Git。确保 Android SDK、Flutter、Java、Cargo 和真正的 Go 编译器在构建进程可见的路径中。Concord 的工具链文件也列出其他平台工具，这是上游支持范围，实际 Android 产物由 Gradle 指定。
- 需要联网解析 Pub、Maven、Gradle、Rust、Go 依赖。本包不提供离线缓存。设置 ANDROID_HOME、FLUTTER_ROOT、JAVA_HOME，接受 SDK 许可证。以下为 Linux 示例。

```sh
export ANDROID_NDK_HOME="$ANDROID_HOME/ndk/28.2.13676358"
export PATH="$FLUTTER_ROOT/bin:$JAVA_HOME/bin:$HOME/.cargo/bin:$PATH"
sdkmanager "platforms;android-37" "ndk;28.2.13676358"
rustup toolchain install 1.100.0
rustup target add --toolchain 1.100.0 aarch64-linux-android
flutter --version
go version
flutter doctor -v
flutter precache --android
flutter pub get
flutter gen-l10n
flutter analyze --no-fatal-infos
flutter test test/common/preferences_test.dart test/common/link_test.dart test/common/dav_client_test.dart test/common/mitm_export_test.dart test/common/app_update_test.dart test/tool/app_identity_test.dart test/tool/package_test.dart test/tool/release_contract_test.dart test/android_tv_launcher_icon_test.dart test/widgets/uncovered_views_test.dart
```

上游忽略 android/gradlew 和 wrapper JAR。Flutter 工具会补齐，直接调用 Gradle 时可仿照 CI 复制。请保留已有 local.properties 的 SDK 和签名配置。

```sh
if [ ! -f android/gradlew ]; then
  cp -Rn "$FLUTTER_ROOT/bin/cache/artifacts/gradle_wrapper/." android/
  chmod +x android/gradlew
fi
if [ ! -f android/local.properties ]; then
  printf 'flutter.sdk=%s\nsdk.dir=%s\n' "$FLUTTER_ROOT" "$ANDROID_HOME" > android/local.properties
fi
(cd android && ./gradlew :common:testDebugUnitTest :service:testDebugUnitTest :app:testDebugUnitTest :core:testDebugUnitTest -Ptarget-platform=android-arm64 -x :app:compileFlutterBuildDebug -x :app:copyFlutterAssetsDebug)
```

## 供后续构建使用

正式包要求从受控渠道提供原签名文件 android/app/keystore.jks，并仅在本地 android/local.properties 配置 storePassword、keyAlias、keyPassword。缺任何一项，官方脚本会用 debug 签名和 .dev 后缀，得到 com.moqiu.monexflow.dev。不要把这样的包用于覆盖验证。禁止提交凭据。

```sh
flutter build apk --release --target-platform android-arm64 --build-name 1.0.0 --build-number 10008 --dart-define=APP_ENV=stable
```

默认输出 build/app/outputs/flutter-apk/app-release.apk。不要追加 --split-per-abi。gradle.properties 禁用 Flutter 自动扩充 ABI，app 显式只保留 arm64-v8a，core 遇到其他目标会报错。开发仓库可用 `dart tool/package.dart android --arch arm64 --env stable`，该命令需要 Git 提交历史并产生 env.json。上游工具的发布文件名前缀和站点仍属 FlClash 发布体系，标签 CI 会改写版本码且包含发布动作，本阶段不要触发上游发布流程。ZIP 直接使用前一条 Flutter 命令。

保留 pubspec 的 setup 和 rust_api 构建钩子。android/core/build.gradle.kts 的 cargoCore 用 xtask dist 生成 dist.json，按 core、tsnet 两项及 JNI 输出收集 libconcord.so、libconcord_tsnet.so、libcore_jni.so。plugins/rust_api/hook/build.dart 通过原生资产流程构建 Rust API，rquickjs 的 bindgen 依赖 NDK libclang。不要用旧版 Go Mobile AAR 代替。不要用上游图标生成脚本覆盖本次复用的图层。

用 apkanalyzer manifest 和 apksigner verify --print-certs 核对旧包与新包的最终 ID、versionCode、签名链及 minSdk，列出 lib/ 下 ABI 和所有动态库。先备份旧数据，在独立设备验证覆盖、旧订阅、VPN 授权、深浅色、首次公告、许可证、通知和磁贴。不得因安装冲突直接卸载或清数据。
