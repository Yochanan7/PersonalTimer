# personal_timer

Personal Timer is an offline Flutter app. Android is the primary platform,
with the Samsung Galaxy A56 as the target device.

Build an ARM64 APK from the project directory:

```sh
flutter build apk --release --target-platform android-arm64
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
Copy it to the phone and open it from My Files. If prompted, allow My Files
to install apps from that source. The current release build uses the local
debug signing key for personal sideloading.
