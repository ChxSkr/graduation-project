# 重置MySQL root密码脚本
$myini = "C:\ProgramData\MySQL\MySQL Server 8.4\my.ini"
$resetSql = "C:\Users\developer\Desktop\Graduation_Project_Workspace\reset_pwd.sql"
$mysqld = "D:\Study\MySQL\mysql-8.4.7-winx64\bin\mysqld.exe"
$mysql = "D:\Study\MySQL\mysql-8.4.7-winx64\bin\mysql.exe"

Write-Host "Step 1: Stop MYSQL8 service"
Stop-Service -Name "MYSQL8" -Force
Start-Sleep -Seconds 3

Write-Host "Step 2: Start mysqld with --skip-grant-tables"
$proc = Start-Process -FilePath $mysqld -ArgumentList "--defaults-file=`"$myini`"", "--skip-grant-tables", "--skip-networking", "--shared-memory" -PassThru -WindowStyle Hidden
Start-Sleep -Seconds 8

Write-Host "Step 3: Reset password"
& $mysql -u root --skip-grant-tables -e "FLUSH PRIVILEGES; ALTER USER 'root'@'localhost' IDENTIFIED BY '123456'; FLUSH PRIVILEGES;"
Write-Host "Exit code: $LASTEXITCODE"

Write-Host "Step 4: Stop mysqld"
Stop-Process -Id $proc.Id -Force
Start-Sleep -Seconds 3

Write-Host "Step 5: Start MYSQL8 service"
Start-Service -Name "MYSQL8"
Start-Sleep -Seconds 3

Write-Host "Step 6: Verify"
& $mysql -u root -p123456 -e "SELECT 'Password reset OK' AS result"
Write-Host "Exit code: $LASTEXITCODE"
