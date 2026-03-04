resource "aws_instance" "phoenix_server" {
  ami                    = "ami-0c101f26f147fa7fd" # Amazon Linux 2023 (Free Tier)
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public_subnet.id
  iam_instance_profile   = aws_iam_instance_profile.phoenix_profile.name
  vpc_security_group_ids = [aws_security_group.phoenix_sg.id]

  # SCRATCH SCRIPT: This installs our app and the logging agent automatically
  user_data = <<-EOF
              #!/bin/bash
              # 1. Install Updates & CloudWatch Agent
              dnf update -y
              dnf install -y amazon-cloudwatch-agent

              # 2. Create a "Fake" App that generates logs
              cat << 'APP' > /home/ec2-user/app.sh
              #!/bin/bash
              while true; do
                echo "$(date) - INFO - System healthy" >> /var/log/phoenix.log
                # Every 10 iterations, simulate a crash signal
                if (( RANDOM % 10 == 0 )); then
                  echo "$(date) - ERROR - 500 Internal Server Error: Database Timeout" >> /var/log/phoenix.log
                fi
                sleep 5
              done
              APP
              chmod +x /home/ec2-user/app.sh
              nohup /home/ec2-user/app.sh &

              # 3. Configure CloudWatch Agent to watch /var/log/phoenix.log
              cat << 'CONFIG' > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
              {
                "logs": {
                  "logs_collected": {
                    "files": {
                      "collect_list": [
                        {
                          "file_path": "/var/log/phoenix.log",
                          "log_group_name": "/aws/app/phoenix-system",
                          "log_stream_name": "{instance_id}"
                        }
                      ]
                    }
                  }
                }
              }
              CONFIG

              # 4. Start the Agent
              /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json -s
              EOF

  tags = { Name = "Phoenix-Target-Server" }
}