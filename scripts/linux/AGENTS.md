# Linux builds and tests

- Use `bash scripts/linux/build.sh <target>...` on the host. It validates all targets before launching Docker and mounts the repository at `/build`. Each image runs the matching target script with `sh`.
- Keep the build environments aligned with the target ABI. GNU x64 and ARM64 use Debian Bullseye, musl x64 and ARM64 use Alpine, and LoongArch64 uses its Debian Trixie image via QEMU on the CI x64 runner.
- Put behavior shared by x64 and ARM64 builds in the corresponding GNU or musl common script. LoongArch64 has its own dependency and toolchain setup. Keep frozen lockfile installs and scope the musl Rust compiler wrapper's CRT override to build scripts and procedural macros.
- Test the GNU binding on the Linux runner and the musl binding inside the Alpine container. Preserve the Xvfb and Openbox setup and wait for the X11 window list before running capture tests.

## Changes to Linux targets

For changes to target dispatch, images, or linker settings, verify the affected target in its configured container when available. For changes shared by GNU and musl, check both variants. Keep target scripts compatible with the shell used to invoke them, and preserve the window-manager readiness check when editing the capture test setup.
