#!/bin/bash

# ElastiAlert Elasticsearch Indices Initialization Script
# Creates all the necessary ElastiAlert indices with proper mappings

set -e

ELASTICSEARCH_URL="${ELASTICSEARCH_URL:-http://localhost:8080}"

echo "Creating ElastiAlert indices with proper mappings..."

# Function to create an ElastiAlert index with the standard mapping
create_elastalert_index() {
    local index_name=$1
    echo "Creating index: $index_name"
    
    curl -X PUT "$ELASTICSEARCH_URL/$index_name" -H "Content-Type: application/json" -d '{
        "mappings": {
            "elastalert": {
                "properties": {
                    "@timestamp": {
                        "type": "date",
                        "format": "dateOptionalTime"
                    },
                    "aggregate_id": {
                        "type": "keyword"
                    },
                    "aggregation_key": {
                        "type": "text",
                        "fields": {
                            "keyword": {
                                "type": "keyword",
                                "ignore_above": 256
                            }
                        }
                    },
                    "alert_exception": {
                        "type": "text",
                        "fields": {
                            "keyword": {
                                "type": "keyword",
                                "ignore_above": 256
                            }
                        }
                    },
                    "alert_info": {
                        "properties": {
                            "http_post_webhook_url": {
                                "type": "text",
                                "fields": {
                                    "keyword": {
                                        "type": "keyword",
                                        "ignore_above": 256
                                    }
                                }
                            },
                            "type": {
                                "type": "text",
                                "fields": {
                                    "keyword": {
                                        "type": "keyword",
                                        "ignore_above": 256
                                    }
                                }
                            }
                        }
                    },
                    "alert_sent": {
                        "type": "boolean"
                    },
                    "alert_time": {
                        "type": "date",
                        "format": "dateOptionalTime"
                    },
                    "match_body": {
                        "type": "object",
                        "enabled": false
                    },
                    "match_time": {
                        "type": "date",
                        "format": "dateOptionalTime"
                    },
                    "rule_name": {
                        "type": "keyword"
                    }
                }
            }
        }
    }'
    echo ""
}

# Wait for Elasticsearch to be ready
echo "Waiting for Elasticsearch to be ready..."
until curl -s "$ELASTICSEARCH_URL/_cluster/health" >/dev/null 2>&1; do
    echo "Waiting for Elasticsearch..."
    sleep 2
done

echo "Elasticsearch is ready!"

# Delete existing indices if they exist (ignore errors)
echo "Cleaning up existing ElastiAlert indices..."
curl -X DELETE "$ELASTICSEARCH_URL/elastalert*" 2>/dev/null || true
echo ""

# Create all ElastiAlert indices
create_elastalert_index "elastalert"
create_elastalert_index "elastalert_status"
create_elastalert_index "elastalert_status_status"
create_elastalert_index "elastalert_status_silence"
create_elastalert_index "elastalert_status_error"
create_elastalert_index "elastalert_status_past"
create_elastalert_index "elastalert_internal_status"
create_elastalert_index "elastalert_internal_status_past"
create_elastalert_index "elastalert_internal_status_status"
create_elastalert_index "elastalert_internal_status_silence"
create_elastalert_index "elastalert_internal_status_error"
create_elastalert_index "elastalert_silence"

echo "All ElastiAlert indices created successfully!"

# List created indices
echo "Created indices:"
curl -X GET "$ELASTICSEARCH_URL/_cat/indices/elastalert*?v"
