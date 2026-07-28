function Test-ForgeGitInstalled
{
    <#
    .SYNOPSIS
        Determines whether Git is installed and available.

    .DESCRIPTION
        Locates the Git executable and retrieves its version information.

        If Git cannot be found or executed, the function throws a terminating
        error. Otherwise, it returns an object containing the executable path
        and version.

    .OUTPUTS
        PSCustomObject

    .EXAMPLE
        Test-ForgeGitInstalled
    #>

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    $gitCommand = Get-Command `
        -Name 'git' `
        -CommandType Application `
        -ErrorAction SilentlyContinue |
        Select-Object -First 1

    if ($null -eq $gitCommand)
    {
        throw [System.InvalidOperationException]::new(
            'Git is not installed or is not available through the PATH environment variable.'
        )
    }

    $versionOutput = & $gitCommand.Source --version 2>&1
    $exitCode = $LASTEXITCODE

    if ($exitCode -ne 0)
    {
        throw [System.InvalidOperationException]::new(
            "Git was found at '$($gitCommand.Source)', but its version could not be determined."
        )
    }

    $version = [string]$versionOutput -replace '^git version\s+', ''

    [pscustomobject]@{
        ExecutablePath = $gitCommand.Source
        Version        = $version.Trim()
    }
}