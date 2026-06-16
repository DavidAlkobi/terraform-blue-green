data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_instance" "blue" {
  count                  = var.enable_blue_deployment ? var.blue-instance-count : 0
  ami                    = data.aws_ami.amazon_linux.id
  subnet_id              = module.vpc.private_subnets[count.index % length(module.vpc.private_subnets)]
  vpc_security_group_ids = [module.ec2_sg.id]
  instance_type          = "t2.micro"
  user_data = templatefile("${path.module}/app.sh",
  { file_content = "version 1.0 - #${count.index}" })
}

resource "aws_lb_target_group" "blue" {
  name     = "blue-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id

  health_check {
    path     = "/"
    protocol = "HTTP"
    interval = 30
    timeout  = 5
  }
}

resource "aws_lb_target_group_attachment" "blue-attachment" {
  count            = length(aws_instance.blue)
  target_group_arn = aws_lb_target_group.blue.arn
  target_id        = aws_instance.blue[count.index].id
  port             = 80
}
