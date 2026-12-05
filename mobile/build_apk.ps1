# Clean Release APK Build Script for ClearPath Mobile (handles parenthesized workspace paths via subst)
$ErrorActionPreference = 'Continue'

$mobileDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$usedDrives = (Get-PSDrive -PSProvider FileSystem).Name
$drv = @('M','P','Q','R','T','W','X','Y','Z') | Where-Object { $_ -notin $usedDrives } | Select-Object -First 1

if (-not $drv) {
    throw "No free drive letter available for temporary virtual mount."
}

Write-Host "Running flutter analyze and flutter test in $mobileDir..."
Set-Location $mobileDir
flutter analyze
if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed" }

flutter test --timeout 15s
if ($LASTEXITCODE -ne 0) { throw "flutter test failed" }

Write-Host "Mounting $mobileDir -> ${drv}: for Gradle APK build"
subst "${drv}:" "$mobileDir"

try {
    $env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
    $env:ANDROID_SDK_ROOT = "$env:LOCALAPPDATA\Android\Sdk"
    if (Test-Path "C:\Program Files\Android\Android Studio\jbr") {
        $env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
    }

    Set-Location "${drv}:\"
    flutter build apk --release
    if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed" }

    $apk = Get-Item "$mobileDir\build\app\outputs\flutter-apk\app-release.apk"
    Write-Host "Built APK: $($apk.FullName) ($([math]::Round($apk.Length / 1MB, 2)) MB)"
}
finally {
    Set-Location $mobileDir
    subst "${drv}:" /D
}
