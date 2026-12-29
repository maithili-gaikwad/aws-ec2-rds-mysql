param(
    [string]$KeyFile = ""
)

$ErrorActionPreference = "Stop"

if (-not $KeyFile) {
    $KeyFile = (terraform output -raw generated_key_path 2>$null)
}

if (-not $KeyFile -or -not (Test-Path $KeyFile)) {
    Write-Error "SSH private key not found. Usage: .\scripts\connect-rds-via-ec2.ps1 -KeyFile <path-to-key.pem>"
    exit 1
}

$ec2Ip   = terraform output -raw ec2_public_ip
$rdsHost = terraform output -raw rds_endpoint
$rdsPort = terraform output -raw rds_port
$dbUser  = terraform output -raw db_username
$dbName  = terraform output -raw db_name

Write-Host "Connecting to RDS ($rdsHost`:$rdsPort/$dbName) via EC2 ($ec2Ip)..."
ssh -t -i $KeyFile "ec2-user@$ec2Ip" "mysql -h '$rdsHost' -P '$rdsPort' -u '$dbUser' -p '$dbName'"
