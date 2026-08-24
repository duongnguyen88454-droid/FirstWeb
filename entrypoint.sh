#!/bin/sh
set -e

# Render cấp cổng qua biến môi trường PORT, container BẮT BUỘC phải lắng nghe đúng cổng này.
# Nếu chạy local không có PORT thì mặc định dùng 8080.
PORT="${PORT:-8080}"

echo "Configuring TomEE to listen on port ${PORT}..."
sed -i "s/port=\"8080\"/port=\"${PORT}\"/" /usr/local/tomee/conf/server.xml

exec catalina.sh run
