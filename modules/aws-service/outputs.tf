output "region" {
  value = var.region
}

output "network_id" {
  value = aws_vpc.main.id
}

output "identity_id" {
  value = aws_iam_role.task.arn
}

output "secret_ids" {
  value = { for k, s in aws_secretsmanager_secret.app : k => s.arn }
}

output "service_id" {
  value = aws_ecs_service.app.id
}

output "effective_tags" {
  value = local.effective_tags
}
