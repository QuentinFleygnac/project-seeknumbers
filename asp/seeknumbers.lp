% Gruppenmitglieder: Quentin Fleygnac <quentin.fleygnac@uni-potsdam.de>

% Lesart fuer einen Knick direkt auf einer Hinweiszelle:
% v=1: zaehlt zum Abschnitt, der dort beginnt (schlug bei dir fehl)
% v=2: zaehlt zum Abschnitt, der dort endet
% v=3: zaehlt zu keinem Abschnitt
#const v=3.

diff(0,1). diff(0,-1). diff(1,0). diff(-1,0).

% ---------- moegliche Kanten ----------
go(X,Y,X+DX,Y+DY,DX,DY) :- cell(X,Y), diff(DX,DY), cell(X+DX,Y+DY).

% ---------- Hamiltonpfad von first nach final ----------
{ path(X,Y,X2,Y2) : go(X,Y,X2,Y2,_,_) } = 1 :- cell(X,Y), not final(X,Y).
{ path(X1,Y1,X,Y) : go(X1,Y1,X,Y,_,_) } = 1 :- cell(X,Y), not first(X,Y).
:- first(X,Y), path(_,_,X,Y).

% alle Zellen von der ersten aus erreichbar (keine getrennten Zyklen)
reach(X,Y) :- first(X,Y).
reach(X2,Y2) :- reach(X1,Y1), path(X1,Y1,X2,Y2).
:- cell(X,Y), not reach(X,Y).

% ---------- Knicke ----------
bend(X,Y) :- path(X0,Y0,X,Y), path(X,Y,X1,Y1), X-X0 != X1-X.
bend(X,Y) :- path(X0,Y0,X,Y), path(X,Y,X1,Y1), Y-Y0 != Y1-Y.

% Knick auf Hinweiszelle: zu welchem Abschnitt gehoert er?
startb(X,Y) :- hint(X,Y,_), bend(X,Y), v=1.
endb(X,Y)   :- hint(X,Y,_), bend(X,Y), v=2.

% ---------- Knicke pro Abschnitt zaehlen ----------
% seg(X,Y,H,B): beim Betreten von (X,Y) soll der Abschnitt H Knicke haben,
% bisher sind es B
seg(X,Y,0,0) :- first(X,Y).

% Hinweiszelle beginnt einen neuen Abschnitt mit Zielwert N
st(X,Y,N,1) :- seg(X,Y,_,_), hint(X,Y,N), startb(X,Y).
st(X,Y,N,0) :- seg(X,Y,_,_), hint(X,Y,N), not startb(X,Y).

% andere Zellen setzen den Abschnitt fort
st(X,Y,H,B+1) :- seg(X,Y,H,B), B < H, not hint(X,Y,_), bend(X,Y).
st(X,Y,H,B)   :- seg(X,Y,H,B), not hint(X,Y,_), not bend(X,Y).

seg(X2,Y2,H,B) :- st(X,Y,H,B), path(X,Y,X2,Y2).

:- cell(X,Y), not seg(X,Y,_,_).

% Abschnitt endet an der naechsten Hinweiszelle bzw. am Ziel
:- seg(X,Y,H,B), hint(X,Y,_), not first(X,Y), not endb(X,Y), B != H.
:- seg(X,Y,H,B), hint(X,Y,_), not first(X,Y), endb(X,Y), B+1 != H.
:- seg(X,Y,H,B), final(X,Y), B != H.

#show path/4.
