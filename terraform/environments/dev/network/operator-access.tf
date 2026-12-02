# Give the private administration host its Systems Manager identity.
resource "aws_iam_role" "operator_host" {
  name = "kingdomgoods-dev-operator-host"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Action    = "sts:AssumeRole"
        Principal = { Service = "ec2.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "operator_host_ssm" {
  role       = aws_iam_role.operator_host.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "operator_host" {
  name = "kingdomgoods-dev-operator-host"
  role = aws_iam_role.operator_host.name
}

# Allow the private operator host to initiate HTTPS connections.
resource "aws_security_group" "operator_host" {
  name        = "kingdomgoods-dev-operator-host"
  description = "Security group for the private dev Session Manager host"
  vpc_id      = aws_vpc.dev.id

  tags = {
    Name = "kingdomgoods-dev-operator-host"
  }
}

resource "aws_vpc_security_group_egress_rule" "operator_host_https" {
  security_group_id = aws_security_group.operator_host.id
  description       = "Outbound HTTPS for Systems Manager and AWS APIs"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# Look up the current standard Amazon Linux 2023 x86_64 AMI.
data "aws_ssm_parameter" "operator_host_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Run the Session Manager operator host in a private application subnet.
resource "aws_instance" "operator_host" {
  ami                         = data.aws_ssm_parameter.operator_host_ami.value
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.application["usw2-az2"].id
  vpc_security_group_ids      = [aws_security_group.operator_host.id]
  iam_instance_profile        = aws_iam_instance_profile.operator_host.name
  associate_public_ip_address = false

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  tags = {
    Name = "kingdomgoods-dev-operator-host"
  }

  depends_on = [
    aws_iam_role_policy_attachment.operator_host_ssm,
    aws_vpc_security_group_egress_rule.operator_host_https
  ]
}