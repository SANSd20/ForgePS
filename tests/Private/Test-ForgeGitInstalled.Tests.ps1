BeforeAll {
    . "$PSScriptRoot/../../src/ForgePS/Private/Test-ForgeGitInstalled.ps1"
}

Describe 'Test-ForgeGitInstalled' {

    It 'returns a result object when Git is available' {
        $result = Test-ForgeGitInstalled

        $result | Should -Not -BeNullOrEmpty
        $result.ExecutablePath | Should -Not -BeNullOrEmpty
        $result.Version | Should -Not -BeNullOrEmpty
    }
}
