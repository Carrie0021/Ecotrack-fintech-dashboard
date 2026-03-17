# 🌍 EcoTrack Fintech Dashboard 

## 🇺🇸 English
A high-performance, real-time Flutter dashboard tailored for **Green Finance (ESG) monitoring**. 
This project demonstrates the ability to handle **high-frequency IoT data streams (e.g., MQTT/WebSocket)** and transform them into **immutable physical asset operation reports** to assist banks in making critical **green credit and ESG investment decisions**.

### ✨ Key Features
- **Real-Time Data Streaming:** Uses `mqtt_client` to connect to a live public HiveMQ broker, ingesting real IoT data (Energy Consumption & Carbon Emission) at extremely high frequency (200ms intervals).
- **High-Performance Rendering:** 
  - Achieves `O(1)` time complexity for data queuing using Dart's `dart:collection` `Queue` instead of standard `List`.
  - Implements **Local Rebuilds** via `ValueNotifier` and `ValueListenableBuilder` to isolate UI updates and avoid expensive full-screen `setState` calls.
  - Leverages **`RepaintBoundary`** to decouple the fast-updating charts (composited textures) from static summary cards, completely eliminating unnecessary GPU layer redraws and CPU overhead.
- **Premium Glassmorphic UI:** Features a sleek dark mode design with modern tech typography (Google Fonts) suitable for financial-grade monitoring dashboards.
- **Cross-Platform:** Built natively with Flutter to deploy across Web, Desktop, and Mobile.

### 🚀 Getting Started

To see the live real-time chart in action, you need to run both the IoT hardware simulator and the dashboard:

**1. Start the IoT Data Publisher (Simulator)**
Open a terminal and run the publisher script. This will start sending randomized high-frequency data to the public MQTT broker.
```bash
dart scripts/mqtt_publisher.dart
```

**2. Start the Dashboard**
Open a new terminal and run the Flutter app.
```bash
flutter pub get
flutter run
```

---

## 🇨🇳 中文
一款专为 **绿色金融 (ESG) 监控** 打造的高性能、实时 Flutter 仪表盘应用。
本项目直观展示了对 **高频物联网 (IoT, 如 MQTT/WebSocket) 持续性数据流** 的处理能力，并将其转化为 **不可篡改的实物资产运行报告**，从而辅助银行及金融机构进行关键的 **绿色信贷与 ESG 投资决策**。

### ✨ 核心亮点
- **真实的实时高频物联网通信：** 彻底摒弃本地模拟，通过集成 `mqtt_client` 接入真实的 HiveMQ 公共 Broker。支持以 200ms 的极高频吞吐真实接收云端下发的数据流（能源消耗与碳排放追踪）。
- **极致的渲染性能优化：**
  - 使用 Dart 底层的 `Queue` 链表数据结构替代传统的 `List` 数组，将核心数据的压入与剔除时间复杂度从 `O(N)` 降至并稳定在 **`O(1)`**。
  - 彻底抛弃全局 `setState`，使用 `ValueNotifier` 结合 `ValueListenableBuilder` 实现了 Element 树级别的 **局部重绘 (Local Rebuilds)**。
  - 加入深度的 **`RepaintBoundary` (图层隔离引擎)**，将极高频刷新的图表区与静态的仪表卡片区在 RenderTexture 层进行物理隔离。将 GPU 显存成本转化为零延迟收益，完全阻断了不必要的主线程光栅化渲染 (Rasterization) 开销。
- **高级数据可视化 UI：** 采用深色系、具有科技感和金融严谨性的 Glassmorphic 拟物玻璃风格，完美契合高端数据监控大屏场景。
- **全平台支持：** 一套代码，原生编译到 Web、桌面端和移动端。

### 🚀 运行项目

为了看到震撼的实时高频数据流，你需要同时启动“硬件传感器模拟器”和“监控大屏”：

**第一步：启动 IoT 数据发送端 (硬件模拟器)**
打开一个终端，运行以下脚本。这将以极高的频率向公网 MQTT 服务器发送数据：
```bash
dart scripts/mqtt_publisher.dart
```

**第二步：启动监控大屏 (Flutter 端)**
打开一个新的终端，运行大屏项目：
```bash
flutter pub get
flutter run
```

### 💼 业务应用场景 (Business Value)
*   **对于银行/信贷机构**：提供企业或物理资产底层真实能耗及碳排放的“秒级不可篡改”实时追踪数据，打破绿色金融中的“数据漂白”难题。
*   **对于 IoT/工业互联**：展示了系统从底层总线平滑承接海量数据点，再到前端无卡顿渲染极值曲线的硬实力。
