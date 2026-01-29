# Home Lab IoT Server

A comprehensive IoT server stack for home automation and data monitoring using Docker Compose.

## 🏗️ Architecture

This project provides a complete IoT infrastructure with:

- **MQTT Broker** (Mosquitto) - Message queue for IoT device communication
- **Time-Series Database** (InfluxDB 2.x) - Store sensor data efficiently
- **Logic Engine** (Node-RED) - Flow-based automation and data processing
- **Smart Home Hub** (Home Assistant) - Centralized home automation control
- **Visualization** (Grafana) - Beautiful dashboards for your data
- **Container Management** (Portainer) - Easy Docker container administration
- **Reverse Proxy** (Nginx Proxy Manager) - SSL termination and domain routing

## 📁 Directory Structure

```
HomeLabs/
├── docker-compose.yml          # Main orchestration file
├── .env.example                # Environment variables template
├── .env                        # Your actual environment variables (create this)
├── config/                     # Service configurations
│   ├── mosquitto/
│   │   └── mosquitto.conf      # MQTT broker config
│   ├── homeassistant/          # Home Assistant config (auto-generated)
│   └── grafana/
│       └── provisioning/       # Grafana datasources & dashboards
└── data/                       # Persistent data volumes
    ├── mosquitto/
    │   ├── data/
    │   └── log/
    ├── influxdb/
    │   ├── data/
    │   └── config/
    ├── nodered/
    ├── grafana/
    ├── portainer/
    └── nginx-proxy-manager/
        ├── data/
        └── letsencrypt/
```

## 🚀 Quick Start

### 1. Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+
- At least 4GB RAM available
- 20GB free disk space

### 2. Initial Setup

```bash
# Clone or navigate to the project directory
cd HomeLabs

# Create your environment file from the template
cp .env.example .env

# Edit .env with your preferred editor and set secure passwords
notepad .env  # or vim, nano, etc.
```

### 3. Configure Environment Variables

Edit `.env` and set:
- `INFLUXDB_ADMIN_PASSWORD` - Strong password for InfluxDB
- `INFLUXDB_ADMIN_TOKEN` - Random 32+ character token
- `GRAFANA_ADMIN_PASSWORD` - Strong password for Grafana
- `TIMEZONE` - Your timezone (e.g., `America/New_York`, `Asia/Kolkata`)

### 4. Launch the Stack

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Check service status
docker-compose ps
```

## 🌐 Access Your Services

Once running, access the web interfaces:

| Service | URL | Default Credentials |
|---------|-----|---------------------|
| **Nginx Proxy Manager** | http://localhost:81 | admin@example.com / changeme |
| **Home Assistant** | http://localhost:8123 | Create on first visit |
| **Portainer** | http://localhost:9000 | Create on first visit |
| **Grafana** | http://localhost:3000 | admin / (from .env) |
| **Node-RED** | http://localhost:1880 | None (configure if needed) |
| **InfluxDB** | http://localhost:8086 | admin / (from .env) |

> **Note:** Use Nginx Proxy Manager to set up custom domains and SSL certificates for all services.

## 🔧 Configuration

### MQTT Broker

- **Internal access:** `mqtt://mosquitto:1883`
- **External access:** `mqtt://localhost:1883`
- **WebSocket:** `ws://localhost:9001`
- Anonymous access is enabled for testing. For production, configure authentication.

### InfluxDB

1. Access InfluxDB UI at http://localhost:8086
2. Login with credentials from `.env`
3. Create buckets for different data types
4. Generate tokens for Node-RED and Grafana

### Node-RED

1. Access Node-RED at http://localhost:1880
2. Install additional nodes: `Menu → Manage palette`
3. Recommended nodes:
   - `node-red-contrib-influxdb`
   - `node-red-contrib-home-assistant-websocket`

### Grafana

1. Login to Grafana
2. Add InfluxDB as a datasource:
   - URL: `http://influxdb:8086`
   - Organization: (from .env)
   - Token: (from InfluxDB)

## 🔒 Security Recommendations

- [ ] Change all default passwords immediately
- [ ] Disable anonymous MQTT access in production
- [ ] Configure Nginx Proxy Manager with SSL certificates
- [ ] Use strong, unique passwords for each service
- [ ] Restrict external access using firewall rules
- [ ] Regularly update Docker images: `docker-compose pull && docker-compose up -d`

## 🛠️ Maintenance

### Backup Data

```bash
# Stop services
docker-compose down

# Backup data directory
tar -czf homelab-backup-$(date +%Y%m%d).tar.gz data/ config/

# Restart services
docker-compose up -d
```

### Update Services

```bash
# Pull latest images
docker-compose pull

# Recreate containers with new images
docker-compose up -d
```

### View Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f mosquitto
```

## 📊 Example Use Cases

1. **Temperature Monitoring:** IoT sensors → MQTT → Node-RED → InfluxDB → Grafana
2. **Home Automation:** Home Assistant → MQTT → Smart devices
3. **Energy Monitoring:** Smart plugs → MQTT → InfluxDB → Grafana dashboards
4. **Alert System:** Node-RED monitors data → Triggers Home Assistant automations

## 🐛 Troubleshooting

### Services won't start
- Check Docker is running: `docker ps`
- Verify .env file exists and has correct values
- Check logs: `docker-compose logs`

### Can't access web interfaces
- Verify ports aren't already in use
- Check firewall settings
- Ensure services are running: `docker-compose ps`

### Home Assistant network issues
- Home Assistant uses `network_mode: host` for device discovery
- This is normal and required for mDNS/SSDP

## 📚 Additional Resources

- [Mosquitto Documentation](https://mosquitto.org/documentation/)
- [InfluxDB 2.x Docs](https://docs.influxdata.com/influxdb/v2/)
- [Node-RED Guide](https://nodered.org/docs/)
- [Home Assistant](https://www.home-assistant.io/docs/)
- [Grafana Tutorials](https://grafana.com/tutorials/)

## 📝 License

This project structure is provided as-is for personal home lab use.
