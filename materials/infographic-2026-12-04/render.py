"""Render the dated A3 atlas from the frozen source map and certified profile."""
import argparse
from datetime import datetime
from fractions import Fraction
import hashlib
import json
import os
from pathlib import Path

from graphics import (Deck, W, H, M, RIGHT, PAPER, INK, SOFT, RULE, WHITE, TEAL, MINT, DEEP,
                      GLOW, QUIET, GRID, BLUE, ICE, AMBER, CREAM, RUST, number, wire, sphere, profile_plot)

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SHORT_LABELS = {
    "S01": "VERIFICATION_STATUS.md",
    "S02": "INVARIANT_SHADOWING_TUBE_AUDIT.json",
    "S03": "BryantSymmetry/Defs.lean",
    "S04": "BryantSymmetry/Classification.lean",
    "S05": "BryantModelComparison.lean",
    "S06": "KernelRigidityConsequences.lean",
    "S07": "R24Poincare.lean",
    "S08": "MPFIExactExprReplay.lean",
    "S09": "FROZEN_ATLAS_CHECKS_20261203.json",
    "S10": "MPFISourceCorrespondence.lean",
    "S11": "R24_CLASSIFICATION_20261203.json",
    "S12": "CONCRETE_ROWS_SOUND_ROADMAP.md",
}


def section_note(d,x,y,w,title,body,tone=TEAL):
    d.line(x,y,x+w,y,RULE,.9)
    d.label(title,x,y+14,21,"Display",tone,limit=w)
    d.para(body,x,y+51,w,15.2,21.5,max_lines=4)


def cover(d):
    d.start('The Bryant soliton: from symmetry to classification','Proof map',"S01 S04 S05",dark=True)
    d.small('GEOMETRIC ANALYSIS   /   R24',M,105,GLOW)
    d.label('The Bryant',M-3,159,81,"Display",WHITE)
    d.label('soliton',M-3,250,81,"Display",WHITE)
    d.label('From symmetry to classification',M,382,32,"Display",GLOW,limit=567)
    d.para('The three-dimensional R24 class of steady gradient solitons has a unique shape. '
           'After rescaling lengths, every metric in the class agrees with the Bryant model.',M,439,533,19,27.5,tone=WHITE,max_lines=5)
    d.label('Theorem hypotheses  →  page 03',M,573,15,"Bold",GLOW)
    d.link(3,M,562,280,36)
    d.line(633,121,633,594,GRID,.85)
    wire(d,689,420,365,136,-66,dark=True,rings=22)
    d.line(689,432,689,475,QUIET,.85)
    d.label('tip',672,489,13,"Body",QUIET)
    d.label('Radial levels · schematic',RIGHT,563,13,"Body",QUIET,"right")
    d.line(M,620,RIGHT,620,GRID,1)
    for x,num,title,page in ((M,"04–06",'Classification',4),(431,"09–11",'Numerical atlas',9),
                             (800,"12–14",'Checks and sources',12)):
        d.label(num,x,653,13,"Mono",GLOW)
        d.label(title,x,683,21,"Display",WHITE)
        d.link(page,x,641,317,77)
    d.finish(True)


def model_profile(d,v,profile):
    d.start('How the Bryant model is constructed','Model · exact profile',"S02 S05",
            'A radial profile defines a smooth, complete metric. The normalized model is constructed in dimensions 3, 4, 5 and 6.')
    profile_plot(d,profile,M,214,674,350)
    d.para(f"The plot shows the tabulated spline bounds on {number(v['profile_cells'])} intervals of the N = 3 chain. "
           'Each vertical band encloses the values on one interval.',M,584,669,14.4,20,tone=SOFT,max_lines=3)
    d.small('THE SOLITON EQUATION',777,228)
    d.label("Ric + Hess f = 0",774,268,37,"Display",TEAL,limit=350)
    d.para('The Hessian of the potential f balances the Ricci curvature. The Ricci flow exists for all time and moves points of the soliton.',777,337,345,17.4,25,max_lines=5)
    d.line(777,480,RIGHT,480,RULE)
    d.label('From the tip to infinity',777,501,18,"Bold",limit=352)
    d.para('The analytic solution at the tip joins the verified chain on [0, 400] and the asymptotic tail.',777,543,345,16.3,23,max_lines=5)
    d.box(M,674,RIGHT-M,75,MINT,r=6)
    d.label('Properties of the model',M+20,699,18,"Bold",TEAL,limit=259)
    d.para('The metric is smooth and its induced distance is complete. Sectional curvature is strictly positive, including at the tip.',M+290,691,754,16,22,max_lines=2)
    d.finish()


