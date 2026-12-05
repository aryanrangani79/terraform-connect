import json

import lambda_function

# Local test only: replace the Secrets Manager lookup with a fixed list.
lambda_function.fetch_valid_ids = lambda: {"12345"}

for name in ("test_event.json", "test_event_invalid.json"):
    with open(name) as f:
        event = json.load(f)
    result = lambda_function.lambda_handler(event, None)
    print(name, "->", json.dumps(result))
