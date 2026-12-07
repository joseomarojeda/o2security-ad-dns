# Paso 8. Usuarios de prueba y permisos de reconciliación

$ou = "OU=Usuarios,OU=IDIRA,DC=o2security,DC=com"
"jperez","oojeda","mlopez","aauditor" | ForEach-Object {
  New-ADUser -Name $_ -SamAccountName $_ -UserPrincipalName "$_@o2security.com" -Path $ou `
    -AccountPassword (Read-Host -AsSecureString "Contraseña de $_") `
    -Enabled $true -PasswordNeverExpires $true -ChangePasswordAtLogon $false
}

Add-ADGroupMember CyberArk_Vault_Admins -Members jperez
Add-ADGroupMember CyberArk_Safe_Managers -Members oojeda
Add-ADGroupMember CyberArk_Users -Members mlopez
Add-ADGroupMember CyberArk_Auditors -Members aauditor

dsacls "CN=adm_servidores,OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com" /G `
  "O2SECURITY\svc_cyb_reconcile:CA;Reset Password" `
  "O2SECURITY\svc_cyb_reconcile:WP;pwdLastSet" `
  "O2SECURITY\svc_cyb_reconcile:WP;lockoutTime"

Get-ADUser -SearchBase "OU=Usuarios,OU=IDIRA,DC=o2security,DC=com" -Filter * -Properties MemberOf |
  Select-Object Name, Enabled, @{n="Grupos";e={($_.MemberOf | ForEach-Object { ($_ -split ",")[0] -replace "CN=" }) -join ", "}}

dsacls "CN=adm_servidores,OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com" | Select-String "svc_cyb_reconcile"

