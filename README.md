# Weather App - Consumo Seguro de API REST

Aplicación Flutter que consume la API de OpenWeatherMap con manejo seguro de secretos y buenas prácticas de seguridad.

## Características

- ✅ Consumo de API REST (OpenWeatherMap) con HTTPS
- ✅ Manejo seguro de API keys con flutter_dotenv
- ✅ Estados de UI: cargando, error, vacío, datos
- ✅ Timeouts configurables (8 segundos)
- ✅ Validación y sanitización de entrada
- ✅ Retry exponencial para errores temporales
- ✅ Manejo de errores HTTP específicos (401, 404, 429, 500)
- ✅ Interfaz responsive y amigable

## Configuración

### 1. Instalar dependencias
```bash
flutter pub get
```

### 2. Configurar API Key
1. Obtén tu API key gratuita en [OpenWeatherMap](https://openweathermap.org/api)
2. Copia el archivo `.env` y agrega tu API key:
```
OPENWEATHER_API_KEY=tu_api_key_aqui
```

### 3. Ejecutar la aplicación
```bash
# Emulador
flutter run

# Dispositivo físico
flutter run -d <device_id>
```

## Estructura del Proyecto

```
lib/
├── main.dart              # Punto de entrada
├── models/
│   └── weather_model.dart # Modelo de datos del clima
├── services/
│   └── weather_service.dart # Servicio API con retry y manejo de errores
└── screens/
    └── weather_screen.dart # Pantalla principal con UI
```

## Seguridad Implementada

### Variables de Entorno
- API key almacenada en `.env` (no commiteada)
- Carga segura con flutter_dotenv
- Validación de presencia de API key

### Validación de Entrada
- Sanitización de texto de ciudad
- Validación de campos vacíos
- Filtrado de caracteres especiales

### Comunicación Segura
- HTTPS obligatorio
- Timeouts configurados (8s)
- Retry exponencial (máximo 3 intentos)
- Manejo específico de códigos de error HTTP

## Dependencias

```yaml
dependencies:
  http: ^1.1.0           # Cliente HTTP
  flutter_dotenv: ^5.1.0 # Variables de entorno
```

## Pruebas

### Emulador
```bash
flutter run
```

### Dispositivo Físico
```bash
flutter devices
flutter run -d <device_id>
```

### Casos de Prueba
- ✅ Ciudad válida (ej: "Querétaro,MX")
- ✅ Ciudad inválida (error 404)
- ✅ Sin conexión a internet
- ✅ API key inválida (error 401)
- ✅ Timeout de red
- ✅ Límite de rate (error 429)

## Buenas Prácticas OWASP

- **Input Validation**: Sanitización de entrada de usuario
- **Secure Communication**: HTTPS obligatorio
- **Error Handling**: Mensajes de error seguros sin exposición de datos internos
- **Timeout Management**: Prevención de ataques de denegación de servicio
- **Rate Limiting**: Manejo de límites de API con retry exponencial

## API Reference

**OpenWeatherMap Current Weather API**
- Endpoint: `https://api.openweathermap.org/data/2.5/weather`
- Documentación: [OpenWeatherMap API](https://openweathermap.org/current)
- Parámetros: `q` (ciudad), `appid` (API key), `units` (métrico), `lang` (español)