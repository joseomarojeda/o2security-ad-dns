# Paso 5. OU IDIRA y sub-OUs (equivalente de lo hecho en la consola)

New-ADOrganizationalUnit -Name "IDIRA" -Path "DC=o2security,DC=com" -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Servidores" -Path "OU=IDIRA,DC=o2security,DC=com" -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Usuarios" -Path "OU=IDIRA,DC=o2security,DC=com" -ProtectedFromAccidentalDeletion $true

# Verificación
Get-ADOrganizationalUnit -SearchBase "OU=IDIRA,DC=o2security,DC=com" -Filter * -Properties ProtectedFromAccidentalDeletion |
  Select-Object Name, DistinguishedName, ProtectedFromAccidentalDeletion
