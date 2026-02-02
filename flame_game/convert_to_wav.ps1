# ============================================================
# Convert MP3 Files to WAV for Universal Web Compatibility
# WAV has 100% support in Web Audio API
# ============================================================

Write-Host "=== MP3 to WAV Converter ===" -ForegroundColor Cyan
Write-Host ""

# Find FFmpeg
$ffmpegPath = "C:\ffmpeg\bin\ffmpeg.exe"

if (-not (Test-Path $ffmpegPath)) {
    Write-Host "FFmpeg not found at: $ffmpegPath" -ForegroundColor Red
    $manualPath = Read-Host "Enter the full path to ffmpeg.exe (or press Enter to exit)"
    
    if ([string]::IsNullOrWhiteSpace($manualPath)) {
        Write-Host "Exiting..." -ForegroundColor Yellow
        exit 1
    }
    
    if (Test-Path $manualPath) {
        $ffmpegPath = $manualPath
    } else {
        Write-Host "Path not found: $manualPath" -ForegroundColor Red
        exit 1
    }
}

Write-Host "Using FFmpeg at: $ffmpegPath" -ForegroundColor Green
Write-Host ""

# Define source folder
$sfxFolder = "SFX"

if (-not (Test-Path $sfxFolder)) {
    Write-Host "SFX folder not found!" -ForegroundColor Red
    Write-Host "Make sure you run this script from: D:\BeachBBQ\flame_game\" -ForegroundColor Yellow
    exit 1
}

# Create backup folder
$backupFolder = "SFX_MP3_BACKUP_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
Write-Host "Creating backup: $backupFolder" -ForegroundColor Cyan
Copy-Item -Path $sfxFolder -Destination $backupFolder -Recurse
Write-Host "Backup created successfully" -ForegroundColor Green
Write-Host ""

# Get all MP3 files
$mp3Files = Get-ChildItem -Path $sfxFolder -Filter "*.mp3" -Recurse

Write-Host "Found $($mp3Files.Count) MP3 files to convert to WAV" -ForegroundColor Cyan
Write-Host ""

$successCount = 0
$failCount = 0

foreach ($file in $mp3Files) {
    $relativePath = $file.FullName.Replace("$PWD\", "")
    Write-Host "Converting: $relativePath" -NoNewline
    
    # Create WAV filename
    $wavFile = $file.FullName -replace '\.mp3$', '.wav'
    
    try {
        # Convert to WAV with standard settings
        $arguments = "-i `"$($file.FullName)`" -acodec pcm_s16le -ar 44100 -ac 2 -y `"$wavFile`""
        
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
        
        if ($process.ExitCode -eq 0 -and (Test-Path $wavFile)) {
            # Delete the MP3 file
            Remove-Item $file.FullName -Force
            Write-Host " SUCCESS" -ForegroundColor Green
            $successCount++
        } else {
            Write-Host " FAILED" -ForegroundColor Red
            if (Test-Path $wavFile) {
                Remove-Item $wavFile -Force
            }
            $failCount++
        }
    } catch {
        Write-Host " ERROR: $_" -ForegroundColor Red
        if (Test-Path $wavFile) {
            Remove-Item $wavFile -Force
        }
        $failCount++
    }
}

Write-Host ""
Write-Host "=== Conversion Complete ===" -ForegroundColor Cyan
Write-Host "Success: $successCount files converted to WAV" -ForegroundColor Green
Write-Host "Failed: $failCount files" -ForegroundColor Red
Write-Host ""

if ($successCount -gt 0) {
    Write-Host "WAV files created successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Original MP3 files are backed up in: $backupFolder" -ForegroundColor White
    Write-Host "2. Code will be updated to use .wav extensions" -ForegroundColor White
    Write-Host "3. Test your game on Chrome with WAV audio" -ForegroundColor White
    Write-Host ""
}

Write-Host ""
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")



