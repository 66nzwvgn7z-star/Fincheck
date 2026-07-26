# FinTrack - ProGuard rules
# Keep Supabase / Gson / reflection-based models from being stripped or renamed.
-keep class io.supabase.** { *; }
-keep class com.fintrack.** { *; }
-keepattributes *Annotation*
-dontwarn okhttp3.**
-dontwarn okio.**
