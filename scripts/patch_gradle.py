from pathlib import Path

for name in ['android/app/build.gradle.kts', 'android/app/build.gradle']:
    p = Path(name)
    if not p.exists():
        continue
    s = p.read_text()
    s = s.replace('minSdk = flutter.minSdkVersion', 'minSdk = 23')
    s = s.replace('minSdkVersion flutter.minSdkVersion', 'minSdkVersion 23')
    if 'proguard-rules.pro' not in s:
        if 'signingConfig = signingConfigs.getByName("debug")' in s:
            s = s.replace(
                'signingConfig = signingConfigs.getByName("debug")',
                'signingConfig = signingConfigs.getByName("debug")\n'
                '            isMinifyEnabled = true\n'
                '            isShrinkResources = true\n'
                '            proguardFiles(getDefaultProguardFile("proguard-android.txt"), "proguard-rules.pro")'
            )
        elif 'signingConfig signingConfigs.debug' in s:
            s = s.replace(
                'signingConfig signingConfigs.debug',
                'signingConfig signingConfigs.debug\n'
                '            minifyEnabled true\n'
                '            shrinkResources true\n'
                '            proguardFiles getDefaultProguardFile("proguard-android.txt"), "proguard-rules.pro"'
            )
    p.write_text(s)
    print('Patched', name)
