#!/bin/bash

# --- 自動錯誤處理 ---
# set -e: 當任何指令執行失敗時 (回傳非 0 的結束代碼)，立即終止腳本
# set -o pipefail: 在管線 (pipe) 中，只要有任何一個指令失敗，整個管線的結果就視為失敗
set -e
set -o pipefail

# 檢查是否提供了 EC2 Instance ID 作為參數
if [ -z "$1" ]; then
  echo "錯誤: 請提供 EC2 Instance ID。"
  echo "用法: $0 <instance-id>"
  exit 1
fi

INSTANCE_ID=$1

# 使用 AWS CLI 獲取 EC2 資訊。
# 由於 set -e 的存在，如果 ID 不存在或權限不足，腳本會在此處自動停止並顯示 AWS 錯誤訊息。
# 改用 --instance-ids，這是查詢特定 ID 的標準做法。
EC2_DATA=$(aws ec2 describe-instances \
  --instance-ids "$INSTANCE_ID" \
  --query "Reservations[].Instances[]" \
  --output json)

# 額外檢查：以防 AWS 指令成功但未回傳任何實例資料
if [ "$(echo "$EC2_DATA" | jq 'length')" -eq 0 ]; then
  echo "錯誤: AWS API 查詢成功，但找不到 Instance ID '$INSTANCE_ID' 的資訊。"
  echo "請再次檢查 ID 是否正確，或您所在的 AWS region 是否正確。"
  exit 1
fi

# 使用 jq 從 JSON 資料中提取各個欄位的值
# .[0] 是因為 describe-instances 回傳的是一個陣列
INSTANCE_TYPE=$(echo "$EC2_DATA" | jq -r '.[0].InstanceType')
STATE=$(echo "$EC2_DATA" | jq -r '.[0].State.Name')
LAUNCH_TIME=$(echo "$EC2_DATA" | jq -r '.[0].LaunchTime')
VPC_ID=$(echo "$EC2_DATA" | jq -r '.[0].VpcId')
SUBNET_ID=$(echo "$EC2_DATA" | jq -r '.[0].SubnetId')
PRIVATE_IP=$(echo "$EC2_DATA" | jq -r '.[0].PrivateIpAddress')
# 如果 PublicIpAddress 不存在或為 null，則回傳 "N/A"
PUBLIC_IP=$(echo "$EC2_DATA" | jq -r '.[0].PublicIpAddress // "N/A"')

# 格式化輸出
echo "=== EC2 Information ==="
printf "Instance ID   : %s\n" "$INSTANCE_ID"
printf "Instance Type : %s\n" "$INSTANCE_TYPE"
printf "State         : %s\n" "$STATE"
printf "Launch Time   : %s\n" "$LAUNCH_TIME"
printf "VPC ID        : %s\n" "$VPC_ID"
printf "Subnet ID     : %s\n" "$SUBNET_ID"
printf "Private IP    : %s\n" "$PRIVATE_IP"
printf "Public IP     : %s\n" "$PUBLIC_IP"

