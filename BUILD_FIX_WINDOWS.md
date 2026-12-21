# Windows Android build recovery

This project uses Android Gradle Plugin 9.1.1 and Kotlin Gradle Plugin 2.4.20. Built-in Kotlin remains disabled intentionally for compatibility with any Flutter plugins that still use the Kotlin Gradle Plugin. The app module itself uses the built-in-compatible `kotlin.compilerOptions` DSL.

If Gradle reports `Could not delete ... kotlin-classes` or `java.io.IOException`, it is usually a Windows file lock (often held by Gradle, Android Studio, VS Code, or antivirus), not a Kotlin source compilation error.

From PowerShell, first close Android Studio/VS Code terminals running builds and stop Gradle daemons:

```powershell
cd C:\path\to\Heat_Alert_Project
.\android\gradlew --stop
```

Then remove only generated build/cache outputs and rebuild:

```powershell
flutter clean
if (Test-Path .\build) { Remove-Item .\build -Recurse -Force }
if (Test-Path .\android\.gradle) { Remove-Item .\android\.gradle -Recurse -Force }
flutter pub get
flutter run
```

If Windows still refuses to delete generated folders, restart Windows, open the project from a normal local folder (not OneDrive or a protected directory), and run the commands again. Do not delete `lib`, `assets`, or source folders.
