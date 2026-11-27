@echo off
setlocal
cd /d "%~dp0"
set "HOST_IP="
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$route = Get-NetRoute -DestinationPrefix '0.0.0.0/0' | Sort-Object RouteMetric | Select-Object -First 1; Get-NetIPAddress -AddressFamily IPv4 -InterfaceIndex $route.ifIndex | Where-Object {$_.IPAddress -notlike '169.254*'} | Select-Object -First 1 -ExpandProperty IPAddress"`) do set "HOST_IP=%%I"
if not defined HOST_IP (
  echo No pude encontrar la direccion de esta red Wi-Fi.
  echo Conecta esta computadora a la red del aula e intenta de nuevo.
  pause
  exit /b 1
)
where py >nul 2>nul
if not errorlevel 1 (
  start "Servidor de la sala" /min py -3 -m http.server 8000 --bind 0.0.0.0
) else (
  where python >nul 2>nul
  if errorlevel 1 (
    echo Necesitas Python para iniciar el servidor local.
    echo Instala Python y vuelve a abrir este archivo.
    pause
    exit /b 1
  )
  start "Servidor de la sala" /min python -m http.server 8000 --bind 0.0.0.0
)
timeout /t 2 /nobreak >nul
start "" "http://%HOST_IP%:8000/reto_arboles_expresiones.html"
echo.
echo La sala esta abierta. Escanea el QR desde celulares conectados al mismo Wi-Fi.
echo No cierres la ventana del servidor hasta terminar.
pause
