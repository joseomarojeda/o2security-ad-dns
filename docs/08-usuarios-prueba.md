# Paso 8. Usuarios de prueba y permisos de reconciliación

<sub>Paso 8 de 8 · [Índice](../README.md#pasos)</sub>

> [!WARNING]
> Cada usuario de prueba va en un solo grupo de rol. Si queda en dos, CyberArk le suma los permisos de ambos.

## Usuarios de prueba

Para probar cada rol de CyberArk creé un usuario por grupo, en `OU=Usuarios`. Cada uno va en un solo grupo de rol: si un usuario queda en dos, CyberArk le da la suma de permisos, y un usuario normal que además esté en auditores puede ver las cuentas de todos los safes.

| Usuario | Grupo | Rol en CyberArk |
|---|---|---|
| `jperez` | `CyberArk_Vault_Admins` | Administrador |
| `oojeda` | `CyberArk_Safe_Managers` | Administra safes |
| `mlopez` | `CyberArk_Users` | Se conecta a servidores |
| `aauditor` | `CyberArk_Auditors` | Auditor |

Se crean sin "cambiar contraseña en el siguiente inicio de sesión". La integración LDAP del laboratorio va sin LDAPS, y sin conexión cifrada el AD no acepta cambios de contraseña desde CyberArk, así que el primer inicio de sesión fallaría.

```powershell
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
```

## Permisos de la cuenta de reconciliación

Si alguien cambia la contraseña de `adm_servidores` por fuera de CyberArk, el CPM ya no la conoce y no puede entrar con ella. Para recuperarla usa `svc_cyb_reconcile`, que resetea la contraseña. Esa cuenta no necesita ser Domain Admin: le di solo tres permisos y únicamente sobre `adm_servidores`.

| Permiso | Para qué |
|---|---|
| Reset Password | Poner una contraseña nueva sin conocer la anterior. |
| Escribir `pwdLastSet` | Registrar la fecha del cambio. |
| Escribir `lockoutTime` | Desbloquear la cuenta si quedó bloqueada. |

```powershell
dsacls "CN=adm_servidores,OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com" /G `
  "O2SECURITY\svc_cyb_reconcile:CA;Reset Password" `
  "O2SECURITY\svc_cyb_reconcile:WP;pwdLastSet" `
  "O2SECURITY\svc_cyb_reconcile:WP;lockoutTime"
```

## Verificación

```powershell
Get-ADUser -SearchBase "OU=Usuarios,OU=IDIRA,DC=o2security,DC=com" -Filter * -Properties MemberOf |
  Select-Object Name, Enabled, @{n="Grupos";e={($_.MemberOf | ForEach-Object { ($_ -split ",")[0] -replace "CN=" }) -join ", "}}

dsacls "CN=adm_servidores,OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com" | Select-String "svc_cyb_reconcile"
```

Cada usuario quedó habilitado y en su grupo, y `svc_cyb_reconcile` tiene los tres permisos sobre `adm_servidores`.

<p align="center"><img src="../img/08-creacion-usuarios.png" width="820" alt="Creación de los usuarios de prueba"><br><sub>Creación de los usuarios de prueba</sub></p>
<p align="center"><img src="../img/08-verificacion.png" width="820" alt="Verificación de usuarios y permisos"><br><sub>Verificación de usuarios y permisos</sub></p>

---

<sub>[← Política de contraseñas y cuentas técnicas del PAM](07-cuentas-tecnicas.md) · [Índice](../README.md#pasos) · [Hallazgos →](../HALLAZGOS.md)</sub>
