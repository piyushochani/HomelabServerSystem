#!/bin/bash
# Bash script to create Media & NAS directory structure
# Run this script from the HomeLabs project root directory

echo "Creating Media & NAS directory structure..."

# Create media root directories
directories=(
    "media_root"
    "media_root/movies"
    "media_root/tv"
    "media_root/music"
    "media_root/photos"
    "media_root/downloads"
    "config/plex"
    "config/navidrome"
)

for dir in "${directories[@]}"; do
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        echo "✓ Created: $dir"
    else
        echo "○ Already exists: $dir"
    fi
done

echo ""
echo "Directory structure created successfully!"
echo ""
echo "Next steps:"
echo "1. Copy .env.example to .env and configure your settings"
echo "2. Get your PUID and PGID by running: id"
echo "3. Set SAMBA_USER and SAMBA_PASSWORD for network access"
echo "4. (Optional) Get PLEX_CLAIM_TOKEN from https://www.plex.tv/claim/"
echo "5. Run: docker-compose up -d"
