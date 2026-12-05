
# Terraform-managed Lambda function
resource "aws_lambda_function" "connect_lambda" {
  function_name = local.connect_lambda_name
  role          = aws_iam_role.connect_lambda.arn

  runtime = "python3.15"
  handler = "lambda_function.lambda_handler"

  filename         = data.archive_file.connect_lambda.output_path
  source_code_hash = data.archive_file.connect_lambda.output_base64sha256

  timeout     = 3
  memory_size = 128

  depends_on = [
    aws_iam_role_policy.connect_lambda_logging,
    aws_cloudwatch_log_group.connect_lambda
  ]
}

# Allow Amazon Connect to invoke the Lambda
resource "aws_lambda_permission" "connect_invoke" {
  statement_id  = "AllowAmazonConnectInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.connect_lambda.function_name
  principal     = "connect.amazonaws.com"
  source_arn    = data.aws_connect_instance.existing.arn
}

# Associate Terraform-managed Lambda with Amazon Connect
resource "aws_connect_lambda_function_association" "connect_lambda_association" {
  instance_id  = data.aws_connect_instance.existing.id
  function_arn = aws_lambda_function.connect_lambda.arn

  depends_on = [
    aws_lambda_permission.connect_invoke
  ]
}

# Customer lookup Lambda
resource "aws_lambda_function" "customer_lookup" {
  function_name = local.customer_lookup_lambda_name
  role          = aws_iam_role.customer_lookup.arn

  runtime = "python3.15"
  handler = "lambda_function.lambda_handler"

  filename         = data.archive_file.customer_lookup.output_path
  source_code_hash = data.archive_file.customer_lookup.output_base64sha256

  timeout     = 5
  memory_size = 128

  environment {
    variables = {
      CUSTOMER_SECRET_ARN = aws_secretsmanager_secret.bank_app_secret.arn
    }
  }

  depends_on = [
    aws_iam_role_policy.customer_lookup_logging,
    aws_cloudwatch_log_group.customer_lookup
  ]
}

# Allow Amazon Connect to invoke customer lookup Lambda
resource "aws_lambda_permission" "customer_lookup_invoke" {
  statement_id  = "AllowAmazonConnectCustomerLookup"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.customer_lookup.function_name
  principal     = "connect.amazonaws.com"
  source_arn    = data.aws_connect_instance.existing.arn
}

# Associate customer lookup Lambda with Connect
resource "aws_connect_lambda_function_association" "customer_lookup_association" {
  instance_id  = data.aws_connect_instance.existing.id
  function_arn = aws_lambda_function.customer_lookup.arn

  depends_on = [
    aws_lambda_permission.customer_lookup_invoke
  ]
}
