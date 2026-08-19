module "sqs" {
  source                            = "./terraform-aws-sqs" #"terraform-aws-modules/sqs/aws"  
  for_each                          = { for queue in var.queues : queue.name => queue }

  name                              = try(each.value.name, "")
  fifo_queue                        = try(each.value.fifo_queue, false)
  content_based_deduplication       = try(each.value.content_based_deduplication, null)
  deduplication_scope               = try(each.value.deduplication_scope, null)
  fifo_throughput_limit             = try(each.value.fifo_throughput_limit, null)
  use_name_prefix                   = try(each.value.use_name_prefix, false)
  
  # Message configuration
  delay_seconds                     = try(each.value.delay_seconds, null)
  max_message_size                  = try(each.value.max_message_size, null)
  message_retention_seconds         = try(each.value.message_retention_seconds, null)
  receive_wait_time_seconds         = try(each.value.receive_wait_time_seconds, null)
  visibility_timeout_seconds        = try(each.value.visibility_timeout_seconds, null)
  
  # Encryption
  kms_master_key_id                 = try(each.value.kms_master_key_id, null)
  kms_data_key_reuse_period_seconds = try(each.value.kms_data_key_reuse_period_seconds, null)
  sqs_managed_sse_enabled           = try(each.value.sqs_managed_sse_enabled, true)
  
  # Redrive policy
  redrive_policy                    = try(each.value.redrive_policy, {})
  redrive_allow_policy              = try(each.value.redrive_allow_policy, {})
  
  # Dead Letter Queue
  create_dlq                        = try(each.value.create_dlq, false)
  dlq_name                          = try(each.value.dlq_name, null)
  dlq_content_based_deduplication   = try(each.value.dlq_content_based_deduplication, null)
  dlq_deduplication_scope           = try(each.value.dlq_deduplication_scope, null)
  dlq_delay_seconds                 = try(each.value.dlq_delay_seconds, null)
  # dlq_kms_data_key_reuse_period_seconds        = try(each.value.dlq_kms_data_key_reuse_period_seconds, null)
  dlq_kms_master_key_id             = try(each.value.dlq_kms_master_key_id, null)
  dlq_message_retention_seconds     = try(each.value.dlq_message_retention_seconds, null)
  dlq_receive_wait_time_seconds     = try(each.value.dlq_receive_wait_time_seconds, null)
  create_dlq_redrive_allow_policy   = try(each.value.create_dlq_redrive_allow_policy, true)
  dlq_redrive_allow_policy          = try(each.value.dlq_redrive_allow_policy, {})
  dlq_sqs_managed_sse_enabled       = try(each.value.dlq_sqs_managed_sse_enabled, true)
  dlq_fifo_throughput_limit         = try(each.value.dlq_fifo_throughput_limit, null)
  dlq_visibility_timeout_seconds    = try(each.value.dlq_visibility_timeout_seconds, null)
  
  # Queue Policy
  create_queue_policy               = try(each.value.create_queue_policy, false)
  source_queue_policy_documents     = try(each.value.source_queue_policy_documents, [])
  override_queue_policy_documents   = try(each.value.override_queue_policy_documents, [])
  queue_policy_statements           = try(each.value.queue_policy_statements, {})
  
  # Dead Letter Queue Policy
  create_dlq_queue_policy           = try(each.value.create_dlq_queue_policy, false)
  source_dlq_queue_policy_documents = try(each.value.source_dlq_queue_policy_documents, [])
  # override_dlq_queue_policy_documents  = try(each.value.override_dlq_queue_policy_documents, [])
  dlq_queue_policy_statements       = try(each.value.dlq_queue_policy_statements, {})
  
  # Tags
  tags                              = try(each.value.tags, {})
  dlq_tags                          = try(each.value.tags, {})
}