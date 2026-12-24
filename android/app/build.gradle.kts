import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// La firma release es obligatoria; debug no depende de estas credenciales.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val signingPropertiesLoaded = runCatching {
    if (keystorePropertiesFile.isFile) {
        FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
    }
}.isSuccess
val requiredSigningKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
val missingSigningKeys = requiredSigningKeys.filter {
    keystoreProperties.getProperty(it).isNullOrBlank()
}
val releaseStoreFile = keystoreProperties.getProperty("storeFile")
    ?.takeIf { it.isNotBlank() }
    ?.let { runCatching { file(it) }.getOrNull() }

val validateReleaseSigning = tasks.register("validateReleaseSigning") {
    group = "verification"
    description = "Verifica la configuración de firma release sin mostrar credenciales."
    doLast {
        if (!keystorePropertiesFile.isFile || !signingPropertiesLoaded) {
            throw GradleException(
                "Firma release no disponible. Configura un android/key.properties legible " +
                    "con storeFile, storePassword, keyAlias y keyPassword. No uses claves debug."
            )
        }
        if (missingSigningKeys.isNotEmpty()) {
            throw GradleException(
                "Firma release incompleta. Completa las propiedades no vacías: " +
                    missingSigningKeys.joinToString(", ") + ". No publiques sus valores."
            )
        }
        if (releaseStoreFile?.isFile != true) {
            throw GradleException(
                "Keystore release no disponible. Revisa storeFile en android/key.properties; " +
                    "las rutas relativas se resuelven desde android/app."
            )
        }
    }
}

android {
    namespace = "com.dailyfocus.app.daily_focus"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.dailyfocus.app.daily_focus"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Habilitar multidex si es necesario
        multiDexEnabled = true
    }

    // Configuración de firma
    signingConfigs {
        create("release") {
            if (signingPropertiesLoaded && missingSigningKeys.isEmpty() && releaseStoreFile != null) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = releaseStoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            isDebuggable = true
            isMinifyEnabled = false
            isShrinkResources = false
        }
        
        release {
            // Habilitar ofuscación y optimización
            isMinifyEnabled = true
            isShrinkResources = true
            
            // Usar ProGuard para ofuscación
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
            
            // Nunca generar una release firmada con la clave debug como fallback.
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

// También cubre invocaciones directas de assemble/bundle/package release.
// No se conecta a tareas debug, de IDE ni de configuración general.
tasks.configureEach {
    if (name.contains("release", ignoreCase = true) && name != "validateReleaseSigning") {
        dependsOn(validateReleaseSigning)
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
