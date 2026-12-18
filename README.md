# 📸 node-screenshots

A native Node.js screenshot library based on [XCap](https://github.com/nashaofu/xcap). Capture monitors and windows and output PNG, JPEG, BMP, or raw RGBA data.

English | [简体中文](README-zh_CN.md)

## Installation

Requires Node.js 20 or later.

```sh
npm install node-screenshots
```

## Supported platforms

| OS          | Targets                                        |
| ----------- | ---------------------------------------------- |
| Windows     | x64, x86, ARM64 (MSVC)                         |
| macOS       | x64, ARM64                                     |
| Linux       | x64 / ARM64 (glibc, musl), LoongArch64 (glibc) |
| OpenHarmony | ARM64, x64, ARMv7                              |

### OpenHarmony

Use `require('node-screenshots')` in an OpenHarmony build of Node.js or in the Electron main process. The OpenHarmony backend supports monitor enumeration and synchronous and asynchronous screen capture. `Window.all()` returns an empty array.

The host app needs screen capture permission for direct display snapshots. The available permission depends on the system API level. Electron apps declare and request permission in their OpenHarmony host app.

To build from source, install the OpenHarmony native SDK and the Rust `aarch64-unknown-linux-ohos` target, set `OHOS_SDK_PATH` to the SDK root containing the `native` directory, and run `pnpm build --target aarch64-unknown-linux-ohos`.

For x64 and ARMv7, use `x86_64-unknown-linux-ohos` or `armv7-unknown-linux-ohos` in both the Rust target installation and the build command. Linux CI builds all three targets with [scripts/ohos.sh](scripts/ohos.sh).

## Examples

### Capture a monitor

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

### Capture a window

```js
const { writeFileSync } = require('node:fs')
const { Window } = require('node-screenshots')

const window = Window.all().find((item) => !item.isMinimized())
if (!window) throw new Error('No non-minimized window found')

writeFileSync('window.png', window.captureImageSync().toPngSync())
```

See [examples](examples/) for more usage examples.

## API

Full typeScript type definition: [index.d.ts](./index.d.ts)

### Monitor

- `static all(): Array<Monitor>`: Get all monitor
- `static fromPoint(x: number, y: number): Monitor | null`: Get a monitor from the specified coordinates
- `captureImageSync(): Image`: Synchronously capture image
- `captureImage(): Promise<Image>`: Asynchronously capture image

### Window

- `static all(): Array<Window>`: Get all window
- `captureImageSync(): Image`: Synchronously capture image
- `captureImage(): Promise<Image>`: Asynchronously capture image

### Image

- `cropSync(x: number, y: number, width: number, height: number): Image`: Synchronously crop image
- `crop(x: number, y: number, width: number, height: number): Promise<Image>`: Asynchronously crop image
- `toPngSync(copyOutputData?: boolean | undefined | null): Buffer`:Synchronously Convert to png
- `toPng(copyOutputData?: boolean | undefined | null): Promise<Buffer>`: Asynchronously Convert to png
- `toJpegSync(copyOutputData?: boolean | undefined | null): Buffer`: Synchronously Convert to jpeg
- `toJpeg(copyOutputData?: boolean | undefined | null): Promise<Buffer>`: Asynchronously Convert to jpeg
- `toBmpSync(copyOutputData?: boolean | undefined | null): Buffer`: Synchronously Convert to bmp
- `toBmp(copyOutputData?: boolean | undefined | null): Promise<Buffer>`: Asynchronously Convert to bmp
- `toRawSync(copyOutputData?: boolean | undefined | null): Buffer`: Synchronously Convert to raw(RGBA data)
- `toRaw(copyOutputData?: boolean | undefined | null): Promise<Buffer>`: Asynchronously Convert to raw(RGBA data)

`Image.width` and `Image.height` are read-only dimensions in pixels. Crop coordinates are in pixels relative to the top-left corner of the image. The output methods accept `copyOutputData` for compatibility and currently use the same buffer conversion for all values.

## Linux runtime dependencies

The native binding needs system libraries for screen capture. The commands below list the runtime library packages installed by this project's Linux CI. Package names can vary by distribution release.

Debian / Ubuntu (GNU binding):

```sh
sudo apt-get install libxcb1 libxrandr2 libdbus-1-3 libpipewire-0.3-0t64 libegl1 libgbm1 libwayland-client0
```

On Debian or Ubuntu releases that package the PipeWire runtime as `libpipewire-0.3-0`, use that package name in place of `libpipewire-0.3-0t64`.

Alpine (musl binding):

```sh
apk add --no-cache libgcc libxcb libxrandr dbus-libs pipewire-libs mesa-egl mesa-gbm wayland-libs-client
```

Screen capture also needs access to a graphical session. For headless X11 tests, CI starts a virtual display with Xvfb and runs Openbox. See [the GNU test script](scripts/linux/test-gnu.sh) and [the musl test script](scripts/linux/test-musl.sh).

## Troubleshooting

- **`Cannot find native binding` on import.** Check that the target environment uses Node.js 20 or later and that its platform, architecture, and Linux libc are supported. Install dependencies on the target platform with optional dependencies enabled. If CI restores dependencies from a cache, check that the cached packages match the target platform, architecture, and libc. Inspect the error's `cause` for details such as a missing platform package or a shared library load failure.
- **The module loads, but enumeration or capture fails.** Check that the process can access the target graphical session and that the host app has screen capture permission. Synchronous capture throws on failure. Asynchronous capture rejects the promise.
- **No monitor or window was found.** `Monitor.fromPoint(x, y)` can return `null`. Use `Monitor.all()` to look for an available monitor. `Window.all()` can return an empty array, so check that a window was selected before calling a capture method.

## Build from source

Install Rust with Cargo and the pnpm version specified in `package.json`. Run these commands from the repository root.

```sh
pnpm install
pnpm build
pnpm check
pnpm test
```

Use `pnpm build:debug` for a debug build. Capture tests need an accessible graphical session and the applicable permissions. See [scripts/windows.ps1](scripts/windows.ps1) for the Windows build matrix and [scripts/linux](scripts/linux/) for Linux build and test scripts.

## Related Repositories

- [xcap](https://github.com/nashaofu/xcap) - XCap is a cross-platform screen capture library written in Rust
