# 1. 使用 Bitnami WordPress 官方映像作為基底
FROM bitnami/wordpress:latest

# 2. 安裝 AWS CLI v2
USER root
RUN install_packages curl unzip ca-certificates && \
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf awscliv2.zip aws

USER 1001