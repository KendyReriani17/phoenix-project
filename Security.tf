# 1. IAM Role for the EC2 Instance
resource "aws_iam_role" "phoenix_role" {
  name = "phoenix_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}
resource "aws_security_group" "phoenix_sg" {
  name        = "phoenix-sg"
  description = "Security group for Phoenix Self-Healing project"
  vpc_id      = aws_vpc.phoenix_vpc.id

  # Inbound: Allow SSH (Port 22) from your IP
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # For testing; ideally use your specific IP
  }

  # Inbound: Allow HTTP (Port 80) if your app needs it
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound: Allow all traffic (Required for CloudWatch Agent to send logs)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "Phoenix-SG" }
}
# 2. Attach CloudWatch Agent Policy (Allows instance to send logs)
resource "aws_iam_role_policy_attachment" "cw_policy" {
  role       = aws_iam_role.phoenix_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# 3. Instance Profile (The "ID Badge" the EC2 wears)
resource "aws_iam_instance_profile" "phoenix_profile" {
  name = "phoenix_instance_profile"
  role = aws_iam_role.phoenix_role.name
}