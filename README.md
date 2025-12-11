歐哥的AWS第一週課程作業
按region的EC2 instance ID列出EC2 資訊的shell script

使用方法與輸出格式為
$ sh ./ec2_info.sh i-0123456789abcdef0
=== EC2 Information ===
Instance ID   : i-0123456789abcdef0
Instance Type : t3.micro
State         : running
Launch Time   : 2025-01-01T10:00:00Z
VPC ID        : vpc-12345678
Subnet ID     : subnet-98765432
Private IP    : 10.0.1.25
Public IP     : 3.115.22.53
