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

-- Create a view that maps timestamp to @timestamp for Quesma compatibility
CREATE VIEW IF NOT EXISTS passivedns.passivedns AS 
SELECT *, timestamp AS `@timestamp` FROM passivedns.passivedns_v2;

-- Insert sample data for testing
INSERT INTO passivedns.passivedns_v2 VALUES 
('2025-08-04 12:51:15.234', '192.168.1.100', '192.168.1.100', 12345, 'Example ISP', 'IN', 'error', 'client-001', 'device-abc123', false, 'com', 'example.com', 'subdomain.example.com', 'US', 'subdomain.example.com', 'A', 1001, '8.8.8.8', '10.0.0.5', 54321, 'segment-1', 'brand-alpha', ['internal', 'trusted'], 300, false, 'workstation-01', 0, 'UDP', false),
('2025-08-05 10:30:45.567', '1.1.1.1', '1.1.1.1', 13335, 'Cloudflare', 'IN', 'info', 'client-002', 'device-def456', false, 'org', 'cloudflare.com', 'dns.cloudflare.com', 'US', 'dns.cloudflare.com', 'A', 1002, '1.1.1.1', '192.168.1.10', 53123, 'segment-2', 'brand-beta', ['external', 'dns'], 3600, false, 'server-02', 0, 'TCP', false),
('2025-08-05 11:15:20.123', '8.8.8.8', '8.8.8.8', 15169, 'Google', 'IN', 'warning', 'client-003', 'device-ghi789', true, 'com', 'google.com', 'dns.google.com', 'US', 'dns.google.com', 'AAAA', 1003, '8.8.8.8', '10.0.1.20', 48912, 'segment-1', 'brand-alpha', ['external', 'google'], 300, false, 'workstation-03', 0, 'UDP', true);
