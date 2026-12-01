# Build context: repository root (the build needs contracts/ as well as core/)
#   docker build -f core/Dockerfile -t rise-core .

# Build stage: compiles and tests with Gradle (no local JDK needed)
FROM gradle:9.9.3-jdk21 AS build
WORKDIR /src
COPY contracts ./contracts
COPY core/settings.gradle.kts core/build.gradle.kts ./core/
WORKDIR /src/core
RUN gradle --no-daemon -q dependencies > /dev/null || true
COPY core/src ./src
RUN gradle --no-daemon -q bootJar

# Runtime stage: small JRE image, non-root user
FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S rise && adduser -S rise -G rise
WORKDIR /app
COPY --from=build /src/core/build/libs/rise-core.jar app.jar
USER rise
EXPOSE 8080
ENV JAVA_OPTS="-XX:MaxRAMPercentage=70 -XX:+ExitOnOutOfMemoryError"
HEALTHCHECK --interval=15s --timeout=5s --start-period=60s --retries=5 \
  CMD wget -qO- http://localhost:8080/actuator/health | grep -q '"UP"' || exit 1
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/app.jar"]
