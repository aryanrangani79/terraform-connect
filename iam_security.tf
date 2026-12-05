locals {
  connect_lambda_name         = "${var.name_prefix}_connect_lambda_tf"
  customer_lookup_lambda_name = "${var.name_prefix}_customer_lookup_lambda"
}

# Shared trust policy: only the Lambda service may assume these roles
data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_cloudwatch_log_group" "connect_lambda" {
  name              = "/aws/lambda/${local.connect_lambda_name}"
  retention_in_days = 30
}

resource "aws_cloudwatch_log_group" "customer_lookup" {
  name              = "/aws/lambda/${local.customer_lookup_lambda_name}"
  retention_in_days = 30
}

# Role and logging policy: connect stub Lambda
resource "aws_iam_role" "connect_lambda" {
  name               = "${var.name_prefix}_connect_lambda_tf_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy" "connect_lambda_logging" {
  name = "ar_connect_lambda_tf_logging_policy"
  role = aws_iam_role.connect_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = ["${aws_cloudwatch_log_group.connect_lambda.arn}:*"]
      }
    ]
  })
}

# Role and logging policy: customer lookup Lambda
resource "aws_iam_role" "customer_lookup" {
  name               = "${var.name_prefix}_customer_lookup_lambda_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy" "customer_lookup_logging" {
  name = "ar_customer_lookup_logging_policy"
  role = aws_iam_role.customer_lookup.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = ["${aws_cloudwatch_log_group.customer_lookup.arn}:*"]
      }
    ]
  })
}
