# =========================================================
# Stage 1: Build file WAR bằng Maven + JDK 8
# =========================================================
FROM maven:3.8.6-openjdk-8 AS build

WORKDIR /app

# Copy pom.xml trước để tận dụng cache layer khi tải dependency
COPY pom.xml .
RUN mvn -B dependency:go-offline || true

# Copy toàn bộ source code rồi build
COPY src ./src
RUN mvn -B clean package -DskipTests

# =========================================================
# Stage 2: Runtime bằng Apache TomEE (Plume = có sẵn CDI, JAX-RS, JPA)
# Dùng TomEE thay vì Tomcat "trần" vì project dùng javaee-api (provided)
# =========================================================
FROM tomee:8-jre-8.0.9-plume

# Xoá app mặc định, copy file WAR build ở stage 1 vào làm ROOT app
RUN rm -rf /usr/local/tomee/webapps/ROOT
COPY --from=build /app/target/*.war /usr/local/tomee/webapps/ROOT.war

# Script khởi động: tự đổi cổng theo biến PORT mà Render cấp
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
