data "aws_iam_policy_document" "tenant_s3_policy" {
  # 允許 tenant 列出自己的資料夾
  statement {
    sid    = "AllowTenantListOwnFolder"
    effect = "Allow"
    actions = [
      "s3:ListBucket"
    ]
    resources = [
      "arn:aws:s3:::${var.bucket_name}"
    ]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${var.tenant_id}/*"]
    }
  }

  # 允許 tenant 讀寫刪除自己的物件
  statement {
    sid    = "AllowTenantReadWriteObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      "arn:aws:s3:::${var.bucket_name}/${var.tenant_id}/*"
    ]
  }
}

resource "aws_iam_policy" "tenant_s3_policy" {
  name        = "wp-saas-tenant-s3-policy-${var.tenant_id}"
  description = "S3 access policy for tenant ${var.tenant_id}"
  policy      = data.aws_iam_policy_document.tenant_s3_policy.json
}