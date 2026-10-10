FROM eclipse-temurin:21-jdk AS build
WORKDIR /workspace
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN ./mvnw -B -q dependency:go-offline
COPY src/ src/
RUN ./mvnw -B -q package -DskipTests \
    && java -Djarmode=tools -jar target/backend-0.1.0-SNAPSHOT.jar extract --layers --destination target/layers

FROM eclipse-temurin:21-jre
RUN groupadd --system amansi && useradd --system --gid amansi --no-create-home amansi
WORKDIR /app
COPY --from=build --chown=amansi:amansi /workspace/target/layers/dependencies/ ./
COPY --from=build --chown=amansi:amansi /workspace/target/layers/spring-boot-loader/ ./
COPY --from=build --chown=amansi:amansi /workspace/target/layers/snapshot-dependencies/ ./
COPY --from=build --chown=amansi:amansi /workspace/target/layers/application/ ./
USER amansi
EXPOSE 8080
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75 -XX:+ExitOnOutOfMemoryError"
ENTRYPOINT ["java", "-jar", "/app/backend-0.1.0-SNAPSHOT.jar"]
