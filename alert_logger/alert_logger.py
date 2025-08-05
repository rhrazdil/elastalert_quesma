from flask import Flask, request
import sys
import json
import os
from datetime import datetime

app = Flask(__name__)

# Get log file path from environment variable, default to alerts.jsonl
LOG_FILE = os.getenv('ALERT_LOG_FILE', 'alerts.jsonl')

def write_alert_to_file(data):
    """Write alert data to file as JSON lines"""
    try:
        # Add timestamp to the alert data
        alert_entry = data
        
        # Write to file as JSON line
        with open(LOG_FILE, 'a', encoding='utf-8') as f:
            f.write(json.dumps(alert_entry) + '\n')
            f.flush()
    except Exception as e:
        print(f"Error writing to log file {LOG_FILE}: {e}", file=sys.stderr)

@app.route('/enqueue/alert', methods=['POST'])
def log_alert():
    data = request.get_json(force=True, silent=True)
    
    # Write to file
    write_alert_to_file(data)
    
    return {'status': 'received'}, 200

@app.route('/', methods=['GET'])
def health():
    return {'status': 'ok'}, 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080) 