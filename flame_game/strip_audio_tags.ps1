# ============================================================
# Strip Corrupted ID3 Tags from MP3 Files
# This fixes the Web Audio API playback issues
# ============================================================

Write-Host "=== Audio Metadata Tag Stripper ===" -ForegroundColor Cyan
Write-Host ""

# Find FFmpeg
$ffmpegPath = $null

# Check common installation locations
$possiblePaths = @(
    "ffmpeg",
    "C:\ffmpeg\bin\ffmpeg.exe",
    "C:\Program Files\ffmpeg\bin\ffmpeg.exe",
    "$env:USERPROFILE\ffmpeg\bin\ffmpeg.exe",
    "$env:LOCALAPPDATA\ffmpeg\bin\ffmpeg.exe"
)

foreach ($path in $possiblePaths) {
    try {
        $testResult = & $path -version 2>&1
        if ($?) {
            $ffmpegPath = $path
            Write-Host "Found FFmpeg at: $path" -ForegroundColor Green
            break
        }
    } catch {
        continue
    }
}

if (-not $ffmpegPath) {
    Write-Host "FFmpeg not found automatically" -ForegroundColor Red
    Write-Host ""
    $manualPath = Read-Host "Enter the full path to ffmpeg.exe (or press Enter to exit)"
    
    if ([string]::IsNullOrWhiteSpace($manualPath)) {
        Write-Host "Exiting..." -ForegroundColor Yellow
        exit 1
    }
    
    if (Test-Path $manualPath) {
        $ffmpegPath = $manualPath
        Write-Host "Using FFmpeg at: $ffmpegPath" -ForegroundColor Green
    } else {
        Write-Host "Path not found: $manualPath" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# Define source folder
$sfxFolder = "SFX"

if (-not (Test-Path $sfxFolder)) {
    Write-Host "SFX folder not found!" -ForegroundColor Red
    Write-Host "Make sure you run this script from: D:\BeachBBQ\flame_game\" -ForegroundColor Yellow
    exit 1
}

# Create backup folder
$backupFolder = "SFX_BACKUP_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
Write-Host "Creating backup: $backupFolder" -ForegroundColor Cyan
Copy-Item -Path $sfxFolder -Destination $backupFolder -Recurse
Write-Host "Backup created successfully" -ForegroundColor Green
Write-Host ""

# Get all MP3 files
$mp3Files = Get-ChildItem -Path $sfxFolder -Filter "*.mp3" -Recurse

Write-Host "Found $($mp3Files.Count) MP3 files to process" -ForegroundColor Cyan
Write-Host ""

$successCount = 0
$failCount = 0

foreach ($file in $mp3Files) {
    $relativePath = $file.FullName.Replace("$PWD\", "")
    Write-Host "Processing: $relativePath" -NoNewline
    
    # Create temp file
    $tempFile = "$($file.DirectoryName)\temp_$($file.Name)"
    
    try {
        # Strip ID3 tags while keeping audio stream intact (no re-encoding)
        $arguments = "-i `"$($file.FullName)`" -map 0:a -codec:a copy -map_metadata -1 -id3v2_version 0 -y `"$tempFile`""
        
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $ffmpegPath
        $psi.Arguments = $arguments
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        
        $process = New-Object System.Diagnostics.Process
        $process.StartInfo = $psi
        [void]$process.Start()
        $process.WaitForExit()
        
        if ($process.ExitCode -eq 0 -and (Test-Path $tempFile)) {
            # Replace original with cleaned file
            Remove-Item $file.FullName -Force
            Move-Item $tempFile $file.FullName -Force
            Write-Host " SUCCESS" -ForegroundColor Green
            $successCount++
        } else {
            Write-Host " FAILED" -ForegroundColor Red
            if (Test-Path $tempFile) {
                Remove-Item $tempFile -Force
            }
            $failCount++
        }
    } catch {
        Write-Host " ERROR: $_" -ForegroundColor Red
        if (Test-Path $tempFile) {
            Remove-Item $tempFile -Force
        }
        $failCount++
    }
}

Write-Host ""
Write-Host "=== Conversion Complete ===" -ForegroundColor Cyan
Write-Host "Success: $successCount files" -ForegroundColor Green
Write-Host "Failed: $failCount files" -ForegroundColor Red
Write-Host ""

if ($successCount -gt 0) {
    Write-Host "MP3 files have been cleaned!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Your original files are backed up in: $backupFolder" -ForegroundColor White
    Write-Host "2. Test your game on Chrome: flutter run -d chrome" -ForegroundColor White
    Write-Host "3. Audio should now work on web!" -ForegroundColor White
    Write-Host ""
    Write-Host "If audio still does not work, you can restore from backup." -ForegroundColor Gray
}

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
