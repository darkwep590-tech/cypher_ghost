from pathlib import Path

for name in ['android/app/build.gradle.kts', 'android/app/build.gradle']:
    p = Path(name)
    if not p.exists():
        continue
    s = p.read_text()
    s = s.replace('minSdk = flutter.minSdkVersion', 'minSdk = 23')
    s = s.replace('minSdkVersion flutter.minSdkVersion', 'minSdkVersion 23')
    s = s.replace('isMinifyEnabled = true', 'isMinifyEnabled = false')
    s = s.replace('isShrinkResources = true', 'isShrinkResources = false')
    s = s.replace('minifyEnabled true', 'minifyEnabled false')
    s = s.replace('shrinkResources true', 'shrinkResources false')
    p.write_text(s)
    print('Patched', name)
