#!/bin/bash

# Master Initialization Script for Quesma Development Environment
# Sets up ClickHouse database, tables, and ElastiAlert indices

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "🚀 Initializing Quesma Development Environment..."
echo "Project directory: $PROJECT_DIR"

# Function to wait for service to be ready
wait_for_service() {
    local service_name=$1
    local health_check=$2
    local max_attempts=30
    local attempt=1
    
    echo "⏳ Waiting for $service_name to be ready..."
    
    while [ $attempt -le $max_attempts ]; do
        if eval "$health_check" >/dev/null 2>&1; then
            echo "✅ $service_name is ready!"
            return 0
        fi
        
        echo "Attempt $attempt/$max_attempts - $service_name not ready yet..."
        sleep 2
        ((attempt++))
    done
    
    echo "❌ $service_name failed to become ready after $max_attempts attempts"
    return 1
}

echo "📋 Step 1: Starting Docker services..."
cd "$PROJECT_DIR"
docker compose up -d

echo "📋 Step 2: Waiting for services to be ready..."

# Wait for ClickHouse
wait_for_service "ClickHouse" "docker compose exec clickhouse clickhouse-client --query 'SELECT 1'"

# Wait for Elasticsearch  
wait_for_service "Elasticsearch" "curl -s http://localhost:9201/_cluster/health"

# Wait for Quesma
wait_for_service "Quesma" "curl -s http://localhost:8080/"

echo "📋 Step 3: Initializing ClickHouse database and tables..."
docker compose exec clickhouse clickhouse-client --multiquery < "$SCRIPT_DIR/init-clickhouse.sql"
echo "✅ ClickHouse initialization complete!"

echo "📋 Step 4: Initializing ElastiAlert indices..."
ELASTICSEARCH_URL="http://localhost:8080" "$SCRIPT_DIR/init-elastalert-indices.sh"
echo "✅ ElastiAlert indices initialization complete!"

echo "📋 Step 5: Restarting Quesma to discover new tables..."
docker compose restart quesma

# Wait for Quesma to restart
wait_for_service "Quesma (after restart)" "curl -s http://localhost:8080/"

echo "📋 Step 6: Testing the setup..."

# Test ClickHouse connection
echo "Testing ClickHouse connection..."
TABLES=$(docker compose exec clickhouse clickhouse-client --database=passivedns --query "SHOW TABLES")
echo "ClickHouse tables in passivedns database: $TABLES"

# Test Quesma passivedns query
echo "Testing Quesma passivedns query..."
PASSIVEDNS_RESULT=$(curl -s -X GET "http://localhost:8080/passivedns/_search" -H "Content-Type: application/json" -d '{"size": 1}')
if echo "$PASSIVEDNS_RESULT" | grep -q '"hits"'; then
    echo "✅ Quesma passivedns query successful!"
else
    echo "❌ Quesma passivedns query failed:"
    echo "$PASSIVEDNS_RESULT"
fi

# Test ElastiAlert indices
echo "Testing ElastiAlert indices..."
ELASTALERT_INDICES=$(curl -s "http://localhost:8080/_cat/indices/elastalert*?h=index" | wc -l)
echo "ElastiAlert indices created: $ELASTALERT_INDICES"

echo "📋 Step 7: Starting ElastiAlert..."
docker compose restart elastalert

echo ""
echo "🎉 Initialization complete!"
echo ""
echo "📊 Services available:"
echo "   - Quesma: http://localhost:8080"
echo "   - Kibana: http://localhost:5601"  
echo "   - ClickHouse: http://localhost:8123"
echo "   - Alert Logger: http://localhost:8081"
echo ""
echo "📝 To check logs:"
echo "   docker compose logs -f quesma"
echo "   docker compose logs -f elastalert"
echo ""
echo "🔍 To test:"
echo "   curl -X GET \"http://localhost:8080/passivedns/_search\""
echo ""
