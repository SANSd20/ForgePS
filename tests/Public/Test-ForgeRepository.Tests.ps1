BeforeAll {
    Import-Module "$PSScriptRoot/../../src/ForgePS/ForgePS.psd1" -Force
}

Describe 'Test-ForgeRepository' {

    Context 'when the path is valid' {

        It 'returns $true when executed inside the ForgePS repository' {

        Test-ForgeRepository | Should -BeTrue

        }
        It 'returns $false for a directory that is not a Git repository' {
        
        Test-ForgeRepository /tmp | Should -BeFalse
        }

    }

    Context 'when the path is invalid' {

        It 'throws when the specified path does not exist' {

            { Test-ForgeRepository '/path/that/does/not/exist' } |
                Should -Throw -ExpectedMessage '*does not exist*'
        }
    }
}    