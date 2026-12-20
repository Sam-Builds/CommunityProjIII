# Build context is the backend/ folder (see deploy-api.yml).
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY api/ ./api/
RUN dotnet publish api/ShopPos.Api.csproj -c Release -o /out

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /out .
RUN mkdir -p /data && chown app:app /data
USER app
ENV ASPNETCORE_URLS=http://+:5000 \
    ASPNETCORE_ENVIRONMENT=Production \
    ShopPos__DatabasePath=/data/shoppos.db
EXPOSE 5000
VOLUME ["/data"]
ENTRYPOINT ["dotnet", "ShopPos.Api.dll"]
