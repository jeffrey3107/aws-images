# Builds the API and the worker. The build context is the code repo. See build.sh.
FROM mcr.microsoft.com/dotnet/sdk:11.0-alpine AS build
WORKDIR /src
# Project files first, so packages are downloaded again only when they change.
COPY global.json Directory.Build.props ./
COPY src/PowerOps.Domain/*.csproj src/PowerOps.Domain/packages.lock.json src/PowerOps.Domain/
COPY src/PowerOps.Application/*.csproj src/PowerOps.Application/packages.lock.json src/PowerOps.Application/
COPY src/PowerOps.Infrastructure/*.csproj src/PowerOps.Infrastructure/packages.lock.json src/PowerOps.Infrastructure/
COPY src/PowerOps.Api/*.csproj src/PowerOps.Api/packages.lock.json src/PowerOps.Api/
COPY src/PowerOps.Worker/*.csproj src/PowerOps.Worker/packages.lock.json src/PowerOps.Worker/
RUN dotnet restore src/PowerOps.Api --locked-mode && dotnet restore src/PowerOps.Worker --locked-mode
COPY src/ src/
RUN dotnet publish src/PowerOps.Api -c Release --no-restore -o /out/api \
 && dotnet publish src/PowerOps.Worker -c Release --no-restore -o /out/worker

# Not Alpine: the SQL Server client needs ICU, which this image already has.
FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS runtime
WORKDIR /app
ENV URLS=http://+:8080 ASPNETCORE_HTTP_PORTS= DOTNET_EnableDiagnostics=0
EXPOSE 8080
USER $APP_UID
# The image has no curl, so bash asks for the health page itself.
HEALTHCHECK --interval=5s --timeout=5s --start-period=30s --retries=6 \
  CMD ["bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/8080 && printf 'GET /health/ready HTTP/1.0\\r\\n\\r\\n' >&3 && head -1 <&3 | grep -q ' 200 '"]

FROM runtime AS api
COPY --from=build /out/api .
ENTRYPOINT ["dotnet", "PowerOps.Api.dll"]

FROM runtime AS worker
COPY --from=build /out/worker .
ENTRYPOINT ["dotnet", "PowerOps.Worker.dll"]
