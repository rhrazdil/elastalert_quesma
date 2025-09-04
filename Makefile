
containers: ## Start all containers (elastalert, elasticsearch, clickhouse, alert-logger)
	@echo "Starting all containers..."
	docker compose up -d kibana elasticsearch clickhouse alert-logger
	@echo "Waiting for services to be healthy..."
	@echo "This may take a few minutes..."
	docker compose exec clickhouse clickhouse-client --query "SELECT 1" --max_execution_time=60 || (echo "Waiting for ClickHouse..." && sleep 10)
	@while ! docker compose exec elasticsearch curl -s http://localhost:9200/_cluster/health >/dev/null 2>&1; do \
		echo "Waiting for Elasticsearch..."; \
		sleep 5; \
	done
	
	@echo "✅ Containers are up and running!"
	@echo ""
	@echo "Services available at:"
	@echo "  - Elasticsearch:   http://localhost:9201"
	@echo "  - ClickHouse:      http://localhost:8123"
	@echo "  - Alert Logger:    http://localhost:8081"
	@echo "  - Kibana:          http://localhost:5601"
	@echo ""
	@echo "Run 'make init' to initialize databases, 'make quesma' and 'make elastalert' to start Quesma and ElastAlert"

init: init-clickhouse init-elastalert ## Initialize ClickHouse database and ElasticAlert indexes
	@echo "✅ All databases and indexes initialized successfully!"
	@echo ""
	@echo "Your environment is ready! You can now:"
	@echo "  - Send data to Quesma proxy on port 8080"
	@echo "  - Query ElasticAlert indices (routed to ClickHouse)"
	@echo "  - Query passivedns data (routed to ClickHouse)"

init-clickhouse: ## Initialize ClickHouse databases and tables
	@echo "Initializing ClickHouse..."
	@echo "Creating passivedns database..."
	docker compose exec -T clickhouse clickhouse-client --query "CREATE DATABASE IF NOT EXISTS passivedns"
	@echo "Creating passivedns_v2 table..."
	docker compose exec -T clickhouse clickhouse-client --query "CREATE TABLE IF NOT EXISTS passivedns.passivedns_v2 ( \
		timestamp DateTime64(6, 'UTC') CODEC(Delta(8), ZSTD(1)), \
		answer String CODEC(ZSTD(1)), \
		answer_ip String CODEC(ZSTD(1)), \
		asn_number UInt32 CODEC(ZSTD(1)), \
		asn_org String CODEC(ZSTD(1)), \
		class LowCardinality(String) CODEC(ZSTD(1)), \
		level LowCardinality(String) CODEC(ZSTD(1)), \
		client_id LowCardinality(String) CODEC(ZSTD(1)), \
		device_id String CODEC(ZSTD(1)), \
		dga_class Bool, \
		domain_l1 LowCardinality(String) CODEC(ZSTD(1)), \
		domain_l2 String CODEC(ZSTD(1)), \
		domain_rest String CODEC(ZSTD(1)), \
		geoip_country_code2 LowCardinality(String) CODEC(ZSTD(1)), \
		query String CODEC(ZSTD(1)), \
		query_type LowCardinality(String) CODEC(ZSTD(1)), \
		resolver_id UInt32 CODEC(ZSTD(1)), \
		server String CODEC(ZSTD(1)), \
		source_ip String CODEC(ZSTD(1)), \
		source_port UInt16 CODEC(ZSTD(1)), \
		segment_id LowCardinality(String) CODEC(ZSTD(1)), \
		brand_id LowCardinality(String) CODEC(ZSTD(1)), \
		tags Array(LowCardinality(String)) CODEC(ZSTD(1)), \
		ttl UInt32, \
		tunnel_class Bool, \
		source_hostname String CODEC(ZSTD(1)), \
		ede_code Int16 DEFAULT -1 CODEC(ZSTD(1)), \
		protocol LowCardinality(String) CODEC(ZSTD(1)), \
		rate_limited Bool CODEC(ZSTD(1)) \
	) ENGINE = MergeTree \
	PARTITION BY toDate(timestamp) \
	PRIMARY KEY (client_id, toUnixTimestamp(timestamp)) \
	ORDER BY (client_id, toUnixTimestamp(timestamp)) \
	TTL toDateTime(timestamp) + toIntervalDay(90) \
	SETTINGS index_granularity = 8192, ttl_only_drop_parts = 1"

	@echo "✅ ClickHouse initialized with passivedns database"

