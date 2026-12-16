# Fundamentos visuales de CertiChain

La credencial organiza la experiencia. Su título, emisor, vigencia y fechas se leen en el mismo orden en la cartera y el detalle. El sello y el grabado de líneas son identidad gráfica. No representan una prueba criptográfica ni una aprobación de la institución.

El sistema se implementa en [theme](../mobile/lib/app/theme/) y [core/widgets](../mobile/lib/core/widgets/). Las vistas conservan la navegación, los contratos y los estados de cada funcionalidad. [Figma · CertiChain](https://www.figma.com/design/XRk4TDOeU4yZwBHIRBRXJ6/CertiChain) documenta la etapa anterior (inicio 4:100, wallet 4:135, detalle 4:176 y perfil 5:219).

## Identidad y composición

| Elemento | Decisión |
|---|---|
| Acción y soporte | Esmeralda `#07594B`, verde oscuro `#063D36`, menta `#BAF2D5` y oro `#EFD599` |
| Lectura | Tinta `#102E2A`, texto `#122721`, auxiliar `#526660`, marfil `#F8F9F5` y blanco |
| Contornos | Campo `#81938A`, separador `#D8E1DB`, foco de 2 px lógicos |
| Estados | Éxito `#056040`, atención `#81460A`, error `#AA2938` e institución `#344D75`. Texto e icono acompañan al color |
| Tipografía | Lora en encabezados y credenciales, 21–36. Inter para navegación 12, auxiliares 13, cuerpo 14–16, acción 15, barra 17 y secciones 18–24 |
| Espacio | Escala 4, 8, 12, 16, 20, 24, 32, 40. Margen habitual 20 y acceso 24. Máximo de formulario 500 y contenido 680 |
| Forma | Radios de 8 en estados, 12 en campos y botones, 16 en credenciales y 18 en diálogos. Las superficies se separan por tono o línea |
| Interacción | Objetivo mínimo de 48 × 48. Botón de 54, barra superior de 60 y navegación inferior de 70 como alturas de referencia ampliables |

La jerarquía se inspira en los pases de [Apple Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet/), la [identidad de Phantom](https://phantom.com/learn/blog/introducing-phantom-s-new-brand-identity), la priorización de acciones de [Revolut](https://www.revolut.com/blog/post/discover-rev-9-0/) y la organización de contenidos de [Airbnb](https://news.airbnb.com/product-releases/airbnb-2025-summer-release). El monograma, el sello y la ilustración se dibujan en Flutter.

## Jerarquía de presentación

```text
CertiChainApp
└─ PublicRouter
   ├─ StartupPanel / VerificationScreen
   │  └─ Resultado, comparación PDF, evidencia y revocación
   └─ Navegación privada
      ├─ WelcomeScreen → LoginScreen → RegisterScreen → RegistrationCredentials
      └─ AuthenticatedArea · AppTopBar + AppBottomNavigation
         ├─ Inicio / WalletContent → CertificateCard → CredentialFace
         │  └─ CertificateDetailScreen → CredentialFace, PDF, QR y secciones
         ├─ ProfileContent
         └─ InstitutionWorkspace → IssuanceScreen / AnchoringPanel / RevocationPanel
```

- `AppTheme` unifica formularios, foco, diálogos, hojas, menús, calendario, progreso y avisos breves. `AppButton` distingue acción principal, contorno y texto. Durante el envío conserva tamaño y etiqueta semántica y bloquea la doble pulsación.
- `BrandSignature`, `Seal` y `Engraving` comparten el monograma. `CredentialFace` aplica verde, pizarra o granate según la vigencia recibida. `StatusBadge` comunica válido, expirado o revocado.
- `ReadLoading`, `ReadEmpty`, `ReadError`, `Notice`, `SectionHeading` y `StepProgress` organizan esperas, vacíos, errores, reintentos, avisos y pasos. El indicador de pasos se apila cuando las etiquetas necesitan espacio.
- `AppMotion` y `Reveal` animan la entrada durante 220 ms. Se omiten animaciones propias con movimiento reducido o navegación accesible. Evitar mantener resultados o identidades salientes durante una transición. Se conservan las transiciones nativas de Android e iOS.
- Se usan áreas seguras, desplazamiento y ajuste de líneas. La cartera completa admite dos columnas con al menos 620 px disponibles y escala hasta 1,1. El texto sigue la preferencia del sistema.

## Contratos de las vistas

| Área | Información y acciones que deben conservarse |
|---|---|
| Acceso | Foco, autofill, visibilidad de contraseña, validaciones, dos pasos y confirmación de correo. La preferencia institucional no concede permisos |
| Inicio y perfil | Total exacto, tres certificados recientes, actualización, opciones disponibles según perfil, copia voluntaria del ID de titular y cierre de sesión |
| Cartera y detalle | Hasta 50 certificados, emisor sujeto a RLS, fechas, identificador, descarga, QR, detalles, blockchain e historial. Sin previsualizaciones inventadas |
| Verificación | QR, código, enlace, caducidad, revocación, emisor no disponible, ausencia de registro, límites de consultas y fallos. Separar registro, integridad de copia, apertura y evidencias de emisión o revocación. Conservar origen y fecha de evidencia previa |
| Espacio institucional | Membresía y estado reales, cambio de institución, listado, consulta de PDF y acciones autorizadas. Las etiquetas de propietario, administrador y emisor se traducen solo en presentación |
| Emisión y revocación | ID voluntario, título, descripción y fechas, elección del PDF, confirmación y recuperación de intentos. Mantener el progreso real, el motivo privado y la confirmación explícita de revocación |

El PDF y la apertura se solicitan mediante una acción explícita. El QR mantiene blanco y negro, margen de cuatro módulos, máximo de 280 px y solo datos públicos. La vigencia no prueba el anclaje. Anvil no se presenta como finalidad PoS.

## Recursos y mantenimiento

Inter 4.1 y [Lora variable](https://github.com/google/fonts/tree/main/ofl/lora) se incluyen localmente en [assets/fonts](../mobile/assets/fonts/) con sus licencias SIL OFL. Lora diferencia la credencial de los controles sin cargar fuentes por red. El recurso añadido es `Lora.ttf`, con [licencia incluida](../mobile/assets/fonts/OFL-Lora.txt). La alternativa de menor tamaño es reutilizar Inter. Al actualizar las fuentes, revisar licencias, métricas y capturas. No se requiere otro paquete Flutter.

Para regenerar los iconos y las imágenes de arranque a partir de `drawMark`, ejecutar desde `mobile/` en PowerShell. El generador utiliza la dependencia de desarrollo `pngjs` que ya existe en `tool/` para exportar los iconos de iOS en RGB.

```powershell
$env:CERTICHAIN_TEST_CAMERA = '0'
npm ci --ignore-scripts --prefix tool
flutter test --no-pub tool/render_brand.dart
```

## Validación

Consultar [pruebas del proyecto](TESTING.md) y [accesibilidad de Flutter](https://docs.flutter.dev/ui/accessibility/accessibility-testing). `test/design_system_test.dart` cubre contraste de pares de color, etiquetas, tamaño de controles, áreas seguras, texto al 200 %, estado ocupado y movimiento reducido. Revisar además formularios con teclado, lectores de pantalla y dispositivos físicos. Las capturas con datos de prueba pertenecen al entorno de validación.

Cámara · SKIP/NOT_RUN · «Omitidas por instrucción del usuario; no hay cámara física disponible». Mantener las comprobaciones independientes de QR estático, códigos, enlaces, PDF y navegación. [Estado de plataformas](PHASE10_ACCEPTANCE.md#límites-y-pendientes-reales).
