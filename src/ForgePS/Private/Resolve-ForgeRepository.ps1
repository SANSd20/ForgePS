function Resolve-ForgeRepository
{
    <#
    .SYNOPSIS
        Resolves the root directory of a Git repository.

    .DESCRIPTION
        Resolves the supplied path and asks Git to locate the top-level
        directory of the repository containing that path.

        The path may refer to the repository root or to any subdirectory inside
        the repository.

        A terminating error is raised when the path does not exist or is not
        located within a Git repository.

    .PARAMETER Path
        A directory located within the Git repository.

        The current directory is used by default.

    .OUTPUTS
        System.String

    .EXAMPLE
        Resolve-ForgeRepository

    .EXAMPLE
        Resolve-ForgeRepository -Path 'C:\Projects\ForgePS\src'
    #>

    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(
            Position = 0,
            ValueFromPipeline,
            ValueFromPipelineByPropertyName
        )]
        [Alias('FullName')]
        [ValidateNotNullOrEmpty()]
        [string]$Path = (Get-Location).Path
    )

    process
    {
        $resolvedPath = Resolve-Path `
            -LiteralPath $Path `
            -ErrorAction Stop

        if (-not (Test-Path -LiteralPath $resolvedPath.Path -PathType Container))
        {
            throw [System.ArgumentException]::new(
                "The path '$Path' is not a directory.",
                'Path'
            )
        }

        $gitResult = Invoke-ForgeGit `
            -ArgumentList @('rev-parse', '--show-toplevel') `
            -WorkingDirectory $resolvedPath.Path `
            -AllowFailure

        if (-not $gitResult.Succeeded)
        {
            throw [System.InvalidOperationException]::new(
                "The path '$($resolvedPath.Path)' is not located within a Git repository."
            )
        }

        $repositoryPath = $gitResult.Output.Trim()

        if ([string]::IsNullOrWhiteSpace($repositoryPath))
        {
            throw [System.InvalidOperationException]::new(
                "Git did not return a repository path for '$($resolvedPath.Path)'."
            )
        }

        [System.IO.Path]::GetFullPath($repositoryPath)
    }
}