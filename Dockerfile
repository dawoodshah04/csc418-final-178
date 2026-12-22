
FROM eclipse-temurin:17-jre

WORKDIR /app

COPY target/shopcalc.jar app.jar

EXPOSE 8080

ENV APP_PORT=8080

CMD ["java", "-jar", "app.jar"]
