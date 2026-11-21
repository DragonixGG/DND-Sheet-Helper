# Compila el APK con la version sacada de Git y lo deja en dist\ con un nombre claro.
#   .\build.ps1            -> APK arm64 (para el movil)
#   .\build.ps1 -Universal -> APK universal (todas las arquitecturas)
# Version: "mayor.menor" de pubspec.yaml + numero de commits (ej. 0.2.7).
# Si hay cambios sin commit, el codigo de Git lleva "-mod".
# La ruta del proyecto tiene una "o" con tilde que rompe el compilador de Dart,
# por eso se compila desde una unidad temporal P: (subst).
param([switch]$Universal)
$ErrorActionPreference = 'Stop'

$git = 'C:\Program Files\Git\cmd\git.exe'
$flutter = 'C:\src\flutter\bin\flutter.bat'
$root = $PSScriptRoot
$projName = Split-Path $root -Leaf
$parent = Split-Path $root -Parent

$count = (& $git -C $root rev-list --count HEAD).Trim()
$sha = (& $git -C $root rev-parse --short HEAD).Trim()
if (& $git -C $root status --porcelain) { $sha = "$sha-mod" }

$pub = Get-Content (Join-Path $root 'pubspec.yaml') | Where-Object { $_ -match '^version:' } | Select-Object -First 1
if ($pub -notmatch 'version:\s*(\d+)\.(\d+)') { throw 'No se encontro la version en pubspec.yaml' }
$name = "$($Matches[1]).$($Matches[2]).$count"
Write-Host "Version $name ($sha)" -ForegroundColor Cyan

$drive = 'P:'
if (Test-Path "$drive\") { subst $drive /D }
subst $drive $parent
try {
    Push-Location "$drive\$projName"
    $fargs = @('build', 'apk', '--release', "--build-name=$name", "--build-number=$count",
        "--dart-define=APP_VERSION=$name", "--dart-define=GIT_SHA=$sha")
    if (-not $Universal) { $fargs += '--split-per-abi' }
    & $flutter @fargs
    if ($LASTEXITCODE -ne 0) { throw "flutter build fallo ($LASTEXITCODE)" }

    $out = 'build\app\outputs\flutter-apk'
    $src = if ($Universal) { "$out\app-release.apk" } else { "$out\app-arm64-v8a-release.apk" }
    New-Item -ItemType Directory -Force 'dist' | Out-Null
    $dest = "dist\dnd-sheet-helper-$name-$sha.apk"
    Copy-Item $src $dest -Force
    Write-Host "APK listo: $root\$dest" -ForegroundColor Green
}
finally {
    Pop-Location
    subst $drive /D
}
