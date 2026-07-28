BeforeAll {
    Import-Module "$PSScriptRoot/../../src/ForgePS/ForgePS.psd1" -Force
}

Describe 'Test-ForgeGitInstalled' {

    It 'returns an object' {

        $result = Test-ForgeGitInstalled

        $result | Should -Not -BeNullOrEmpty
    }
}