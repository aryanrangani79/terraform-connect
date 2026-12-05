import json
import logging
import os

logger = logging.getLogger()
logger.setLevel(logging.INFO)

_valid_ids_cache = None


def fetch_valid_ids():
    """Return the set of valid customer IDs from Secrets Manager.

    The secret value is JSON: {"valid_customer_ids": ["12345", "67890"]}.
    It is set outside Terraform, so no customer data is in code or state.
    Fails closed: any problem returns an empty set (nobody is verified).
    """
    global _valid_ids_cache
    if _valid_ids_cache is not None:
        return _valid_ids_cache

    secret_arn = os.environ.get("CUSTOMER_SECRET_ARN")
    if not secret_arn:
        logger.error("CUSTOMER_SECRET_ARN is not set")
        return set()

    try:
        import boto3

        client = boto3.client("secretsmanager")
        secret = client.get_secret_value(SecretId=secret_arn)["SecretString"]
        ids = json.loads(secret).get("valid_customer_ids", [])
        _valid_ids_cache = {str(i).strip() for i in ids}
    except Exception:
        logger.exception("Could not read the customer list from Secrets Manager")
        return set()

    return _valid_ids_cache


def lambda_handler(event, context):
    parameters = event.get("Details", {}).get("Parameters", {})
    customer_id = str(parameters.get("customer_id", "")).strip()

    verified = bool(customer_id) and customer_id in fetch_valid_ids()
    status = "VERIFIED" if verified else "NOT_VERIFIED"

    # The customer ID is deliberately not logged.
    logger.info("verification_status=%s", status)
    return {"verification_status": status}
