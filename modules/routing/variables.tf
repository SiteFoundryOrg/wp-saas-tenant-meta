
variable "ingress_entry" {
  type = object({
    name = string
    namespace = string
    host = string
    path = string
    service_name = string
    service_port = number
  })
}