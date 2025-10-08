# Configuración Firebase Multi-Proyecto

## Estructura Alternativa

### Proyectos Separados:
- `maxsdev-daily-focus`
- `maxsdev-te-leo`
- `maxsdev-shared`

## Ventajas del Multi-Proyecto

✅ **Aislamiento completo** entre aplicaciones
✅ **Configuraciones independientes**
✅ **Facturación separada** por app
✅ **Límites independientes**
✅ **Despliegues independientes**

## Desventajas

❌ **Más complejo de gestionar**
❌ **Facturación múltiple**
❌ **Configuración duplicada**
❌ **Difícil intercambio de datos**

## Configuración Multi-Proyecto

### 1. Crear Proyectos Separados

```bash
# Proyecto para Daily Focus
firebase projects:create maxsdev-daily-focus

# Proyecto para Te Leo  
firebase projects:create maxsdev-te-leo

# Proyecto compartido
firebase projects:create maxsdev-shared
```

### 2. Configurar Firebase CLI

```bash
# Agregar múltiples proyectos
firebase use --add maxsdev-daily-focus
firebase use --add maxsdev-te-leo  
firebase use --add maxsdev-shared

# Cambiar entre proyectos
firebase use maxsdev-daily-focus
firebase deploy
```

### 3. Configuración por Ambiente

```javascript
// firebase-config.js
const config = {
  development: {
    projectId: 'maxsdev-daily-focus-dev',
    // ...
  },
  staging: {
    projectId: 'maxsdev-daily-focus-staging', 
    // ...
  },
  production: {
    projectId: 'maxsdev-daily-focus',
    // ...
  }
};
```
