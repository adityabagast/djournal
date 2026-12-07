# Flutter / Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Google Sign-In / Play Services
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# sqlite / drift / sqlcipher
-keep class com.sqlite.** { *; }
-dontwarn com.sqlite.**

# home_widget
-keep class io.flutter.plugins.** { *; }

# ML Kit text recognition: plugin mengacu ke model aksara lain (compileOnly);
# app hanya memakai aksara Latin.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit memuat registrar dari meta-data manifest lewat refleksi; R8 full mode
# membuang konstruktor kosongnya sehingga pemindai/OCR gagal (NPE) di rilis.
-keep class * implements com.google.firebase.components.ComponentRegistrar { public <init>(); }
