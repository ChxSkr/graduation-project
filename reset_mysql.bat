@echo off
echo === Step 1: Stop MYSQL8 ===
net stop MYSQL8
timeout /t 3 /nobreak >nul

echo === Step 2: Start with skip-grant-tables ===
start "" "D:\Study\MySQL\mysql-8.4.7-winx64\bin\mysqld.exe" --defaults-file="C:\ProgramData\MySQL\MySQL Server 8.4\my.ini" --skip-grant-tables --shared-memory
timeout /t 10 /nobreak >nul

echo === Step 3: Reset password ===
"D:\Study\MySQL\mysql-8.4.7-winx64\bin\mysql.exe" -u root -e "FLUSH PRIVILEGES; ALTER USER 'root'@'localhost' IDENTIFIED BY '123456'; FLUSH PRIVILEGES;"
echo Exit code: %errorlevel%
timeout /t 2 /nobreak >nul

echo === Step 4: Kill mysqld ===
taskkill /F /IM mysqld.exe
timeout /t 5 /nobreak >nul

echo === Step 5: Start MYSQL8 service ===
net start MYSQL8
timeout /t 3 /nobreak >nul

echo === Step 6: Verify ===
"D:\Study\MySQL\mysql-8.4.7-winx64\bin\mysql.exe" -u root -p123456 -e "SELECT 'Password reset OK' AS result"
echo Exit code: %errorlevel%

echo === DONE ===
