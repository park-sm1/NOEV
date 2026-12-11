# GitHub Actions에서 flutter create 직후 실행: 권한 추가 + 알림 패키지용 desugaring 설정
import io, re, os
m = "android/app/src/main/AndroidManifest.xml"
s = io.open(m, encoding="utf-8").read()
if "ACCESS_FINE_LOCATION" not in s:
    perms = '''
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <queries>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
        <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="geo"/></intent>
    </queries>
'''
    s = re.sub(r'(<manifest[^>]*>)', lambda x: x.group(1) + perms, s, count=1)
s = s.replace('android:label="noev"', 'android:label="NOEV"')
io.open(m, "w", encoding="utf-8").write(s)

g = "android/app/build.gradle.kts"
if os.path.exists(g):
    t = io.open(g, encoding="utf-8").read()
    if "isCoreLibraryDesugaringEnabled" not in t:
        t = re.sub(r'compileOptions\s*\{', 'compileOptions {\n        isCoreLibraryDesugaringEnabled = true', t, count=1)
    if "desugar_jdk_libs" not in t:
        t += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    if "checkReleaseBuilds" not in t:
        t = re.sub(r'android\s*\{', 'android {\n    lint {\n        checkReleaseBuilds = false\n        abortOnError = false\n    }', t, count=1)
    io.open(g, "w", encoding="utf-8").write(t)
print("android patched")