init-elastalert: ## Initialize ElasticAlert indexes via Quesma proxy
	@echo "Initializing ElasticAlert indexes..."
	@echo "Creating elastalert index..."
	@curl -X PUT "http://localhost:8080/elastalert" \
		-H "Content-Type: application/json" \
		-d @elastalert_mappings/elastalert.json \
		-w "\\n" -s || echo "Index already exists or creation failed"
	@echo "Creating elastalert_status index..."
	@curl -X PUT "http://localhost:8080/elastalert_status" \
		-H "Content-Type: application/json" \
		-d @elastalert_mappings/elastalert_status.json \
		-w "\\n" -s || echo "Index already exists or creation failed"
	@echo "Creating elastalert_error index..."
	@curl -X PUT "http://localhost:8080/elastalert_error" \
		-H "Content-Type: application/json" \
		-d @elastalert_mappings/elastalert_error.json \
		-w "\\n" -s || echo "Index already exists or creation failed"
	@echo "Creating elastalert_silence index..."
	@curl -X PUT "http://localhost:8080/elastalert_silence" \
		-H "Content-Type: application/json" \
		-d @elastalert_mappings/elastalert_silence.json \
		-w "\\n" -s || echo "Index already exists or creation failed"
	@echo "✅ ElasticAlert indexes initialized"

quesma: ## Start Quesma container
	@echo "Starting Quesma container..."
	docker compose up -d quesma
	@while ! curl -s http://localhost:8080/_cluster/health >/dev/null 2>&1; do \
		echo "Waiting for Quesma..."; \
		sleep 5; \
	done
	@echo "Service available at:"
	@echo "  - Quesma:          http://localhost:9999"
	@echo "✅ Quesma container started"

elastalert: ## Start ElasticAlert container
	@echo "Starting ElasticAlert container..."
	docker compose up -d elastalert

down: ## Stop all containers
	@echo "Stopping all containers..."
	docker compose down

up: ## Start all containers (alias for 'make containers')
	@echo "Starting all containers..."
	docker compose up -d

clean: ## Stop containers and remove volumes (DESTRUCTIVE - removes all data)
	@echo "⚠️  This will remove all data including databases!"
	@read -p "Are you sure? [y/N] " -r; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker compose down -v; \
		docker volume rm elastalert_quesma_elasticsearch_data elastalert_quesma_clickhouse_data 2>/dev/null || true; \
		echo "✅ All containers stopped and data volumes removed"; \
	else \
		echo "Operation cancelled"; \
	fi

logs: ## Show logs from all containers
	docker compose logs -f

logs-quesma: ## Show logs from Quesma only
	docker compose logs -f quesma

logs-clickhouse: ## Show logs from ClickHouse only
	docker compose logs -f clickhouse

logs-elasticsearch: ## Show logs from Elasticsearch only
	docker compose logs -f elasticsearch

logs-elastalert: ## Show logs from ElasticAlert only
	docker compose logs -f elastalert

logs-alert-logger: ## Show logs from Alert Logger only
	docker compose logs -f alert-logger

status: ## Show status of all containers
	@echo "Container Status:"
	@docker compose ps
	@echo ""
	@echo "Service Health Checks:"
	@echo -n "Elasticsearch: "
	@if docker compose exec elasticsearch curl -s http://localhost:9200/_cluster/health >/dev/null 2>&1; then \
		echo "✅ Healthy"; \
	else \
		echo "❌ Unhealthy"; \
	fi
	@echo -n "ClickHouse: "
	@if docker compose exec clickhouse clickhouse-client --query "SELECT 1" >/dev/null 2>&1; then \
		echo "✅ Healthy"; \
	else \
		echo "❌ Unhealthy"; \
	fi
	@echo -n "Quesma: "
	@if curl -s http://localhost:8080/_cluster/health >/dev/null 2>&1; then \
		echo "✅ Healthy"; \
	else \
		echo "❌ Unhealthy"; \
	fi

