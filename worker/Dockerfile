# Multi-stage build for Worker
FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app

# Copy parent pom
COPY pom.xml .
# Copy worker module
COPY worker/pom.xml worker/
COPY worker/src worker/src/

# Build the application
RUN mvn clean package -pl worker -am -DskipTests

# Runtime stage
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Copy the built jar
COPY --from=build /app/worker/target/*.jar app.jar

EXPOSE 8081

ENTRYPOINT ["java", "-jar", "app.jar"]