def geometry_class(d):
    d.start('Which solitons satisfy the hypotheses?','Geometry · hypotheses',"S03 S04",
            'SteadyNoncollapsed3 is defined on a three-dimensional manifold with a Riemannian metric g, a potential f and a constant κ.')
    d.small('HYPOTHESES',M,220)
    entries=[
        ('Connectedness and completeness','The manifold is connected and the distance induced by g is complete.'),
        ('Steady and nonflat','The equation Ric + Hess f = 0 holds. The curvature tensor is nonzero at some point.'),
        ('Spatial κ-noncollapsing','Under the curvature bound, a ball of radius r has volume at least κr³, where κ > 0.'),
    ]
    for i,(title,body) in enumerate(entries):
        y=259+i*118
        d.line(M,y,548,y,RULE)
        d.label(title,M,y+14,18.6,"Bold",limit=489)
        d.para(body,M,y+46,482,16.1,22.5,max_lines=3)
    d.box(585,211,545,409,MINT,r=7)
    d.small('GEOMETRY FAR FROM THE TIP',611,239)
    wire(d,639,409,158,54,-8,rings=8)
    d.arrow(838,397,882,397,TEAL,1.3)
    wire(d,926,396,136,51,0,cylinder=True,rings=5)
    d.label('soliton',623,484,14,"Body",TEAL)
    d.label('round cylinder',924,484,14,"Body",TEAL)
    d.para('Along a subsequence escaping to infinity, the normalized flows converge to the round cylinder S² × ℝ.',611,532,490,15.3,21.5,max_lines=3)
    section_note(d,M,656,RIGHT-M,'Potential levels and curvature',
                 'F = −f has a unique minimum point. Every nonempty regular level is homeomorphic to S². With u = F − min F + 1, the scalar curvature lies between a/u and b/u for positive a and b.')
    d.finish()


def route(d):
    d.start('The proof of rotational symmetry','From the November edition to December',"S01 S03 S04 S05",
            'The November proof constructed smooth local solutions. The December proof passes from an equation on the sphere to isometries of the three-dimensional soliton.')
    d.small('16 NOVEMBER',M,224,SOFT)
    d.small('4 DECEMBER',554,224,TEAL)
    d.box(M,261,405,274,WHITE,RULE,7)
    d.label('Local equation',M+23,286,26,"Display")
    d.para('The equation on a sublevel set has an energy solution with smooth local representatives.',M+23,349,355,18,26,max_lines=5)
    d.arrow(484,395,532,395,TEAL,2)
    d.box(554,261,576,274,DEEP,r=7)
    d.label('Global symmetry',578,286,28,"Display",WHITE)
    d.para('A tensor Schrödinger equation is solvable on the sphere. The equation for conformal Killing fields then yields rotational isometries of the soliton.',578,346,523,17.6,25,tone=WHITE,max_lines=5)
    d.label("rotationalSymmetryGoal",578,482,16,"Mono",GLOW)
    d.small('CONSEQUENCES',M,582)
    steps=[('Isometries','Act on the given metric.'),('Radial coordinates','Cover the entire manifold.'),('Comparison','Identifies the soliton with the R11 model up to scale.')]
    for i,(title,body) in enumerate(steps):
        x=M+i*366
        d.line(x,624,x+327,624,TEAL,1.4)
        d.label(title,x,644,20,"Bold",limit=329)
        d.para(body,x,687,324,15.3,22,max_lines=2)
    d.finish()


