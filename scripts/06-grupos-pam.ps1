# Paso 6. OU y grupos de seguridad para el PAM

$base = "OU=IDIRA,DC=o2security,DC=com"

New-ADOrganizationalUnit -Name "Grupos" -Path $base -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "CuentasServicio" -Path $base -ProtectedFromAccidentalDeletion $true

$ouGrupos = "OU=Grupos,$base"
"CyberArk_Vault_Admins","CyberArk_Safe_Managers","CyberArk_Auditors","CyberArk_Users","CyberArk_Admins","Srv_Admins" |
  ForEach-Object { New-ADGroup -Name $_ -GroupScope Global -GroupCategory Security -Path $ouGrupos }

# Verificación

Get-ADOrganizationalUnit -SearchBase "OU=IDIRA,DC=o2security,DC=com" -Filter * | Select-Object Name, DistinguishedName
Get-ADGroup -SearchBase "OU=Grupos,OU=IDIRA,DC=o2security,DC=com" -Filter * |
  Select-Object Name, GroupScope, GroupCategory
