# Multi-stage build for Jackett
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copy project files first for better caching
COPY ["src/Jackett.Server/Jackett.Server.csproj", "Jackett.Server/"]
COPY ["src/Jackett.Common/Jackett.Common.csproj", "Jackett.Common/"]
COPY ["src/DateTimeRoutines/DateTimeRoutines.csproj", "DateTimeRoutines/"]
COPY ["src/Directory.Build.props", "./"]
COPY README.md LICENSE /

# Restore dependencies
RUN dotnet restore "Jackett.Server/Jackett.Server.csproj"

# Copy the rest of the source code
COPY src/ .

# Build and Publish
WORKDIR "/src/Jackett.Server"
RUN dotnet publish "Jackett.Server.csproj" -c Release -f net9.0 -o /app/publish /p:UseAppHost=false

# Runtime image
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
COPY --from=build /app/publish .

# Environment variables for configuration persistence
ENV XDG_CONFIG_HOME=/config
ENV XDG_DATA_HOME=/config
ENV IPLogging=true

# Expose port
EXPOSE 9117

# Volume for persistence
VOLUME /config

ENTRYPOINT ["dotnet", "jackett.dll", "--NoRestart"]
