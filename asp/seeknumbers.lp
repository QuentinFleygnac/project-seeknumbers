
% Group member Quentin Fleygnac quentin.fleygnac@uni-potsdam.de>

diff(0,1). diff(0,-1). diff(1,0). diff(-1,0).

% ---------- possible edges ----------
go(X,Y,X+DX,Y+DY,DX,DY) :- cell(X,Y), diff(DX,DY), cell(X+DX,Y+DY).

% ---------- Hamiltonian path from first to final ----------
% every cell except the final one has exactly one successor
{ path(X,Y,X2,Y2) : go(X,Y,X2,Y2,_,_) } = 1 :- cell(X,Y), not final(X,Y).
% every cell except the first one has exactly one predecessor
{ path(X1,Y1,X,Y) : go(X1,Y1,X,Y,_,_) } = 1 :- cell(X,Y), not first(X,Y).
% the first cell has no predecessor
:- first(X,Y), path(_,_,X,Y).

% every cell is reachable from the first one (rules out detached cycles)
reach(X,Y) :- first(X,Y).
reach(X2,Y2) :- reach(X1,Y1), path(X1,Y1,X2,Y2).
:- cell(X,Y), not reach(X,Y).

% ---------- bends ----------
% the path bends in (X,Y) if the incoming and outgoing directions differ
bend(X,Y) :- path(X0,Y0,X,Y), path(X,Y,X1,Y1), X-X0 != X1-X.
bend(X,Y) :- path(X0,Y0,X,Y), path(X,Y,X1,Y1), Y-Y0 != Y1-Y.

% ---------- counting bends per segment ----------
% seg(X,Y,H,B): when arriving at (X,Y), the current segment must have
% H bends in total and has B so far (counting cells before (X,Y))
seg(X,Y,0,0) :- first(X,Y).

% st(X,Y,H,B): state after leaving (X,Y)
% a hint cell starts a new segment (its own bend belongs to the new segment)
st(X,Y,N,1) :- seg(X,Y,_,_), hint(X,Y,N), bend(X,Y).
st(X,Y,N,0) :- seg(X,Y,_,_), hint(X,Y,N), not bend(X,Y).
% other cells continue the current segment (B < H keeps grounding finite)
st(X,Y,H,B+1) :- seg(X,Y,H,B), B < H, not hint(X,Y,_), bend(X,Y).
st(X,Y,H,B)   :- seg(X,Y,H,B), not hint(X,Y,_), not bend(X,Y).

seg(X2,Y2,H,B) :- st(X,Y,H,B), path(X,Y,X2,Y2).

% every cell must receive a valid state (bend counts never exceeded)
:- cell(X,Y), not seg(X,Y,_,_).

% a segment ends at the next hint cell or at the final cell:
% the number of bends must match exactly
:- seg(X,Y,H,B), hint(X,Y,_), B != H.
:- seg(X,Y,H,B), final(X,Y), B != H.

#show path/4.
