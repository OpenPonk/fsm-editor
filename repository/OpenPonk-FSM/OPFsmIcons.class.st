"
An icon utility provider supplying toolbar and palette icons for Finite State Machine diagrams.
"
Class {
	#name : 'OPFsmIcons',
	#superclass : 'OPIcons',
	#category : 'OpenPonk-FSM-Icons',
	#package : 'OpenPonk-FSM',
	#tag : 'Icons'
}

{ #category : 'accessing - icons' }
OPFsmIcons class >> opFsmDiagramIcon [
	"Answers the diagram icon for FSM."

	^ self iconAt: #opFsmDiagramIcon fromContents: self opFsmDiagramIconContents
]

{ #category : 'private - contents' }
OPFsmIcons class >> opFsmDiagramIconContents [
	"Answers base64 encoded PNG data for the FSM diagram icon."

	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAABmJLR0QA/wD/AP+gvaeTAAAA
CXBIWXMAAAsTAAALEwEAmpwYAAAAB3RJTUUH3gwRERYhhKBmygAAABl0RVh0Q29tbWVudABD
cmVhdGVkIHdpdGggR0lNUFeBDhcAAABvSURBVDjLzZKxDcAgDAQvzMJMdEzAoGQGlvk0jmRF
iBCRgpeuMfrHxsBOikA1Yuc8Ac1IvYAKyKgds4BiqBfyDJCjmfFWsRrBFTNwGhk4HMuaGmEm
ZPiIb9LKLVqZU7MtNmeUX9VI4c+vvMeqPusCWs8vzPVQRpYAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPFsmIcons class >> opFsmFinalStateIcon [

	^ self iconAt: #opFsmFinalStateIcon fromContents: self opFsmFinalStateIconContents
]

{ #category : 'private - contents' }
OPFsmIcons class >> opFsmFinalStateIconContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmFinalState.png"
	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAABmJLR0QA/wD/AP+gvaeTAAAA
CXBIWXMAAAsTAAALEwEAmpwYAAAAB3RJTUUH3gwREQUOTp4aAQAAABl0RVh0Q29tbWVudABD
cmVhdGVkIHdpdGggR0lNUFeBDhcAAAClSURBVDjLrZPBDcMgDEWfes6dndiADTxEtmAHNugE
uTAL19xDLx+JtolSFb70L9a3/bENfMMBESjAIRbFHDeIQAV2IAFeTIpVaU6xSZCABQjAUwyK
JWm2q86rxBXIgIlZsSDNmxPXdW7JduLQuiLNiWvdd1m8Sv4ssignogm37pl75M5FQWvyGpb9
UMCk9cDxYAKGnzA8xOE1Dh/SlFOe8pn++s4v54Jh4eRQWrEAAAAASUVORK5CYII='
]

{ #category : 'accessing - icons' }
OPFsmIcons class >> opFsmInitialStateIcon [

	^ self iconAt: #opFsmInitialStateIcon fromContents: self opFsmInitialStateIconContents
]

{ #category : 'private - contents' }
OPFsmIcons class >> opFsmInitialStateIconContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmInitialState.png"
	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAABmJLR0QA/wD/AP+gvaeTAAAA
CXBIWXMAAAsTAAALEwEAmpwYAAAAB3RJTUUH3gwREQgUBlKdNgAAABl0RVh0Q29tbWVudABD
cmVhdGVkIHdpdGggR0lNUFeBDhcAAAA0SURBVDjLY2AYBYQADxSTBSIZGBj+Q3EkJZpJNoQH
i2YYxvAOE60CjyIvUCUQqRKNIwUAAFRhFQHiIcRQAAAAAElFTkSuQmCC'
]

{ #category : 'accessing - icons' }
OPFsmIcons class >> opFsmRegularStateIcon [

	^ self iconAt: #opFsmRegularStateIcon fromContents: self opFsmRegularStateIconContents
]

{ #category : 'private - contents' }
OPFsmIcons class >> opFsmRegularStateIconContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmRegularState.png"
	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAABmJLR0QA/wD/AP+gvaeTAAAA
CXBIWXMAAAsTAAALEwEAmpwYAAAAB3RJTUUH3gwREQMGFh81tQAAABl0RVh0Q29tbWVudABD
cmVhdGVkIHdpdGggR0lNUFeBDhcAAACSSURBVDjLrdO9DcJADIbhR4QG6QbJEvQZAIpscHuk
YpX02SEFy6SlCY1pgBDy80purE/32WebTxJqdBgiusglM9QY0SOjjMiRG0PzlSYE+YdBDk0z
5VyZp3qvJP3hPFVJern3ltOjLnBDi/vCB464ijGVKyooMRxspMAZjxUtXHDa/Im7jHHzIu2y
yrsc06pzfgKTTTJXZ7zJ7gAAAABJRU5ErkJggg=='
]

{ #category : 'accessing - icons' }
OPFsmIcons class >> opFsmTransitionIcon [

	^ self iconAt: #opFsmTransitionIcon fromContents: self opFsmTransitionIconContents
]

{ #category : 'private - contents' }
OPFsmIcons class >> opFsmTransitionIconContents [
	"Private - Method generated with the content of the file File @ /home/peter/prog/dynacase/icons/dcFsmTransition.png"
	^ 'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAABmJLR0QA/wD/AP+gvaeTAAAA
CXBIWXMAAAsTAAALEwEAmpwYAAAAB3RJTUUH3gwREQch13lF2gAAABl0RVh0Q29tbWVudABD
cmVhdGVkIHdpdGggR0lNUFeBDhcAAABqSURBVDjLY2AYBcQCRlwSzCQY8p+BgeEdAwPDKUpc
cICBgeEKAwODArKEBQkG/WBgYLBmYGCYwsDA0MDAwNDIwsDA4E+iN/5D2cEMDAyNpHolF2pA
LkyAhQTNdxgYGJ7gixFCQGc0NWMHAKweDmH+UsOrAAAAAElFTkSuQmCC'
]
