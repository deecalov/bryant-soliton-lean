"""Vector drawing, typography, and PDF navigation for an A3 landscape atlas."""
from functools import lru_cache
import math
import os
from pathlib import Path

from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A3, landscape
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas


W, H = landscape(A3)
M, RIGHT = 60, W - 60
PAPER, INK, SOFT, RULE = "#F6F4ED", "#142F39", "#4A6066", "#C6D1CA"
WHITE, TEAL, MINT, DEEP = "#FFFDF7", "#08695E", "#DAEBE0", "#123D43"
GLOW, QUIET, GRID = "#A5E4BC", "#BFD2CD", "#356268"
BLUE, ICE = "#385F82", "#E1E9F0"
AMBER, CREAM = "#8B4F1D", "#F5E5CE"
RUST = "#AC5030"
TAU = 2 * math.pi


def register_fonts():
    directory = Path(os.environ.get("BRYANT_FONTS", "C:/Windows/Fonts"))
    for name, file in {"Body":"arial.ttf", "Bold":"arialbd.ttf", "Display":"georgia.ttf",
                       "Italic":"georgiai.ttf", "Mono":"consola.ttf", "Symbol":"seguisym.ttf"}.items():
        pdfmetrics.registerFont(TTFont(name, str(directory / file)))


def number(n):
    return f"{n:,}"


@lru_cache(maxsize=2048)
def font_runs(text, font):
    runs = []
    for ch in text:
        used = next((name for name in (font,"Body","Symbol")
                     if ord(ch) in pdfmetrics.getFont(name).face.charToGlyph), None)
        if used is None:
            raise ValueError(f"Missing glyph U+{ord(ch):04X} in {text!r}")
        if runs and runs[-1][0] == used:
            runs[-1] = (used,runs[-1][1]+ch)
        else:
            runs.append((used,ch))
    return runs


def width(text, font, size):
    return sum(pdfmetrics.stringWidth(s, f, size) for f,s in font_runs(text,font))


