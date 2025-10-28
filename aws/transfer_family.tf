# Transfer Family Server for SFTP
resource "aws_transfer_server" "sftp" {
  identity_provider_type = "SERVICE_MANAGED"
  protocols              = ["SFTP"]
  endpoint_type          = "PUBLIC"

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-sftp-server"
  })
}

# IAM Role for Transfer Family
resource "aws_iam_role" "transfer_user" {
  name = "${var.project_name}-transfer-user-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "transfer.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

resource "aws_iam_role_policy" "transfer_user" {
  name = "${var.project_name}-transfer-user-policy"
  role = aws_iam_role.transfer_user.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "${aws_s3_bucket.data.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.data.arn
      }
    ]
  })
}

# Transfer Family User
resource "aws_transfer_user" "main" {
  server_id = aws_transfer_server.sftp.id
  user_name = var.sftp_username
  role      = aws_iam_role.transfer_user.arn

  home_directory_type = "LOGICAL"

  home_directory_mappings {
    entry  = "/"
    target = "/${aws_s3_bucket.data.bucket}"
  }

  tags = var.common_tags
}

# Generate SSH Key for SFTP User
resource "tls_private_key" "sftp_key" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_transfer_ssh_key" "main" {
  server_id = aws_transfer_server.sftp.id
  user_name = aws_transfer_user.main.user_name
  body      = tls_private_key.sftp_key.public_key_openssh
}