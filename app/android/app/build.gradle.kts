import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // T-118: Glance (the home-screen widget) is written with @Composable.
    id("org.jetbrains.kotlin.plugin.compose")
}

// T-038: the shared Capture Guard golden cases and configs (T-035), read in
// place by the Kotlin tests, never copied.
val guardFixtures: File = rootProject.file("../../packages/zaghlol_parsing/test/fixtures/guard")

android {
    namespace = "app.zaghlol"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Prod applicationId; dev/staging add a suffix below (deployment.md section 1).
        applicationId = "app.zaghlol"
        // ADR-019: minSdk 26 (Android 8.0), targetSdk 36.
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        // T-178 (platform-channels §4a): the Google Cloud project linked to
        // Play Integrity. Not a secret; set it with -Pzaghlol.playIntegrityCloudProjectNumber=
        // or in gradle.properties for store builds. 0 (unset) makes attestation
        // fail closed with ATTEST_UNAVAILABLE without calling Google.
        val integrityProject = (findProperty("zaghlol.playIntegrityCloudProjectNumber") as String?)
            ?.trim()?.takeIf { it.matches(Regex("[0-9]{1,19}")) }?.toLongOrNull() ?: 0L
        buildConfigField("long", "PLAY_INTEGRITY_CLOUD_PROJECT_NUMBER", "${integrityProject}L")
    }

    buildFeatures {
        // AGP 9 disables resValue by default; used for the per-flavor app_name.
        resValues = true
        // T-178: the Play Integrity cloud project number (BuildConfig).
        buildConfig = true
    }

    // Dimension order matters: variants are named <env><Sms|NoSms>, e.g. prodNoSms.
    flavorDimensions += listOf("env", "sms")

    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Zaghlol Dev")
            // SMS-device: the debug-only "SMS diagnostics" counters exist in dev builds only.
            buildConfigField("boolean", "SMS_DIAG", "true")
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "Zaghlol Staging")
            buildConfigField("boolean", "SMS_DIAG", "false")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "Zaghlol")
            buildConfigField("boolean", "SMS_DIAG", "false")
        }
        // ADR-004: READ_SMS / RECEIVE_SMS live only in src/sms/AndroidManifest.xml.
        create("sms") {
            dimension = "sms"
        }
        create("noSms") {
            dimension = "sms"
        }
    }

    // T-208: native libs stay stored uncompressed and page-aligned inside the APK
    // and are mapped from it (no extraction to /data/app/.../lib). Legacy
    // packaging (compressed libs, extracted at install) would keep every .so
    // twice on the phone: about 54 MiB extra for arm64. This is the AGP default
    // for minSdk 23+; stated explicitly so a plugin or a template change cannot
    // flip it silently. app-ci asserts the result on every release APK.
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }

    // T-165: AllowBackup / DataExtractionRules / FullBackupContent are fatal (lint.xml).
    lint {
        lintConfig = file("lint.xml")
        abortOnError = true
    }

    // T-038: the Guard golden runner lives once in src/sharedTest and runs on
    // the JVM (unit tests, JVM regex) and on devices (androidTest, ICU regex).
    // The shared golden directory is packaged into the test APK only (never
    // into the app APK; GuardGoldenInstrumentedTest asserts it).
    sourceSets {
        getByName("test").java.srcDir("src/sharedTest/kotlin")
        getByName("androidTest").java.srcDir("src/sharedTest/kotlin")
        getByName("androidTest").assets.srcDir(guardFixtures)
    }

    // T-176: upload-key signing for store builds. The key comes from CI
    // secrets (ZAGHLOL_UPLOAD_* environment variables, written by the release
    // workflow) or from android/key.properties (git-ignored) on a release
    // machine. Never from source.
    val keyProps = Properties().apply {
        val f = rootProject.file("key.properties")
        if (f.exists()) f.inputStream().use { load(it) }
    }
    fun uploadSetting(env: String, prop: String): String? =
        (System.getenv(env) ?: keyProps.getProperty(prop))?.takeIf { it.isNotBlank() }
    val uploadStoreFile = uploadSetting("ZAGHLOL_UPLOAD_KEYSTORE_FILE", "storeFile")
    val uploadStorePassword = uploadSetting("ZAGHLOL_UPLOAD_STORE_PASSWORD", "storePassword")
    val uploadKeyAlias = uploadSetting("ZAGHLOL_UPLOAD_KEY_ALIAS", "keyAlias")
    val uploadKeyPassword = uploadSetting("ZAGHLOL_UPLOAD_KEY_PASSWORD", "keyPassword")
    val haveUploadKey = listOf(uploadStoreFile, uploadStorePassword, uploadKeyAlias, uploadKeyPassword)
        .all { it != null }
    // The release workflow sets this when it was given the upload key, so a
    // store build can never fall back to debug signing silently. Ordinary
    // release builds (CI APK checks, flutter run --release) still work unsigned.
    val requireUploadKey = System.getenv("ZAGHLOL_REQUIRE_UPLOAD_KEY") == "true"
    if (requireUploadKey && !haveUploadKey) {
        throw GradleException(
            "ZAGHLOL_REQUIRE_UPLOAD_KEY=true but the upload key is not configured " +
                "(ZAGHLOL_UPLOAD_KEYSTORE_FILE / _STORE_PASSWORD / _KEY_ALIAS / _KEY_PASSWORD or android/key.properties)."
        )
    }

    signingConfigs {
        if (haveUploadKey) {
            create("upload") {
                storeFile = file(uploadStoreFile!!)
                storePassword = uploadStorePassword
                keyAlias = uploadKeyAlias
                keyPassword = uploadKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // Upload key when configured; otherwise the debug key so that
            // `flutter run --release` and the CI APK checks keep working.
            // Such a build is not uploadable (the workflow refuses it).
            signingConfig = if (haveUploadKey) signingConfigs.getByName("upload") else signingConfigs.getByName("debug")
            // Native debug symbols go inside the AAB; Play keeps them private
            // and uses them to symbolicate native crashes (no third-party SDK).
            ndk { debugSymbolLevel = "SYMBOL_TABLE" }
            // T-190 (NFR-PERF-07): R8 code shrinking and resource shrinking, set
            // explicitly (the Flutter Gradle plugin enables them by default). The
            // keep rules are in proguard-rules.pro; the Flutter plugin adds that
            // file together with proguard-android-optimize.txt and its own rules.
            isMinifyEnabled = true
            isShrinkResources = true
        }
    }
}

