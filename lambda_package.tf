# Build the Lambda deployment packages from source at plan time.
# Output goes to build/ (gitignored).

data "archive_file" "connect_lambda" {
  type        = "zip"
  source_file = "${path.module}/lambda_src/lambda_function.py"
  output_path = "${path.module}/build/ar_connect_lambda.zip"
}

data "archive_file" "customer_lookup" {
  type        = "zip"
  source_file = "${path.module}/lambda_src/customer_lookup/lambda_function.py"
  output_path = "${path.module}/build/ar_customer_lookup_lambda.zip"
}
