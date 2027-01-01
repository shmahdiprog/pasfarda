import re,shutil,os
p='android/app/src/main/AndroidManifest.xml'
s=open(p,encoding='utf-8').read()
s=re.sub(r'android:label="[^"]*"','android:label="PASFARDA"',s)
perms=''.join(f'<uses-permission android:name="android.permission.{n}"/>' for n in ['POST_NOTIFICATIONS','RECEIVE_BOOT_COMPLETED','USE_EXACT_ALARM'])
perms+='<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32"/>'
s=s.replace('<application',perms+'<application',1)
n='com.dexterous.flutterlocalnotifications.'
r=f'<receiver android:exported="false" android:name="{n}ScheduledNotificationReceiver"/><receiver android:exported="false" android:name="{n}ScheduledNotificationBootReceiver"><intent-filter><action android:name="android.intent.action.BOOT_COMPLETED"/><action android:name="android.intent.action.MY_PACKAGE_REPLACED"/></intent-filter></receiver>'
r+='<receiver android:name=".TodayWidget" android:exported="true"><intent-filter><action android:name="android.appwidget.action.APPWIDGET_UPDATE"/></intent-filter><meta-data android:name="android.appwidget.provider" android:resource="@xml/today_info"/></receiver>'
open(p,'w',encoding='utf-8').write(s.replace('</application>',r+'</application>'))
open('android/app/build.gradle.kts','a').write("""
android {
    compileOptions { isCoreLibraryDesugaringEnabled = true }
    buildTypes { getByName("release") { isMinifyEnabled = false; isShrinkResources = false } }
}
dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
""")
shutil.copytree('res','android/app/src/main/res',dirs_exist_ok=True,ignore=shutil.ignore_patterns('*.b64*'))
d='android/app/src/main/kotlin/ir/mkstudio/pasfarda'
os.makedirs(d,exist_ok=True); shutil.copy('ci/TodayWidget.kt',d)
