FROM eclipse-temurin:8-jre
WORKDIR /app

COPY distribution/proxy-server-0.1/ /app/

EXPOSE 4900 4993 8090
VOLUME ["/app/logs", "/root/.lanproxy"]

CMD ["java", "-Dapp.home=/app", "-Xms64m", "-Xmx1024m", "-classpath", "/app/conf:/app/lib/*", "org.fengfei.lanproxy.server.ProxyServerContainer"]
