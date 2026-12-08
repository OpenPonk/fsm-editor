"
I am a base class for FSM vertex figures and I provide basic adornment behavior.
"
Class {
	#name : 'OPFsmAbstractStateShape',
	#superclass : 'OPBoundNode',
	#instVars : [
		'adornmentCreationBlock',
		'adornmentBuilder'
	],
	#category : 'OpenPonk-FSM-DiagramElements',
	#package : 'OpenPonk-FSM',
	#tag : 'DiagramElements'
}

{ #category : 'accessing' }
OPFsmAbstractStateShape >> adornmentCreationBlock: aBlock [

	adornmentCreationBlock := aBlock
]

{ #category : 'interactions' }
OPFsmAbstractStateShape >> configuredAdornmentBuilder [

	| builder |
	builder := OPRSAdornmentBuilder new.
	builder horizontalLocation
		outer;
		right.
	builder verticalLocation
		inner;
		middle.
	builder directionDown.
	adornmentCreationBlock value: builder.
	^ builder
]

{ #category : 'interactions' }
OPFsmAbstractStateShape >> hideAdornments [

	adornmentBuilder ifNil: [ ^ self ].
	adornmentBuilder hide.
	adornmentBuilder := nil
]

{ #category : 'removing' }
OPFsmAbstractStateShape >> removeRender [

	self hideAdornments.
	super removeRender
]

{ #category : 'interactions' }
OPFsmAbstractStateShape >> selectableInteraction [

	| selectableInteraction |
	selectableInteraction := OPRSSelectable new.
	adornmentCreationBlock ifNil: [ ^ selectableInteraction ].
	selectableInteraction
		when: RSHighlightEvent do: [ :event | self showAdornmentsOn: event shape ] for: self;
		when: RSUnHighlightEvent do: [ self hideAdornments ] for: self.
	^ selectableInteraction
]

{ #category : 'interactions' }
OPFsmAbstractStateShape >> showAdornmentsOn: aShape [

	self hideAdornments.
	adornmentBuilder := self configuredAdornmentBuilder.
	adornmentBuilder showOn: aShape
]

{ #category : 'rendering' }
OPFsmAbstractStateShape >> updateRenderFromTheme [

	self isRendered ifFalse: [ ^ self ].
	self updateShapeColorsFromTheme.
	adornmentBuilder ifNotNil: [ self showAdornmentsOn: self roassalShape ].
	super updateRenderFromTheme.
	self roassalShape signalUpdate
]

{ #category : 'rendering' }
OPFsmAbstractStateShape >> updateShapeColorsFromTheme [

	self subclassResponsibility
]
