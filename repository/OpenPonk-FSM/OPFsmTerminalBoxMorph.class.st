"
I am a box containing a terminal symbol of the input.

!! Collaborators

DCFsmTerminalPanel
"
Class {
	#name : 'OPFsmTerminalBoxMorph',
	#superclass : 'BorderedMorph',
	#instVars : [
		'colors',
		'state'
	],
	#category : 'OpenPonk-FSM-Simulations',
	#package : 'OpenPonk-FSM',
	#tag : 'Simulations'
}

{ #category : 'updating' }
OPFsmTerminalBoxMorph >> applyState: aStateSymbol [

	state := aStateSymbol.
	self borderColor: (self borderColorForState: aStateSymbol).
	self color: (colors at: aStateSymbol)
]

{ #category : 'updating' }
OPFsmTerminalBoxMorph >> borderColorForState: aStateSymbol [

	aStateSymbol == #processed ifTrue: [ ^ self diagramTheme warningColor ].
	aStateSymbol == #failure ifTrue: [ ^ self diagramTheme errorColor ].
	aStateSymbol == #success ifTrue: [ ^ self diagramTheme successColor ].
	^ self diagramTheme inkColor
]

{ #category : 'accessing - defaults' }
OPFsmTerminalBoxMorph >> defaultBorderColor [

	^ self diagramTheme inkColor
]

{ #category : 'accessing - defaults' }
OPFsmTerminalBoxMorph >> defaultBorderWidth [
	^ 1
]

{ #category : 'accessing - defaults' }
OPFsmTerminalBoxMorph >> defaultBounds [
	^ 0 @ 0 corner: 25 @ 25
]

{ #category : 'accessing - defaults' }
OPFsmTerminalBoxMorph >> defaultColor [

	^ self theme windowColor
]

{ #category : 'accessing' }
OPFsmTerminalBoxMorph >> diagramTheme [

	^ OPDiagramTheme forUITheme: self theme
]

{ #category : 'updating' }
OPFsmTerminalBoxMorph >> failure [

	self applyState: #failure
]

{ #category : 'initialization' }
OPFsmTerminalBoxMorph >> initialize [

	super initialize.
	state := #normal.
	self initializeColorScheme.
	self
		layoutPolicy: StackLayout new;
		cellPositioning: #center;
		cellInset: 5;
		normal
]

{ #category : 'initialization' }
OPFsmTerminalBoxMorph >> initializeColorScheme [

	| theme |
	theme := self diagramTheme.
	colors := {
		          (#normal -> self theme windowColor).
		          (#processed -> (theme adaptFillColor: Color paleOrange)).
		          (#failure -> (theme adaptFillColor: Color paleRed)).
		          (#success -> (theme adaptFillColor: Color paleGreen)) } asDictionary
]

{ #category : 'accessing' }
OPFsmTerminalBoxMorph >> morphForTerminal: aSymbol [
	^ aSymbol asMorph
]

{ #category : 'updating' }
OPFsmTerminalBoxMorph >> normal [

	self applyState: #normal
]

{ #category : 'updating' }
OPFsmTerminalBoxMorph >> processed [

	self applyState: #processed
]

{ #category : 'updating' }
OPFsmTerminalBoxMorph >> success [

	self applyState: #success
]

{ #category : 'accessing' }
OPFsmTerminalBoxMorph >> terminal: aSymbol [
	self submorphsDo: #delete.
	self addMorph: (self morphForTerminal: aSymbol).
	self bounds: (self submorphs last bounds expandBy: 4)
]

{ #category : 'theme' }
OPFsmTerminalBoxMorph >> themeChanged [

	self initializeColorScheme.
	self applyState: state.
	super themeChanged
]
