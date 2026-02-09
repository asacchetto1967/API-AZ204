# ASP.NET Core Web API Project

This is a new ASP.NET Core 8.0 Web API project created following Visual Studio conventions.

## Project Structure

- **Program.cs** - Entry point and application configuration
- **Properties/launchSettings.json** - Launch and debug configurations
- **appsettings.json** - Configuration file (production)
- **appsettings.Development.json** - Configuration file (development)
- **az204.http** - HTTP file for testing API endpoints
- **az204.csproj** - Project file with dependencies and settings

## Features

- Minimal APIs for building HTTP endpoints
- Swagger/OpenAPI integration for API documentation
- HTTPS support and redirection
- .NET 8.0 target framework
- Nullable reference types enabled
- Implicit usings enabled

## Running the Project

### Prerequisites
- .NET 8.0 SDK installed

### Build the Project
```bash
dotnet build
```

### Run the Project
```bash
dotnet run
```

The API will be available at `https://localhost:5001` (HTTPS) or `http://localhost:5000` (HTTP).

### Access Swagger Documentation
When running in development, visit:
- https://localhost:5001/swagger

## Sample Endpoint

The project includes a sample `/weatherforecast` GET endpoint that returns weather forecast data.

## Debugging

To debug the project, press F5 in Visual Studio Code or run:
```bash
dotnet run
```

The application is configured to attach a debugger when launched from VS Code.

## Dependencies

- Microsoft.AspNetCore.OpenApi (8.0.23)
- Swashbuckle.AspNetCore (6.6.2)

## Next Steps

1. Modify the sample endpoint or add new endpoints as needed
2. Add your business logic and services
3. Configure authentication/authorization if needed
4. Update appsettings files with your configuration values
