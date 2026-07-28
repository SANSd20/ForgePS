function Invoke-ForgeGit
{
    <#
    .SYNOPSIS
        Executes a Git command.

    .DESCRIPTION
        Provides a centralized interface for running Git commands within
        ForgePS.

        The function captures Git output and the process exit code. Failed Git
        commands produce terminating errors unless AllowFailure is specified.

    .PARAMETER ArgumentList
        The arguments passed to the Git executable.

    .PARAMETER WorkingDirectory
        The directory in which the Git command is executed.

        The current directory is used by default.

    .PARAMETER AllowFailure
        Returns the Git result object instead of throwing when Git exits with
        a nonzero exit code.

    .OUTPUTS
        PSCustomObject

    .EXAMPLE
        Invoke-ForgeGit -ArgumentList @('status', '--porcelain')

    .EXAMPLE
        Invoke-ForgeGit `
            -ArgumentList @('branch', '--show-current') `
            -WorkingDirectory 'C:\Projects\ForgePS'

    .EXAMPLE
        Invoke-ForgeGit `
            -ArgumentList @('rev-parse', '--show-toplevel') `
            -AllowFailure
    #>

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string[]]$ArgumentList,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$WorkingDirectory = (Get-Location).Path,

        [Parameter()]
        [switch]$AllowFailure
    )

    $resolvedWorkingDirectory = Resolve-Path `
        -LiteralPath $WorkingDirectory `
        -ErrorAction Stop

    if (-not (Test-Path -LiteralPath $resolvedWorkingDirectory.Path -PathType Container))
    {
        throw [System.IO.DirectoryNotFoundException]::new(
            "The working directory '$WorkingDirectory' does not exist or is not a directory."
        )
    }

    $gitInstallation = Test-ForgeGitInstalled

    Write-Verbose (
        "Running Git command in '{0}': git {1}" -f
        $resolvedWorkingDirectory.Path,
        ($ArgumentList -join ' ')
    )

    Push-Location -LiteralPath $resolvedWorkingDirectory.Path

    try
    {
        $outputLines = @(
            & $gitInstallation.ExecutablePath @ArgumentList 2>&1 |
            ForEach-Object {
                $_.ToString()
            }
        )

        $exitCode = $LASTEXITCODE
    }
    finally
    {
        Pop-Location
    }

    $result = [pscustomobject]@{
        PSTypeName       = 'ForgePS.GitCommandResult'
        Arguments        = $ArgumentList
        WorkingDirectory = $resolvedWorkingDirectory.Path
        ExitCode         = $exitCode
        Succeeded        = $exitCode -eq 0
        Output           = $outputLines -join [Environment]::NewLine
    }

    if (-not $result.Succeeded -and -not $AllowFailure)
    {
        $message = "Git command failed with exit code ${exitCode}: git $($ArgumentList -join ' ')"

        if (-not [string]::IsNullOrWhiteSpace($result.Output))
        {
            $message += [Environment]::NewLine + $result.Output
        }

        throw [System.InvalidOperationException]::new($message)
    }

    $result
}