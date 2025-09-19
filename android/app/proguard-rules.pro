-keep class android.window.BackEvent { *; }
-keepclassmembers class io.flutter.embedding.android.FlutterActivity {
    void startBackGesture(android.window.BackEvent);
    void progressBackGesture(android.window.BackEvent);
    void cancelBackGesture(android.window.BackEvent);
    void commitBackGesture(android.window.BackEvent);
}
