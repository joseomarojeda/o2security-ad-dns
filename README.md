<h1><img src="img/titulo.svg" width="100%" alt="Active Directory y DNS, laboratorio O2SECURITY.COM"></h1>

En este repositorio documento cómo monté el dominio `o2security.com` en Windows Server 2025, con Active Directory y DNS, para usarlo como base de mi laboratorio de CyberArk PAM. Cada paso tiene su explicación, los comandos que usé y capturas del resultado. Los problemas que fueron saliendo están en [HALLAZGOS.md](HALLAZGOS.md), con su causa y cómo los resolví.

**Serie del laboratorio:** este repositorio es la primera parte.

| # | Repositorio | Contenido |
|---|---|---|
| 1 | **o2security-ad-dns** (este) | Dominio, DNS, OU, grupos y cuentas para el PAM |
| 2 | [o2security-cyberark-pam](https://github.com/joseomarojeda/o2security-cyberark-pam) | Vault, PVWA, CPM y PSM |
| 3 | [o2security-cyberark-dr-vault](https://github.com/joseomarojeda/o2security-cyberark-dr-vault) | DR Vault, replicación, failover y failback |

## Arquitectura

![Arquitectura del dominio o2security.com](img/arquitectura.svg)

El controlador de dominio da autenticación, DNS y hora a todo el laboratorio. Los servidores de CyberArk que están en el dominio lo usan para LDAP y Kerberos. El Vault principal y el DR Vault se quedan fuera del dominio, como recomienda CyberArk; del DC solo usan su registro en el DNS. La cuenta `svc_cyberark_bind` queda lista para cuando se haga la integración LDAP. Los nombres de internet se resuelven a través de los reenviadores.

## Datos del laboratorio

| Parámetro | Valor |
|---|---|
| Sistema operativo | Windows Server 2025 |
| Dominio | `o2security.com` |
| NetBIOS | `O2SECURITY` |
| Controlador de dominio | `O2SECURITYDC01` |
| IP | `192.168.100.30/24` |
| Puerta de enlace | `192.168.100.1` |
| Nivel funcional | Windows Server 2016 |
| Zonas DNS | `o2security.com` y `100.168.192.in-addr.arpa`, integradas en AD |
| Reenviadores DNS | `1.0.0.1`, `8.8.8.8`, `9.9.9.9`, `208.67.222.222` |

## Pasos

| # | Paso | Qué queda listo | Estado |
|---|---|---|---|
| 1 | [Preparación del servidor](docs/01-preparacion-servidor.md) | Nombre, IP fija y zona horaria | Terminado |
| 2 | [Instalación de los roles AD DS y DNS](docs/02-instalacion-roles.md) | Binarios de AD y DNS | Terminado |
| 3 | [Promoción a controlador de dominio](docs/03-promocion-dc.md) | Bosque `o2security.com` | Terminado |
| 4 | [Configuración y verificación del DNS](docs/04-configuracion-dns.md) | Zonas, reenviadores y pruebas | Terminado |
| 5 | [Creación de la OU IDIRA](docs/05-ou-idira.md) | `IDIRA`, `Servidores` y `Usuarios` | Terminado |
| 6 | [OU y grupos de seguridad para el PAM](docs/06-grupos-pam.md) | 6 grupos de CyberArk | Terminado |
| 7 | [Política de contraseñas y cuentas técnicas](docs/07-cuentas-tecnicas.md) | `MinPasswordAge` en 0 y 5 cuentas | Terminado |
| 8 | [Usuarios de prueba y permisos de reconciliación](docs/08-usuarios-prueba.md) | 4 usuarios y permisos `dsacls` | Terminado |

## Estructura de la OU IDIRA

![Contenido de la OU IDIRA](img/estructura-ou.svg)

<details>
<summary>Ver la captura de la consola Usuarios y equipos de Active Directory</summary>
<br>
<p align="center"><img src="img/06-estructura-final.png" width="700" alt="Estructura final de IDIRA en la consola"></p>
</details>

## Hallazgos

| # | Paso | Resumen |
|---|---|---|
| 1 | 1 | La hora del servidor venía desfasada 8 horas y el NTP no respondió; la ajusté a mano. |
| 2 | 1 | El primer nombre del servidor pasaba de 15 caracteres; lo cambié antes de promoverlo. |
| 3 | 4 | Revisé que las capturas de DNS no expusieran una IPv6 global de mi conexión. |
| 4 | 5 | La columna de protección salía vacía porque faltaba `-Properties`. |

El detalle de cada uno está en [HALLAZGOS.md](HALLAZGOS.md).

## Estructura del repositorio

```
.
├── README.md
├── HALLAZGOS.md
├── docs/      un archivo por paso
├── scripts/   los comandos de cada paso
└── img/       capturas y diagramas, nombrados por número de paso
```

## Lo que no está en el repositorio

No hay contraseñas ni archivos de credenciales. Todos los comandos que crean cuentas las piden en pantalla con `Read-Host -AsSecureString`. El `.gitignore` excluye archivos de credenciales por si alguno llega a caer en la carpeta. Las IPs son de mi red de laboratorio.
