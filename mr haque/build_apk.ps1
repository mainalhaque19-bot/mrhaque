# Staff Khata App - Build Script
# Run this in PowerShell from the project directory

Write-Host "=== Staff Khata App Build Script ===" -ForegroundColor Cyan

# Step 1: Get dependencies
Write-Host "`n[1/4] Getting Flutter dependencies..." -ForegroundColor Yellow
flutter pub get

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: flutter pub get failed!" -ForegroundColor Red
    exit 1
}

# Step 2: Generate Hive adapters (if any)
Write-Host "`n[2/4] Running build_runner..." -ForegroundColor Yellow
flutter pub run build_runner build --delete-conflicting-outputs

# Step 3: Build APK
Write-Host "`n[3/4] Building Release APK..." -ForegroundColor Yellow
flutter build apk --release --target-platform android-arm64

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Build failed!" -ForegroundColor Red
    exit 1
}

# Step 4: Show output location
Write-Host "`n[4/4] Build Complete!" -ForegroundColor Green
$apkPath = "build\app\outputs\flutter-apk\app-release.apk"
if (Test-Path $apkPath) {
    $size = (Get-Item $apkPath).Length / 1MB
    Write-Host "APK Location: $apkPath" -ForegroundColor Green
    Write-Host "APK Size: $([math]::Round($size, 2)) MB" -ForegroundColor Green
} else {
    Write-Host "APK not found at expected location" -ForegroundColor Red
}
