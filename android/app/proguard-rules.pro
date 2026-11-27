# R8 rules for UptimeX release builds. Flutter and most plugins ship their own
# consumer rules; add a rule here only when a release build or crash report
# shows a class R8 removed or renamed.

# Flutter's deferred components reference Play Core classes the app doesn't use.
-dontwarn com.google.android.play.core.**

# flutter_secure_storage (Tink) references annotation classes that aren't packaged.
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
