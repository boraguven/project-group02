# Stage 1: Build and publish inside the SDK image
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY *.csproj ./
RUN dotnet restore

COPY . ./
RUN dotnet publish -c Release -o /app/publish --no-restore

# Stage 2: Lightweight ASP.NET Core runtime image
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish ./

# .NET 8+ official images listen on 0.0.0.0:8080 by default
EXPOSE 8080
ENTRYPOINT ["dotnet", "Group02Api.dll"]