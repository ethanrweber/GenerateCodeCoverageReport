function GenerateCodeCoverageReport {
    <#
    .SYNOPSIS
    Generates code coverage reports for .NET solution
    
    .DESCRIPTION
    Runs dotnet test with coverage collection, generates HTML report using reportgenerator, and opens the report
    
    .PARAMETER CoverageFile
    Name of the coverage output file (default: "output.xml")
    
    .PARAMETER ReportDirectory
    Directory for the generated HTML report (default: "CoverageReport")
    
    .PARAMETER OpenReport
    Whether to automatically open the report in browser (default: $true)
    
    .EXAMPLE
    GenerateCodeCoverageReport
    
    .EXAMPLE
    GenerateCodeCoverageReport -CoverageFile "coverage.xml" -ReportDirectory "Reports" -OpenReport $false
    #>
    
    param(
        [string]$CoverageFile = "output.xml",
        [string]$ReportDirectory = "CoverageReport", 
        [bool]$OpenReport = $true
    )
    
    Write-Host "Starting code coverage report generation..." -ForegroundColor Green
    
    # Step 1: Run tests with coverage collection
    Write-Host "Running tests with coverage collection..." -ForegroundColor Yellow
    try {
        dotnet-coverage collect "dotnet test" -f xml -o $CoverageFile
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Failed to run tests with coverage collection"
            return
        }
        Write-Host "✓ Tests completed and coverage data collected" -ForegroundColor Green
    }
    catch {
        Write-Error "Error running tests: $($_.Exception.Message)"
        return
    }

    # Step 2: Verify coverage file was created
    if (!(Test-Path $CoverageFile)) {
        Write-Error "Coverage file '$CoverageFile' was not created"
        return
    }
    
    # Step 3: Generate HTML report using reportgenerator
    Write-Host "Generating HTML coverage report..." -ForegroundColor Yellow
    try {
        reportgenerator -reports:$CoverageFile -targetdir:$ReportDirectory -reporttypes:"Html"
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Failed to generate coverage report"
            return
        }
        Write-Host "✓ HTML coverage report generated in '$ReportDirectory'" -ForegroundColor Green
    }
    catch {
        Write-Error "Error generating report: $($_.Exception.Message)"
        return
    }
    
    # Step 4: Open the report if requested
    $indexPath = Join-Path $ReportDirectory "index.html"
    if (Test-Path $indexPath) {
        if ($OpenReport) {
            Write-Host "Opening coverage report..." -ForegroundColor Yellow
            try {
                Start-Process $indexPath
                Write-Host "✓ Coverage report opened in default browser" -ForegroundColor Green
            }
            catch {
                Write-Warning "Could not open report automatically: $($_.Exception.Message)"
                Write-Host "Report available at: $indexPath" -ForegroundColor Cyan
            }
        } else {
            Write-Host "Report available at: $indexPath" -ForegroundColor Cyan
        }
    } else {
        Write-Warning "Index file not found at expected location: $indexPath"
    }
    
    Write-Host "Code coverage report generation completed!" -ForegroundColor Green
}
