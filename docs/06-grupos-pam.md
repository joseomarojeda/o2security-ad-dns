# Paso 6. OU y grupos de seguridad para el PAM

<sub>Paso 6 de 8 · [Índice](../README.md#pasos)</sub>

Con la base de `IDIRA` lista, agregué dos OU más: una para los grupos de seguridad y otra para las cuentas de servicio. La cuenta que usa el PAM para conectarse a los servidores y rotar contraseñas tiene permisos altos, así que conviene tenerla separada de los usuarios normales para poder auditarla y aplicarle políticas propias.

```
o2security.com
└── IDIRA
    ├── Servidores
    ├── Usuarios
    ├── Grupos
    └── CuentasServicio
```

El PAM que voy a montar es CyberArk. Sus roles se asignan por grupo del AD: cuando la bóveda se integra por LDAP, cada rol de CyberArk se mapea a un grupo, y quien entra al portal recibe los permisos del grupo en el que está. Por eso los nombres de los grupos siguen la nomenclatura de CyberArk, así el mapeo es directo.

| Grupo | Para qué |
|---|---|
| `CyberArk_Vault_Admins` | Rol de administradores de CyberArk. |
| `CyberArk_Safe_Managers` | Rol de quienes crean y administran safes. |
| `CyberArk_Auditors` | Rol de auditores: revisan sesiones y bitácoras. |
| `CyberArk_Users` | Rol de usuarios que se conectan a los servidores a través del PAM. |
| `CyberArk_Admins` | Administradores locales del servidor PSM; se usa para instalarlo. |
| `Srv_Admins` | Administradores de los servidores. Aquí va la cuenta de dominio que CyberArk va a custodiar y rotar. |

Los cuatro primeros son los roles que se mapean en la integración LDAP. Los dos últimos no son roles de CyberArk, pero se necesitan para la instalación del PSM y para que exista una cuenta de dominio privilegiada que administrar.

## Comandos utilizados

```powershell
$base = "OU=IDIRA,DC=o2security,DC=com"

New-ADOrganizationalUnit -Name "Grupos" -Path $base -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "CuentasServicio" -Path $base -ProtectedFromAccidentalDeletion $true

$ouGrupos = "OU=Grupos,$base"
"CyberArk_Vault_Admins","CyberArk_Safe_Managers","CyberArk_Auditors","CyberArk_Users","CyberArk_Admins","Srv_Admins" |
  ForEach-Object { New-ADGroup -Name $_ -GroupScope Global -GroupCategory Security -Path $ouGrupos }
```

## Verificación

```powershell
Get-ADOrganizationalUnit -SearchBase "OU=IDIRA,DC=o2security,DC=com" -Filter * | Select-Object Name, DistinguishedName
Get-ADGroup -SearchBase "OU=Grupos,OU=IDIRA,DC=o2security,DC=com" -Filter * |
  Select-Object Name, GroupScope, GroupCategory
```

Los seis grupos quedaron como globales de seguridad dentro de `OU=Grupos`.

<p align="center"><img src="../img/06-grupos.png" width="820" alt="Grupos creados"><br><sub>Grupos creados</sub></p>
Así quedó la OU `IDIRA` con sus cuatro sub-OU:

<p align="center"><img src="../img/06-estructura-final.png" width="820" alt="Estructura final de IDIRA"><br><sub>Estructura final de IDIRA</sub></p>

---

<sub>[← Unidad organizativa IDIRA](05-ou-idira.md) · [Índice](../README.md#pasos) · [Política de contraseñas y cuentas técnicas del PAM →](07-cuentas-tecnicas.md)</sub>
