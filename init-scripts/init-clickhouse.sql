-- ClickHouse Initialization Script
-- Creates the passivedns database, tables, and views needed for Quesma

-- Create the passivedns database
CREATE DATABASE IF NOT EXISTS passivedns;

-- Create the main passivedns_v2 table
CREATE TABLE IF NOT EXISTS passivedns.passivedns_v2 (
    timestamp DateTime64(6, 'UTC') CODEC(Delta(8), ZSTD(1)),
    answer String CODEC(ZSTD(1)),
    answer_ip String CODEC(ZSTD(1)),
    asn_number UInt32 CODEC(ZSTD(1)),
    asn_org String CODEC(ZSTD(1)),
    class LowCardinality(String) CODEC(ZSTD(1)),
    level LowCardinality(String) CODEC(ZSTD(1)),
    client_id LowCardinality(String) CODEC(ZSTD(1)),
    device_id String CODEC(ZSTD(1)),
    dga_class Bool,
    domain_l1 LowCardinality(String) CODEC(ZSTD(1)),
    domain_l2 String CODEC(ZSTD(1)),
    domain_rest String CODEC(ZSTD(1)),
    geoip_country_code2 LowCardinality(String) CODEC(ZSTD(1)),
    query String CODEC(ZSTD(1)),
    query_type LowCardinality(String) CODEC(ZSTD(1)),
    resolver_id UInt32 CODEC(ZSTD(1)),
    server String CODEC(ZSTD(1)),
    source_ip String CODEC(ZSTD(1)),
    source_port UInt16 CODEC(ZSTD(1)),
    segment_id LowCardinality(String) CODEC(ZSTD(1)),
    brand_id LowCardinality(String) CODEC(ZSTD(1)),
    tags Array(LowCardinality(String)) CODEC(ZSTD(1)),
    ttl UInt32,
    tunnel_class Bool,
    source_hostname String CODEC(ZSTD(1)),
    ede_code Int16 DEFAULT -1 CODEC(ZSTD(1)),
    protocol LowCardinality(String) CODEC(ZSTD(1)),
    rate_limited Bool CODEC(ZSTD(1))
) ENGINE = MergeTree
PARTITION BY toDate(timestamp)
PRIMARY KEY (client_id, toUnixTimestamp(timestamp))
ORDER BY (client_id, toUnixTimestamp(timestamp))
TTL toDateTime(timestamp) + toIntervalDay(90)
SETTINGS index_granularity = 8192, ttl_only_drop_parts = 1;

