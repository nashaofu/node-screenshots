# 📸 node-screenshots

基于 [XCap](https://github.com/nashaofu/xcap) 的 Node.js 原生截图库，支持显示器和窗口截图，可输出 PNG、JPEG、BMP 或原始 RGBA 数据。

[English](README.md) | 简体中文

## 安装

要求 Node.js 20 或更新版本。

```sh
npm install node-screenshots
```

## 支持平台

| 系统        | 构建目标                                       |
| ----------- | ---------------------------------------------- |
| Windows     | x64, x86, ARM64 (MSVC)                         |
| macOS       | x64, ARM64                                     |
| Linux       | x64 / ARM64 (glibc, musl), LoongArch64 (glibc) |
| OpenHarmony | ARM64, x64, ARMv7                              |

### OpenHarmony

在 OpenHarmony 版 Node.js 或 Electron 主进程中使用 `require('node-screenshots')`。OHOS 后端支持显示器枚举、同步和异步屏幕截图。`Window.all()` 返回空数组。

直接截取屏幕需要宿主应用获得屏幕捕获权限，可用权限取决于系统 API 级别。Electron 应用在其 OpenHarmony 宿主应用中声明并申请权限。

从源码构建时，安装 OpenHarmony Native SDK 和 Rust 的 `aarch64-unknown-linux-ohos` 目标，将 `OHOS_SDK_PATH` 指向包含 `native` 目录的 SDK 根目录，再运行 `pnpm build --target aarch64-unknown-linux-ohos`。

构建 x64 或 ARMv7 时，将 Rust target 和构建参数一并改为 `x86_64-unknown-linux-ohos` 或 `armv7-unknown-linux-ohos`。Linux CI 使用 [scripts/ohos.sh](scripts/ohos.sh) 构建这三个目标。

## 示例

### 显示器截图

```js
const { writeFile } = require('node:fs/promises')
const { Monitor } = require('node-screenshots')

async function main() {
  const monitor = Monitor.fromPoint(100, 100) ?? Monitor.all()[0]
  if (!monitor) throw new Error('No monitor found')

  const image = await monitor.captureImage()
  await writeFile('monitor.png', await image.toPng())
}

main().catch((error) => {
  console.error(error)
  process.exitCode = 1
})
```

### 窗口截图

```js
const { writeFileSync } = require('node:fs')
const { Window } = require('node-screenshots')

const window = Window.all().find((item) => !item.isMinimized())
if (!window) throw new Error('No non-minimized window found')

writeFileSync('window.png', window.captureImageSync().toPngSync())
```

更多示例见 [examples](examples/)。

## API

完整的 TypeScript 类型定义：[index.d.ts](./index.d.ts)

### Monitor

- `static all(): Array<Monitor>`：获取所有监视器
- `static fromPoint(x: number, y: number): Monitor | null`：根据指定的坐标获取监视器
- `captureImageSync(): Image`：同步捕获图像
- `captureImage(): Promise<Image>`：异步捕获图像

### Window

- `static all(): Array<Window>`：获取所有窗口
- `captureImageSync(): Image`：同步捕获图像
- `captureImage(): Promise<Image>`：异步捕获图像

### Image

- `cropSync(x: number, y: number, width: number, height: number): Image`：同步裁剪图像
- `crop(x: number, y: number, width: number, height: number): Promise<Image>`：异步裁剪图像
- `toPngSync(copyOutputData?: boolean | undefined | null): Buffer`：同步转换为 PNG 格式
- `toPng(copyOutputData?: boolean | undefined | null): Promise<Buffer>`：异步转换为 PNG 格式
- `toJpegSync(copyOutputData?: boolean | undefined | null): Buffer`：同步转换为 JPEG 格式
- `toJpeg(copyOutputData?: boolean | undefined | null): Promise<Buffer>`：异步转换为 JPEG 格式
- `toBmpSync(copyOutputData?: boolean | undefined | null): Buffer`：同步转换为 BMP 格式
- `toBmp(copyOutputData?: boolean | undefined | null): Promise<Buffer>`：异步转换为 BMP 格式
- `toRawSync(copyOutputData?: boolean | undefined | null): Buffer`：同步转换为原始格式（RGBA 数据）
- `toRaw(copyOutputData?: boolean | undefined | null): Promise<Buffer>`：异步转换为原始格式（RGBA 数据）

`Image.width` 和 `Image.height` 是只读的像素尺寸。裁剪坐标以图像左上角为原点，单位为像素。接口保留 `copyOutputData` 参数，当前实现对所有取值使用相同的 Buffer 转换方式。

## Linux 运行依赖

原生绑定需要系统截图相关的运行库。以下命令列出项目 Linux CI 安装的运行库包，具体包名可能随发行版版本变化。

Debian / Ubuntu（GNU 绑定）：

```sh
sudo apt-get install libxcb1 libxrandr2 libdbus-1-3 libpipewire-0.3-0t64 libegl1 libgbm1 libwayland-client0
```

如果发行版提供的 PipeWire 运行库包名是 `libpipewire-0.3-0`，将命令中的 `libpipewire-0.3-0t64` 替换为该包名。

Alpine（musl 绑定）：

```sh
apk add --no-cache libgcc libxcb libxrandr dbus-libs pipewire-libs mesa-egl mesa-gbm wayland-libs-client
```

截图还需要访问图形会话。CI 在无桌面环境中使用 Xvfb 创建虚拟显示，并运行 Openbox 进行 X11 截图测试。参见 [GNU 测试脚本](scripts/linux/test-gnu.sh)和 [musl 测试脚本](scripts/linux/test-musl.sh)。

## 常见问题

- **加载时提示 `Cannot find native binding`**。先确认目标环境使用 Node.js 20 或更新版本，且平台、架构和 Linux libc 类型在支持范围内。请在目标平台安装依赖，并启用可选依赖。如果 CI 从缓存恢复依赖，确认缓存中的包与目标平台、架构和 libc 匹配。还可以查看异常的 `cause`，定位平台包缺失或本地库加载失败等具体原因。
- **能加载模块，但枚举或截图失败**。检查运行进程是否能访问目标图形会话，以及宿主应用是否有截屏权限。截图失败时，同步方法会抛出异常，异步方法返回的 Promise 会被拒绝。
- **找不到显示器或窗口**。`Monitor.fromPoint(x, y)` 可能返回 `null`，可用 `Monitor.all()` 查找可用显示器。`Window.all()` 可能返回空数组，调用截图方法前先检查是否选中了窗口。

## 从源码构建

安装 Rust（含 Cargo）及 `package.json` 指定版本的 pnpm，在仓库根目录运行以下命令。

```sh
pnpm install
pnpm build
pnpm check
pnpm test
```

使用 `pnpm build:debug` 构建调试版本。截图测试需要可捕获的图形会话和对应权限。Windows 多架构构建见 [scripts/windows.ps1](scripts/windows.ps1)，Linux 各目标的构建和测试脚本见 [scripts/linux](scripts/linux/)。

## 相关仓库

- [xcap](https://github.com/nashaofu/xcap) - XCap 是一个使用 Rust 编写的跨平台的屏幕捕获库
