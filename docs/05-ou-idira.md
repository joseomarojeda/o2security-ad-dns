# Paso 5. Unidad organizativa IDIRA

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

![Verificación de la protección](../img/05-verificacion-proteccion.png)

![Creación de las OU por PowerShell](../img/05-creacion-ous.png)

![Estructura de la OU IDIRA en la consola](../img/05-ou-idira.png)
