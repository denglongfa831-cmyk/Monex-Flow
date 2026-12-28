<div align="center">

<img src="assets/images/icon.png" alt="Monex Flow" width="88">

# Monex Flow

一款简洁、美观、流畅的 Android 代理客户端。

[English](README.md) · **简体中文**

</div>

> Monex Flow 基于 [FlClash](https://github.com/chen08209/FlClash) 二次开发，在其基础上重做了界面设计、交互动效与日常使用体验，并加入了多项针对国内使用习惯的专属功能。

## 为什么做 Monex Flow

很多代理客户端功能强大，但界面粗糙、操作繁琐，日常使用总差一口气。Monex Flow 的目标很简单：**好看、好用、顺手**。

- 界面采用仿 iOS 风格的圆润设计，卡片、圆角、动效都向 iOS 的细腻感看齐，打开应用的第一眼就舒服。
- 针对 **Android 17 与 ColorOS 17** 做了专门适配优化，在一加、OPPO 等机型上运行更稳定，系统层面的小毛病尽量提前处理好。
- 日常高频操作尽量一步到位：连接、切换节点、看流量，不用在多层菜单里翻找。

## 专属功能

- **智能连接**：自动判断网络状态，帮你选好合适的连接方式，少手动折腾。
- **自定义流体云**：连接状态以流体云形式实时显示，样式可自定义，抬眼就能看到当前状态。
- **实时流量显示**：上传、下载速率实时呈现，跑没跑流量一目了然。
- **系统快捷开关**：下拉通知栏即可一键开关代理，不用每次都打开应用。

## 核心能力

- **mihomo (Clash.Meta) 内核**：规则分流、代理组、延迟测试、系统代理与 TUN 模式，该有的都有。
- **配置管理**：通过订阅链接或文件导入配置，内置编辑器，支持覆写脚本以及自定义规则、代理和代理组。
- **实时查看**：连接、请求、DNS 查询和日志，随时掌握网络在干什么。
- **备份与恢复**：支持 WebDAV 或本地文件，换机、重装都不丢配置。
- **开源无广告**：代码公开，没有广告，没有多余的打扰。

## 下载

前往 [Releases](../../releases) 页面下载最新版 APK（arm64，适用于绝大多数安卓手机），安装即可使用。

## 从源码构建

需要 [Flutter](https://docs.flutter.dev/get-started/install) 环境：

```bash
git clone https://github.com/denglongfa831-cmyk/Monex-Flow.git
cd Monex-Flow
flutter pub get
flutter build apk --release
```

## 开发者

MoQiu

## 致谢

- 上游项目与 [mihomo / Clash.Meta](https://github.com/MetaCubeX/mihomo) 内核的开发者们

## 开源协议

GPL-3.0，详见 [LICENSE](LICENSE)。
