"
Tests dynamic property form generation, field bindings, and validation for FSM view models.
"
Class {
	#name : 'OPFsmViewModelFormTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-FSM-Tests-ViewModels',
	#package : 'OpenPonk-FSM-Tests',
	#tag : 'ViewModels'
}

{ #category : 'tests' }
OPFsmViewModelFormTest >> testStateViewModelBindsNameAndFinal [

	| form viewModel model undoManager namePresenter multilineName |
	model := OPFsmState new
		         name: 'S1';
		         isFinal: true;
		         yourself.
	viewModel := OPFsmStateViewModel new model: model.
	undoManager := OPUndoManager new.
	form := OPPropertiesForm new.
	form undoManager: undoManager.
	form viewModel: viewModel.
	self assert: (form bindings collect: #selector as: Array) equals: #( #name #isFinal ).
	self assert: (form bindings collect: #class as: Array) equals: {
			OPFormTextBinding.
			OPFormCheckboxBinding }.
	self assert: (form bindings collect: [ :each | each presenter class ] as: Array) equals: {
			SpTextPresenter.
			SpCheckBoxPresenter }.

	multilineName := String cr join: #( 'Line 1' 'Line 2' ).
	namePresenter := form bindings first presenter.
	namePresenter text: multilineName.
	self assert: model name equals: multilineName.

	undoManager undo.
	self assert: model name equals: 'S1'.
	undoManager redo.
	self assert: model name equals: multilineName
]

{ #category : 'tests' }
OPFsmViewModelFormTest >> testTransitionViewModelBindsNameAndMatchRegexWithSafeValidationAndUndo [

	| sourceState targetState transition viewModel undoManager form regexBinding regexPresenter statusLabel |
	sourceState := OPFsmState named: 'A'.
	targetState := OPFsmState named: 'B'.
	transition := (sourceState => targetState)
		              name: 'd';
		              matchRegex: '^[0-9]$';
		              yourself.
	viewModel := OPFsmTransitionViewModel new model: transition.
	undoManager := OPUndoManager new.
	form := OPPropertiesForm new.
	form undoManager: undoManager.
	form viewModel: viewModel.

	self assert: (form bindings collect: #selector as: Array) equals: #( #name #matchRegex ).
	regexBinding := form bindings second.
	regexPresenter := regexBinding presenter.
	statusLabel := regexBinding statusLabel.
	self assert: regexPresenter text equals: '^[0-9]$'.
	self assert: statusLabel label equals: ''.

	"Incomplete invalid regex while typing must not crash, mutate model, or pollute undo stack"
	regexPresenter text: '^[0-9'.
	self assert: transition matchRegex equals: '^[0-9]$'.
	self deny: undoManager canUndo description: 'Invalid partial regex must not record an undo command'.
	self denyEmpty: statusLabel label.

	"Completing a valid regex commits via undoManager and clears validation hint"
	regexPresenter text: '^[a-z]$'.
	self assert: transition matchRegex equals: '^[a-z]$'.
	self assert: (transition matches: 'm') description: 'Updated regex must match lowercase letter'.
	self deny: (transition matches: '5') description: 'Updated regex must reject digit'.
	self assert: statusLabel label equals: ''.
	self assert: undoManager canUndo description: 'Valid regex update must be undoable'.

	"Undo/Redo roundtrips valid regex change"
	undoManager undo.
	self assert: transition matchRegex equals: '^[0-9]$'.
	self assert: regexPresenter text equals: '^[0-9]$'.
	undoManager redo.
	self assert: transition matchRegex equals: '^[a-z]$'.
	self assert: regexPresenter text equals: '^[a-z]$'.

	"Clearing regex restores literal Name matching and is undoable"
	undoManager clear.
	regexPresenter text: ''.
	self assert: transition matchRegex isNil description: 'Blank Match Regex must clear stored regex'.
	self assert: (transition matches: 'd') description: 'Cleared regex must fall back to transition Name matching'.
	self deny: (transition matches: 'm') description: 'Cleared regex must no longer match old regex'.
	undoManager undo.
	self assert: transition matchRegex equals: '^[a-z]$'.
	self assert: regexPresenter text equals: '^[a-z]$'
]
