FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
# Restaura antes de copiar o código para aproveitar o cache de camadas.
COPY src/Lanni.Api/Lanni.Api.csproj src/Lanni.Api/
COPY src/Lanni.Domain/Lanni.Domain.csproj src/Lanni.Domain/
COPY src/Lanni.Infrastructure/Lanni.Infrastructure.csproj src/Lanni.Infrastructure/
RUN dotnet restore src/Lanni.Api/Lanni.Api.csproj
COPY src/ src/
RUN dotnet publish src/Lanni.Api/Lanni.Api.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
EXPOSE 8080
ENTRYPOINT ["dotnet", "Lanni.Api.dll"]
