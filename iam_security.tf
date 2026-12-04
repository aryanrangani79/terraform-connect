locals {
  connect_lambda_name         = "ar_connect_lambda_tf"
  customer_lookup_lambda_name = "ar_customer_lookup_lambda"
}

resource "aws_cloudwatch_log_group" "connect_lambda" {
  name              = "/aws/lambda/${local.connect_lambda_name}"
  retention_in_days = 30
}

resource "aws_cloudwatch_log_group" "customer_lookup" {
  name              = "/aws/lambda/${local.customer_lookup_lambda_name}"
  retention_in_days = 30
}

resource "aws_iam_role_policy" "lambda_logging" {
  name = "ar_connect_lambda_logging_policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = [
          "${aws_cloudwatch_log_group.connect_lambda.arn}:*",
          "${aws_cloudwatch_log_group.customer_lookup.arn}:*"
        ]
      }
    ]
  })
}
