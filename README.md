# Laboratorio O2SECURITY.COM: DNS y Active Directory como base para PAM

En este repositorio documento cómo monté el dominio `O2SECURITY.COM` sobre Windows Server 2025, con su servidor DNS y Active Directory, para usarlo después como base de un laboratorio de PAM (Privileged Access Management) con CyberArk.

Cada paso tiene su explicación, los comandos que usé y capturas de cómo quedó. También dejé registro de los problemas que fueron saliendo y cómo los resolví, porque en un laboratorio real eso es lo que más se aprende.

## Datos del laboratorio

| Parámetro | Valor |
|---|---|
| Sistema operativo | Windows Server 2025 |
| Dominio (FQDN) | `O2SECURITY.COM` |
| Nombre NetBIOS | `O2SECURITY` |
| Controlador de dominio | `O2SECURITYDC01` |
| IP del DC | `192.168.100.30/24` |
| Puerta de enlace | `192.168.100.1` |
| Nivel funcional | Windows Server 2016 |
| Zonas DNS | `o2security.com` y `100.168.192.in-addr.arpa`, integradas en AD |
| Reenviadores DNS | `1.0.0.1`, `8.8.8.8`, `9.9.9.9`, `208.67.222.222` |

## Estructura de unidades organizativas

La OU `IDIRA` concentra lo que va a usar el PAM. Dentro tiene una OU para servidores, otra para usuarios, otra para los grupos de seguridad y otra para las cuentas de servicio.

```
O2SECURITY.COM
└── IDIRA
    ├── Servidores
    ├── Usuarios
    ├── Grupos
    └── CuentasServicio
```

![Estructura final de IDIRA en la consola](img/06-estructura-final.png)

## Lo que quedó creado para el PAM

| Objeto | Tipo | Ubicación | Para qué |
|---|---|---|---|
| `CyberArk_Vault_Admins` | Grupo | Grupos | Rol de administradores de CyberArk |
| `CyberArk_Safe_Managers` | Grupo | Grupos | Rol de quienes administran safes |
| `CyberArk_Auditors` | Grupo | Grupos | Rol de auditores |
| `CyberArk_Users` | Grupo | Grupos | Rol de usuarios que se conectan a servidores |
| `CyberArk_Admins` | Grupo | Grupos | Administradores locales del PSM |
| `Srv_Admins` | Grupo | Grupos | Administradores de servidores |
| `cyberark.admin` | Cuenta técnica | CuentasServicio | Instalación del PSM |
| `svc_cyberark_bind` | Cuenta técnica | CuentasServicio | Consulta del AD por LDAP desde la bóveda |
| `adm_servidores` | Cuenta técnica | CuentasServicio | Cuenta privilegiada que custodia CyberArk |
| `svc_cyb_reconcile` | Cuenta técnica | CuentasServicio | Reconciliación de `adm_servidores` |
| `svc_cyb_discovery` | Cuenta técnica | CuentasServicio | Descubrimiento de cuentas |
| `jperez`, `oojeda`, `mlopez`, `aauditor` | Usuarios de prueba | Usuarios | Uno por cada rol de CyberArk |

La OU `Servidores` queda vacía por ahora. Ahí van a ir las cuentas de equipo de los servidores de CyberArk y de los servidores destino cuando se unan al dominio.

## Pasos

1. [Preparación del servidor](docs/01-preparacion-servidor.md)
2. [Instalación de los roles AD DS y DNS](docs/02-instalacion-roles.md)
3. [Promoción a controlador de dominio](docs/03-promocion-dc.md)
4. [Configuración y verificación del DNS](docs/04-configuracion-dns.md)
5. [Creación de la OU IDIRA](docs/05-ou-idira.md)
6. [OU y grupos de seguridad para el PAM](docs/06-grupos-pam.md)
7. [Política de contraseñas y cuentas técnicas](docs/07-cuentas-tecnicas.md)
8. [Usuarios de prueba y permisos de reconciliación](docs/08-usuarios-prueba.md)

Los problemas que encontré en el camino están en [HALLAZGOS.md](HALLAZGOS.md).

## Contenido del repositorio

- `docs/`: un archivo por paso.
- `scripts/`: los comandos de PowerShell de cada paso, listos para ejecutar.
- `img/`: capturas de pantalla, nombradas con el número del paso.

Las contraseñas no aparecen en ningún archivo. Todos los comandos que crean cuentas las piden en pantalla con `Read-Host -AsSecureString`.
