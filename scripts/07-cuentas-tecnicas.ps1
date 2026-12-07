# Paso 7. Política de contraseñas y cuentas técnicas del PAM

Set-ADDefaultDomainPasswordPolicy -Identity o2security.com -MinPasswordAge 0.00:00:00
Get-ADDefaultDomainPasswordPolicy

$ou = "OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com"
"cyberark.admin","svc_cyberark_bind","adm_servidores","svc_cyb_reconcile","svc_cyb_discovery" | ForEach-Object {
  New-ADUser -Name $_ -SamAccountName $_ -UserPrincipalName "$_@o2security.com" -Path $ou `
    -AccountPassword (Read-Host -AsSecureString "Contraseña de $_") `
    -Enabled $true -PasswordNeverExpires $true -ChangePasswordAtLogon $false
}

Add-ADGroupMember CyberArk_Admins -Members cyberark.admin
Add-ADGroupMember Srv_Admins -Members adm_servidores

# Verificación

Get-ADUser -SearchBase "OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com" -Filter * -Properties PasswordNeverExpires |
  Select-Object Name, Enabled, PasswordNeverExpires
Get-ADGroupMember CyberArk_Admins | Select-Object Name
Get-ADGroupMember Srv_Admins | Select-Object Name
