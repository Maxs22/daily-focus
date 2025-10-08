# Configuración Firebase para Múltiples Apps

## Estructura del Proyecto Firebase

### Proyecto Principal: `maxsdev-apps`

#### Aplicaciones dentro del proyecto:
1. **Daily Focus** (Android/iOS/Web)
2. **Te Leo** (Android/iOS/Web) 
3. **Otras Apps** (futuras)

## Pasos de Configuración

### 1. Agregar Aplicaciones al Proyecto

#### Para Daily Focus:
1. En Firebase Console → Agregar app
2. Seleccionar plataforma (Android/iOS/Web)
3. Registrar la app con:
   - **Android**: `com.maxsdev.dailyfocus` (o tu package name)
   - **iOS**: `com.maxsdev.dailyfocus`
   - **Web**: `daily-focus` (alias)

#### Para Te Leo:
1. Agregar otra app al mismo proyecto
2. Registrar con:
   - **Android**: `com.maxsdev.teleo`
   - **iOS**: `com.maxsdev.teleo`
   - **Web**: `te-leo`

### 2. Estructura de Colecciones en Firestore

```
maxsdev-apps/
├── daily_focus_users/
├── daily_focus_sessions/
├── daily_focus_settings/
├── daily_focus_stats/
├── teleo_users/
├── teleo_readings/
├── teleo_settings/
├── teleo_stats/
└── shared_data/ (datos compartidos entre apps)
```

### 3. Reglas de Seguridad por App

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Daily Focus Collections
    match /daily_focus_{collection}/{docId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
    
    // Te Leo Collections  
    match /teleo_{collection}/{docId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
    
    // Shared Collections
    match /shared_{collection}/{docId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
  }
}
```

### 4. Configuración por App

Cada aplicación tendrá su propio `firebase_options.dart` con:
- Mismo Project ID
- Diferentes App IDs
- Mismas API Keys (pueden ser compartidas)

## Ventajas de este Enfoque

✅ **Un solo proyecto** para gestionar
✅ **Facturación consolidada**
✅ **Configuración compartida** (Authentication, etc.)
✅ **Fácil intercambio de datos** entre apps
✅ **Reglas de seguridad centralizadas**

## Desventajas

❌ **Límites de apps por proyecto** (hasta 30 apps)
❌ **Menos aislamiento** entre aplicaciones
❌ **Configuración más compleja** de reglas
