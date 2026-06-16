module "vpc" {
  source             = "terraform-aws-modules/vpc/aws"
  version            = "6.6.1"
  name               = "my-vpc"
  cidr               = "10.0.0.0/16"
  azs                = ["us-east-1a", "us-east-1b"]
  private_subnets    = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets     = ["10.0.101.0/24", "10.0.102.0/24"]
  enable_nat_gateway = true
}

module "lb_sg" {
  source            = "terraform-aws-modules/security-group/aws//modules/http-80"
  version           = "6.0.0"
  name              = "lb-sg"
  description       = "Security group for load balancer with HTTP ports open to world"
  vpc_id            = module.vpc.vpc_id
  ingress_cidr_ipv4 = { world = "0.0.0.0/0" }
}

module "ec2_sg" {
  source            = "terraform-aws-modules/security-group/aws//modules/http-80"
  version           = "6.0.0"
  name              = "ec2-sg"
  description       = "Security group for ec2 instances with HTTP ports open to the load balancer"
  vpc_id            = module.vpc.vpc_id
  ingress_cidr_ipv4 = { vpc = module.vpc.vpc_cidr_block }
}

resource "aws_lb" "lb" {
  name               = "lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [module.lb_sg.id]
  subnets            = module.vpc.public_subnets
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "forward"

    forward {
      target_group {
        arn    = aws_lb_target_group.blue.arn
        weight = lookup(local.traffic_dist_map[var.traffic_distribution], "blue", 100)
      }

      target_group {
        arn    = aws_lb_target_group.green.arn
        weight = lookup(local.traffic_dist_map[var.traffic_distribution], "green", 0)
      }

      stickiness {
        enabled  = false
        duration = 1
      }
    }
  }
}
