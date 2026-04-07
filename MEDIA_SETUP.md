# Media & NAS Layer Setup Guide

This guide covers the setup and usage of the Media & NAS services added to your Home Lab IoT stack.

## 📦 Services Added

### 1. **Samba (NAS)** - Network File Sharing
- **Image:** `dperson/samba`
- **Ports:** 139, 445
- **Purpose:** Share files across your network (Windows/Mac/Linux compatible)

### 2. **Plex Media Server** - Media Streaming
- **Image:** `linuxserver/plex`
- **Port:** 32400 (+ DLNA ports)
- **Purpose:** Stream movies, TV shows, music, and photos to any device

### 3. **Navidrome** - Music Streaming
- **Image:** `deluan/navidrome`
- **Port:** 4533
- **Purpose:** Subsonic-compatible music server with web UI and mobile apps

---

## 🚀 Quick Setup

### Step 1: Create Directory Structure

**On Windows (PowerShell):**
```powershell
cd C:\Users\NishantRaj\Documents\Projects\HomeLabs
.\setup-media-directories.ps1
```

**On Linux/Mac (Bash):**
```bash
cd ~/HomeLabs
chmod +x setup-media-directories.sh
./setup-media-directories.sh
```

**Manual Creation (if scripts don't work):**
```bash
mkdir -p media_root/{movies,tv,music,photos,downloads}
mkdir -p config/{plex,navidrome}
```

### Step 2: Configure Environment Variables

Edit your `.env` file and add:

```bash
# User/Group IDs (Windows: use 1000, Linux/Mac: run 'id' command)
PUID=1000
PGID=1000

# Samba credentials
SAMBA_USER=admin
SAMBA_PASSWORD=YourSecurePassword123

# Plex claim token (optional, get from https://www.plex.tv/claim/)
PLEX_CLAIM_TOKEN=
```

### Step 3: Start the Services

```bash
docker-compose up -d samba plex navidrome
```

---

## 🌐 Accessing Your Services

| Service | URL | Default Credentials |
|---------|-----|---------------------|
| **Samba Share** | `\\localhost\media` (Windows)<br>`smb://localhost/media` (Mac) | User: admin<br>Password: (from .env) |
| **Plex** | http://localhost:32400/web | Create account on first visit |
| **Navidrome** | http://localhost:4533 | Create admin on first visit |

---

## 📂 Directory Structure

```
HomeLabs/
├── media_root/              # Shared media storage
│   ├── movies/              # Movies for Plex
│   ├── tv/                  # TV shows for Plex
│   ├── music/               # Music for Navidrome & Plex
│   ├── photos/              # Photos for Plex
│   └── downloads/           # Temporary downloads
├── config/
│   ├── plex/                # Plex configuration & metadata
│   └── navidrome/           # Navidrome database & config
```

---

## 🔧 Configuration Details

### Samba (NAS)

**Connecting from Windows:**
1. Open File Explorer
2. Type in address bar: `\\localhost\media`
3. Enter credentials: `admin` / (your password from .env)
4. Right-click → "Map network drive" for permanent access

**Connecting from Mac:**
1. Finder → Go → Connect to Server (⌘K)
2. Enter: `smb://localhost/media`
3. Enter credentials when prompted

**Connecting from Linux:**
```bash
# Install smbclient if needed
sudo apt install smbclient

# Mount the share
sudo mount -t cifs //localhost/media /mnt/media -o username=admin,password=yourpass
```

**Permissions:**
- **Admin user:** Full read/write access
- **Guest access:** Read-only (enabled by default)

---

### Plex Media Server

**Initial Setup:**
1. Navigate to http://localhost:32400/web
2. Sign in with your Plex account (or create one)
3. If you used `PLEX_CLAIM_TOKEN`, the server will auto-link to your account
4. Add libraries:
   - Movies: `/media/movies`
   - TV Shows: `/media/tv`
   - Music: `/media/music`
   - Photos: `/media/photos`

**Hardware Transcoding (Intel QuickSync):**

To enable GPU transcoding, uncomment these lines in `docker-compose.yml`:

```yaml
plex:
  volumes:
    - /dev/dri:/dev/dri  # Add this line
  devices:
    - /dev/dri:/dev/dri  # Add this section
```

Then restart: `docker-compose up -d plex`

**Network Mode:**

Currently using **bridge mode** with explicit ports. For better DLNA/Chromecast support:

1. Comment out the `ports:` section
2. Uncomment `network_mode: host`
3. Restart: `docker-compose up -d plex`

---

### Navidrome (Music Server)

**Initial Setup:**
1. Navigate to http://localhost:4533
2. Create your admin account
3. Music will be scanned from `/media/music` automatically

**Mobile Apps (Subsonic-compatible):**
- **Android:** DSub, Ultrasonic, Subtracks
- **iOS:** play:Sub, substreamer, Amperfy
- **Desktop:** Sonixd, Sublime Music

**Server Settings for Apps:**
- **Server URL:** `http://your-ip:4533`
- **Username:** (your admin username)
- **Password:** (your admin password)

---

## 🔒 Security & Permissions

### Understanding PUID and PGID

All three services use `PUID` and `PGID` to ensure they can read/write the same files without permission errors.

**On Windows (Docker Desktop):**
```bash
# Use default values
PUID=1000
PGID=1000
```

**On Linux/Mac:**
```bash
# Run this command to get your user ID
id

# Example output:
# uid=1001(yourname) gid=1001(yourname)
# Use these values in .env:
PUID=1001
PGID=1001
```

### File Permissions

After starting containers, if you encounter permission issues:

**On Linux:**
```bash
# Set ownership to match PUID/PGID
sudo chown -R 1000:1000 media_root/
sudo chown -R 1000:1000 config/plex/
sudo chown -R 1000:1000 config/navidrome/
```

---

## 📊 Typical Workflow

1. **Upload media via Samba:**
   - Connect to `\\localhost\media` from Windows
   - Drag and drop movies to `movies/` folder
   - Drag and drop music to `music/` folder

2. **Plex auto-scans:**
   - Plex detects new files automatically
   - Metadata is downloaded (posters, descriptions, etc.)
   - Content appears in your library

3. **Navidrome indexes music:**
   - Scans every hour by default
   - Manual scan: Settings → Scan Library

4. **Stream anywhere:**
   - Watch via Plex apps on TV, phone, tablet
   - Listen to music via Navidrome web UI or mobile apps

---

## 🐛 Troubleshooting

### Samba: Can't connect to share

**Check if container is running:**
```bash
docker ps | grep samba
```

**Check logs:**
```bash
docker logs samba
```

**Windows: Reset credentials:**
```powershell
# Remove saved credentials
cmdkey /delete:localhost
# Try connecting again
```

### Plex: "Server not found"

**Verify port mapping:**
```bash
docker ps | grep plex
# Should show 0.0.0.0:32400->32400/tcp
```

**Check if Plex is accessible:**
```bash
curl http://localhost:32400/web
```

**Try accessing via IP instead of localhost:**
```
http://192.168.1.x:32400/web
```

### Navidrome: Music not showing up

**Check music folder permissions:**
```bash
ls -la media_root/music/
# Should be owned by PUID:PGID
```

**Force a scan:**
- Login to Navidrome
- Settings → Scan Library Now

**Check logs:**
```bash
docker logs navidrome
```

### Permission Denied Errors

**Verify PUID/PGID in .env:**
```bash
cat .env | grep PUID
```

**Fix ownership (Linux):**
```bash
sudo chown -R 1000:1000 media_root/ config/
```

---

## 🎯 Advanced Configuration

### Organizing Media for Plex

**Movies:**
```
media_root/movies/
├── Avatar (2009)/
│   └── Avatar (2009).mkv
├── Inception (2010)/
│   └── Inception (2010).mp4
```

**TV Shows:**
```
media_root/tv/
├── Breaking Bad/
│   ├── Season 01/
│   │   ├── Breaking Bad - S01E01.mkv
│   │   └── Breaking Bad - S01E02.mkv
│   └── Season 02/
│       └── Breaking Bad - S02E01.mkv
```

**Music:**
```
media_root/music/
├── Artist Name/
│   ├── Album 1/
│   │   ├── 01 - Track Name.mp3
│   │   └── 02 - Track Name.mp3
│   └── Album 2/
│       └── 01 - Track Name.flac
```

### Reverse Proxy with Nginx Proxy Manager

Add proxy hosts for cleaner URLs:

1. Login to Nginx Proxy Manager (http://localhost:81)
2. Add Proxy Host:
   - **Domain:** `plex.yourdomain.com`
   - **Forward to:** `plex:32400`
   - **Scheme:** `http`
   - **Enable SSL:** Yes (use Let's Encrypt)

Repeat for Navidrome (`music.yourdomain.com` → `navidrome:4533`)

---

## 📚 Additional Resources

- [Plex Documentation](https://support.plex.tv/)
- [Navidrome Documentation](https://www.navidrome.org/docs/)
- [Samba Configuration Guide](https://github.com/dperson/samba)
- [LinuxServer.io Plex Image](https://docs.linuxserver.io/images/docker-plex)

---

## 🎉 Enjoy Your Media Server!

You now have a complete media solution:
- ✅ Network file sharing (Samba)
- ✅ Movie/TV streaming (Plex)
- ✅ Music streaming (Navidrome)
- ✅ All integrated with your existing IoT stack
