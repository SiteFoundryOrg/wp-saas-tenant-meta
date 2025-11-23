output "wordpress" {
  description = "WordPress URLs for each host"
  value = {
    for host in local.ingress_hosts : host => {
      url       = "https://${host}"
      admin_url = "https://${host}/wp-admin"
      login_url = "https://${host}/wp-login.php"
    }
  }
}

