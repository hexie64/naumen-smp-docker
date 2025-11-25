#!/bin/sh
set -e


# Если директория data пуста — копируем дефолтные файлы
if [ -d "/opt/naumen/nausd4/data" ] && [ -z "$(ls -A /opt/naumen/nausd4/data 2>/dev/null)" ]; then
  echo "Initializing /opt/naumen/nausd4/data ..."
  cp -r /opt/naumen/nausd4/default/data/ /opt/naumen/nausd4/
fi

# Если директория logs пуста — копируем дефолтный лог
if [ -d "/opt/naumen/nausd4/logs" ] && [ -z "$(ls -A /opt/naumen/nausd4/logs 2>/dev/null)" ]; then
  echo "Initializing /opt/naumen/nausd4/logs ..."
  cp -r /opt/naumen/nausd4/default/logs/ /opt/naumen/nausd4/
fi

# Если директория logs пуста — копируем дефолтный конфигурацию
if [ -d "/opt/naumen/nausd4/conf" ] && [ -z "$(ls -A /opt/naumen/nausd4/conf 2>/dev/null)" ]; then
  echo "Initializing /opt/naumen/nausd4/conf ..."
  cp -r /opt/naumen/nausd4/default/conf/ /opt/naumen/nausd4/
fi

# Удаляем старый PID
rm -f /opt/naumen/nausd4/tomcat/temp/catalina.pid

# Запускаем Tomcat в фоне
/opt/naumen/nausd4/tomcat/bin/startup.sh

# Лог
exec tail -f /opt/naumen/nausd4/logs/sdng.log