def group_action(d):
    d.start('What the O(3) action does','Symmetries of the given metric',"S03 S04",
            'Each orthogonal matrix gives a smooth isometry of the manifold. The group contains rotations and reflections.')
    d.box(M,218,509,441,MINT,r=7)
    d.small('ACTION ON A LEVEL SET · SCHEMATIC',M+22,242)
    sphere(d,314,437,119)
    d.label("x",432,424,17,"Italic",TEAL)
    d.label("A(Q) x",279,354,16,"Italic",INK)
    d.para('The two marked points lie on the same potential level.',M+25,592,455,15,21,tone=SOFT,max_lines=2)
    details=[
        ('A common tip','For every matrix Q, the isometry A(Q) fixes the same point p.'),
        ('Metric and potential','A(Q) preserves inner products of tangent vectors and the value of f at each point.'),
        ('A faithful action','Distinct matrices give distinct maps. Matrix multiplication corresponds to composition of isometries.'),
    ]
    for i,(title,body) in enumerate(details):
        y=224+i*140
        section_note(d,619,y,511,title,body)
    d.line(M,695,RIGHT,695,RULE)
    d.label("A(Q) p = p",M,715,21,"Display",TEAL)
    d.label("f(A(Q) x) = f(x)",410,715,21,"Display",TEAL)
    pullback_x=843+d.label("A(Q)",843,715,21,"Display",TEAL)
    d.label("*",pullback_x+1,710,13,"Display",TEAL)
    d.label("g = g",pullback_x+14,715,21,"Display",TEAL)
    d.finish()


def comparison(d,v):
    d.start('One Bryant soliton for the entire class','Homothety · R24 and the R11 model',"S02 S04 S05",
            'In global radial coordinates, every soliton in the class can be compared with one fixed, normalized model.')
    d.box(M,218,507,164,MINT,r=7)
    d.small('GEOMETRIC PROOF',M+21,238)
    d.label('An arbitrary soliton',M+21,274,25,"Display")
    d.para('Symmetry gives a global chart and expressions for the metric and potential in that chart.',M+21,322,467,16,22.5,max_lines=2)
    d.box(622,218,508,164,ICE,r=7)
    d.small('MODEL CONSTRUCTION',644,238,BLUE)
    d.label('Certified profile',644,274,24,"Display",limit=466)
    d.para('The model in dimension 3 uses the verified R11 dyadic certificate.',644,322,463,16,22.5,max_lines=2)
    d.curve([(311,383),(311,409),(526,409)],TEAL,1.6)
    d.curve([(876,383),(876,409),(666,409)],BLUE,1.6)
    d.line(526,409,666,409,TEAL,1.5)
    d.arrow(596,409,596,441,TEAL,1.5)
    d.box(M,452,RIGHT-M,157,DEEP,r=7)
    d.label('What the homothety changes',M+22,472,24,"Display",WHITE)
    for x,title,equation in ((M+22,'METRIC','factor of a²'),(430,'DISTANCES','factor of a'),(795,'POTENTIAL','shift by k')):
        d.small(title,x,531,GLOW)
        d.label(equation,x,554,23,"Display",WHITE)
    d.para('Here a > 0 and k is constant. R14 proves homothety for two complete rotationally symmetric solitons on the positive branch in N ≥ 3. In dimension 3, R24 supplies that symmetry even when the solitons lie on different manifolds.',M,630,RIGHT-M,16.3,22.5,max_lines=3)
    d.label(f"Joint model and geometry build  ·  {number(v['model_modules'])} local modules",M,723,15,"Bold",TEAL)
    d.finish()


