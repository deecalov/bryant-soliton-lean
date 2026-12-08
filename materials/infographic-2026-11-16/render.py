"""Render the dated November atlas from its public source index."""
from pathlib import Path
import argparse, json, math, os, re
from xml.sax.saxutils import escape
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor, Color
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle

OUT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description="Render the 16 November 2026 Bryant atlas in English.")
parser.add_argument("--output", type=Path, default=OUT.parents[1] / ".lake/infographic/november/bryant-proven-results-en.pdf")
PDF = parser.parse_args().output.resolve()
PDF.parent.mkdir(parents=True, exist_ok=True)
FONTS = Path(os.environ.get("BRYANT_FONTS", "C:/Windows/Fonts"))
os.environ["SOURCE_DATE_EPOCH"] = "1794787200"  # 16 November 2026, 00:00 UTC
W, H = 1190.55, 841.89  # A3 landscape
M = 48
BG, INK, MUTED = '#F5F3ED', '#172E3D', '#52626A'
TEAL, PALE = '#087F75', '#E4F1EB'
PURPLE, LILAC = '#6B52A0', '#EEE8F7'
AMBER, SAND = '#9B611C', '#F8EAD5'
LINE, WHITE, BLUE = '#D7DFDB', '#FFFFFF', '#2E6C98'
TOTAL = 14

pdfmetrics.registerFont(TTFont('Arial', str(FONTS / 'arial.ttf')))
pdfmetrics.registerFont(TTFont('ArialB', str(FONTS / 'arialbd.ttf')))
pdfmetrics.registerFont(TTFont('Math', str(FONTS / 'seguisym.ttf')))
pdfmetrics.registerFontFamily('Arial', normal='Arial', bold='ArialB', italic='Arial', boldItalic='ArialB')

c = canvas.Canvas(str(PDF), pagesize=(W, H), pageCompression=1, invariant=1, lang="en")
c.setTitle('The Bryant soliton: a guide to the verified results')
c.setAuthor('Bryant / Lean project')
c.setSubject('Illustrated overview as of 16 November 2026. Main commit 0a563e0 and the separate R24 draft.')
page_no = 0
layout_log = []
issues = []

def color(s): return HexColor(s)

def rect(x, y, w, h, fill=WHITE, radius=12, stroke=None):
    c.setFillColor(color(fill))
    if stroke: c.setStrokeColor(color(stroke))
    c.roundRect(x, H-y-h, w, h, radius, fill=1, stroke=bool(stroke))

def line(x1,y1,x2,y2,stroke=LINE,width=1,dash=None):
    c.setStrokeColor(color(stroke)); c.setLineWidth(width)
    if dash: c.setDash(dash)
    c.line(x1,H-y1,x2,H-y2)
    c.setDash()

def arrow(x1,y1,x2,y2,stroke=TEAL,width=2):
    line(x1,y1,x2,y2,stroke,width)
    a=math.atan2(y2-y1,x2-x1); r=7
    p=c.beginPath(); p.moveTo(x2,H-y2)
    p.lineTo(x2-r*math.cos(a-.45),H-(y2-r*math.sin(a-.45)))
    p.lineTo(x2-r*math.cos(a+.45),H-(y2-r*math.sin(a+.45)))
    p.close(); c.setFillColor(color(stroke)); c.drawPath(p,fill=1,stroke=0)

def circle(x,y,r,fill=TEAL,stroke=None,width=1):
    c.setFillColor(color(fill))
    if stroke: c.setStrokeColor(color(stroke))
    c.setLineWidth(width); c.circle(x,H-y,r,fill=1,stroke=bool(stroke))

def ellipse(x,y,w,h,stroke=TEAL,width=1,fill=None):
    c.setStrokeColor(color(stroke)); c.setLineWidth(width)
    if fill:c.setFillColor(color(fill))
    c.ellipse(x,H-y-h,x+w,H-y,fill=bool(fill),stroke=1)

