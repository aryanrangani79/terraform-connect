# Day 13: contact trace records to Kinesis.
# DISABLED BY DEFAULT: an instance has one CTR storage config, and this one is shared.
# Enable only with approval, after confirming the instance has no existing CTR config.
resource "aws_connect_instance_storage_config" "ctr_stream" {
  count = var.enable_ctr_streaming ? 1 : 0

  instance_id   = data.aws_connect_instance.existing.id
  resource_type = "CONTACT_TRACE_RECORDS"

  storage_config {
    storage_type = "KINESIS_STREAM"

    kinesis_stream_config {
      stream_arn = aws_kinesis_stream.ctr_stream.arn
    }
  }
}
