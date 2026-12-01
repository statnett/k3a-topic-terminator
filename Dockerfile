FROM maven:3-eclipse-temurin-25@sha256:a137daeb54bf7f7af6f4849f13485d5760be6246b4a2af064432c38deac3d27e AS builder
WORKDIR /workspace
COPY pom.xml pom.xml
# Tests are run outside docker-build
RUN mvn dependency:resolve -DincludeScope=runtime
COPY src/main src/main
RUN mvn --batch-mode -Dmaven.test.skip=true package

FROM eclipse-temurin:25.0.5.1_2-jre-alpine@sha256:69c2a26e9894016e274c880fa542956d005b3755f84db765145185e87405bd89
WORKDIR /app
COPY --from=builder /workspace/target/k3a-topic-terminator.jar ./
RUN apk update \
  && apk upgrade \
  && rm -rf /var/cache/apk/*

ENTRYPOINT ["java", "-jar", "k3a-topic-terminator.jar"]
