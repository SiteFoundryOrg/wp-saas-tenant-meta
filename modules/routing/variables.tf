
variable "ingress_entry" {
  type = object({
    name         = string
    namespace    = string
    hosts        = list(string)
    path         = string
    service_name = string
    service_port = number
  })
}