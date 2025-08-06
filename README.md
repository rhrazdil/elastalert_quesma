Quesma "elasticsearch-to-clickhouse" Starter
============================================

This repository provides a minimal Quesma setup for local development and testing.  
Quesma exposes an Elasticsearch-compatible HTTP REST API at [http://localhost:8080](http://localhost:8080).  
You can view your data through Kibana at [http://localhost:5601](http://localhost:5601).

The included `docker-compose.yml` creates four containers: Quesma, Elasticsearch, ClickHouse, and Kibana.  
All data is stored in ClickHouse. No sample datasets are loaded by default.

## Usage

A `Makefile` is provided to simplify common tasks:

- **Start containers:**  
    ```shell
    make containers
    ```
- **Initialize the environment (setup schemas, etc.):**  
    ```shell
    make init
    ```
- **Run ElastAlert:**  
    ```shell
    make elastalert
    ```