def rigidity(d):
    d.start('Why the deviation vanishes','Tensor rigidity',"S06",
            'For each tensor A in the decaying kernel, rigidity gives a single number a such that A = a Ric at every point.')
    d.box(M,224,RIGHT-M,227,DEEP,r=7)
    d.small('RESIDUAL AFTER SUBTRACTING A MULTIPLE OF RICCI',M+25,251,GLOW)
    d.label("A − a Ric = 0",M+25,304,58,"Display",WHITE)
    d.para('On every level of the shifted potential, the deviation from a multiple of Ricci is zero.',663,311,434,18,26,tone=WHITE,max_lines=4)
    section_note(d,M,507,496,'The earlier normalization',
                 'The earlier statement required deviation 1 for the same kernel element. Rigidity gives deviation 0, so that normalized family is empty.',AMBER)
    section_note(d,622,507,508,'Convergence for a family',
                 'Each element has its own coefficient a. The residual norm tends uniformly to zero, including in moving neck charts.')
    d.box(M,681,RIGHT-M,58,CREAM,r=5)
    d.para('A separate theorem gives the cylindrical limit of the geometry itself. See page 03.',M+20,699,1016,15,20,tone=AMBER,max_lines=1)
    d.link(3,M,681,RIGHT-M,58)
    d.finish()


def poincare(d,v):
    d.start('Two theorems in one Lean environment','Compatibility · R12 catalog',"S04 S07",
            'Lean 4.33.1 loads both the R24 soliton classification and the R12 Poincaré theorem under their original names.')
    d.label(number(v["upstream"]),M-3,222,76,"Display",TEAL)
    d.label('modules in the pinned R12 catalog',M,317,20,"Bold")
    d.para('Module names and source hashes match the accepted catalog. Lean resolved both theorem names in their original modules.',650,240,470,17.2,25,max_lines=5)
    x,y,bw=M,408,RIGHT-M
    split=bw*v["retained"]/v["upstream"]
    d.box(x,y,split,34,TEAL)
    d.box(x+split,y,bw-split,34,BLUE)
    d.dot(x+5,y+69,5,TEAL)
    d.label(f"{number(v['retained'])}  already built",x+19,y+58,18,"Bold")
    d.dot(x+split+6,y+69,5,BLUE)
    d.label(f"{number(v['built'])}  built for the joint check",x+split+19,y+58,18,"Bold")
    d.box(M,538,RIGHT-M,181,WHITE,RULE,7)
    d.small('THE TWO DECLARATIONS IN THE IMPORT LOG',M+23,565)
    d.label("DifferentialGeometry.Topology.poincare_conjecture",M+23,610,18,"Mono",limit=1010)
    d.label("BryantVerification.Symmetry.steady_noncollapsed_faithful_action",M+23,647,18,"Mono",limit=1010)
    d.finish()


def exact_atlas(d,v):
    d.start('What one rectangle proves','Numerical atlas · exact spline',"S08 S09",
            'The kernel turns an interval-program check into six real bounds. Each bound holds at every point of the verified rectangle.')
    d.box(M,216,485,354,MINT,r=7)
    d.small('PARAMETER DOMAIN · SCHEMATIC',M+22,239)
    x,y=150,474
    d.arrow(x-14,y,x+305,y,SOFT,1.3)
    d.arrow(x,y+14,x,y-186,SOFT,1.3)
    d.box(x+42,y-135,181,97,"#B2D7BE",TEAL)
    d.line(x+132.5,y-135,x+132.5,y-38,TEAL,.6,[3,4])
    d.line(x+42,y-86.5,x+223,y-86.5,TEAL,.6,[3,4])
    d.dot(x+132.5,y-86.5,5,TEAL,WHITE,1)
    d.label('midpoint',x+144,y-110,13,"Bold",TEAL)
    d.label("n",x-19,y-194,17,"Italic")
    d.label('chart coordinate',x+172,y+11,13,"Body",SOFT)
    d.para('The estimate uses the whole rectangle and its midpoint.',M+22,517,440,14,19,max_lines=2)
    d.small('SIX QUANTITIES',588,229)
    quantities=[('h and h′','The spline profile and its derivative.'),
                ('Residual and invariant','The equation residual and the error in the first integral.'),
                ('Two curvatures','Radial and orbital sectional curvature.')]
    for i,(title,body) in enumerate(quantities):
        y=271+i*95
        d.line(588,y,RIGHT,y,RULE)
        d.label(title,588,y+13,21,"Display",TEAL)
        d.para(body,588,y+51,535,15.2,21,max_lines=2)
    d.box(M,607,RIGHT-M,134,DEEP,r=7)
    d.label(number(v["coefficients"]),M+22,629,46,"Display",GLOW)
    d.label('coefficients decoded exactly',M+23,697,17,"Bold",WHITE)
    d.para(f"{v['slices']} slices × ({v['tip']} + {v['tail']}) cells × {v['per_cell']} coefficients. "
           'Knots, addresses and p96 decoding were checked using exact arithmetic.',650,648,454,16.3,23,tone=WHITE,max_lines=3)
    d.finish()


