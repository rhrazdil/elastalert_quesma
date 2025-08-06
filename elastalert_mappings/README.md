# ElasticAlert Index Mappings

This directory contains the index mappings required by ElasticAlert. These mappings were captured from a working ElasticAlert setup and are used to create the necessary indexes during initialization.

## Files:

- **elastalert.json** - Main ElasticAlert alerts index mapping
- **elastalert_status.json** - ElasticAlert status tracking index mapping  
- **elastalert_error.json** - ElasticAlert error logging index mapping
- **elastalert_silence.json** - ElasticAlert silence rules index mapping

## Usage:

These mappings are automatically applied during `make init` to create the required ElasticAlert indexes via the Quesma proxy.

## Captured from:

ElasticAlert version: 2.0.0
Elasticsearch version: 7.17.23
Date captured: August 6, 2025
