from brand import *
H='M0 34 L1 13 C1.3 7 7 6 10 10 L17 21 L24 21 L31 10 C34 6 40 7 40 13'
DH=DHEAD
def ear(d=EAR): return f'<path class="ear" d="{d}" fill="#8C6246"/>'
def sit(h=H):
    if h is not H: return h+' L46 42 C68 52 88 79 88 106 C88 118 82 124 70 124 L16 124 C8 124 4 119 5 111 L8 78 C6 70 3 64 1 57 Z'
    return h+' L40 40 C64 50 86 78 86 106 C86 118 80 124 68 124 L14 124 C6 124 2 119 3 111 L7 72 C2 62 0 50 0 34 Z'
S_TAIL='M74 115 C98 121 116 112 112 92'
SLEEP='M2 106 L3 84 C3 78 9 77 12 81 L19 92 L27 92 L34 81 C37 77 43 78 43 84 L44 90 C60 74 86 69 108 76 C134 84 148 104 141 118 C139 123 134 124 128 124 L14 124 C6 124 2 118 2 106 Z'
DSLEEP='M-16 112 C-22 103 -15 97 -5 96 L2 94 C4 82 14 76 27 77 C39 78 46 86 47 96 C62 76 86 69 108 76 C134 84 148 104 141 118 C139 123 134 124 128 124 L-4 124 C-11 124 -14 119 -16 112 Z'
SEAR='M34 82 C47 81 56 92 53 107 C51 117 42 117 39 109 C36 99 30 92 34 82 Z'
STRETCH='M30 88 L31 66 C31 60 37 59 40 63 L47 74 L54 74 L61 63 C64 59 70 60 70 66 L71 76 C84 52 100 36 122 36 C140 36 150 48 150 66 L150 112 C150 120 145 124 137 124 C129 124 124 120 124 112 L124 84 C112 86 102 100 90 112 C82 120 74 124 62 124 L10 124 C2 124 -2 119 -2 114 C-2 108 3 104 10 104 L34 104 C31 99 30 94 30 88 Z'
def p(d,**k): return f'<path d="{d}" fill="currentColor"/>'
def ln(d,w=14.5,c='currentColor',cls=''): return f'<path class="{cls}" d="{d}" fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def eye(x,y,c=YEL): return f'<circle class="eye" cx="{x}" cy="{y}" r="6" fill="{c}"/>'
def P(name,e=YEL,cls='',vb=None):
    g,v={
     'sit':(ln(S_TAIL,cls='tl')+p(sit())+eye(14,39,e),'-4 4 126 120'),
     'dogsit':(ln('M76 114 C94 117 106 108 108 95',15,cls='tl')+p(sit(DH))+ear()+eye(15,27,e),'-24 4 146 120'),
     'scratch':(ln('M78 116 C100 120 114 112 112 98')+p(sit())+ln('M76 104 C108 92 100 48 62 36',14.5,cls='kick')+eye(14,39,e),'-4 4 126 120'),
     'sleep':(p(SLEEP)+ln('M9 108 Q14 113 19 108',4,e),'-2 69 148 55'),
     'dogscratch':(ln('M78 116 C94 118 104 110 106 98',15)+p(sit(DH))+ear()+ln('M78 104 C110 92 106 50 72 38',14.5,cls='kick')+eye(15,27,e),'-24 4 146 120'),
     'dogsleep':(p(DSLEEP)+ear(SEAR)+ln('M10 99 Q15 104 20 99',4,e),'-22 69 168 55'),
     'stretch':(ln('M139 46 C156 34 160 18 150 6',cls='tl')+p(STRETCH)+eye(44,92,e),'-6 -3 170 127'),
     'stand':(mark(eye=e),'0 2 134 122'),
     'dog':(mark(eye=e,dog=True),'-24 2 158 122')}[name]
    return f'<svg viewBox="{vb or v}" class="pose {cls}" aria-hidden="true">{g}</svg>'
