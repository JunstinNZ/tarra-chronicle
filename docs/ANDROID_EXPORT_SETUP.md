# Android APK export setup — 2026-10-20

The screenshot errors were caused by missing export templates, JDK and SDK tooling, not gameplay code.

## Installed on this PC

- Godot: 4.7.2.stable.official.ed1daf0bf.
- Templates: C:/Users/krjus/AppData/Roaming/Godot/export_templates/4.7.2.stable/{android_debug.apk,android_release.apk,android_source.zip}.
- Java SDK Path: D:/Projects/.tools/android/jdk/jdk-17.0.20.1+1 (Temurin OpenJDK 17).
- Android SDK Path: D:/Projects/.tools/android/sdk.
- SDK folders: platform-tools (adb 37.0.1) and build-tools/36.0.0 (apksigner, zipalign, aapt).
- Godot user settings: C:/Users/krjus/AppData/Roaming/Godot/editor_settings-4.7.tres. Only export/android/java_sdk_path and export/android/android_sdk_path were assigned. Prior settings backup is D:/Projects/.tools/android/editor_settings-before-android-20261020.tres.

Restart an already-open editor so its in-memory settings do not overwrite the configured paths. Use Project > Export > Android > Export Project for a debug APK. Export path now defaults to builds/Tarra Chronicle.apk, outside the source browser via builds/.gdignore. Candidate music remains disabled in battles; no gameplay changes were made.

## Actual verification

Successfully executed --headless --export-debug Android builds/TarraChronicle-debug.apk (exit 0). Debug APK size: 263,557,868 bytes. Package com.krjus.tarrachronicle, version 0.1.3 / code 4, minimum SDK 24, target/compile SDK 36, ARM64 only. apksigner verify succeeded (v2/v3), and zipalign -c -P 16 4 succeeded. Log: .godot/android_export_validation.log. No export/script errors; exporter printed an informational embedded text-server/ICU compatibility notice, so actual Korean rendering still needs physical-device testing. content_test passed in .godot/android_setup_content.log using isolated user dirs.

This is a DEBUG test build, not a Play Store release. No phone installation, real-device testing, AAB export, release signing or store upload was performed. The configured non-Gradle APK path does not need Android Studio/NDK/CMake. Gradle/AAB builds still require their additional SDK platform/Gradle dependencies and release signing setup; do not claim those workflows were validated.

## Sources and reproducibility

- Official matching templates: https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable . tests/tools/install_godot_android_templates.py fetches only matching Android entries via HTTP ranges, verifies version.txt and ZIP CRC. It is explicitly version-pinned; do not use it for a different Godot version.
- JDK metadata: https://api.adoptium.net/v3/assets/latest/17/hotspot?architecture=x64&image_type=jdk&os=windows&vendor=eclipse . Downloaded SHA256 was verified against the official API metadata.
- Google package metadata: https://dl.google.com/android/repository/repository2-1.xml . Used official build-tools_r36_windows.zip and platform-tools_r37.0.1-win.zip.
- Godot guide: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html . Match actual engine requirements, not only a documentation version's sample package numbers.

Tools/install archives remain under D:/Projects/.tools/android, outside the game export/source tree. Paths and installed templates are PC-local and do not transfer merely by copying the Godot project. Other computers must configure their own JDK/SDK and the exact matching template version. Actual player save/settings files were not reset; only Godot editor export settings were modified.
