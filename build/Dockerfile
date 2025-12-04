# 使用 Debian 標準基礎映像檔（包含 bash 等基本工具）
FROM debian:stable

# 這是主要步驟，合併成一個 RUN 層以減少最終映像檔大小
RUN apt-get update && \
    # 1. 安裝 kubectl 所需的依賴套件 (curl、unzip、ca-certificates、wget 等)
    apt-get install -y python3 apt-transport-https ca-certificates curl unzip wget gnupg jq && \
    
    # --- 開始安裝 Kubectl (Method 2: 使用 apt 套件管理工具) ---
    # 2. 建立 keyrings 目錄
    mkdir -p /etc/apt/keyrings && \
    
    # 3. 下載 Kubernetes 套件倉庫的公鑰並儲存到 /etc/apt/keyrings
    curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.31/deb/Release.key | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg && \
    
    # 4. 新增 Kubernetes APT 倉庫到 sources.list.d
    echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.31/deb/ /' | tee /etc/apt/sources.list.d/kubernetes.list && \
    
    # 5. 再次更新 apt 索引，使新的倉庫生效
    apt-get update && \
    
    # 6. 安裝 kubectl
    apt-get install -y kubectl && \
    
    # --- 結束安裝 Kubectl ---
    
    # --- 開始安裝 AWS CLI v2 (使用您原有的步驟) ---
    # 7. 下載 AWS CLI v2 安裝包
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    
    # 8. 解壓縮
    unzip awscliv2.zip && \
    
    # 9. 執行安裝腳本 (預設安裝到 /usr/local/aws-cli)
    ./aws/install && \
    
    # 10. 清理下載和解壓後的檔案
    rm -rf awscliv2.zip aws && \
    
    # 11. 驗證安裝
    kubectl version --client && \
    aws --version && \
    bash --version && \
    # 驗證 kubectl 在 PATH 中
    which kubectl && \
    # 驗證 kubectl 可執行
    kubectl --help > /dev/null && \
    
    # 12. 清理 apt 快取以減少映像檔大小
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 確保 bash 是預設 shell
SHELL ["/bin/bash", "-c"]

# 確保 kubectl 和 aws cli 在 PATH 中
ENV PATH="/usr/local/bin:/usr/bin:/bin:/usr/local/aws-cli/bin:${PATH}"