def coverage(d,v,by_chart,ranges):
    d.start('How many rectangles were verified?','Atlas · verification coverage',"S08 S09",
            'The atlas contains primary rows and their associated boundary cases. The external computation and the Lean kernel covered the counts shown below.')
    d.box(M,218,509,402,ICE,r=7)
    d.small('EXTERNAL INTEGER COMPUTATION · p96',M+22,240,BLUE)
    d.label(number(v["rectangles"]),M+19,286,55,"Display",BLUE,limit=460)
    d.label('rectangles',M+23,360,20,"Bold")
    d.line(M+23,413,543,413,"#B5C8D6")
    d.para(f"{number(v['primary'])} primary rows and {number(v['boundary'])} boundary rectangles.",M+23,437,456,17,24,max_lines=2)
    d.label('Operations',M+23,518,13.2,"Bold",SOFT)
    d.label('Out-of-bounds results',355,518,13.2,"Bold",SOFT)
    d.label(number(v["ops"]),M+23,547,23,"Display",BLUE,limit=252)
    d.label("0",355,547,23,"Display",BLUE)
    d.box(608,218,522,402,MINT,r=7)
    d.small('LEAN KERNEL · SIX BOUNDS PER RECTANGLE',630,240)
    d.label(number(v["checked"]),628,286,55,"Display",TEAL)
    d.label('rectangles',631,360,20,"Bold")
    d.line(631,413,1105,413,"#B3CAB9")
    d.label('Chart',631,434,13.2,"Bold",SOFT)
    d.label('Primary',927,434,13.2,"Bold",SOFT,"right")
    d.label('Boundary',1103,434,13.2,"Bold",SOFT,"right")
    names={0:'Tip',1:'Blend',2:'Tail'}
    for i,(k,main,bound) in enumerate(by_chart):
        y=467+i*32
        d.label(names[k],631,y,15.5)
        d.label(str(main),927,y,15.5,"Mono",TEAL,"right")
        d.label(str(bound),1103,y,15.5,"Mono",TEAL,"right")
    d.line(631,561,1105,561,"#A3BEAC",.85)
    d.label('Total',631,575,15,"Bold")
    d.label(str(v["checked_primary"]),927,574,16,"Bold",TEAL,"right")
    d.label(str(v["checked_boundary"]),1103,574,16,"Bold",TEAL,"right")
    d.small('VERIFIED PRIMARY ROWS · ZERO-BASED INDICES',M,656)
    for (first,last),(x,align) in zip(ranges,[(M,"left"),(217,"left"),(526,"left"),(RIGHT,"right")],strict=True):
        label=number(first) if first==last else f"{number(first)}–{number(last)}"
        d.label(label,x,697,22,"Mono",TEAL,align)
    d.finish()


