function GenerateCodeCoverageReport {
    param(
        [string]$CoverageFile = "output.xml",
        [string]$ReportDirectory = "CoverageReport",
        [bool]$OpenReport = $true
    )

    Write-Host "Starting code coverage report generation..." -ForegroundColor Green

    try {
        dotnet-coverage collect "dotnet test" -f xml -o $CoverageFile
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Failed to run tests with coverage collection"
            return
        }
    }
    catch {
        Write-Error "Error running tests: $($_.Exception.Message)"
        return
    }

    if (!(Test-Path $CoverageFile)) {
        Write-Error "Coverage file '$CoverageFile' was not created"
        return
    }

    try {
        reportgenerator -reports:$CoverageFile -targetdir:$ReportDirectory -reporttypes:"Html"
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Failed to generate coverage report"
            return
        }
    }
    catch {
        Write-Error "Error generating report: $($_.Exception.Message)"
        return
    }

    $indexPath = Join-Path $ReportDirectory "index.html"
    if (Test-Path $indexPath) {
        if ($OpenReport) {
            try {
                Start-Process $indexPath
            }
            catch {
                Write-Warning "Could not open report automatically: $($_.Exception.Message)"
            }
        }
    }

    Write-Host "Code coverage report generation completed!" -ForegroundColor Green
}