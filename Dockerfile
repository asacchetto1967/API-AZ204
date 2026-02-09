# Stage 1: Build
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY ["az204.csproj", "./"]
RUN dotnet restore "az204.csproj"

COPY . .
RUN dotnet build "az204.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "az204.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Stage 2: Runtime
FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app

COPY --from=publish /app/publish .

EXPOSE 8080

ENV ASPNETCORE_URLS=http://+:8080

ENTRYPOINT ["dotnet", "az204.dll"]