def csv_source(d,v,prefix):
    d.start('From CSV bytes to Lean data','Atlas · original bytes',"S09 S10",
            'Joining the blocks preserves record order. The uncompressed CSV length is accounted for by the field bytes, delimiters and line endings.')
    d.box(M,216,RIGHT-M,132,DEEP,r=7)
    d.small('START OF SOURCE ROW 0',M+22,240,GLOW)
    d.label(prefix+"…",M+20,279,23,"Mono",WHITE,limit=1000)
    steps=[(f"{v['csv_fields']} fields",'Parsing one record yields numbers and a cell address.'),
           (f"{number(v['selected'])} records",'The kernel checked every selected model record.'),
           (f"{v['selected_chunks']} blocks",'Their assembly was also verified.')]
    for i,(title,body) in enumerate(steps):
        x=M+i*367
        d.line(x,401,x+327,401,TEAL,1.3)
        d.label(title,x,420,23,"Display",TEAL,limit=329)
        d.para(body,x,464,313,16.2,23,max_lines=3)
    d.line(M,552,RIGHT,552,RULE)
    d.label(number(v["bytes"]),M-2,578,45,"Display",INK)
    d.label('bytes in the uncompressed CSV',M,638,17,"Bold")
    d.para(f"The full table can be assembled from {v['blocks']} blocks given a parser witness and byte-count proof for each block.",M,686,502,15.2,21,max_lines=3)
    d.box(621,577,509,157,CREAM,r=7)
    d.small('TAMPERING TEST',643,594,AMBER)
    d.label('+1 byte',642,622,24,"Display",AMBER)
    d.para('In a seven-row sample, the block length and total size were increased by one. The kernel rejected the altered proof.',643,663,467,14.4,19.5,max_lines=3)
    d.finish()


def audit(d,v):
    d.start('What the kernel checked','Audit · types and proof terms',"S05 S11",
            'Declaration counts include library dependencies. Geometry and comparison with the model have separate verification records.')
    cols=[
        (M,'GEOMETRIC PROOF',v["geometry_replayed"],'declarations replayed',
         f"For {number(v['geometry_roots'])} project declarations, the kernel rechecked their dependencies in an empty environment. This chain contains 0 numerical modules.",TEAL),
        (617,'COMPARISON WITH THE MODEL',v["model_references"],'declarations in the dependency graph',
         f"Traversing types and proof terms reached the dimension-three dyadic certificate. The dependencies include {number(v['numerical_modules'])} generated numerical modules.",BLUE)]
    for x,label,value,title,body,tone in cols:
        d.small(label,x,228,tone)
        d.label(number(value),x-2,266,52,"Display",tone)
        d.label(title,x,339,19,"Bold",limit=502)
        d.para(body,x,399,498,16.6,24,max_lines=5)
    d.line(588,221,588,502,RULE)
    d.box(M,532,RIGHT-M,138,WHITE,RULE,7)
    d.small('CLAIM REGISTRY AND CONTROL CASES',M+22,553)
    d.para(f"Axioms were checked for {number(v['claims'])} claims, including {v['public']} public claims. "
           f"All {v['controls']} controls and {v['baselines']} baseline cases gave the expected result.",M+22,587,1017,17,24,max_lines=2)
    d.label('Axioms in the verified proofs',M,704,16,"Bold")
    d.label("propext   ·   Classical.choice   ·   Quot.sound",465,702,17,"Mono",TEAL,limit=665)
    d.finish()


