mock_provider "aws" {
  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock-ecs-role"
    }
  }
  mock_resource "aws_secretsmanager_secret" {
    defaults = {
      arn = "arn:aws:secretsmanager:eu-central-2:123456789012:secret:mock-secret"
    }
  }
  mock_resource "aws_cloudwatch_log_group" {
    defaults = {
      arn = "arn:aws:logs:eu-central-2:123456789012:log-group:/ecs/mock"
    }
  }
}

variables {
  name_prefix     = "sample-api"
  environment     = "prod"
  container_image = "123456789012.dkr.ecr.eu-central-2.amazonaws.com/sample-api:v1.0.0"
  secret_names    = ["db-password", "api-key"]
  tags            = { owner = "platform-team" }
}

run "defaults_to_zurich_and_applies_prod_guardrails" {
  command = plan

  assert {
    condition     = output.region == "eu-central-2"
    error_message = "Expected default AWS region to be eu-central-2 (Zurich)."
  }

  assert {
    condition     = aws_cloudwatch_log_group.app.retention_in_days == 90
    error_message = "Expected 90-day log retention in prod."
  }

  assert {
    condition     = aws_ecs_service.app.network_configuration[0].assign_public_ip == false
    error_message = "ECS tasks must not assign public IPs."
  }

  assert {
    condition     = aws_ecs_service.app.deployment_circuit_breaker[0].rollback == true
    error_message = "Deployment circuit breaker rollback must be enabled."
  }

  assert {
    condition     = length(output.secret_ids) == 2
    error_message = "Expected two provisioned secret shells."
  }

  assert {
    condition     = output.effective_tags["managed_by"] == "opentofu" && output.effective_tags["environment"] == "prod"
    error_message = "Mandatory governance tags must be merged."
  }

  assert {
    condition     = aws_appautoscaling_target.app.min_capacity == 1 && aws_appautoscaling_target.app.max_capacity == 4
    error_message = "Autoscaling target must mirror min_instances and max_instances."
  }

  assert {
    condition     = aws_appautoscaling_policy.cpu.target_tracking_scaling_policy_configuration[0].target_value == 70
    error_message = "CPU target tracking policy should default to 70%."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}

run "rejects_inverted_scaling_bounds" {
  command = plan

  variables {
    min_instances = 5
    max_instances = 2
  }

  expect_failures = [var.max_instances]
}