def safe_markup(s):
    # Fallback only for glyphs absent from Arial; retain explicit Paragraph markup.
    parts=re.split(r'(<[^>]+>|&[^;]+;)',s)
    face=pdfmetrics.getFont('Arial').face
    out=[]
    for part in parts:
        if part.startswith('<') or part.startswith('&'): out.append(part); continue
        for ch in part:
            if ord(ch)>127 and ord(ch) not in face.charToGlyph:
                out.append('<font name="Math">'+ch+'</font>')
            else:out.append(ch)
    return ''.join(out)

def text(s,x,y,w,size=14,leading=None,font='Arial',fill=INK,maxh=None,align=0):
    st=ParagraphStyle('p',fontName=font,fontSize=size,leading=leading or size*1.34,
                      textColor=color(fill),alignment=align,spaceBefore=0,spaceAfter=0,
                      allowWidows=0,allowOrphans=0)
    p=Paragraph(safe_markup(s),st); pw,ph=p.wrap(w,2000)
    if maxh is not None and ph>maxh+.1:
        issues.append(f'Page {page_no}: text height {ph:.1f}>{maxh} at {x},{y}: {s[:90]}')
    if y+ph>H-57:
        issues.append(f'Page {page_no}: footer overlap at {y+ph:.1f}: {s[:80]}')
    p.drawOn(c,x,H-y-ph)
    layout_log.append({'page':page_no,'x':x,'y':y,'w':w,'h':ph,'text':re.sub('<[^>]+>','',s)})
    return ph

def pill(label,x,y,kind='main',w=None):
    tone,bg={'main':(TEAL,PALE),'draft':(PURPLE,LILAC),'open':(AMBER,SAND),'conditional':(AMBER,SAND)}[kind]
    w=w or pdfmetrics.stringWidth(label,'ArialB',10)+20
    rect(x,y,w,24,bg,7)
    text(label,x+10,y+5,w-20,10,font='ArialB',fill=tone,maxh=14)
    return w

def page(section,title,subtitle,refs,status='main'):
    global page_no
    page_no+=1
    c.setFillColor(color(BG)); c.rect(0,0,W,H,fill=1,stroke=0)
    text(f'BRYANT / LEAN     {section.upper()}',M,28,850,10,font='ArialB',fill=MUTED)
    pill({'main':'PROVED IN THE MAIN TREE','draft':'VERIFIED IN A SEPARATE DRAFT','open':'REMAINING STEPS'}[status],W-M-310,23,status,w=310)
    text(title,M,72,W-2*M,34,leading=39,font='ArialB',maxh=82)
    text(subtitle,M,126,W-2*M,14.2,leading=19,fill=MUTED,maxh=46)
    line(M,H-45,W-M,H-45)
    # Footer drawn outside checked content region.
    c.setFillColor(color(MUTED));c.setFont('Arial',8.7)
    c.drawString(M,25,f'16 November 2026  |  main 0a563e0  |  Sources: {refs}')
    c.drawRightString(W-M,25,f'{page_no:02d} / {TOTAL:02d}')
    c.bookmarkPage(f'p{page_no}')
    c.addOutlineEntry(title,f'p{page_no}',level=0)

def end(): c.showPage()

def card(x,y,w,h,num,title,body,kind='main',tag=None):
    rect(x,y,w,h)
    tone=TEAL if kind=='main' else PURPLE if kind=='draft' else AMBER
    text(num,x+18,y+15,50,12,font='ArialB',fill=tone)
    text(title,x+18,y+43,w-36,19,leading=24,font='ArialB',maxh=55)
    text(body,x+18,y+107,w-36,13.5,leading=18.6,maxh=h-122)
    if tag:pill(tag,x+70,y+12,kind)

def band(y,label,body,kind='main',h=66):
    tone,bg={'main':(TEAL,PALE),'draft':(PURPLE,LILAC),'open':(AMBER,SAND)}[kind]
    rect(M,y,W-2*M,h,bg,10)
    text(label,M+18,y+13,260,14,font='ArialB',fill=tone,maxh=h-20)
    text(body,M+290,y+12,W-2*M-312,13.2,leading=18,maxh=h-20)

