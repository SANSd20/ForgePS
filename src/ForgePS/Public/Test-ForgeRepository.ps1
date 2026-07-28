function Test-ForgeRepository
{
    <#
    .SYNOPSIS
        Determines whether a path is located within a Git repository.

    .DESCRIPTION
        Tests the supplied directory and returns $true when it is located
        within a Git repository.

        Returns $false when the directory exists but is not located within a
        Git repository.

        A terminating error is raised when the path does not exist, is not a
        directory, or Git is unavailable.

    .PARAMETER Path
        The directory to test.

        The current directory is used by default.

    .OUTPUTS
        System.Boolean

    .EXAMPLE
        Test-ForgeRepository

    .EXAMPLE
        Test-ForgeRepository -Path '/Users/example/Projects/MyProject'
    #>

    [CmdletBinding()]
    [OutputType([bool])]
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
        Test-ForgeGitInstalled | Out-Null

        try
        {
            Resolve-ForgeRepository -Path $Path | Out-Null
            $true
        }
        catch [System.InvalidOperationException]
        {
            $false
        }
    }
}