// T-190 (NFR-PERF-07): release builds ship arm64-v8a and armeabi-v7a only. Flutter's
// --target-platform filters the engine and libapp.so, but not the .so files that come
// with AARs (ML Kit, Tesseract, ...) or native assets, so the x86_64 ones are excluded
// from the release packaging here. Debug and profile keep x86_64 for emulators.
// -Pzaghlol.releaseX86=true keeps them, for a release-configuration smoke test on an x86_64 emulator.
androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        if (findProperty("zaghlol.releaseX86") != "true") {
            variant.packaging.jniLibs.excludes.add("lib/x86_64/**")
        }
    }
}

// T-159 (CR-02, BR-SYNC-03): ML Kit pulls in the Google datatransport CCT/firelog
// backend, which uploads SDK-usage telemetry to Google. Excluded from every
// configuration. transport-runtime stays (ML Kit's classes link against it);
// with no backend registered it drops events locally and uploads nothing.
// app-ci asserts the release runtime classpath stays free of these modules.
configurations.configureEach {
    exclude(group = "com.google.android.datatransport", module = "transport-backend-cct")
    exclude(group = "com.google.firebase", module = "firebase-datatransport")
}

// AGP 9.1.0's Unified Test Platform (device-test reporting; never in an APK) pulls BouncyCastle 1.79: GHSA-cggx-vw4r-j93f and
// older advisories, all fixed by 1.85. The three artifacts move together. Drop this once AGP brings 1.85 or newer.
configurations.matching { it.name.startsWith("_internal-unified-test-platform") }.configureEach {
    resolutionStrategy.eachDependency {
        if (requested.group == "org.bouncycastle" && requested.name.endsWith("-jdk18on")) {
            useVersion("1.85")
            because("GHSA-cggx-vw4r-j93f")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// T-038: JVM unit tests read the golden file in place; the source scan reads
// the Guard sources. The fixture dir is a task input, so a golden change
// re-runs the tests.
tasks.withType<Test>().configureEach {
    systemProperty("zaghlol.guardFixtures", guardFixtures.absolutePath)
    // T-178: the shared restore-binding vectors, read in place.
    systemProperty("zaghlol.bindingVectors", rootProject.file("../../backend/tests/Zaghlol.Contract.Tests/vectors/restore-binding-v1.json").absolutePath)
    systemProperty("zaghlol.guardSources", file("src/main/kotlin/app/zaghlol/platform/guard").absolutePath)
    inputs.dir(guardFixtures).withPathSensitivity(PathSensitivity.RELATIVE).withPropertyName("guardFixtures")
}

dependencies {
    // T-041: the ingestion worker (expedited WorkManager work, architecture
    // section 7) runs in every flavour (notifications, T-043, need it in
    // *NoSms too). 2.12.0 is stable (2026-09-23), minSdk 24 <= 26. Brings
    // androidx.startup and kotlinx-coroutines-android. Its exported
    // DiagnosticsReceiver is removed in src/main/AndroidManifest.xml.
    implementation("androidx.work:work-runtime:2.12.0")
    // T-103: the unlock prompt (DeviceSecurityHost.authenticate), replacing local_auth.
    implementation("androidx.biometric:biometric:1.4.0")
    // T-178: Play Integrity standard request (platform-channels §4a). 1.6.0 is
    // the latest on Google Maven (2025-11); minSdk 23 <= 26. Adds no permission.
    implementation("com.google.android.play:integrity:1.7.0")
    // T-118: Glance home-screen widget (architecture section 7). Stable 1.1.1;
    // minSdk 23 <= 26. No permission, no analytics.
    implementation("androidx.glance:glance-appwidget:1.1.1")
    // T-159 (ADR-009, CR-02): on-device OCR, versions pinned on purpose.
    // ML Kit Text Recognition v2, Latin, BUNDLED model (no model download).
    // Google ML Kit terms; adds roughly 4 MB per ABI (compressed .so).
    implementation("com.google.mlkit:text-recognition:16.0.1")
    // Tesseract 5.5 JNI wrapper, standard (single-thread) variant. Apache-2.0.
    // The bundled model is tessdata_fast ara (Apache-2.0), see TessdataSpec.
    implementation("cz.adaptech.tesseract4android:tesseract4android:4.9.0")
    testImplementation("junit:junit:4.13.2")
    // T-060: instrumented tests (Keystore cipher, share store on a device).
    // Versions match what the integration_test plugin already puts on the debug
    // runtime classpath; Gradle's consistent resolution rejects anything else.
    // T-175 L-3: junit 4.12 has CVE-2020-15250 (TemporaryFolder permissions; test APK only, never shipped). Not bumped to
    // 4.13.2: the line below must match the integration_test plugin's 4.12 (consistent resolution). Revisit when the plugin moves.
    androidTestImplementation("junit:junit:4.13.2")
    androidTestImplementation("androidx.test:runner:1.3.0")
    androidTestImplementation("androidx.test.ext:junit:1.1.2")
}

flutter {
    source = "../.."
}
