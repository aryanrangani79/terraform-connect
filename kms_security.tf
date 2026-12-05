data "aws_iam_policy_document" "bank_connect_key" {
  # Account root keeps full control; IAM policies then decide who may use the key.
  statement {
    sid       = "EnableIamPermissions"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }

  # CloudWatch alarms must be able to publish to the encrypted SNS topic.
  statement {
    sid       = "AllowCloudWatchAlarms"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:GenerateDataKey*"]
    resources = ["*"]

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }
  }
}

resource "aws_kms_key" "bank_connect_key" {
  description             = "${var.name_prefix} Connect encryption key"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy                  = data.aws_iam_policy_document.bank_connect_key.json
}

resource "aws_kms_alias" "bank_connect_key" {
  name          = "alias/${var.name_prefix}_connect_security"
  target_key_id = aws_kms_key.bank_connect_key.key_id
}
