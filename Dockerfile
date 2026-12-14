FROM maven:3.9-eclipse-temurin-25-alpine AS builder
WORKDIR /build

COPY pom.xml .
RUN mvn -B dependency:go-offline

COPY src/ ./src/
RUN mvn -B -DskipTests package

ARG JAR_FILE=target/CrudRestApi-0.0.1-SNAPSHOT.jar

RUN ls -lah target/ && cp "$JAR_FILE" application.jar
RUN java -Djarmode=tools -jar application.jar \
    extract --layers --destination extracted

FROM eclipse-temurin:25-jre-alpine
WORKDIR /app

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY --from=builder /build/extracted/dependencies/ ./
COPY --from=builder /build/extracted/spring-boot-loader/ ./
COPY --from=builder /build/extracted/snapshot-dependencies/ ./
COPY --from=builder /build/extracted/application/ ./

USER appuser
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "application.jar"]