def bowl(x,y,w,h,stroke=TEAL):
    # An explanatory meridian with rings, not a numerical model or claimed embedding.
    for t in [.08,.18,.3,.45,.62,.8,1.0]:
        r=(t**.52)*h/2
        ellipse(x+w*t-10,y+h/2-r,20,2*r,stroke,.8)
    for s in [-1,1]:
        p=c.beginPath()
        for i in range(121):
            t=i/120; xx=x+w*t; yy=y+h/2+s*h/2*t**.52
            if i==0:p.moveTo(xx,H-yy)
            else:p.lineTo(xx,H-yy)
        c.setLineWidth(2.4);c.setStrokeColor(color(stroke));c.drawPath(p)
    circle(x,y+h/2,3.5,stroke)

def cylinder(x,y,w,h,stroke=TEAL):
    ellipse(x,y,27,h,stroke,1.7)
    ellipse(x+w-27,y,27,h,stroke,1.7)
    line(x+13.5,y,x+w-13.5,y,stroke,2)
    line(x+13.5,y+h,x+w-13.5,y+h,stroke,2)
    for t in [.23,.46,.69]:ellipse(x+w*t,y,27,h,stroke,.65)

def timeline(nodes,x,y,w,h=125,kind='main'):
    gap=26; bw=(w-gap*(len(nodes)-1))/len(nodes)
    for i,(title,body) in enumerate(nodes):
        xx=x+i*(bw+gap);rect(xx,y,bw,h)
        text(title,xx+14,y+15,bw-28,16,font='ArialB',maxh=47)
        text(body,xx+14,y+64,bw-28,12.6,leading=17,maxh=h-76)
        if i<len(nodes)-1:arrow(xx+bw+4,y+h/2,xx+bw+gap-4,y+h/2,PURPLE if kind=='draft' else TEAL,1.8)

# 01: map
page('01 / Overview','What we proved about the Bryant soliton',
     'Results are grouped by their mathematical role. The newest R24 results belong to a separate draft.','S01-S24')
rect(M,187,520,261,INK)
text('A geometry preserved by motion',M+24,209,460,24,font='ArialB',fill=WHITE)
text('Ricci flow changes this geometry only by moving its points. The project constructs it and studies when it is unique.',M+24,250,465,15,fill='#E6EEEF',maxh=66)
bowl(M+30,340,425,77,stroke='#65C6B2')
text('Tip',M+27,420,140,11,fill='#E6EEEF')
text('Infinite end',M+319,420,180,11,fill='#E6EEEF')
rect(592,187,550,261)
text('Two lines of proof',612,208,500,23,font='ArialB')
pill('CONSTRUCTION AND UNIQUENESS',612,252)
text('The soliton exists in dimensions 3–6. In N ≥ 3, any two rotationally symmetric solitons on the specified positive branch have the same shape.',612,287,502,14,maxh=64)
pill('FROM A GENERAL 3D SOLITON TO SYMMETRY',612,363,w=494)
text('Curvature, topology and cylindrical asymptotics are proved. Classification of the whole class was still open at this date.',612,399,502,13.6,maxh=42)
for i,(title,body) in enumerate([
    ('Constructing the soliton','An exact solution, a smooth complete metric and positive curvature.'),
    ('Comparing shapes','Uniqueness up to scaling and an additive constant in the potential.'),
    ('Describing infinity','Spherical levels, cylindrical limits and decay estimates.'),
    ('Developing the analysis','Field estimates, limits and a local energy solution of the Dirichlet problem.')]):
    xx=M+i*278
    card(xx,472,260,211,f'0{i+1}',title,body,kind='draft' if i==3 else 'main')
pill('MAIN TREE',M,709)
pill('SEPARATELY VERIFIED DRAFT',256,709,'draft')
pill('CONDITIONAL STEP / OPEN PROBLEM',646,709,'open')
text('The drawings illustrate the geometry schematically. They represent neither numerical metric data nor isometric embeddings.',M,752,1090,11.5,fill=MUTED)
end()

# 02: constructed geometry
page('02 / The soliton','A smooth, complete space',
     'For each N = 3, 4, 5, 6, the proof constructs a nonflat normalized soliton.','S02-S04')
