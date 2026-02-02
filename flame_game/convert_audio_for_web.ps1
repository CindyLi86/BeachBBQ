# Audio Conversion Script for Flutter Web Compatibility
# This script converts MP3 files to web-compatible CBR format using FFmpeg
# 
# Prerequisites: FFmpeg must be installed and in your PATH
# Download FFmpeg from: https://ffmpeg.org/download.html

$sourceFolder = "SFX"
$outputFolder = "SFX_WEB"

Write-Host "=== Audio Conversion for Flutter Web ===" -ForegroundColor Cyan
Write-Host ""

# Check if FFmpeg is installed
try {
    $ffmpegVersion = ffmpeg -version 2>&1 | Select-Object -First 1
    Write-Host "✓ FFmpeg found: $ffmpegVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ FFmpeg not found!" -ForegroundColor Red
    Write-Host "  Please install FFmpeg from: https://ffmpeg.org/download.html" -ForegroundColor Yellow
    Write-Host "  Or use online converter: https://cloudconvert.com/mp3-converter" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Create output folder
if (Test-Path $outputFolder) {
    Write-Host "Removing old output folder..." -ForegroundColor Yellow
    Remove-Item $outputFolder -Recurse -Force
}
New-Item -ItemType Directory -Path $outputFolder | Out-Null

# Get all MP3 files recursively
$mp3Files = Get-ChildItem -Path $sourceFolder -Filter "*.mp3" -Recurse

Write-Host "Found $($mp3Files.Count) MP3 files to convert" -ForegroundColor Cyan
Write-Host ""

$successCount = 0
$failCount = 0

foreach ($file in $mp3Files) {
    # Create relative path structure
    $relativePath = $file.DirectoryName.Replace("$PWD\$sourceFolder", "")
    $outputDir = Join-Path $outputFolder $relativePath
    
    # Create directory if it doesn't exist
    if (-not (Test-Path $outputDir)) {
        New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
    }
    
    $outputFile = Join-Path $outputDir $file.Name
    
    Write-Host "Converting: $($file.Name)" -NoNewline
    
    try {
        # Convert to CBR MP3 at 128kbps (web-compatible)
        $ffmpegArgs = @(
            "-i", $file.FullName,
            "-codec:a", "libmp3lame",
            "-b:a", "128k",
            "-ac", "2",
            "-ar", "44100",
            "-write_xing", "0",  # Disable VBR headers
            "-y",  # Overwrite output files
            $outputFile
        )
        
        $process = Start-Process -FilePath "ffmpeg" -ArgumentList $ffmpegArgs -Wait -NoNewWindow -PassThru -RedirectStandardError "NUL"
        
        if ($process.ExitCode -eq 0) {
            Write-Host " ✓" -ForegroundColor Green
            $successCount++
        } else {
            Write-Host " ✗ (exit code: $($process.ExitCode))" -ForegroundColor Red
            $failCount++
        }
    } catch {
        Write-Host " ✗ (error: $_)" -ForegroundColor Red
        $failCount++
    }
}

Write-Host ""
Write-Host "=== Conversion Complete ===" -ForegroundColor Cyan
Write-Host "Success: $successCount files" -ForegroundColor Green
Write-Host "Failed: $failCount files" -ForegroundColor Red
Write-Host ""

if ($successCount -gt 0) {
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Backup your current SFX folder" -ForegroundColor White
    Write-Host "2. Replace SFX folder with SFX_WEB folder" -ForegroundColor White
    Write-Host "3. Rename SFX_WEB to SFX" -ForegroundColor White
    Write-Host "4. Run: flutter clean" -ForegroundColor White
    Write-Host "5. Run: flutter pub get" -ForegroundColor White
    Write-Host "6. Test your game again" -ForegroundColor White
}

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")



