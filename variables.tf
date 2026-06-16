variable "enable_blue_deployment" {
  description = "Whether to enable the blue deployment"
  type        = bool
  default     = true
}

variable "blue-instance-count" {
  description = "Number of instances in the blue deployment"
  type        = number
  default     = 2
}

variable "enable_green_deployment" {
  description = "Whether to enable the green deployment"
  type        = bool
  default     = true
}

variable "green-instance-count" {
  description = "Number of instances in the green deployment"
  type        = number
  default     = 2
}

variable "traffic_distribution" {
  description = "Levels of traffic distribution"
  type        = string

  validation {
    condition     = contains(["blue", "blue-90", "split", "green-90", "green"], var.traffic_distribution)
    error_message = "traffic_distribution must be one of: blue, blue-90, split, green-90, green."
  }
}

locals {
  traffic_dist_map = {
    blue = {
      blue  = 100
      green = 0
    }
    blue-90 = {
      blue  = 90
      green = 10
    }
    split = {
      blue  = 50
      green = 50
    }
    green-90 = {
      blue  = 10
      green = 90
    }
    green = {
      blue  = 0
      green = 100
    }
  }
}
