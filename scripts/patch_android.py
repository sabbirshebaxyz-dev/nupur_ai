import sys
p = sys.argv[1] if len(sys.argv) > 1 else '_build/android/app/src/main/AndroidManifest.xml'
s = open(p, encoding='utf-8').read()
if 'android.permission.INTERNET' not in s:
    s = s.replace('<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
tts = '<intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>'
if 'TTS_SERVICE' not in s:
    if '<queries>' in s:
        s = s.replace('<queries>', '<queries>\n        ' + tts, 1)
    else:
        s = s.replace('</manifest>', '    <queries>\n        ' + tts + '\n    </queries>\n</manifest>')
s = s.replace('android:label="nupur_ai"', 'android:label="NUPUR AI"')
open(p, 'w', encoding='utf-8').write(s)
print('manifest patched')
