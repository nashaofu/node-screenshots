$ErrorActionPreference = 'Stop'

if (-not $env:OHOS_SDK_PATH) {
    throw 'Set OHOS_SDK_PATH to the OpenHarmony SDK root containing the native directory.'
}

$native = Join-Path (Resolve-Path -LiteralPath $env:OHOS_SDK_PATH).Path 'native'
$clang = Join-Path $native 'llvm/bin/clang.exe'
$sysroot = Join-Path $native 'sysroot'
if (-not (Test-Path -LiteralPath $clang -PathType Leaf) -or
    -not (Test-Path -LiteralPath $sysroot -PathType Container)) {
    throw "The SDK is missing clang.exe or the sysroot under $native."
}

$oldLinker = $env:CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_LINKER
$oldEncodedFlags = $env:CARGO_ENCODED_RUSTFLAGS
# Cargo's encoded flags keep an SDK path with spaces in a single argument.
$separator = [char]31
$rustFlags = if ($null -ne $oldEncodedFlags) {
    $oldEncodedFlags -split $separator
} elseif ($env:RUSTFLAGS) {
    $env:RUSTFLAGS -split '\s+'
} elseif ($env:CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_RUSTFLAGS) {
    $env:CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_RUSTFLAGS -split '\s+'
} elseif ($env:CARGO_BUILD_RUSTFLAGS) {
    $env:CARGO_BUILD_RUSTFLAGS -split '\s+'
}
$rustFlags = @($rustFlags | Where-Object { $_ })
$rustFlags += @('-C', 'link-arg=--target=aarch64-linux-ohos', '-C', "link-arg=--sysroot=$sysroot")

Push-Location (Join-Path $PSScriptRoot '..')
try {
    $env:CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_LINKER = $clang
    $env:CARGO_ENCODED_RUSTFLAGS = $rustFlags -join $separator
    & yarn build --target aarch64-unknown-linux-ohos @args
    $buildExitCode = $LASTEXITCODE
} finally {
    $env:CARGO_TARGET_AARCH64_UNKNOWN_LINUX_OHOS_LINKER = $oldLinker
    $env:CARGO_ENCODED_RUSTFLAGS = $oldEncodedFlags
    Pop-Location
}
exit $buildExitCode
