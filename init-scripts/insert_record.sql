INSERT INTO passivedns.passivedns_v2 (timestamp,answer,answer_ip,asn_number,asn_org,class,level,client_id,device_id,dga_class,domain_l1,domain_l2,domain_rest,geoip_country_code2,query,query_type,resolver_id,server,source_ip,source_port,segment_id,brand_id,tags,ttl,tunnel_class,source_hostname,ede_code,protocol,rate_limited) VALUES (
    '2025-09-04 06:51:31.285000',     -- timestamp, adjust as needed
    'SERVFAIL',              -- answer
    '',                      -- answer_ip
    12345,                   -- asn_number
    'Example ASN',           -- asn_org
    'IN',                    -- class
    'INFO',                  -- level
    '111961',                -- client_id
    'device123',             -- device_id
    true,                    -- dga_class
    'com',                   -- domain_l1
    'amazon.com',            -- domain_l2
    'www',                   -- domain_rest
    'US',                    -- geoip_country_code2
    'www.amazon.com',        -- query
    'A',                     -- query_type
    1,                       -- resolver_id
    '8.8.8.8',              -- server
    '192.168.0.1',          -- source_ip
    53421,                   -- source_port
    'segment1',              -- segment_id
    'brand1',                -- brand_id
    ['dns', 'query'],        -- tags
    300,                     -- ttl
    false,                   -- tunnel_class
    'client-hostname',       -- source_hostname
    -1,                      -- ede_code
    'UDP',                   -- protocol
    false,                   -- rate_limited
);