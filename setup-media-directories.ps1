# PowerShell script to create Media & NAS directory structure
# Run this script from the HomeLabs project root directory

Write-Host "Creating Media & NAS directory structure..." -ForegroundColor Green

# Create media root directories
$directories = @(
    "media_root",
    "media_root/movies",
    "media_root/tv",
    "media_root/music",
    "media_root/photos",
    "media_root/downloads",
    "config/plex",
    "config/navidrome"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "✓ Created: $dir" -ForegroundColor Cyan
    }
    else {
        Write-Host "○ Already exists: $dir" -ForegroundColor Yellow
    }
}

Write-Host "`nDirectory structure created successfully!" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Copy .env.example to .env and configure your settings"
Write-Host "2. Set PUID and PGID (use 1000 for Windows Docker Desktop)"
Write-Host "3. Set SAMBA_USER and SAMBA_PASSWORD for network access"
Write-Host "4. (Optional) Get PLEX_CLAIM_TOKEN from https://www.plex.tv/claim/"
Write-Host "5. Run: docker-compose up -d"
