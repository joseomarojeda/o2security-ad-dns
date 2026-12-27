# Paso 5. Unidad organizativa IDIRA

<sub>Paso 5 de 8 · [Índice](../README.md#pasos)</sub>

> [!NOTE]
> Si la columna de protección sale vacía, falta `-Properties`. Ver [hallazgo #4](../HALLAZGOS.md#4-columna-de-protección-vacía-al-verificar-las-ou).

Los objetos que va a administrar el PAM los separé del resto del dominio en una unidad organizativa propia, `IDIRA`. Tenerlos aparte permite aplicar GPO y delegar permisos solo sobre esa parte, sin tocar los contenedores predeterminados (`Users`, `Computers`), a los que no se les pueden ligar GPO.

```
o2security.com
└── IDIRA
    ├── Servidores
    └── Usuarios
```

Las tres OU quedan con la protección contra eliminación accidental activada. Este paso lo hice con PowerShell; abajo dejo también cómo se hace desde la consola.

## Comandos utilizados

```powershell
New-ADOrganizationalUnit -Name "IDIRA" -Path "DC=o2security,DC=com" -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Servidores" -Path "OU=IDIRA,DC=o2security,DC=com" -ProtectedFromAccidentalDeletion $true
New-ADOrganizationalUnit -Name "Usuarios" -Path "OU=IDIRA,DC=o2security,DC=com" -ProtectedFromAccidentalDeletion $true
```

## Alternativa desde la consola

1. Abrir Usuarios y equipos de Active Directory.
2. Clic derecho sobre `o2security.com` > Nuevo > Unidad organizativa.
3. Nombre `IDIRA`, dejar marcada "Proteger contenedor contra eliminación accidental" y Aceptar.
4. Clic derecho sobre `IDIRA` > Nuevo > Unidad organizativa > `Servidores`.
5. Clic derecho sobre `IDIRA` > Nuevo > Unidad organizativa > `Usuarios`.

## Verificación

```powershell
Get-ADOrganizationalUnit -SearchBase "OU=IDIRA,DC=o2security,DC=com" -Filter * -Properties ProtectedFromAccidentalDeletion |
  Select-Object Name, DistinguishedName, ProtectedFromAccidentalDeletion
```

La primera vez lo ejecuté sin `-Properties` y la columna de protección salió vacía (ver hallazgo #4). Con la propiedad pedida, las tres OU aparecen protegidas.

<p align="center"><img src="../img/05-verificacion-proteccion.png" width="820" alt="Verificación de la protección"><br><sub>Verificación de la protección</sub></p>
<p align="center"><img src="../img/05-creacion-ous.png" width="820" alt="Creación de las OU por PowerShell"><br><sub>Creación de las OU por PowerShell</sub></p>
<p align="center"><img src="../img/05-ou-idira.png" width="820" alt="Estructura de la OU IDIRA en la consola"><br><sub>Estructura de la OU IDIRA en la consola</sub></p>

---

<sub>[← Configuración y verificación del DNS](04-configuracion-dns.md) · [Índice](../README.md#pasos) · [OU y grupos de seguridad para el PAM →](06-grupos-pam.md)</sub>
