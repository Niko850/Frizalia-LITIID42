# Frizalia Mobile 🍦

Aplicación móvil para los clientes de la paletería Frizalia, desarrollada con Flutter y Dart. Permite consultar productos, buscar, gestionar favoritos y el carrito, realizar pedidos, consultar su estado y solicitar cancelaciones.

La aplicación consume la API REST central de Frizalia, compartida con el sistema administrativo web. No se conecta directamente a MySQL ni necesita un servidor JSON independiente.

## 1. Requisitos previos

- Git.
- Flutter SDK (versión utilizada durante el desarrollo: 3.47.5, con Dart 3.13.4).
- Android Studio, Android SDK y un emulador Android, o un teléfono Android físico.
- Node.js 24 y npm, para ejecutar el backend.
- MySQL Server 8.4 y MySQL Workbench (para importar el esquema).
- VS Code o Android Studio como editor (opcional).

Comprueba que Flutter y las herramientas de Android estén configurados:

```powershell
flutter --version
flutter doctor -v
flutter devices
```

Si faltan las licencias de Android, ejecuta `flutter doctor --android-licenses` y acepta las correspondientes. Corrige los problemas de Android que indique `flutter doctor` antes de continuar.

Documentación de instalación de Flutter: https://docs.flutter.dev/get-started/install

## 2. Descargar los repositorios

Los comandos de esta guía están escritos para Windows PowerShell. Abre una terminal en la carpeta donde deseas guardar los proyectos:

```powershell
git clone https://github.com/Rlb345lo/Frizalia.git
git clone https://github.com/Niko850/Frizalia-LITIID42.git Frizalia-Mobile
```

Se obtendrán dos carpetas independientes:

```text
Frizalia/          # Backend, frontend administrativo y base de datos
Frizalia-Mobile/   # Aplicación Flutter
```

Si ya descargaste los repositorios, utiliza sus carpetas existentes en lugar de clonarlos nuevamente. Si el backend ya está instalado y funcionando, puedes pasar a la sección 5.

## 3. Configurar la base de datos

1. Inicia MySQL Server y abre MySQL Workbench.
2. Conéctate con un usuario que tenga permisos para crear y utilizar la base de datos.
3. Abre el archivo `Frizalia/database/frizalia_db.sql` y ejecuta el script completo **solo en una instalación nueva**. No lo ejecutes sobre una base de datos existente con información importante.
4. Comprueba la instalación:

```sql
USE frizalia_db;
SHOW TABLES;
SELECT * FROM categorias;
```

El esquema inicial contiene categorías, pero no incluye cuentas ni operaciones de prueba. Para visualizar un catálogo con productos, será necesario registrarlos desde el panel administrativo (sección 8).

## 4. Instalar e iniciar el backend

Desde la carpeta que contiene ambos repositorios:

```powershell
cd Frizalia\backend
npm ci
```

Crea el archivo de configuración local, únicamente si todavía no existe:

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
notepad .env
```

Configura los siguientes valores según tu instalación de MySQL:

```dotenv
PORT=3000
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=
DB_NAME=frizalia_db
JWT_SECRET=
JWT_EXPIRES_IN=2h
ADMIN_REGISTRATION_KEY=
```

`DB_PASSWORD` debe contener la contraseña real de tu usuario MySQL. Utiliza un usuario autorizado; `root` es únicamente un ejemplo para desarrollo local.

Genera dos claves independientes ejecutando dos veces este comando:

```powershell
node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
```

Pega una salida en `JWT_SECRET` y la otra en `ADMIN_REGISTRATION_KEY`. No publiques ni compartas el archivo `.env`.

Inicia el servidor:

```powershell
npm run dev
```

Mantén esta terminal abierta. En el navegador de la computadora comprueba:

- http://localhost:3000/ — respuesta de bienvenida de la API.
- http://localhost:3000/api/productos — catálogo en JSON (puede estar vacío en una instalación nueva).

## 5. Instalar las dependencias de Mobile

Abre una segunda terminal en la carpeta que contiene ambos repositorios:

```powershell
cd Frizalia-Mobile
flutter pub get
flutter analyze
flutter test
```

Estas comprobaciones permiten detectar problemas de código y ejecutar las pruebas automatizadas disponibles.

## 6. Ejecutar la aplicación en un emulador Android

Inicia un dispositivo virtual desde Android Studio > Device Manager. En la terminal de `Frizalia-Mobile` ejecuta:

```powershell
flutter devices
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

Si hay varios dispositivos, selecciona el emulador cuando Flutter lo solicite o utiliza `-d ID_DEL_DISPOSITIVO`.

`10.0.2.2` es la dirección especial que permite al emulador estándar de Android Studio acceder al servidor de la computadora anfitriona. No se debe utilizar esa dirección en un teléfono físico.

## 7. Ejecutar la aplicación en un teléfono Android físico

### 7.1. Configurar la red

Conecta el teléfono y la computadora a la misma red Wi-Fi de confianza. Mantén MySQL y el backend ejecutándose.

En PowerShell ejecuta:

```powershell
ipconfig
```

Identifica la dirección IPv4 del adaptador Wi-Fi. Por ejemplo, `192.168.1.105` (sustituye este valor por tu IP real).

