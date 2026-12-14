$ErrorActionPreference = 'Stop'

if ($env:OS -ne 'Windows_NT') {
    throw 'This script must run on Windows.'
}

$targets = @(
    'x86_64-pc-windows-msvc'
    'aarch64-pc-windows-msvc'
    'i686-pc-windows-msvc'
)

foreach ($target in $targets) {
    Write-Host "Building Windows target: $target"
    rustup target add $target
    if ($LASTEXITCODE -ne 0) {
        throw "rustup target add failed for $target (exit code $LASTEXITCODE)."
    }

    pnpm build --target $target
    if ($LASTEXITCODE -ne 0) {
        throw "Build failed for $target (exit code $LASTEXITCODE)."
    }
}
