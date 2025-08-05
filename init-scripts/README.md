# Quesma Development Environment Setup

This directory contains initialization scripts to set up a complete Quesma development environment with ClickHouse, ElastiAlert, and proper mappings.

## Quick Start

### Option 1: Automatic Setup (Recommended)

Run the master setup script that handles everything:

```bash
./init-scripts/setup.sh
```

This script will:
1. Start all Docker services
2. Wait for services to be ready
3. Initialize ClickHouse database and tables
4. Create ElastiAlert indices with proper mappings
5. Restart Quesma to discover tables
6. Test the setup
7. Start ElastiAlert

### Option 2: Manual Setup

If you prefer to run steps manually:

```bash
# 1. Start services
docker compose up -d

# 2. Wait for services to be ready, then initialize ClickHouse
docker compose exec clickhouse clickhouse-client --multiquery < init-scripts/init-clickhouse.sql

# 3. Create ElastiAlert indices
ELASTICSEARCH_URL="http://localhost:8080" ./init-scripts/init-elastalert-indices.sh

# 4. Restart Quesma to discover new tables
docker compose restart quesma

# 5. Start ElastiAlert
docker compose restart elastalert
```

## What Gets Created

### ClickHouse
- **Database**: `passivedns`
- **Table**: `passivedns.passivedns_v2` - Main data table with proper schema
- **View**: `passivedns.passivedns` - Maps `timestamp` → `@timestamp` for Quesma compatibility
- **Sample data**: 3 test records for validation

### ElastiAlert Indices
All indices created with proper mappings including the crucial `alert_time` field:
- `elastalert` - Main writeback index
- `elastalert_status*` - Status tracking indices
- `elastalert_internal_status*` - Internal status indices
- `elastalert_silence` - Silence tracking

## Services

After setup, these services will be available:

| Service | URL | Purpose |
|---------|-----|---------|
| Quesma | http://localhost:8080 | Main proxy service |
| Kibana | http://localhost:5601 | Web UI for Elasticsearch |
| ClickHouse | http://localhost:8123 | ClickHouse web interface |
| Elasticsearch | http://localhost:9201 | Direct ES access |
| Alert Logger | http://localhost:8081 | Alert webhook receiver |

## Testing the Setup

### Test Quesma → ClickHouse
```bash
curl -X GET "http://localhost:8080/passivedns/_search" -H "Content-Type: application/json" -d '{"query": {"match_all": {}}}'
```

### Test ElastiAlert Indices
```bash
curl -X GET "http://localhost:8080/_cat/indices/elastalert*?v"
```

### Test ElastiAlert Query
```bash
curl -X GET "http://localhost:8080/elastalert/elastalert/_search?size=1000"
```

## Monitoring Logs

```bash
# Watch Quesma logs
docker compose logs -f quesma

# Watch ElastiAlert logs  
docker compose logs -f elastalert

# Watch all logs
docker compose logs -f
```

## Troubleshooting

### Quesma can't find passivedns table
1. Check ClickHouse: `docker compose exec clickhouse clickhouse-client --database=passivedns --query "SHOW TABLES"`
2. Restart Quesma: `docker compose restart quesma`
3. Check Quesma logs: `docker compose logs quesma | grep discovery`

### ElastiAlert mapping errors
1. Check indices exist: `curl "http://localhost:8080/_cat/indices/elastalert*?v"`
2. Re-run ElastiAlert setup: `./init-scripts/init-elastalert-indices.sh`
3. Restart ElastiAlert: `docker compose restart elastalert`

### Data persistence
- ClickHouse data is persisted in Docker volume `clickhouse_data`
- ElastiAlert indices are persisted in Docker volume `elasticsearch_data`
- To reset everything: `docker compose down -v && ./init-scripts/setup.sh`

## Configuration

### Quesma Configuration
- Main config: `config/starter-config.yml`
- ClickHouse connection: `clickhouse://clickhouse:9000/passivedns`
- Index routing: `passivedns` → ClickHouse, `elastalert*` → Elasticsearch

### ElastiAlert Configuration
- Config: `elastalert_config/config.yaml`
- Rules: `elastalert_rules/`
- ElastiAlert connects to Quesma on port 8080

## File Structure

```
init-scripts/
├── setup.sh                    # Master setup script
├── init-clickhouse.sql         # ClickHouse database/table creation
├── init-elastalert-indices.sh  # ElastiAlert indices creation
└── README.md                   # This file

config/
└── starter-config.yml          # Quesma configuration

elastalert_config/
└── config.yaml                 # ElastiAlert configuration

elastalert_rules/
└── example_frequency_rule.yaml # Sample ElastiAlert rule

elasticsearch_mappings_for_elastalert/
└── *.json                      # Production mappings (reference)
```
