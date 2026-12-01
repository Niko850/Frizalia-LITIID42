# Frizalia Mobile

Aplicación móvil para los clientes de Frizalia,
desarrollada con Flutter y Dart.

## Tecnologías

- Flutter
- Dart
- API REST
- Node.js
- Express
- MySQL
- JWT

## Funcionalidades

- Inicio de sesión y registro de clientes.
- Consulta y búsqueda de productos.
- Carrito de productos.
- Solicitudes de recogida.
- Historial y cancelación de pedidos.
- Favoritos.
- Edición de perfil.
- Persistencia segura de sesión.

## Backend

La aplicación utiliza el backend oficial de Frizalia.

Repositorio:
https://github.com/Rlb345lo/Frizalia

El backend debe estar ejecutándose en el puerto 3000
y conectado a la base de datos frizalia_db.

## Instalación

flutter pub get

## Ejecutar en Android

flutter run

La dirección predeterminada para el emulador es:

http://10.0.2.2:3000/api

Para utilizar un dispositivo físico, configurar la IP
local de la computadora donde se ejecuta el backend:

flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000/api

La dirección IP anterior es un ejemplo.

## Verificar código

flutter analyze

## Base de datos

La aplicación no se conecta directamente a MySQL.
Todas las operaciones se realizan mediante la API REST.