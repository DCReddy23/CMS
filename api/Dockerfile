# Multi-stage build for API
FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app

# Copy parent pom
COPY pom.xml .
# Copy api module
COPY api/pom.xml api/
COPY api/src api/src/

# Build the application
RUN mvn clean package -pl api -am -DskipTests

# Runtime stage
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Copy the built jar
COPY --from=build /app/api/target/*.jar app.jar

# Run migrations and start the application
COPY api/src/main/resources/db/migration /app/migrations

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