rect(M,189,660,322)
bowl(95,233,539,170)
text('A regular tip',77,431,210,16,font='ArialB')
text('The coordinate singularity is removable. The metric is smooth at the center.',77,460,268,13.5,maxh=42)
text('The end is infinitely far away',374,431,290,16,font='ArialB')
text('No curve can escape the space in finite length.',374,460,285,13.5,maxh=42)
rect(730,189,412,322,PALE)
text('The soliton equation',753,211,366,21,font='ArialB')
text('Ric + Hess f = 0',753,257,366,27,font='ArialB',fill=TEAL)
text('<b>Ric</b> measures Ricci curvature.<br/><b>f</b> is the potential generating the motion.<br/><b>Hess f</b> balances curvature.',753,316,360,15,leading=23,maxh=100)
text('Writing F = −f gives Hess F = Ric.',753,444,355,13,fill=MUTED,maxh=42)
timeline([
    ('Solving the equation','Construct an exact radial profile.'),
    ('Metric and potential','Recover the geometry on ℝᴺ from the profile.'),
    ('Completeness and smoothness','Check the tip, the distance and all other points.'),
    ('The soliton','Prove the tensor equation everywhere.')
],M,540,W-2*M,h=135)
band(700,'Verified properties','The metric is positive definite. Sectional and Ricci curvature are strictly positive, including at the tip. The Riemannian distance induces the usual topology.',h=70)
end()

# 03: scalar profile
page('03 / The exact profile','Joining the tip, finite region and tail',
     'The construction starts with a scalar solution of the original second-order equation.','S02, S03, S24')
rect(M,190,W-2*M,285)
text('A single curve passes through all three regions',72,208,1000,19,font='ArialB')
line(99,425,1095,425,MUTED,1.3);arrow(1050,425,1105,425,MUTED,1.3)
line(99,425,99,269,MUTED,1.3)
text('h',80,256,30,15,font='ArialB')
text('ξ ≥ 0',1055,439,70,13)
p=c.beginPath()
for i in range(201):
    t=i/200;xx=100+t*960;yy=274+132*(1-math.exp(-4*t))
    if i==0:p.moveTo(xx,H-yy)
    else:p.lineTo(xx,H-yy)
c.setLineWidth(3);c.setStrokeColor(color(TEAL));c.drawPath(p)
for xx in [211,817]:line(xx,264,xx,432,LINE,1,[3,4])
text('Analytic tip',115,253,250,12,font='ArialB',fill=TEAL)
text('Certified chain',345,314,320,13,font='ArialB',fill=TEAL)
text('Asymptotic tail',836,368,270,13,font='ArialB',fill=TEAL)
text('The curve illustrates decay. The plotted points are schematic.',97,448,1010,11,fill=MUTED)
card(M,498,348,193,'01','At the tip','h(0) = 1. Normalization fixes the slope, and the profile agrees with the exact analytic germ.')
card(421,498,348,193,'02','On the half-line','h′ = p, and p′ satisfies the original equation. For ξ &gt; 0 we have 0 &lt; h &lt; 1, p &lt; 0 and first integral 1.')
card(794,498,348,193,'03','At infinity','h → 0, ξp → 0 and ξh → 1. The physical profile is unique on the entire positive half-line.')
band(711,'1,281 cells','Exact local certificates join the tip and tail into one solution for N = 3–6. The interval files and full audit of the earlier atlas have separate verification records.',h=65)
end()

# 04: uniqueness
page('04 / Uniqueness','One shape up to scale',
     'R14 proves that in every N ≥ 3, any two complete rotationally symmetric steady solitons on the positive Ricci branch are homothetic.','S05, S06')
