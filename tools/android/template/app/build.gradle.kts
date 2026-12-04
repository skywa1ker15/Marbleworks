// Mirrors the structure of Godot's official Android export template (platform/android/java/app),
// but is driven by -P properties set by build_apk.sh.
fun p(name: String, default: String) = (project.findProperty(name) as String?)?.takeIf { it.isNotBlank() } ?: default

plugins {
    id("com.android.application")
}

android {
    namespace = "com.marbleworks.game"       // owns GodotApp + R; independent of applicationId
    compileSdk = 34
    buildToolsVersion = "34.0.0"

    defaultConfig {
        applicationId = p("appId", "com.marbleworks.game")
        minSdk = 24
        targetSdk = 34
        versionCode = p("vCode", "1").toInt()
        versionName = p("vName", "1.0")
        manifestPlaceholders["screenOrientation"] = p("orientation", "portrait")
        ndk { abiFilters += p("abis", "arm64-v8a,armeabi-v7a").split(",") }
    }

    signingConfigs {
        create("dbg") {
            storeFile = file(p("keystore", "debug.keystore"))
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("dbg")   // development key, sideload/testing only
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    sourceSets {
        getByName("main") {
            assets.srcDirs(p("assetsDir", "assets-stub"))      // game data: res:// tree served from APK assets
            res.srcDirs("src/main/res", p("genResDir", "gen-res"))
        }
    }

    androidResources {
        // Same pattern as Godot's template: keep dot-directories (.godot/imported) in assets.
        ignoreAssetsPattern = "!.svn:!.git:!.gitignore:!.ds_store:!*.scc:<dir>_*:!CVS:!thumbs.db:!picasa.ini:!*~"
        noCompress += listOf("ogg", "wav", "mp3", "ctex", "oggstr", "sample", "scn", "res", "binary", "pck")
    }

    packaging {
        jniLibs { useLegacyPackaging = p("legacyPackaging", "false").toBoolean() }   // false: uncompressed page-aligned .so loaded straight from the APK (extractNativeLibs=false); true: deflated in APK, extracted at install (much smaller APK)
        resources { excludes += setOf("/META-INF/*.version", "/META-INF/*.kotlin_module", "DebugProbesKt.bin", "kotlin-tooling-metadata.json") }
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    implementation("org.godotengine:godot:4.4.1.stable")
    implementation("androidx.fragment:fragment:1.7.1")   // GodotActivity extends FragmentActivity (runtime-scoped in the AAR's POM)
}
