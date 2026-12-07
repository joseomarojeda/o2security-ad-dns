# Paso 7. Política de contraseñas y cuentas técnicas del PAM

## Edad mínima de la contraseña

De fábrica, el dominio no deja cambiar una contraseña más de una vez al día (`MinPasswordAge` de 1 día). CyberArk cambia las contraseñas de las cuentas que custodia con su componente CPM, y si una contraseña se puso hoy, el CPM no puede volver a cambiarla hasta mañana. Por eso la dejé en cero.

```powershell
Set-ADDefaultDomainPasswordPolicy -Identity o2security.com -MinPasswordAge 0.00:00:00
Get-ADDefaultDomainPasswordPolicy
```

`MinPasswordAge` quedó en `00:00:00`. El resto de la política se quedó con los valores de fábrica: vigencia máxima de 42 días, longitud mínima de 7 y complejidad activada.

![Política de contraseñas](../img/07-politica-contrasenas.png)

## Cuentas técnicas

Estas cuentas no son de personas: las usa CyberArk para funcionar o las administra. Van en `OU=CuentasServicio`, separadas de los usuarios, para poder auditarlas y aplicarles políticas propias.

| Cuenta | Para qué |
|---|---|
| `cyberark.admin` | Instalar el PSM. Va en `CyberArk_Admins`. |
| `svc_cyberark_bind` | Con esta cuenta la bóveda consulta el AD por LDAP. Solo queda en Domain Users. |
| `adm_servidores` | Cuenta de dominio privilegiada que CyberArk va a custodiar y rotar. Va en `Srv_Admins`. |
| `svc_cyb_reconcile` | La usa el CPM para resetear la contraseña de `adm_servidores` si alguien la cambia por fuera. |
| `svc_cyb_discovery` | Cuenta del escaneo de descubrimiento de cuentas privilegiadas. |

Todas se crean con `PasswordNeverExpires`. La vigencia máxima del dominio es de 42 días y la rotación la hace CyberArk, no el AD; si la contraseña expirara antes, la cuenta dejaría de funcionar sin que CyberArk se enterara.

Las contraseñas deben tener al menos 7 caracteres, mezclar tres tipos de caracteres y no incluir partes del nombre de la cuenta. Para `svc_cyberark_bind`, por ejemplo, no sirve nada que contenga "cyberark" o "bind".

## Comandos utilizados

El comando pide la contraseña de cada cuenta, una por una.

```powershell
$ou = "OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com"
"cyberark.admin","svc_cyberark_bind","adm_servidores","svc_cyb_reconcile","svc_cyb_discovery" | ForEach-Object {
  New-ADUser -Name $_ -SamAccountName $_ -UserPrincipalName "$_@o2security.com" -Path $ou `
    -AccountPassword (Read-Host -AsSecureString "Contraseña de $_") `
    -Enabled $true -PasswordNeverExpires $true -ChangePasswordAtLogon $false
}

Add-ADGroupMember CyberArk_Admins -Members cyberark.admin
Add-ADGroupMember Srv_Admins -Members adm_servidores
```

## Verificación

```powershell
Get-ADUser -SearchBase "OU=CuentasServicio,OU=IDIRA,DC=o2security,DC=com" -Filter * -Properties PasswordNeverExpires |
  Select-Object Name, Enabled, PasswordNeverExpires
Get-ADGroupMember CyberArk_Admins | Select-Object Name
Get-ADGroupMember Srv_Admins | Select-Object Name
```

Las cinco cuentas quedaron habilitadas y con la contraseña sin vencimiento, con `cyberark.admin` dentro de `CyberArk_Admins` y `adm_servidores` dentro de `Srv_Admins`.

![Creación de las cuentas](../img/07-creacion-cuentas.png)

![Membresías de grupo](../img/07-membresias.png)

![Verificación de las cuentas técnicas](../img/07-verificacion-cuentas.png)

![Membresía de Srv_Admins](../img/07-membresia-srv-admins.png)
