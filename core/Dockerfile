# Build stage: compiles the Spring Boot jar with Gradle (no local JDK needed)
FROM gradle:8.14-jdk21 AS build
WORKDIR /src
COPY settings.gradle.kts build.gradle.kts ./
RUN gradle --no-daemon -q dependencies > /dev/null || true
COPY src ./src
RUN gradle --no-daemon -q bootJar -x test

# Runtime stage: small JRE image, non-root user
FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S rise && adduser -S rise -G rise
WORKDIR /app
COPY --from=build /src/build/libs/rise-core.jar app.jar
USER rise
EXPOSE 8080
ENV JAVA_OPTS="-XX:MaxRAMPercentage=70 -XX:+ExitOnOutOfMemoryError"
HEALTHCHECK --interval=15s --timeout=5s --start-period=60s --retries=5 \
  CMD wget -qO- http://localhost:8080/actuator/health | grep -q '"UP"' || exit 1
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/app.jar"]
