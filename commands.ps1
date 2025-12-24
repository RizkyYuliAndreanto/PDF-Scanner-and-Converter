# R-Scanner - Quick Commands

# 1. DEVELOPMENT
Write-Host "=== R-SCANNER DEVELOPMENT COMMANDS ===" -ForegroundColor Cyan
Write-Host ""

# Run app
function Run-App {
    Write-Host "🚀 Running R-Scanner..." -ForegroundColor Green
    flutter run
}

# Clean build
function Clean-Build {
    Write-Host "🧹 Cleaning build..." -ForegroundColor Yellow
    flutter clean
    flutter pub get
    Write-Host "✅ Clean complete!" -ForegroundColor Green
}

# Analyze code
function Analyze-Code {
    Write-Host "🔍 Analyzing code..." -ForegroundColor Blue
    flutter analyze
}

# Check devices
function Check-Devices {
    Write-Host "📱 Checking connected devices..." -ForegroundColor Magenta
    flutter devices
}

# Build APK
function Build-APK {
    Write-Host "📦 Building APK Release..." -ForegroundColor Cyan
    flutter build apk --release
    Write-Host "✅ APK saved to: build/app/outputs/flutter-apk/app-release.apk" -ForegroundColor Green
}

# Show menu
function Show-Menu {
    Write-Host ""
    Write-Host "Available Commands:" -ForegroundColor Yellow
    Write-Host "  1. Run-App          - Run aplikasi di device/emulator"
    Write-Host "  2. Clean-Build      - Clean & rebuild dependencies"
    Write-Host "  3. Analyze-Code     - Check code quality"
    Write-Host "  4. Check-Devices    - List available devices"
    Write-Host "  5. Build-APK        - Build release APK"
    Write-Host ""
    Write-Host "Example: Run-App" -ForegroundColor Gray
    Write-Host ""
}

Show-Menu