def separate_runs(d,v,commands):
    d.start('Two complete checks remain','Atlas · reproduction',"S05 S09 S10 S12",
            'Run these commands from the repository root. Each checks a different part of the frozen table.')
    targets=[
        ('Real bounds on every rectangle',commands[0],
         f"Full RowsSound requires kernel evaluation for {number(v['primary'])} primary rows and {number(v['boundary'])} boundary cases."),
        ('Parsing the complete CSV',commands[1],
         f"For {number(v['primary'])} records, field parsing and byte counts must be assembled for all {v['blocks']} blocks.")]
    for i,(title,command,note) in enumerate(targets):
        y=216+i*202
        d.box(M,y,RIGHT-M,174,CREAM,r=7)
        d.label(title,M+22,y+19,23.5,"Display",AMBER)
        d.label(command,M+22,y+65,17.2,"Mono",INK,limit=1018)
        d.para(note,M+22,y+111,1014,15.5,21.5,max_lines=2)
    d.box(M,630,RIGHT-M,113,MINT,r=7)
    d.small('CLASSIFICATION DEPENDENCIES',M+22,649)
    d.para("R24 symmetry and homothety to the fixed R11 model have been verified. The comparison uses the model's own certificates and is independent of full-atlas RowsSound.",M+22,678,1018,16.3,23,max_lines=2)
    d.finish()


def index(d, groups):
    d.start('Where to check the results','Source index',"S01 S02 S03 S04 S05 S06 S07 S08 S09 S10 S11 S12",
            'The source IDs at the foot of each page lead here. Find a file by its short name or select a row to open the corresponding page.')
    for i, (ref, group) in enumerate(groups.items()):
        title, page, short = group["title"], group["entry_page"], SHORT_LABELS[ref]
        col,row=divmod(i,6)
        x=M+col*554
        y=213+row*77
        d.line(x,y,x+514,y,RULE,.8)
        d.label(ref,x,y+12,12,"Mono",TEAL)
        d.label(title,x+48,y+10,16.6,"Bold",limit=430)
        d.label(short,x+48,y+37,11.8,"Mono",SOFT,limit=405)
        d.label(f"{page:02d}",x+512,y+37,12,"Mono",TEAL,"right")
        d.link(page,x,y+2,515,67)
    d.box(M,697,RIGHT-M,49,MINT,r=5)
    d.label("sources.json",M+16,711,15,"Mono",TEAL)
    d.para('Contains the source paths, SHA-256 hashes and figures shown on these pages.',M+160,710,883,14.6,19,max_lines=1)
    d.finish()


def checked_json(source_map, relative):
    content = (ROOT / relative).read_bytes()
    if hashlib.sha256(content).hexdigest() != source_map["sha256"][relative]:
        raise ValueError(f"Different source for the December edition: {relative}")
    return json.loads(content)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / ".lake/infographic/bryant-proven-results-en.pdf")
    output = parser.parse_args().output.resolve()
    source_map = json.loads((HERE / "sources.json").read_bytes())
    series = source_map["profile_series"]
    profile = checked_json(source_map, series["file"])
    dimension = next(row for row in profile["dimensions"] if row["n"] == series["dimension"])
    points = [[float(Fraction(row[key])) for key in series["columns"]] for row in dimension["records"]]
    atlas = checked_json(source_map, "external/FROZEN_ATLAS_CHECKS_20261203.json")
    commands = [atlas["full_arithmetic_run"]["reproduce"], atlas["full_csv_transcript"]["full_build_command"]]
    stamp = datetime.fromisoformat(source_map["snapshot_utc"])
    os.environ["SOURCE_DATE_EPOCH"] = str(int(stamp.timestamp()))
    output.parent.mkdir(parents=True, exist_ok=True)
    d = Deck(output)
    v = source_map["values"]
    cover(d)
    model_profile(d, v, points)
    geometry_class(d)
    route(d)
    group_action(d)
    comparison(d, v)
    rigidity(d)
    poincare(d, v)
    exact_atlas(d, v)
    coverage(d, v, source_map["kernel_sample_by_chart"], source_map["kernel_primary_index_ranges"])
    csv_source(d, v, source_map["first_csv_prefix"])
    audit(d, v)
    separate_runs(d, v, commands)
    index(d, source_map["groups"])
    if len(d.pages) != 14:
        raise ValueError("Incomplete page set")
    d.c.save()
    print(output)


if __name__ == "__main__":
    main()
