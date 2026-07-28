BeforeAll {
    Import-Module "$PSScriptRoot/../../src/ForgePS/ForgePS.psd1" -Force
}

Describe 'Test-ForgeRepository' {

    Context 'when the path is valid' {

        It 'returns $true when executed inside the ForgePS repository' {
            Test-ForgeRepository | Should -BeTrue
        }

        It 'returns $false for a directory that is not a Git repository' {
            $basePath = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath())
            $directoryPath = Join-Path -Path $basePath -ChildPath ("ForgePS-" + [System.Guid]::NewGuid().ToString())
            $previousCeilingDirectories = $env:GIT_CEILING_DIRECTORIES

            try {
                New-Item -ItemType Directory -Path $directoryPath -Force | Out-Null
                $env:GIT_CEILING_DIRECTORIES = $basePath

                Test-ForgeRepository -Path $directoryPath | Should -BeFalse
            }
            finally {
                if ($null -eq $previousCeilingDirectories) {
                    Remove-Item Env:GIT_CEILING_DIRECTORIES -ErrorAction SilentlyContinue
                }
                else {
                    $env:GIT_CEILING_DIRECTORIES = $previousCeilingDirectories
                }

                Remove-Item -LiteralPath $directoryPath -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    Context 'when the path is invalid' {

        It 'throws when the specified path does not exist' {
            { Test-ForgeRepository -Path (Join-Path -Path $TestDrive -ChildPath 'does-not-exist') } |
                Should -Throw -ExpectedMessage '*does not exist*'
        }
    }
}