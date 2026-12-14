FROM eclipse-temurin:17-jre

WORKDIR /app

ENV TZ=Asia/Shanghai \
    JAVA_OPTS="-Xms256m -Xmx512m -Dfile.encoding=UTF-8"

# jar 由项目自带 JDK21 + Maven 离线构建：
#   tools\jdk-21.0.9\bin\java.exe -classpath tools\apache-maven-3.9.6\boot\plexus-classworlds-2.7.0.jar ...
#   或执行 tools/build-backend.sh package
COPY campus-backend/target/campus-life.jar /app/app.jar

RUN mkdir -p /app/uploads/avatar /app/uploads/post

EXPOSE 8080

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
