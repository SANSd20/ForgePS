$privateFunctions = Get-ChildItem `
    -Path (Join-Path $PSScriptRoot 'Private') `
    -Filter '*.ps1' `
    -File

foreach ($function in $privateFunctions) {
    . $function.FullName
}

$publicFunctions = Get-ChildItem `
    -Path (Join-Path $PSScriptRoot 'Public') `
    -Filter '*.ps1' `
    -File

foreach ($function in $publicFunctions) {
    . $function.FullName
}

Export-ModuleMember -Function $publicFunctions.BaseName