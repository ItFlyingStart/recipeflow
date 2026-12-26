# ML Kit creates these by name; without this rule, reading photos fails in
# release builds only.
-keep class * implements com.google.firebase.components.ComponentRegistrar { <init>(); }
