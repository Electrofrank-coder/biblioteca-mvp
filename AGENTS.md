# Reglas del proyecto — MVP Tutorías y asesorías (G3)

## Entorno
- Flutter 3.50.2+ (stable), Dart 3.14. Destino: Chrome (`flutter run -d chrome`).
- Únicos paquetes: material_ui y provider (flutter_lints en dev).

## Imports de diseño (obligatorio)
- Usar `package:material_ui/material_ui.dart`.
- PROHIBIDO `package:flutter/material.dart` (deprecado desde Flutter 3.50).
- Si la IA genera el import antiguo, corregirlo antes de aceptar el código.

## Arquitectura
- Capas: modelos/ → datos/ → estado/ → pantallas/.
- R4: datos desde assets/data/tutorias.json vía repositorio que implementa
  `abstract interface class RepositorioTutorias`.
- R5: ChangeNotifier + provider. No usar otros paquetes de estado.
- R1: cuatro estados de lista con `sealed class EstadoLista`
  (Cargando, Datos, Vacio, ErrorLista) y switch exhaustivo.

## Estilo
- Identificadores, textos de UI y comentarios en español.
- Null safety estricto: evitar `!` y `dynamic` innecesarios.
- Funciones cortas, sin código muerto ni prints.

## Calidad (antes de aceptar cualquier cambio)
- `flutter analyze` sin errores ni advertencias.
- `flutter test` todo en verde (mínimo 3 unitarias + 1 de widget).
- Registrar cada instrucción relevante en la bitácora del equipo.