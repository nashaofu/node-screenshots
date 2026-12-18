# Build scripts

- Run platform entry points from the repository root. `macos.sh`, `windows.ps1`, and `ohos.sh` build their target lists through `pnpm build --target <triple>`. Keep the `node-screenshots.*.node` outputs in the repository root for CI artifact collection.
- Keep target lists aligned with `package.json` and the loader's platform and architecture mappings. Check `.cargo/config.toml` and [the CI instructions](../.github/workflows/AGENTS.md) when changing targets or artifact names.
- `ohos.sh` downloads and verifies the SDK before building ARM64, x64, and ARMv7. It replaces the configured SDK version directory under `~/.openharmony-sdk/`. For a single local build with an existing SDK, set `OHOS_SDK_PATH` and use `pnpm build --target <triple>`.
- Keep the Linux container build and test setup described in [linux/AGENTS.md](linux/AGENTS.md).

## Changes to build entry points

Keep `pnpm build --target <triple>` and root-level artifact output compatible with CI. When changing either contract, update the affected build entry points and CI consumers together. Verify the expected artifact filename on an affected target when the required toolchain is available.
