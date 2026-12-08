"
Diagram element representing an FSM state.
Manages the rendering details of its underlying Roassal shape, including the display of inner circles for final states.
"
Class {
	#name : 'OPFsmStateShape',
	#superclass : 'OPFsmAbstractStateShape',
	#instVars : [
		'label',
		'innerCircle'
	],
	#category : 'OpenPonk-FSM-DiagramElements',
	#package : 'OpenPonk-FSM',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPFsmStateShape >> attachedShapes [

	^ super attachedShapes , {
		  label.
		  innerCircle }
]

{ #category : 'removing' }
OPFsmStateShape >> removeRender [

	super removeRender.
	label := nil.
	innerCircle := nil
]

{ #category : 'rendering' }
OPFsmStateShape >> renderBasicShape [

	^ RSCircle new
		  size: 60;
		  color: self diagramTheme surfaceColor;
		  border: (RSBorder new
				   color: self diagramTheme inkColor;
				   width: 1.5;
				   yourself);
		  yourself
]

{ #category : 'rendering' }
OPFsmStateShape >> renderShapeDetails [

	super renderShapeDetails.
	label := RSComposite new.
	RSLocation new stick: label on: self roassalShape.

	innerCircle := RSCircle new
		               size: (self roassalShape width * 0.88) asInteger;
		               color: Color transparent;
		               model: self;
		               yourself.
	RSLocation new stick: innerCircle on: self roassalShape.

	self updateLabel.

	self canvas
		add: label;
		add: innerCircle
]

{ #category : 'interactions' }
OPFsmStateShape >> selectableInteraction [

	^ super selectableInteraction
		  highlightBorderColor: [ self diagramTheme selectionColor ];
		  yourself
]

{ #category : 'rendering' }
OPFsmStateShape >> updateBorderColorFromTheme [

	self roassalShape propertyAt: OPRSSelectable ifPresent: [ :selectable |
			| key |
			key := selectable copyKey , 'border'.
			self roassalShape properties at: key ifPresent: [ :savedBorders |
					savedBorders do: [ :eachBorder | eachBorder color: self diagramTheme inkColor ].
					self roassalShape borderColor: self diagramTheme selectionColor.
					^ self ] ].
	self roassalShape borderColor: self diagramTheme inkColor
]

{ #category : 'rendering' }
OPFsmStateShape >> updateLabel [

	| rawString textLines |
	label children copy do: [ :each | label removeShape: each ].
	rawString := self modelElement name ifNil: [ '' ] ifNotNil: [ :name | name asString ].
	textLines := rawString lines.
	textLines ifEmpty: [ textLines := #( '' ) ].
	label addAll: (textLines collect: [ :eachLine |
				 RSLabel new
					 text: eachLine;
					 color: self diagramTheme textColor;
					 fontSize: 11;
					 yourself ]).
	RSVerticalLineLayout new
		alignCenter;
		verticalGap: 1;
		on: label children.
	label adjustToChildren.
	RSLocation new move: label on: self roassalShape
]

{ #category : 'rendering' }
OPFsmStateShape >> updateRenderFromModel [

	self updateLabel.
	innerCircle borderColor: (self modelElement isFinal
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ]).
	super updateRenderFromModel.
	roassalShape signalUpdate
]

{ #category : 'rendering' }
OPFsmStateShape >> updateShapeColorsFromTheme [

	self roassalShape color: self diagramTheme surfaceColor.
	self updateBorderColorFromTheme.
	label children do: [ :eachLabel | eachLabel color: self diagramTheme textColor ].
	innerCircle borderColor: (self modelElement isFinal
			 ifTrue: [ self diagramTheme inkColor ]
			 ifFalse: [ Color transparent ])
]
