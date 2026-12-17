# --- MIDTRANS CORE & EVENTBUS (BIANG KEROKNYA DI SINI) ---
-keep class com.midtrans.** { *; }
-keep interface com.midtrans.** { *; }
-keep class id.co.midtrans.** { *; }
-keep interface id.co.midtrans.** { *; }
-keep class org.greenrobot.eventbus.** { *; }
-keepclassmembers class ** {
    @org.greenrobot.eventbus.Subscribe <methods>;
}

# --- GSON & NETWORK ---
-keep class com.google.gson.** { *; }
-keep class * extends com.google.gson.TypeAdapter { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-keep class retrofit2.** { *; }
-keep class okhttp3.** { *; }
-keep class okio.** { *; }

# --- FLUTTER STANDAR ---
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-keepattributes *Annotation*

# --- ABAIKAN WARNING SAAT BUILD ---
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.**
-dontwarn com.midtrans.**
-dontwarn id.co.midtrans.**
-dontwarn com.google.gson.**
-dontwarn org.greenrobot.eventbus.**
-dontwarn retrofit2.**
-dontwarn okhttp3.**
-dontwarn okio.**