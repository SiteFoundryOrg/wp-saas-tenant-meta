output "wp_s3_access_key_id" {
  value = aws_iam_access_key.wp_s3_key.id
}

output "wp_s3_secret_access_key" {
  value     = aws_iam_access_key.wp_s3_key.secret
  sensitive = true
}