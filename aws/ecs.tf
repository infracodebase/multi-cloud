# RStudio ECS Task Definition
resource "aws_ecs_task_definition" "rstudio" {
  family                   = "${var.project_name}-rstudio"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.rstudio_cpu
  memory                   = var.rstudio_memory
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name      = "rstudio"
      image     = "${aws_ecr_repository.rstudio.repository_url}:latest"
      essential = true

      portMappings = [
        {
          containerPort = 8787
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "DISABLE_AUTH"
          value = "true"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.rstudio.name
          awslogs-region        = data.aws_region.current.name
          awslogs-stream-prefix = "ecs"
        }
      }

      mountPoints = [
        {
          sourceVolume  = "efs-storage"
          containerPath = "/home/rstudio"
        }
      ]

      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost:8787/ || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 60
      }
    }
  ])

  volume {
    name = "efs-storage"

    efs_volume_configuration {
      file_system_id = aws_efs_file_system.main.id
      root_directory = "/"
    }
  }

  tags = var.common_tags
}

# Shiny ECS Task Definition
resource "aws_ecs_task_definition" "shiny" {
  family                   = "${var.project_name}-shiny"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.shiny_cpu
  memory                   = var.shiny_memory
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  container_definitions = jsonencode([
    {
      name      = "shiny"
      image     = "${aws_ecr_repository.shiny.repository_url}:latest"
      essential = true

      portMappings = [
        {
          containerPort = 3838
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.shiny.name
          awslogs-region        = data.aws_region.current.name
          awslogs-stream-prefix = "ecs"
        }
      }

      mountPoints = [
        {
          sourceVolume  = "efs-storage"
          containerPath = "/srv/shiny-server"
        }
      ]

      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost:3838/ || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 60
      }
    }
  ])

  volume {
    name = "efs-storage"

    efs_volume_configuration {
      file_system_id = aws_efs_file_system.main.id
      root_directory = "/"
    }
  }

  tags = var.common_tags
}

# RStudio ECS Service
resource "aws_ecs_service" "rstudio" {
  name            = "${var.project_name}-rstudio"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.rstudio.arn
  desired_count   = var.desired_capacity
  launch_type     = "FARGATE"

  network_configuration {
    security_groups = [aws_security_group.ecs.id]
    subnets         = aws_subnet.private[*].id
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.rstudio.arn
    container_name   = "rstudio"
    container_port   = 8787
  }

  depends_on = [aws_lb_listener.rstudio]

  tags = var.common_tags
}

# Shiny ECS Service
resource "aws_ecs_service" "shiny" {
  name            = "${var.project_name}-shiny"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.shiny.arn
  desired_count   = var.desired_capacity
  launch_type     = "FARGATE"

  network_configuration {
    security_groups = [aws_security_group.ecs.id]
    subnets         = aws_subnet.private[*].id
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.shiny.arn
    container_name   = "shiny"
    container_port   = 3838
  }

  depends_on = [aws_lb_listener.shiny]

  tags = var.common_tags
}

# Auto Scaling for RStudio
resource "aws_appautoscaling_target" "rstudio" {
  max_capacity       = var.max_capacity
  min_capacity       = var.min_capacity
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.rstudio.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"

  tags = var.common_tags
}

resource "aws_appautoscaling_policy" "rstudio_cpu" {
  name               = "${var.project_name}-rstudio-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.rstudio.resource_id
  scalable_dimension = aws_appautoscaling_target.rstudio.scalable_dimension
  service_namespace  = aws_appautoscaling_target.rstudio.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 70.0
  }
}

# Auto Scaling for Shiny
resource "aws_appautoscaling_target" "shiny" {
  max_capacity       = var.max_capacity
  min_capacity       = var.min_capacity
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.shiny.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"

  tags = var.common_tags
}

resource "aws_appautoscaling_policy" "shiny_cpu" {
  name               = "${var.project_name}-shiny-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.shiny.resource_id
  scalable_dimension = aws_appautoscaling_target.shiny.scalable_dimension
  service_namespace  = aws_appautoscaling_target.shiny.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = 70.0
  }
}