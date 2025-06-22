divert(-1)

define(`_N_BRANCH', `4')
define(`_N_SPRINKLERS_PER_BRANCH', `3')

define(`RECT', `border `$1'01(t=0, 1){ x=($2) + ($4)*t; y=($3); label=$6; }
border `$1'02(t=0, 1){ x=($2) + ($4); y=($3) + ($5)*t; label=$7; }
border `$1'03(t=0, 1){ x=($2) + ($4)*(1-t); y=($3) + ($5); label=$8; }
border `$1'04(t=0, 1){ x=($2); y=($3) + ($5)*(1-t); label=$9; }')dnl

define(`CIRCLE', `border `$1'(t=0, 2*pi){ x=($2) + ($4)*cos(t); y=($3) + ($4)*sin(t); label=$5; }')dnl

define(`FOR', `ifelse(eval($2 < $3), 1, `define(`$1', $2)$4`'FOR(`$1', incr($2), $3, `$4')')')

define(`SUM_MESH', `InletH01(n) + InletH02(n) + InletV01(n) + InletV02(n) + InletV03(n) + Frame01(n) + Frame02A(n) + Frame02B(n) + Frame03(n) + Frame04(n) + dnl
FOR(`i', 1, 5, `Down0`'i`'(-n) + ')dnl
FOR(`i', 1, 5, `Up0`'i`'(-n) + ')dnl
FOR(`i', 1, $1, `FOR(`j', 1, 5, `Pipe`'i`'0`'j`'(-n) + ')')dnl
FOR(`i', 1, $1 + 1, `FOR(`j', 1, _N_SPRINKLERS_PER_BRANCH+1, `Sprinkler`'i`'`'j`'(-n)dnl
ifelse(eval(i!=$1 || j!=_N_SPRINKLERS_PER_BRANCH), 1, ` + ')')')')

divert`'dnl
real W, H, dFrame, nBranch, dBranch, dSprinkler, offBranch, offSprinkler, sepBranch, sepSprinkler, dOutput;
W = 8.8193;
H = 10;
dFrame = 2.5 * 0.0254;
nBranch = _N_BRANCH;
dBranch = 1 * 0.0254;
dSprinkler = 0.25 * 0.0254;
offBranch = 1.25;
offSprinkler = 2.00;
sepBranch = 2.5;
sepSprinkler = 2.4102;

dOutput = 0.010;

int INPUT, OUTPUT, FRAME, PIPE;
INPUT = 0;
OUTPUT = 1;
FRAME = 2;
PIPE = 3;

// Frame
border Frame01(t=0, 1){ x=(0) + (W)*t; y=(0); label=FRAME; }
// Frame02 is below
border Frame03(t=0, 1){ x=(0) + (W)*(1-t); y=(0) + (H); label=FRAME; }
border Frame04(t=0, 1){ x=(0); y=(0) + (H)*(1-t); label=FRAME; }

// Offset
RECT(Down, dFrame, dFrame, W-2*dFrame, offBranch-dFrame-dBranch/2, FRAME, FRAME, PIPE, FRAME)

RECT(Up, dFrame, H-offBranch+dBranch/2, W-2*dFrame, offBranch-dFrame-dBranch/2, PIPE, FRAME, FRAME, FRAME)

// Pipes
FOR(`i', 1, _N_BRANCH, `RECT(
    Pipe`'i, 
    dFrame, 
    offBranch+decr(i)*sepBranch+dBranch/2, 
    W-2*dFrame, sepBranch-dBranch,
    PIPE, 
    FRAME, 
    PIPE, 
    FRAME)ifelse(eval(i<_N_BRANCH-1), 1, `

')')

// Sprinklers
FOR(`i', 1, _N_BRANCH+1, 
    `FOR(`j', 1, _N_SPRINKLERS_PER_BRANCH+1, 
        `CIRCLE(Sprinkler`'i`'`'j, 
offSprinkler + (j-1)*sepSprinkler, 
offBranch + (i-1)*sepBranch,
dOutput/2, 
OUTPUT)
')')

// Inlet
real inletHeight = offBranch + sepBranch/2;
real inletExtension = 6.2793;
real inletVertical = 0.2213;

// Fix continuity
border Frame02A(t=0, 1){ x=(0) + (W); y=(0) + (inletHeight - dFrame/2)*t; label=FRAME; }
border Frame02B(t=0, 1){ x=(0) + (W); y=(inletHeight + dFrame/2) + (H - (inletHeight + dFrame/2))*t; label=FRAME; }

// Horizontal Part
border InletH01(t=0, 1) { x=W + t*(inletExtension + dFrame/2); y=inletHeight - dFrame/2; label=FRAME; }
border InletH02(t=0, 1) { x=W + (1-t)*(inletExtension - dFrame/2); y=inletHeight + dFrame/2; label=FRAME; }

// Vertical Part
border InletV01(t=0, 1) { x=W + inletExtension - dFrame/2; y=inletHeight + dFrame/2 + (1-t)*(inletVertical-dFrame/2); label=FRAME; }
border InletV02(t=0, 1) { x=W + inletExtension + dFrame/2; y=inletHeight - dFrame/2 + t*(inletVertical+dFrame/2); label=FRAME; }
border InletV03(t=0, 1) { x=W + inletExtension - dFrame/2 + dFrame*(1-t); y=inletHeight + inletVertical; label=INPUT; }

int n = 6;

mesh Th = buildmesh(SUM_MESH(_N_BRANCH));

plot(Th, svg="mesh.svg");

savemesh(Th, "system.msh");