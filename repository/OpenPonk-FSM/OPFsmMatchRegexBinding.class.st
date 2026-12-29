"
Text field binding for FSM transition regular expression matching.
Validates regex syntax live while editing so incomplete patterns do not raise errors or record broken undo commands, reporting validation feedback through an optional status label.
"
Class {
	#name : 'OPFsmMatchRegexBinding',
	#superclass : 'OPFormTextBinding',
	#instVars : [
		'statusLabel'
	],
	#category : 'OpenPonk-FSM-ViewModels',
	#package : 'OpenPonk-FSM',
	#tag : 'ViewModels'
}

{ #category : 'updating' }
OPFsmMatchRegexBinding >> applyModelValueToPresenter: aValue [

	super applyModelValueToPresenter: aValue.
	self updateStatusMessage: ''
]

{ #category : 'updating' }
OPFsmMatchRegexBinding >> presenterValueChanged: aNewValue [

	isUpdating ifTrue: [ ^ self ].
	(OPFsmTransition isValidMatchRegex: aNewValue)
		ifTrue: [
				self updateStatusMessage: ''.
				super presenterValueChanged: (aNewValue ifEmpty: [ nil ]) ]
		ifFalse: [ self updateStatusMessage: 'Invalid regex (not applied)' ]
]

{ #category : 'accessing' }
OPFsmMatchRegexBinding >> statusLabel [

	^ statusLabel
]

{ #category : 'accessing' }
OPFsmMatchRegexBinding >> statusLabel: aLabelPresenter [

	statusLabel := aLabelPresenter
]

{ #category : 'private' }
OPFsmMatchRegexBinding >> updateStatusMessage: aString [

	statusLabel ifNotNil: [ :label | label label: aString ]
]
