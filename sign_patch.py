"""Добавляет подпись релиза в android/app/build.gradle (ключ берётся из переменных окружения)."""
import re,sys
p=sys.argv[1] if len(sys.argv)>1 else 'android/app/build.gradle'
s=open(p).read()
if 'signingConfigs.release' in s:
    print('подпись уже настроена');sys.exit(0)
block='''
    signingConfigs {
        release {
            storeFile file(System.getenv("KEYSTORE_FILE"))
            storePassword System.getenv("KEYSTORE_PASSWORD")
            keyAlias System.getenv("KEY_ALIAS")
            keyPassword System.getenv("KEY_PASSWORD")
        }
    }
'''
s,n1=re.subn(r'(\n\s*buildTypes\s*\{)',block+r'\1',s,count=1)
s,n2=re.subn(r'(buildTypes\s*\{\s*release\s*\{)',r'\1\n            signingConfig signingConfigs.release',s,count=1)
if not(n1 and n2):
    sys.exit('Не удалось найти buildTypes/release в '+p)
open(p,'w').write(s);print('подпись релиза настроена')
