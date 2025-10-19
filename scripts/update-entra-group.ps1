<#
.SYNOPSIS
    Add or remove users from an Entra ID group by UPN list.
.DESCRIPTION
    Uses Microsoft Graph PowerShell SDK. No secrets are stored here.
#>

param(
    [Parameter(Mandatory=$true)][string]$GroupObjectId = "<GROUP_OBJECT_ID>",
    [Parameter(Mandatory=$true)][string]$CsvPath,
    [ValidateSet("Add","Remove")][string]$Action = "Add"
)

Write-Host "Connecting to Microsoft Graph..." -ForegroundColor Cyan
# Connect-MgGraph -Scopes "Group.ReadWrite.All"  # Uncomment in real use

# $users = Import-Csv -Path $CsvPath
# foreach($u in $users){
#   $user = Get-MgUser -UserId $u.UPN
#   if($Action -eq "Add"){
#       New-MgGroupMember -GroupId $GroupObjectId -DirectoryObjectId $user.Id
#   } else {
#       Remove-MgGroupMemberByRef -GroupId $GroupObjectId -DirectoryObjectId $user.Id -ErrorAction SilentlyContinue
#   }
# }

Write-Host "Template only: replace with your operational code." -ForegroundColor Yellow