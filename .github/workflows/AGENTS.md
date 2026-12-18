# CI and npm release

- `CI.yml` runs lint and builds the native target matrix through the scripts under `scripts/`. Linux build images install their own toolchains and dependencies. The x64 Linux runner enables QEMU for the LoongArch64 build.
- Each build uploads root-level `node-screenshots.*.node` files as `bindings-<matrix name>`. Keep the upload names, test downloads, and release download pattern aligned. The test job downloads and exercises the built bindings without rebuilding them.
- Windows and macOS run the tests on their runners. Linux tests both GNU on the runner and musl in Alpine. OpenHarmony and LoongArch64 are built in this workflow and have no runtime test jobs.
- Check effective Node versions when editing the test matrix. The current matrix value selects the Alpine image, while host-side tests use the Node 24 setup step.
- Keep publishing gated on version-tag pushes and successful lint and binding tests. Publishing creates the platform package directories, downloads and stages all binding artifacts with NAPI-RS, publishes with npm provenance, and then publishes the GitHub release.
- When adding or renaming a target, review `package.json`, the platform scripts, Cargo target settings, loader resolution, artifact handoff, and the platform tables in both READMEs.

## Changes to test and release wiring

For changes to artifact names or paths, verify all three consumers together: the build upload, the test download, and NAPI-RS npm staging. Preserve the publish trigger and its lint and test dependencies unless the change explicitly calls for a different release policy. When changing test coverage, verify the Node version and architecture each runner or container actually uses.
