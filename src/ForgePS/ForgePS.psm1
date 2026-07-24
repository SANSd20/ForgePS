# Load private functions.
$PrivateFunctions = Get-ChildItem `
    -Path (Join-Path $PSScriptRoot 'Private') `
    -Filter '*.ps1' `
    -File `
    -ErrorAction SilentlyContinue

foreach ($Function in $PrivateFunctions) {
    . $Function.FullName
}

# Load and export public functions.
$PublicFunctions = Get-ChildItem `
    -Path (Join-Path $PSScriptRoot 'Public') `
    -Filter '*.ps1' `
    -File `
    -ErrorAction SilentlyContinue

foreach ($Function in $PublicFunctions) {
    . $Function.FullName
}

Export-ModuleMember -Function $PublicFunctions.BaseName
