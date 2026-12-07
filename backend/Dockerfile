# syntax=docker/dockerfile:1
# One image, two processes: the API (default) and the worker (override the entrypoint).
# Build context: the backend/ directory.

# T-175 L-5 / T-192: base images are pinned by multi-arch index digest (resolved 2026-11-20 with `docker buildx imagetools inspect`).
# The tag stays in the comment; Dependabot (docker ecosystem, .github/dependabot.yml) bumps tag and digest weekly.
# Tag: 10.0 (Docker allows no comment after an instruction).
FROM mcr.microsoft.com/dotnet/sdk:11.0@sha256:df45bb838cf806ad4436aac1bf2246187824dd6b87c7c6d08b35238a33a57112 AS build
WORKDIR /src

COPY global.json Directory.Build.props Directory.Packages.props nuget.config .editorconfig ./
COPY src/Zaghlol.Domain/Zaghlol.Domain.csproj src/Zaghlol.Domain/
COPY src/Zaghlol.Application/Zaghlol.Application.csproj src/Zaghlol.Application/
COPY src/Zaghlol.Infrastructure/Zaghlol.Infrastructure.csproj src/Zaghlol.Infrastructure/
COPY src/Zaghlol.Api/Zaghlol.Api.csproj src/Zaghlol.Api/
COPY src/Zaghlol.Workers/Zaghlol.Workers.csproj src/Zaghlol.Workers/
RUN dotnet restore src/Zaghlol.Api/Zaghlol.Api.csproj \
 && dotnet restore src/Zaghlol.Workers/Zaghlol.Workers.csproj

COPY src/ src/
COPY contracts/ contracts/
RUN dotnet publish src/Zaghlol.Api/Zaghlol.Api.csproj -c Release --no-restore -p:UseAppHost=false -o /app/api \
 && dotnet publish src/Zaghlol.Workers/Zaghlol.Workers.csproj -c Release --no-restore -p:UseAppHost=false -o /app/worker

# Chiseled (distroless-style) runtime: no shell, no package manager, non-root by default.
# Tag: 10.0-noble-chiseled
FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble-chiseled@sha256:9ff147edbb811d8943cef69d05ede5b54f1420e90e3485e2a09150b7ebc0a832 AS final
WORKDIR /app
COPY --from=build /app/api ./api
COPY --from=build /app/worker ./worker

ENV ASPNETCORE_ENVIRONMENT=Production \
    ASPNETCORE_HTTP_PORTS=8080 \
    DOTNET_EnableDiagnostics=0

# Numeric UID of the built-in non-root "app" user of the .NET images.
USER 1654:1654
EXPOSE 8080
ENTRYPOINT ["dotnet", "/app/api/Zaghlol.Api.dll"]