Abre Chrome desde el teléfono y comprueba:

```text
http://192.168.1.105:3000/api/productos
```

Si aparece una respuesta JSON, el teléfono puede acceder a la API. Si no carga, revisa el firewall, la IP y las restricciones de la red antes de continuar. No desactives el firewall por completo.

### 7.2. Opción A: generar e instalar un APK (recomendada para la demostración)

Desde `Frizalia-Mobile`, ejecuta los siguientes comandos. Introduce la IPv4 real de tu computadora cuando se solicite:

```powershell
$ip = Read-Host "IPv4 de la computadora"
flutter build apk --release --dart-define="API_BASE_URL=http://${ip}:3000/api"
```

Abre la carpeta del instalador:

```powershell
explorer .\build\app\outputs\flutter-apk
```

El archivo generado es:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Transfiere el APK al teléfono, ábrelo y autoriza la instalación desde esa fuente si Android lo solicita. Inicia Frizalia.

El APK no necesita Flutter ejecutándose, pero sí acceso al backend. Si cambia la IP del servidor, vuelve a compilarlo con la nueva dirección. No es necesario modificar el código fuente.

### 7.3. Opción B: ejecutar mediante depuración USB o inalámbrica

Activa las opciones de desarrollador en Android pulsando siete veces el número de compilación. Activa Depuración USB y conecta el teléfono con un cable de datos, aceptando la autorización. Para depuración inalámbrica (Android 11 o superior), activa esa opción y vincula el teléfono desde Android Studio > Device Manager > Pair Devices Using Wi-Fi.

```powershell
flutter devices
$ip = Read-Host "IPv4 de la computadora"
$id = Read-Host "ID del telefono mostrado por flutter devices"
flutter run -d $id --dart-define="API_BASE_URL=http://${ip}:3000/api"
```

La depuración permite utilizar Hot Reload (`r`) mientras Flutter se ejecuta.

## 8. Preparar productos y probar la integración con Web

Para una instalación nueva, abre otra terminal en la carpeta que contiene los repositorios:

```powershell
cd Frizalia\frontend
npm ci
npm run dev
```

1. Abre http://localhost:5173/registro y registra un administrador utilizando la clave `ADMIN_REGISTRATION_KEY` de tu configuración local.
2. Inicia sesión en el panel administrativo.
3. En Inventario registra al menos un producto disponible, con precio y existencias mayores a cero.
4. Abre una caja si deseas probar el cobro de un pedido.
5. En Mobile registra una cuenta de cliente e inicia sesión.
6. Consulta el catálogo, agrega un producto al carrito y envía una solicitud de pedido.
7. En Web, abre Solicitudes, acepta el pedido, cambia su estado a En preparación y después a Lista.
8. Consulta los cambios desde Mobile. En Web, cobra y entrega el pedido.

Resultado esperado: las aplicaciones consultan los mismos registros; las existencias se reservan al aceptar la solicitud y no se descuentan otra vez al cobrarla. La venta y el ingreso en caja se registran al completar el cobro.

## 9. Estructura de Mobile

```text
lib/
├── Models/       # Modelos de datos
├── Screens/      # Pantallas de la aplicación
├── Services/     # Comunicación con la API REST
├── Utils/        # Colores y utilidades
├── Widgets/      # Componentes reutilizables
└── main.dart     # Punto de entrada
assets/           # Recursos gráficos
test/             # Pruebas automatizadas
pubspec.yaml      # Dependencias y recursos
```

La conexión con el backend se centraliza en `lib/Services/api_service.dart`. La variable de compilación `API_BASE_URL` permite establecer la dirección de la API sin editar el código.

## 10. Solución de problemas

| Problema | Solución |
| --- | --- |
| Flutter no detecta Android | Ejecutar `flutter doctor -v`, iniciar el emulador o autorizar la depuración del teléfono. |
| Error de conexión a la API | Comprobar que el backend y MySQL estén activos y que la URL sea correcta. |
| El teléfono no accede al puerto 3000 | Comprobar la misma red Wi-Fi y permitir el tráfico TCP 3000 únicamente en una red privada de confianza si es necesario. Algunas redes institucionales aíslan los dispositivos. |
| El APK dejó de conectarse al cambiar de red | Obtener la nueva IP y recompilar con `API_BASE_URL`. |
| El catálogo está vacío | Registrar productos disponibles con existencias desde el panel web. |
| No se puede instalar el APK | Revisar permisos de instalación, compatibilidad y firma. Si hay conflicto de firma, desinstalar la versión anterior solo si se acepta perder sus datos locales. |
| No se puede cobrar un pedido | Verificar que la caja esté abierta y que la solicitud esté lista para entregar. |

## 11. Consideraciones de seguridad y ejecución

Esta guía describe una instalación local para evaluación académica. La API utiliza HTTP sin cifrado en esta configuración; utiliza cuentas de prueba y una red de confianza. Para un despliegue público se requiere HTTPS y una configuración de seguridad apropiada. No expongas MySQL directamente a internet ni publiques credenciales.

## Repositorios

- Mobile: https://github.com/Niko850/Frizalia-LITIID42
- Web, backend y base de datos: https://github.com/Rlb345lo/Frizalia

Proyecto académico
