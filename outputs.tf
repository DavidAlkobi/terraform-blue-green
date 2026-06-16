output "lb_dns_name" {
  description = "DNS name of the public application load balancer."
  value       = aws_lb.lb.dns_name
}

output "lb_url" {
  description = "HTTP URL of the public application load balancer."
  value       = "http://${aws_lb.lb.dns_name}"
}
