@echo off
chcp 65001 >nul
title yy-claude - 停止后台服务
if not exist "%~dp0core\yy-agent.exe" (
  echo 未找到 core\yy-agent.exe，请确认在程序目录中运行。
  pause
  exit /b 1
)
echo 正在停止 yy-claude 后台守护进程...
"%~dp0core\yy-agent.exe" daemon stop
echo.
echo 后台服务已停止，现在可以安全移动或删除本目录。
echo （如之前开启过开机自启，请打开 start.bat 按 s 关闭。）
echo.
pause
exit /b 0