class Deck:
    def __init__(self, path):
        register_fonts()
        self.c = Canvas(str(path), pagesize=(W,H), pageCompression=1, invariant=1, lang="en")
        self.c.setTitle('The Bryant soliton: from symmetry to classification')
        self.c.setAuthor('Bryant / Lean project')
        self.c.setSubject('Illustrated proof map, 4 December 2026')
        self.pages, self.records = [], []

    def box(self,x,y,w,h,fill,stroke=None,r=0):
        c=self.c
        c.setFillColor(HexColor(fill))
        if stroke:
            c.setStrokeColor(HexColor(stroke))
            c.setLineWidth(0.8)
        c.roundRect(x,H-y-h,w,h,r,fill=1,stroke=int(bool(stroke)))

    def line(self,x1,y1,x2,y2,tone=RULE,weight=1,dash=None):
        c=self.c
        c.setStrokeColor(HexColor(tone)); c.setLineWidth(weight)
        c.setDash(dash or [])
        c.line(x1,H-y1,x2,H-y2)
        c.setDash([])

    def curve(self,pts,tone=TEAL,weight=1,fill=None,closed=False,dash=None):
        c=self.c
        path=c.beginPath()
        path.moveTo(pts[0][0],H-pts[0][1])
        for x,y in pts[1:]:
            path.lineTo(x,H-y)
        if closed:
            path.close()
        if fill:
            c.setFillColor(HexColor(fill))
        c.setStrokeColor(HexColor(tone))
        c.setLineWidth(weight); c.setDash(dash or [])
        c.drawPath(path,stroke=int(weight>0),fill=int(bool(fill)))
        c.setDash([])

    def dot(self,x,y,r,tone,outline=None,weight=1):
        self.c.setFillColor(HexColor(tone))
        if outline:
            self.c.setStrokeColor(HexColor(outline)); self.c.setLineWidth(weight)
        self.c.circle(x,H-y,r,fill=1,stroke=int(bool(outline)))

    def arrow(self,x1,y1,x2,y2,tone=TEAL,weight=1.5,head=8):
        self.line(x1,y1,x2,y2,tone,weight)
        a=math.atan2(y2-y1,x2-x1)
        self.curve([(x2-head*math.cos(a-.45),y2-head*math.sin(a-.45)),(x2,y2),
                    (x2-head*math.cos(a+.45),y2-head*math.sin(a+.45))],tone,weight)

    def label(self,s,x,y,size=16,font="Body",tone=INK,align="left",limit=None):
        w=width(s,font,size)
        if limit is not None and w>limit+.15:
            raise ValueError(f"Page {len(self.pages)}: label {w:.1f} > {limit:.1f}: {s}")
        if align=="right":
            x-=w
        elif align=="center":
            x-=w/2
        asc,desc=pdfmetrics.getAscentDescent(font,size)
        baseline=H-y-asc
        self.c.setFillColor(HexColor(tone))
        current=x
        for face,part in font_runs(s,font):
            self.c.setFont(face,size)
            self.c.drawString(current,baseline,part)
            current+=pdfmetrics.stringWidth(part,face,size)
        self.records.append(dict(page=len(self.pages),x=round(x,3),y=round(y,3),w=round(w,3),
                                 h=round(asc-desc,3),text=s))
        return w

    def para(self,s,x,y,w,size=17,leading=24,font="Body",tone=INK,max_lines=None):
        lines=[]
        for paragraph in s.split("\n"):
            line=""
            for word in paragraph.split(" "):
                proposed=(line+" "+word).strip(" ")
                if width(proposed,font,size)>w and line:
                    lines.append(line)
                    line=word
                else:
                    line=proposed
            lines.append(line)
        if max_lines is not None and len(lines)>max_lines:
            raise ValueError(f"Page {len(self.pages)}: {len(lines)} lines > {max_lines}: {s}")
        for i,line in enumerate(lines):
            if line:
                self.label(line,x,y+i*leading,size,font,tone,limit=w)
        return len(lines)*leading

    def small(self,s,x,y,tone=TEAL):
        self.label(s,x,y,11.3,"Bold",tone)

    def link(self,page,x,y,w,h):
        self.c.linkRect("",f"p{page}",(x,H-y-h,x+w,H-y),relative=0,thickness=0)

    def start(self,title,section,refs,sub=None,dark=False):
        n=len(self.pages)+1
        self.pages.append(dict(number=n,title=title,section=section,sources=refs.split()))
        self.c.bookmarkPage(f"p{n}")
        self.c.addOutlineEntry(title,f"p{n}",0,False)
        self.box(0,0,W,H,INK if dark else PAPER)
        fg,pale=(GLOW,QUIET) if dark else (TEAL,SOFT)
        self.box(M,34,8,8,fg)
        self.label("BRYANT / LEAN",M+18,31,12,"Bold",GLOW if dark else INK)
        self.label(section.upper(),M+151,32,11,"Bold",pale)
        self.label('4 DECEMBER 2026',RIGHT,31,11,"Bold",pale,"right")
        self.line(M,59,RIGHT,59,GRID if dark else RULE,.8)
        if sub is not None:
            self.label(title,M,88,40,"Display",WHITE if dark else INK,limit=RIGHT-M)
            self.para(sub,M,159,RIGHT-M,16.3,22,tone=pale,max_lines=2)
        return n

    def finish(self,dark=False):
        page=self.pages[-1]
        fg,rule=(QUIET,GRID) if dark else (SOFT,RULE)
        self.line(M,785,RIGHT,785,rule,.85)
        refs=" · ".join(page["sources"])
        self.label(f"SOURCES   {refs}",M,803,10,"Bold",fg)
        self.label(f'{page["number"]:02d} / 14',RIGHT,801,12,"Mono",fg,"right")
        if page["number"] != 14:
            self.link(14,M,794,243,29)
        self.c.showPage()


