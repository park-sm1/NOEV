# 웹앱 빌드: python3 web-src/build.py  (먼저 pip install fonttools brotli)
# web-src 의 원본을 합쳐 docs/index.html 을 만든다.
import sys,base64,subprocess,json,re,os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
import brand as B, poses as P
def pose(n,cls='',e=B.YEL): return P.P(n,e=e,cls=('p-'+n+' '+cls).strip()).replace('class="tl"','class="tlx"')
LOGO=B.svg(B.word(),'0 2 470 124','aria-hidden="true"')
WALK=B.DWALK.replace('class="tail"','class="tailg"')
h=open('index.src.html',encoding='utf-8').read()
for k,v in {'LOGO':LOGO,'SIT':pose('sit'),'DOGSIT':pose('dogsit'),'DWALK':WALK,'DSCR':pose('dogscratch'),'SLEEP':pose('sleep'),'DOG':pose('dog'),'STRETCH':pose('stretch'),'PALS':pose('dogsit')+pose('sit')+pose('dog')+pose('stretch')+pose('dogsleep','p-sleep')}.items(): h=h.replace('@'+k+'@',v)
assert '@' not in re.sub(r'data:[^"]+','',h), re.findall(r'@\w+@',h)
MARKS='const MARKS='+json.dumps({'dog':pose('dog'),'cat':pose('stand'),'sit':pose('sit'),'dogsit':pose('dogsit'),'sleep':pose('sleep')})+';\n'
js=MARKS+''.join(open(f,encoding='utf-8').read()+'\n' for f in('data.js','symptoms.js','app.js','motion.js'))
assert '</script' not in js
# 입력한 이름이나 글자도 같은 글꼴로 보이게 한글은 자주 쓰는 2,350자를 모두 넣는다
ks=''.join(bytes([a,b]).decode('euc-kr') for a in range(0xB0,0xC9) for b in range(0xA1,0xFF))
chars=''.join(sorted(set(h+js+ks+''.join(map(chr,range(32,127)))+'“”‘’·…×→')))
open('chars.txt','w',encoding='utf-8').write(chars)
subprocess.run(['pyftsubset','font/WantedSansVariable.ttf','--text-file=chars.txt','--flavor=woff2','--output-file=ws.woff2','--layout-features=kern,liga,calt'],check=True)
font=base64.b64encode(open('ws.woff2','rb').read()).decode()
fav='data:image/svg+xml;base64,'+base64.b64encode(B.svg(f'<rect width="512" height="512" rx="112" fill="{B.INK}"/><g transform="translate(112 118) scale(2.2)">{B.mark("#FFF8EE","#F39A0B")}</g>','0 0 512 512').encode()).decode()
T='NOEV 노에브, 동물병원 가기 전 1분 정리'; D='강아지나 고양이가 아플 때, 묻는 대로 누르면 수의사에게 보여줄 한 장이 됩니다. 가입도 설치도 없습니다.'
calm="try{var m=localStorage.getItem('noev-motion');if(m==='off'||(m!=='on'&&matchMedia('(prefers-reduced-motion:reduce)').matches))document.documentElement.classList.add('calm')}catch(e){}"
def page(src,extra='',inline=True):
    return f'''<!DOCTYPE html>
<html lang="ko"><head><meta charset="utf-8"><title>{T}</title>
<meta name="claude:search" content="강아지나 고양이가 아플 때 쓰는 웹앱. 증상을 고르고 묻는 대로 누르면 언제부터, 얼마나 자주, 무엇이 달라졌는지를 수의사에게 보여줄 한 장으로 정리한다. 이미지와 글로 저장하고, 날마다 경과를 누르고, 접종 일정과 품종별 질환, 정부 조사 진료비를 볼 수 있다. 밀크티 갈색과 망고색.">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover"><meta name="description" content="{D}"><meta property="og:title" content="{T}"><meta property="og:description" content="{D}"><meta name="theme-color" content="#F0DEC8"><link rel="icon" href="{fav}">{extra}
<style>@font-face{{font-family:"Wanted Sans";font-weight:400 1000;font-display:swap;src:url({src}) format("woff2")}}
{open('style.css',encoding='utf-8').read()}</style><script>{calm}</script></head>
<body data-v="home">{h}
<script>{js}</script></body></html>'''
open('pub.html','w',encoding='utf-8').write(page('data:font/woff2;base64,'+font))
os.makedirs('../docs',exist_ok=True)
open('../docs/ws.woff2','wb').write(open('ws.woff2','rb').read())
sw="<script>if('serviceWorker'in navigator&&location.protocol==='https:')navigator.serviceWorker.register('sw.js')</script>"
open('../docs/index.html','w',encoding='utf-8').write(page('ws.woff2','<link rel="manifest" href="manifest.webmanifest"><link rel="apple-touch-icon" href="icon-192.png"><meta property="og:image" content="og.png">').replace('</body>',sw+'</body>'))
print('font KB',len(font)//1024,'page KB',os.path.getsize('pub.html')//1024)
