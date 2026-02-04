-ignorewarnings
-keepattributes *Annotation*
-keepattributes Exceptions
-keepattributes InnerClasses
-keepattributes Signature
-keepattributes SourceFile,LineNumberTable
-keep class com.huawei.hianalytics.**{*;}
-keep class com.huawei.updatesdk.**{*;}
-keep class com.huawei.hms.**{*;}
-keep class com.huawei.hms.flutter.**{*;}
-repackageclasses
 
#Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.** { *; }
 
## Flutter wrapper
-keep class com.module.flutter_module.**{ *; }
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**

-keep class com.google.common.reflect.TypeToken
-keep class * extends com.google.common.reflect.TypeToken
 
# Аппметрика
-keep class com.yandex.metrica.** { *; }
-dontwarn com.yandex.metrica.**
 
# CQ
-keep class io.carrotquest_sdk.** { *; }
-keep public class io.carrotquest_sdk.android.Carrot
-keep public interface io.carrotquest_sdk.android.Carrot$Callback {*;}
-keep public class io.carrotquest_sdk.android.Dashly
-keep public interface io.carrotquest_sdk.android.Dashly$Callback {*;}
-keep public class io.carrotquest_sdk.android.core.main.ThemeSdk
-keepclassmembers enum io.carrotquest_sdk.android.core.main.ThemeSdk {
    public *;
}
 
# PS
-keep class org.bouncycastle.** { *; }
-keep class * extends javax.crypto.Cipher {
    *;
}
-keep class * extends java.security.Provider {
    *;
}
 
# In app story
-keepattributes *Annotation*
 
-keepclassmembers class fqcn.of.javascript.interface.for.webview {
    public *;
}
 
-keep class com.inappstory.sdk.** {
 *;
}
 
# location
-ignorewarnings
-keepattributes *Annotation*
-keepattributes Exceptions
-keepattributes InnerClasses
-keepattributes Signature
-keepattributes SourceFile,LineNumberTable
-keep class com.huawei.hianalytics.**{*;}
-keep class com.huawei.updatesdk.**{*;}
-keep class com.huawei.hms.**{*;}
-keep class * extends com.huawei.hms.core.aidl.IMessageEntity{ *; }
-keep public class com.huawei.location.nlp.network.** {*; }
-keep class com.huawei.wisesecurity.ucs.**{*;}


# Please add these rules to your existing keep rules in order to suppress warnings.
# This is generated automatically by the Android Gradle plugin.
-dontwarn org.bouncycastle.jsse.BCSSLParameters
-dontwarn org.bouncycastle.jsse.BCSSLSocket
-dontwarn org.bouncycastle.jsse.provider.BouncyCastleJsseProvider
-dontwarn org.conscrypt.Conscrypt$Version
-dontwarn org.conscrypt.Conscrypt
-dontwarn org.conscrypt.ConscryptHostnameVerifier
-dontwarn org.openjsse.javax.net.ssl.SSLParameters
-dontwarn org.openjsse.javax.net.ssl.SSLSocket
-dontwarn org.openjsse.net.ssl.OpenJSSE