rect(M,189,1094,278)
bowl(89,248,337,119)
bowl(687,222,366,170,stroke=BLUE)
arrow(466,304,641,304,INK,2)
text('Rescale',457,259,211,15,font='ArialB',align=1)
text('and identify smoothly',452,326,221,14,fill=MUTED,align=1)
text('Soliton 1',93,418,250,17,font='ArialB')
text('Soliton 2',793,418,250,17,font='ArialB')
rect(M,492,522,188,PALE)
text('What one shape means',70,511,475,21,font='ArialB')
text('Φ* g₁ = a² g₂,   a &gt; 0<br/>f₁ ∘ Φ = f₂ + k',70,555,475,23,leading=34,font='ArialB',fill=TEAL)
text('After pulling back by a diffeomorphism, the metrics differ by a constant factor and the potentials by an additive constant.',70,632,474,13,maxh=36)
rect(593,492,549,188)
text('Hypotheses',615,512,505,21,font='ArialB')
text('Completeness, connectedness, smoothness, the soliton equation, rotational isometries acting in the standard way at the tip, an invariant potential and the positive Ricci branch near the tip.',615,556,500,14,leading=20,maxh=110)
band(706,'From coordinates to geometry','R5–R11 derive the profile and a global radial chart from geometry. R14 compares two given solitons directly. Existence for N &gt; 6 is a separate question.',h=70)
end()

# 05: flow/curvature
page('05 / Flow and curvature','An eternal Ricci flow',
     'R13–R19 connect the construction to the library definition of Ricci flow and extend the analysis to solitons without prescribed rotations.','S07-S10')
rect(M,190,W-2*M,210)
for i,(label,fac) in enumerate([('t &lt; 0',.8),('t = 0',1),('t &gt; 0',.85)]):
    xx=90+i*354;bowl(xx,244,220,82)
    text(label,xx,213,240,17,font='ArialB',align=1)
    text('The same geometry, with points moving',xx-5,351,255,11.7,fill=MUTED,align=1)
    if i<2:arrow(xx+252,287,xx+322,287,TEAL,2)
text('∂g / ∂t = -2 Ric(g)     •     t ∈ ℝ     •     g(0) = g',166,413,900,24,font='ArialB',fill=TEAL,align=1)
text('Under κ-noncollapsing, curvature control gives a lower bound for the volume of a ball.',100,454,995,12,fill=MUTED,align=1,maxh=18)
rect(M,483,522,211)
text('Starting with rotational symmetry',71,501,477,21,font='ArialB')
text('<b>R13:</b> the metric, connection, Ricci tensor, Hessian and completeness agree with their library definitions.<br/><b>R15:</b> the global smooth flow exists for all time and every slice is complete.<br/><b>R16, N = 3:</b> the flow is κ-noncollapsed and is an ancient κ-solution.',71,541,475,13.5,leading=19.7,maxh=140)
rect(594,483,548,211)
text('Starting with a general 3D soliton',616,501,501,21,font='ArialB')
text('<b>R17:</b> an eternal flow and ancient κ-solution, nonflatness, R &gt; 0 and a positive Hamilton constant.<br/><b>R18–R19:</b> sectional and Ricci curvature are positive. The curvature operator is positive and has rank 3.',616,541,500,13.5,leading=19.7,maxh=140)
band(715,'The class without prescribed symmetry','A smooth, complete, connected, nonflat 3D steady soliton with κ &gt; 0 and spatial κ-noncollapsing at all scales. Rotational symmetry is not assumed.',h=62)
end()

# 06: infinity
page('06 / Geometry at infinity','Distant regions become cylindrical',
     'R20–R23 describe the topology, limiting geometry and potential of the general 3D class on the preceding page.','S11, S12')
