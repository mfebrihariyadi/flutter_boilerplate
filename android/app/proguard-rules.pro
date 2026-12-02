# Tambahkan aturan keep untuk library yang memakai refleksi/JNI di sini.
# Flutter engine utilities invoked dynamically via JNI (mis. path_provider_android)
-keep class io.flutter.util.PathUtils { *; }
