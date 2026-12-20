# Build context is the backend/ folder (see deploy-api.yml).
# syntax=docker/dockerfile:1
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY api/ShopPos.Api.csproj ./api/
RUN --mount=type=cache,target=/root/.nuget/packages \
    dotnet restore api/ShopPos.Api.csproj
COPY api/ ./api/
RUN --mount=type=cache,target=/root/.nuget/packages \
    dotnet publish api/ShopPos.Api.csproj -c Release -o /out --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /out .
RUN mkdir -p /data && chown app:app /data
USER app
# Internal port only. Nothing on the host or the internet can reach it.
ENV ASPNETCORE_URLS=http://+:5071 \
    ASPNETCORE_ENVIRONMENT=Production \
    ShopPos__DatabasePath=/data/shoppos.db
EXPOSE 5071
VOLUME ["/data"]
ENTRYPOINT ["dotnet", "ShopPos.Api.dll"]