def wire(d,x,y,length,radius,slope=0,dark=False,cylinder=False,rings=16):
    """Axial levels projected as a line drawing; x,y marks the center of the tip."""
    back,front,edge=(GRID,"#71AF96",GLOW) if dark else ("#A8C4B9","#65A68D",TEAL)
    def point(t,a):
        r=radius*(1 if cylinder else math.sqrt(t)*(1-.105*t))
        return (x+length*t+.36*r*math.cos(a),y+slope*t+r*math.sin(a)-.12*r*math.cos(a))
    for j in range(12):
        a=TAU*j/12
        d.curve([point(i/72,a) for i in range(73)],back if math.cos(a)<0 else front,.62)
    for k in range(0 if cylinder else 1,rings+1):
        t=(k/rings)**1.35 if not cylinder else k/rings
        for a,b,col in ((math.pi/2,1.5*math.pi,back),(-math.pi/2,math.pi/2,front)):
            d.curve([point(t,a+(b-a)*i/56) for i in range(57)],col,.75)
    for a in (math.pi/2+.12,-math.pi/2+.12):
        d.curve([point(i/90,a) for i in range(91)],edge,1.7)
    d.curve([point(1,TAU*i/100) for i in range(101)],edge,1.4)
    if not cylinder:
        d.dot(x,y,3.8,edge)


def sphere(d,x,y,r):
    def proj(lon,lat):
        a=math.cos(lat)*math.cos(lon); b=math.cos(lat)*math.sin(lon); z=math.sin(lat)
        return x+r*a, y-r*(.92*z+.392*b)
    d.dot(x,y,r,MINT,TEAL,1.4)
    for k in range(12):
        d.curve([proj(k*TAU/12,-math.pi/2+math.pi*i/80) for i in range(81)],"#74A995",.65)
    for k in range(-2,3):
        d.curve([proj(TAU*i/100,k*math.pi/8) for i in range(101)],TEAL if k==0 else "#88B3A2",1.3 if k==0 else .7)
    for a in (.37,1.7):
        xx,yy=proj(a,0)
        d.dot(xx,yy,5,TEAL,WHITE,1.6)
    d.curve([proj(.37+1.33*i/50,0) for i in range(51)],TEAL,3)
    x1,y1=proj(.99,0)
    x2,y2=proj(1.09,0)
    d.arrow(x1,y1,x2,y2,TEAL,2.4,7)


def profile_plot(d,rows,x,y,w,h):
    d.box(x,y,w,h,WHITE,RULE,8)
    d.small('SPLINE VALUE INTERVALS',x+22,y+20)
    d.label("N = 3",x+w-20,y+18,14,"Mono",SOFT,"right")
    left,right,top,bottom=x+62,x+w-26,y+74,y+h-65
    px=lambda value: left+(right-left)*math.log1p(value)/math.log(401)
    py=lambda value: bottom-(bottom-top)*value/1.04
    for val,label in [(0,"0"),(.25,"0,25"),(.5,"0,50"),(.75,"0,75"),(1,"1,00")]:
        yy=py(val)
        d.line(left,yy,right,yy,RULE,.65)
        d.label(label,left-9,yy-5.3,10.5,"Body",SOFT,"right")
    for val in (0,1,4,20,100,400):
        xx=px(val)
        d.line(xx,top,xx,bottom,RULE,.6,[2,4])
        d.label(str(val),xx,bottom+9,11,"Body",SOFT,"center")
    upper=[]; lower=[]
    for lo,hi,a,b in rows:
        upper.extend([(px(lo),py(b)),(px(hi),py(b))])
        lower.extend([(px(lo),py(a)),(px(hi),py(a))])
    d.curve(upper+lower[::-1],TEAL,0,"#96CBB2",True)
    d.curve(upper,TEAL,1.1); d.curve(lower,TEAL,.8)
    d.label("h",left-26,top-18,13,"Italic",INK)
    d.label('ξ   ·   log(1 + ξ) scale',right,y+h-23,11,"Body",SOFT,"right")