rect(M,190,1094,230)
bowl(79,225,373,133)
arrow(476,289,628,289,INK,2)
text('Move toward infinity',467,226,170,15,font='ArialB',align=1)
text('and choose a scale',460,327,185,13,fill=MUTED,align=1)
cylinder(683,235,384,119)
text('Shrinking round cylinder S² × ℝ',672,373,422,16,font='ArialB',align=1)
for i,(num,title,body) in enumerate([
 ('R20','Topology of the space','The original manifold is diffeomorphic to ℝ³. Normalized limits exist along subsequences.'),
 ('R21','Cylindrical limit','Every sequence of normalized flows based at points escaping to infinity has a subsequence with a round cylindrical limit.'),
 ('R22','One tip and spherical levels','R → 0 at infinity. F = −f has a unique minimum and compact sublevels. Every nonempty regular level is homeomorphic to S².'),
 ('R23','Direction and roundness','The normalized gradient of F approaches the neck axis. The Gaussian curvature of high levels approaches R/2.')]):
    xx=M+(i%2)*559;yy=443+(i//2)*145
    rect(xx,yy,535,129)
    text(num,xx+16,yy+15,61,12,font='ArialB',fill=TEAL)
    text(title,xx+84,yy+12,435,18,font='ArialB')
    text(body,xx+17,yy+49,501,13.1,leading=18,maxh=72)
text('Spherical levels describe topology. The cylindrical limit holds along a subsequence. A global round metric on every level was still open.',M,746,1090,12.1,leading=16.3,fill=MUTED,maxh=35)
end()

# 07: quantitative estimates
page('07 / Quantitative asymptotics','Bounds on the errors',
     'For the general 3D class, u = F − Fmin + 1 ≥ 1 measures distance from the tip through the potential. R denotes scalar curvature.','S12, S13')
rows=[
 ('Curvature decays as 1/u','a/u ≤ R ≤ b/u','Two positive constants give upper and lower bounds.'),
 ('Bounds for derivatives','|∇<super>a</super> ∂<sub>t</sub><super>b</super> Rm| ≤ K<sub>a,b</sub> u<super>-1-a/2-b</super>','The higher the derivative order, the faster the proved upper bound decays.'),
 ('The gradient length becomes nearly constant','| |∇F|² - C | ≤ B/u,   C &gt; 0','The gradient direction approaches the axis of a well-controlled neck.'),
 ('High levels have almost round curvature','|K<sub>Σ</sub> - R/2| ≤ D/u²','The relative error |2K<sub>Σ</sub>/R − 1| is at most E/u.')]
for i,(title,formula,body) in enumerate(rows):
    yy=189+i*130;rect(M,yy,1094,113)
    text(f'0{i+1}',M+18,yy+18,44,12,font='ArialB',fill=TEAL)
    text(title,M+74,yy+14,950,18,font='ArialB')
    text(formula,M+74,yy+49,590,21,font='ArialB',fill=TEAL,maxh=49)
    text(body,738,yy+49,379,13.1,leading=18.3,maxh=58)
band(718,'Two further estimates','|dR| ≤ K u<super>−3/2</super>. The tangential Ricci defect from R/2 is of order u<super>−2</super>. The rate for selecting more accurate necks and smooth convergence of the metrics on entire levels remain separate questions.',h=60)
end()

# 08: analysis tools
page('08 / Analytic foundations','Tools for vector fields',
     'A vector field assigns an arrow to each point. Partial differential equations (PDEs) provide the tools used to correct approximate rotations.','S14, S15, S17')
data=[
 ('01','Heat kernel','The integral operator is identified with the Gaussian kernel. Its derivative bounds and the Hörmander condition are proved.'),
 ('02','Integral norm estimates','Lᵖ norms measure average size. The proof gives weak type (1,1), extension to L¹∩L², interpolation, duality and estimates on all of L⁶ and L<super>6/5</super>.'),
 ('03','Interior PDE estimates','Bounds on a field and its source control two spatial derivatives and one time derivative in L⁶ under the stated coefficient assumptions.'),
 ('04','Coordinate equations','The field equations follow from geometry. Metrics, frames, coefficients, measurability and a common small radius are compatible.'),
 ('05','Analysis on the round sphere',"Korn's identity, spectral energy and smoothing on S². The zero modes are preserved exactly."),
 ('06','Cylinder model','The equation splits into scalar and angular parts. The full vector estimate holds for solutions independent of the axial coordinate.')]
for i,(num,title,body) in enumerate(data):
    xx=M+(i%3)*373;yy=190+(i//3)*235
    card(xx,yy,348,215,num,title,body)
band(685,'Tensors and corrected fields','The pointwise Anderson–Chow inequality and conditional gluing of Ricci multiples are proved. Under the Killing condition and PW = 0, the field preserves F, commutes with ∇F, is complete and generates a global flow.',h=87)
end()

# 09: compactness and axis
page('09 / A common limit','Fields and axis in the same charts',
     'As of 11 November, common coordinates allow fields from different geometries to be compared. The limiting geometric axis agrees with the cylinder axis.','S16')
rect(M,190,1094,242)
for i in range(3):
    xx=87+i*204;yy=231
    rect(xx,yy,163,143,PALE,8)
    for row in range(3):
        for col in range(3):
            ax=xx+26+col*45;ay=yy+31+row*39
            arrow(ax,ay,ax+23,ay+(7-2*i)*math.sin(row+col),TEAL,1.1)
    text(f'Family {i+1}',xx,389,166,12,align=1,fill=MUTED)
arrow(695,304,783,304,INK,2)
cylinder(814,247,273,119)
arrow(831,306,1075,306,PURPLE,3)
text('Nonzero limiting axis',797,389,311,12.5,font='ArialB',align=1)
timeline([
 ('A common estimate','Bounds on the field and source give integral derivative estimates.'),
 ('Field compactness','Hölder bounds and local C⁰ convergence along a subsequence.'),
 ('Defect → 0','The commutator with the axis is related to the time derivative. Its L⁶ defect decays.'),
 ('Identifying the axis','The limiting axis has length √C and agrees with the axis of the same R21 cylinder.')
],M,460,1094,h=161)
rect(M,646,1094,128,SAND)
text('Scope of the main branch',71,664,1034,18,font='ArialB',fill=AMBER)
text('One subsequence works on countably many compact sets in a fixed chart. The fields require common C⁰ bounds on the field and source. The geometric axis needs no extra C⁰ assumption. Its sign is fixed on each connected compact set in a chart. Global gluing, weak passage in the commutator and axial invariance were still open on main.',71,700,1039,13.1,leading=18.5,maxh=64)
end()

# 10: draft progress
page('10 / R24 after the main branch','A smooth local solution in the draft',
     'The verified additions of 12–16 November were developed separately from main. The diagram distinguishes the steps proved from their remaining hypotheses.','S18-S23',status='draft')
rect(M,190,1094,174,LILAC)
text('Further steps in the limit argument',71,208,1040,20,font='ArialB',fill=PURPLE)
text('Weak passage in the brackets and equation → axial invariance → gluing the cylinder limit → covering a whole level → improvement of the estimate under rescaling.',71,250,1036,15,leading=21,maxh=49)
text('The draft also proves a uniform sublevel estimate for normalized fields and HarmonicFieldCompactness. A locally bounded sequence of fields with vanishing drift admits a smooth local limit along a subsequence.',71,311,1036,13.4,leading=18.5,maxh=42)
text('Constructing a Dirichlet solution',M,390,1094,22,font='ArialB')
steps=[
 ('Energy','A variational solution with zero boundary data.'),
 ('Local W¹˒²','The solution has component functions and weak first derivatives.'),
 ('Weak system','The coordinate PDE follows from the variational identity.'),
 ('Smoothness','Reduction to a scalar principal part gives smooth local representatives.')]
timeline(steps,M,434,1094,h=155,kind='draft')
pill('LATEST VERIFIED STEP · 16 NOVEMBER',M,611,'draft',w=418)
text('The weak equation is stated for the smooth representatives with their ordinary derivatives.',493,614,645,14,fill=PURPLE,maxh=40)
rect(M,672,1094,104,SAND)
text('What a full sublevel solution still needs',71,688,1040,18,font='ArialB',fill=AMBER)
text('Derive the strong pointwise drift equation, identify and glue local representatives on overlaps, prove boundary comparison and continuity of the norm. SublevelDriftSolvable and an unconditional global corrector remained open at this date.',71,725,1040,13,leading=18,maxh=45)
end()

# 11: remaining route
page('11 / The overall goal','Rotational symmetry would complete classification',
     'Derive rotations for the original complete, nonflat, noncollapsed 3D soliton, then apply R14 uniqueness.','S06, S17-S23',status='open')
items=[
 ('Approximate rotations','Construct three fields on the original soliton with the required error estimates.','OPEN'),
 ('Global correctors','Local energy and smoothness are established. The strong equation, gluing and boundary comparison remain.','OPEN'),
 ('Rigidity and operator identities','Prove Th = 0 ⇒ h = λ Ric in the decaying class and the general identity relating drift and Lie derivative.','OPEN'),
 ('Exact rotations and their group','Construct the exact fields, their Lie brackets and their normalization, then integrate them to a rotation action.','OPEN')]
for i,(title,body,status) in enumerate(items):
    yy=188+i*106;rect(M,yy,1094,91)
    circle(75,yy+30,13,SAND)
    text(str(i+1),68,yy+21,15,12,font='ArialB',fill=AMBER,align=1)
    text(title,103,yy+13,835,18,font='ArialB')
    text(body,103,yy+45,1008,13.2,leading=18.4,maxh=40)
    pill(status,1016,yy+11,'open',w=101)
rect(M,629,1094,145,PALE)
text('Proved conditional steps',71,647,1040,21,font='ArialB',fill=TEAL)
text('Suitable corrected fields preserve the potential and are complete. Quantitative hypotheses transfer rank two to high levels. A given SO(3) action and equivariant development extend isometrically to O(3), including reflections. Compatible rotational data then satisfy R14.',71,689,1040,14,leading=20,maxh=70)
end()

# 12: verification
page('12 / What a proof verifies','The Lean kernel checks the logical steps',
     'This November edition uses sources, theorem statements and recorded checks. Preparing the infographic did not require a new full Lean build.','S01, S18-S24')
timeline([
 ('Statement','The hypotheses and conclusion are expressed as precise mathematical types.'),
 ('Proof','Each step has a proof term the kernel can check.'),
 ('Lean kernel','The official kernel checks the proof and its actual dependencies.'),
 ('Snapshot verification','Hashes bind the checks to source files. The controls reject deliberately invalid mutations.')
],M,190,1094,h=158)
rect(M,375,522,232)
text('Main branch',71,396,477,21,font='ArialB')
text('0a563e0',71,438,475,35,font='ArialB',fill=TEAL)
text('653 geometry modules.<br/>Axis block: 8 new modules and 144,801 declarations replayed from the proof dependencies.<br/>645 verified parent objects were reused.',71,496,475,14,leading=21,maxh=97)
rect(594,375,548,232,LILAC)
text('New R24 draft block',616,396,499,21,font='ArialB')
text('129 727',616,438,499,35,font='ArialB',fill=PURPLE)
text('Declarations replayed in the dependency closure of 67 root declarations for the smooth local representatives.<br/>2 new modules and 8 rejected mathematical mutations. Verification record dated 16 November.',616,496,500,14,leading=21,maxh=97)
rect(M,630,1094,145)
text('Scope of the checks',71,648,1040,19,font='ArialB')
text('These audits report only propext, Classical.choice and Quot.sound. The official Lean kernel replays the proofs in an empty environment. The counts include library dependencies as well as project declarations.',71,687,1040,13.4,leading=19,maxh=63)
text('Later checks are incremental. The original numerical files and full earlier atlas have separate verification requirements.',71,751,1040,11.4,leading=15,maxh=20)
end()

sources = json.loads((OUT / 'sources.json').read_bytes())['source_groups']

for batch in range(2):
    page(f'{13+batch:02d} / Source index',
         'Where to verify each group of results' if batch==0 else 'Sources for the analysis and the R24 draft',
         'IDs S01–S24 appear at the foot of the thematic pages. The accompanying sources.json lists the November inputs and their hashes.',
         'S01-S12' if batch==0 else 'S13-S24')
    for j, group in enumerate(sources[batch*12:(batch+1)*12]):
        sid, title, short = group["id"], group["title"], group["display_path"]
        xx=M+(j//6)*559;yy=190+(j%6)*89
        rect(xx,yy,535,78)
        text(sid,xx+12,yy+12,43,11,font='ArialB',fill=PURPLE if sid in ['S18','S19','S20','S21','S22','S23'] else TEAL)
        text(title,xx+65,yy+10,454,14,font='ArialB',leading=17,maxh=35)
        text(escape(short).replace('/', '/<wbr/>'),xx+65,yy+45,454,10.6,leading=13,maxh=28,fill=MUTED)
    text('The source map distinguishes the main snapshot, the 12–16 November draft, and the earlier numbered stages of the construction.',M,741,1094,11.5,leading=16,fill=MUTED,maxh=35)
    end()

assert page_no==TOTAL
c.save()
if issues:
    raise ValueError('\n'.join(issues))
