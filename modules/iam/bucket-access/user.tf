resource "aws_iam_user" "wp_s3_user" {
  name = "wp-s3-user-${var.tenant_id}"
  path = "/wordpress/"   # 幫 user 分類，方便管理
}

# 把 policy attach 到 user
resource "aws_iam_user_policy_attachment" "wp_s3_attach" {
  user       = aws_iam_user.wp_s3_user.name
  policy_arn = aws_iam_policy.tenant_s3_policy.arn
}

# 建 access key
resource "aws_iam_access_key" "wp_s3_key" {
  user = aws_iam_user.wp_s3_user.name
}