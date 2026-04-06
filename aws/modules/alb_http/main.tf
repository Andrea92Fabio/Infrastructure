############################################
# ALB (HTTP/HTTPS)
# - HTTP :80
# - HTTPS :443 (when enable_https = true)
# - Target group forwards to IP targets (kept ready for future use)
# - When reserved_only = true, listeners return a fixed 200 response so the ALB
#   stays healthy and clearly unused until a service is attached.
############################################

locals {
  tags    = var.tags
  lb_name = substr(replace("${var.name}-alb", ".", "-"), 0, 32)
  tg_name = substr(replace("${var.name}-default", ".", "-"), 0, 32)
}

# -------------------------
# Security Group
# -------------------------
resource "aws_security_group" "alb" {
  name        = "${var.name}-alb-sg"
  description = "ALB security group (HTTP/HTTPS)"
  vpc_id      = var.vpc_id

  # Wide egress (ALB → clients/targets as needed)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.tags

  # Prevent harmless desc edits from forcing replacement
  lifecycle {
    ignore_changes = [description]
  }
}

# Allow HTTP (80) from allowed CIDRs
resource "aws_security_group_rule" "alb_http_ingress" {
  type              = "ingress"
  security_group_id = aws_security_group.alb.id
  protocol          = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_blocks       = var.allowed_ingress_cidrs
  description       = "HTTP"
}

# Allow HTTPS (443) only when HTTPS is enabled
resource "aws_security_group_rule" "alb_https_ingress" {
  count             = var.enable_https ? 1 : 0
  type              = "ingress"
  security_group_id = aws_security_group.alb.id
  protocol          = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_blocks       = var.allowed_ingress_cidrs
  description       = "HTTPS"
}

# -------------------------
# The ALB (public, application)
# -------------------------
resource "aws_lb" "this" {
  name               = local.lb_name
  internal           = false
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [aws_security_group.alb.id]

  # Sensible default
  idle_timeout = 60

  # Make intent explicit: not used by EKS, kept for future services
  tags = merge(local.tags, {
    Purpose   = "ReservedForFutureServices"
    Notes     = "Not used by EKS. EKS uses NLB. Do not bind via TGB."
    ManagedBy = "Terraform"
  })
}

# -------------------------
# Default Target Group (HTTP, IP targets)
# -------------------------
resource "aws_lb_target_group" "default" {
  name        = local.tg_name
  vpc_id      = var.vpc_id
  protocol    = "HTTP"
  port        = 80
  target_type = "ip"

  health_check {
    protocol            = "HTTP"
    path                = "/"
    matcher             = "200-404"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }

  # Graceful drain
  deregistration_delay = 20

  tags = local.tags
}

# -------------------------
# Listeners
# -------------------------

# HTTPS listener (present only when enable_https = true)
resource "aws_lb_listener" "https" {
  count             = var.enable_https ? 1 : 0
  load_balancer_arn = aws_lb.this.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  # Reserved mode: fixed 200 so ALB stays healthy but unused
  dynamic "default_action" {
    for_each = var.reserved_only ? [1] : []
    content {
      type = "fixed-response"
      fixed_response {
        content_type = "text/plain"
        message_body = "ALB is provisioned and awaiting service attachment (non-EKS)."
        status_code  = "200"
      }
    }
  }

  # Active mode: forward to default target group
  dynamic "default_action" {
    for_each = var.reserved_only ? [] : [1]
    content {
      type             = "forward"
      target_group_arn = aws_lb_target_group.default.arn
    }
  }
}

# HTTP listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  # Reserved mode: fixed 200 so ALB stays healthy but unused
  dynamic "default_action" {
    for_each = var.reserved_only ? [1] : []
    content {
      type = "fixed-response"
      fixed_response {
        content_type = "text/plain"
        message_body = "ALB is provisioned and awaiting service attachment (non-EKS)."
        status_code  = "200"
      }
    }
  }

  # Active mode: forward to default target group
  dynamic "default_action" {
    for_each = var.reserved_only ? [] : [1]
    content {
      type             = "forward"
      target_group_arn = aws_lb_target_group.default.arn
    }
  }
}
