INK='#402A1E'; YEL='#FFB02E'; SKY='#F0DEC8'
BODY='M0 34 L1 13 C1.3 7 7 6 10 10 L17 21 L24 21 L31 10 C34 6 40 7 40 13 L40 30 C47 24 54 22 62 22 C88 22 106 40 106 66 L106 92 L72 92 L72 70 C72 60 65 53 55 53 C44 53 35 60 35 71 L35 92 L0 92 Z'
FULL='M0 34 L1 13 C1.3 7 7 6 10 10 L17 21 L24 21 L31 10 C34 6 40 7 40 13 L40 30 C47 24 54 22 62 22 C88 22 106 40 106 66 L106 110 C106 119 99 124 89 124 C79 124 72 119 72 110 L72 70 C72 60 65 53 55 53 C44 53 35 60 35 71 L35 110 C35 119 28 124 17.5 124 C7 124 0 119 0 110 Z'
DHEAD='M1 57 C-9 58 -20 55 -20 45 C-20 37 -13 33 -5 32 L2 30 C3 14 13 6 26 6 C39 6 46 15 46 28'
DOG=DHEAD+' C50 24 56 22 62 22 C88 22 106 40 106 66 L106 110 C106 119 99 124 89 124 C79 124 72 119 72 110 L72 70 C72 60 65 53 55 53 C44 53 35 60 35 71 L35 110 C35 119 28 124 17.5 124 C7 124 0 119 0 110 L0 64 Z'
EAR='M33 11 C46 8 57 19 55 38 C54 50 44 52 40 43 C36 33 29 22 33 11 Z'
TAIL='M95 61 C117 59 127.5 44 125 22'; DTAIL='M94 46 C108 42 114 32 116 22'
O='M52 22 C82 22 104 44 104 73 C104 102 82 124 52 124 C22 124 0 102 0 73 C0 44 22 22 52 22 Z M52 54 C41 54 34 62 34 73 C34 84 41 92 52 92 C63 92 70 84 70 73 C70 62 63 54 52 54 Z'
E_='M52 22 C82 22 103 43 103 72 C103 79 99 83 92 83 L35 83 C38 92 46 96 56 96 C63 96 69 94 74 91 C80 87 87 88 91 94 C95 100 94 106 88 111 C79 119 67 124 53 124 C22 124 0 103 0 73 C0 44 22 22 52 22 Z M52 48 C43 48 37 53 35 62 L69 62 C67 53 61 48 52 48 Z'
V='M2 42 C-3 31 3 22 15 22 C23 22 29 26 32 34 L53 84 L74 34 C77 26 83 22 91 22 C103 22 109 31 104 42 L74 110 C70 119 63 124 53 124 C43 124 36 119 32 110 Z'
EARP=f'<path class="ear" d="{EAR}" fill="#8C6246"/>'
def mark(c='currentColor',eye=YEL,dog=False):
    return (f'<path d="{DOG if dog else FULL}" fill="{c}"/>{EARP if dog else ""}<path d="{DTAIL if dog else TAIL}" fill="none" stroke="{c}" stroke-width="{15 if dog else 14.5}" stroke-linecap="round"/><circle cx="{15 if dog else 14}" cy="{27 if dog else 39}" r="6" fill="{eye}"/>')
def word(c='currentColor',eye=YEL):
    g=mark(c,eye)
    for d,x in ((O,141),(E_,256),(V,363)): g+=f'<path transform="translate({x} 0)" fill-rule="evenodd" fill="{c}" d="{d}"/>'
    return g
def svg(inner,vb,attrs=''): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" {attrs}>{inner}</svg>'
LOGO=lambda a='':svg(word(),'0 2 470 124',a)
MARK=lambda a='',dog=False,eye=YEL:svg(mark(eye=eye,dog=dog),'-24 2 158 124' if dog else '0 2 134 124',a)
# 걷는 고양이: 다리·꼬리가 따로 움직인다
WALK=('<svg viewBox="-10 0 150 126" class="cat" aria-hidden="true"><g class="tail"><path d="%s" fill="none" stroke="currentColor" stroke-width="14.5" stroke-linecap="round"/></g>'
 '<path class="leg lb" d="M72 60 h34 v50 c0 9 -7 14 -17 14 s-17 -5 -17 -14z" fill="currentColor"/><path class="leg lf" d="M0 60 h35 v50 c0 9 -7 14 -17.5 14 S0 119 0 110z" fill="currentColor"/>'
 '<path d="%s" fill="currentColor"/><circle class="eye" cx="14" cy="39" r="6" fill="#FFB02E"/></svg>')%(TAIL,BODY)
DBODY=DOG.replace('L106 110 C106 119 99 124 89 124 C79 124 72 119 72 110 L72 70','L106 92 L72 92 L72 70').replace('L35 110 C35 119 28 124 17.5 124 C7 124 0 119 0 110 L0 64 Z','L35 92 L0 92 L0 64 Z')
DWALK=WALK.replace(BODY,DBODY).replace(TAIL,DTAIL).replace('stroke-width="14.5"','stroke-width="15"').replace('<circle class="eye" cx="14" cy="39"',EARP+'<circle class="eye" cx="15" cy="27"')
