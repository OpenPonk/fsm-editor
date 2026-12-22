"
Spec presenter managing the visualization of the FSM recognizer simulation within the editor.
Observes recognizer events and triggers highlighting of figures through the diagram controller.
"
Class {
	#name : 'OPFsmSimulator',
	#superclass : 'SpPresenter',
	#instVars : [
		'diagramController',
		'recognizer',
		'input',
		'inputLabel',
		'startButton',
		'stopButton',
		'resetButton',
		'letterPanel',
		'backButton',
		'nextButton',
		'separatorInput',
		'separatorLabel',
		'runButton',
		'highlighter',
		'highlightedPlace',
		'highlightRole'
	],
	#category : 'OpenPonk-FSM-Simulations',
	#package : 'OpenPonk-FSM',
	#tag : 'Simulations'
}

{ #category : 'layout' }
OPFsmSimulator class >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: (SpBoxLayout newLeftToRight
				   add: #inputLabel width: 50;
				   add: #input;
				   add: #separatorLabel width: 80;
				   add: #separatorInput width: 60;
				   yourself)
		  height: 25;
		  add: (SpBoxLayout newLeftToRight
				   add: #startButton;
				   add: #stopButton;
				   add: #resetButton;
				   yourself)
		  height: self toolbarHeight;
		  add: (SpBoxLayout newLeftToRight
				   add: #letterPanel;
				   yourself)
		  height: self toolbarHeight;
		  add: (SpBoxLayout newLeftToRight
				   add: #backButton;
				   add: #nextButton;
				   add: #runButton;
				   add: SpNullPresenter new;
				   yourself)
		  height: self toolbarHeight;
		  add: SpNullPresenter new;
		  yourself
]

{ #category : 'actions' }
OPFsmSimulator >> backAction [
	nextButton disable.
	backButton disable.
	runButton disable.
	recognizer back
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> backButton [
	^ backButton
]

{ #category : 'initialization' }
OPFsmSimulator >> connectPresenters [

	super connectPresenters.
	inputLabel label: 'Input:'.
	input whenTextChangedDo: [ :text | 
		text
			ifEmpty: [ startButton disable ]
			ifNotEmpty: [ startButton enable ] ].
	separatorLabel label: 'Separated by:'.
	separatorInput text: ','.
	startButton
		label: 'Start';
		iconName: #smallDoIt;
		action: [ self startAction ];
		disable.
	stopButton
		label: 'Stop';
		iconName: #stop;
		action: [ self stopAction ];
		disable.
	resetButton
		label: 'Reset';
		iconName: #smallUpdate;
		action: [ self resetAction ].
	letterPanel data: ''.
	backButton
		label: 'Back';
		iconName: #back;
		action: [ self backAction ];
		disable.
	nextButton
		label: 'Next';
		iconName: #forward;
		action: [ self nextAction ];
		disable.
	runButton
		label: 'Run';
		iconName: #smallDoIt;
		action: [ self runAction ];
		disable
]

{ #category : 'accessing' }
OPFsmSimulator >> diagramTheme [

	^ diagramController diagramElement ifExists: [ :diagram | diagram diagramTheme ] else: [ OPDiagramTheme current ]
]

{ #category : 'accessing' }
OPFsmSimulator >> highlightColorForRole: aRoleSymbol [

	aRoleSymbol == #success ifTrue: [ ^ self diagramTheme successColor ].
	aRoleSymbol == #failure ifTrue: [ ^ self diagramTheme errorColor ].
	^ self diagramTheme warningColor
]

{ #category : 'accessing' }
OPFsmSimulator >> highlighter [

	^ highlighter ifNil: [
			  highlighter := OPDiagramHighlighter
				                 on: diagramController
				                 layer: #simulationState
				                 priority: OPDiagramHighlighter simulationStatePriority ]
]

{ #category : 'initialization' }
OPFsmSimulator >> initialize [

	recognizer := OPFsmRecognizer new.
	self watchRecognizer: recognizer.
	super initialize
]

{ #category : 'initialization' }
OPFsmSimulator >> initializePresenters [

	inputLabel := self newLabel.
	input := self newTextInput.
	separatorLabel := self newLabel.
	separatorInput := self newTextInput.
	startButton := self newButton.
	stopButton := self newButton.
	resetButton := self newButton.
	letterPanel := self instantiate: OPFsmTerminalPanelPresenter.
	backButton := self newButton.
	nextButton := self newButton.
	runButton := self newButton
]

{ #category : 'initialization' }
OPFsmSimulator >> initializeWindow: aWindow [

	super initializeWindow: aWindow.
	OPDiagramTheme announcer unsubscribe: self.
	OPDiagramTheme announcer weak when: OPThemeChanged send: #refreshTheme to: self.
	aWindow
		initialExtent: 400 @ 300;
		title: 'Finite State Machine Simulator';
		whenClosedDo: [ OPDiagramTheme announcer unsubscribe: self ]
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> input [
	^ input
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> inputData [
	"^self input text"

	^ self separatorInput text
		ifEmpty: [ self input text trim asArray collect: #asString ]
		ifNotEmpty: [ :sep | ^ ((self input text splitOn: sep) collect: #trim) removeAllSuchThat: #isEmpty ]
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> inputLabel [
	^ inputLabel
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> letterPanel [
	^ letterPanel
]

{ #category : 'actions' }
OPFsmSimulator >> nextAction [
	nextButton disable.
	backButton disable.
	runButton disable.
	recognizer next
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> nextButton [
	^ nextButton
]

{ #category : 'instance creation' }
OPFsmSimulator >> openOn: aDiagramController [

	diagramController := aDiagramController.
	self application: aDiagramController editor application.
	self open
]

{ #category : 'actions' }
OPFsmSimulator >> preconditions [
	diagramController model states
		detect: #isInitial
		ifNone: [ UIManager default abort: 'No initial state has been defined.'.
			^ false ].
	(diagramController model states detect: #isInitial) outgoing isEmpty
		ifTrue: [ UIManager default abort: 'No outgoing transitions from initial state.'.
			^ false ].
	^ true
]

{ #category : 'updating' }
OPFsmSimulator >> refreshButtonIcons [

	startButton icon: (self iconNamed: #smallDoIt).
	stopButton icon: (self iconNamed: #stop).
	resetButton icon: (self iconNamed: #smallUpdate).
	backButton icon: (self iconNamed: #back).
	nextButton icon: (self iconNamed: #forward).
	runButton icon: (self iconNamed: #smallDoIt)
]

{ #category : 'updating' }
OPFsmSimulator >> refreshTheme [

	self refreshButtonIcons.
	(highlightedPlace isNotNil and: [ highlightRole isNotNil ]) ifTrue: [
		self highlighter highlightStrokeOfModel: highlightedPlace color: (self highlightColorForRole: highlightRole) ]
]

{ #category : 'actions' }
OPFsmSimulator >> resetAction [

	highlightedPlace := nil.
	highlightRole := nil.
	self highlighter clearAll
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> resetButton [
	^ resetButton
]

{ #category : 'actions' }
OPFsmSimulator >> runAction [
	nextButton disable.
	backButton disable.
	runButton disable.
	recognizer nextUpToEnd
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> runButton [
	^ runButton
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> separatorInput [
	^ separatorInput
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> separatorLabel [
	^ separatorLabel
]

{ #category : 'actions' }
OPFsmSimulator >> startAction [

	self preconditions ifFalse: [ ^ self ].
	input disable.
	separatorInput disable.
	startButton disable.
	stopButton enable.
	backButton disable.
	nextButton enable.
	runButton enable.
	self resetAction.
	recognizer input: self inputData startingAt: (diagramController model states detect: #isInitial).
	letterPanel data: self inputData
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> startButton [
	^ startButton
]

{ #category : 'actions' }
OPFsmSimulator >> stopAction [
	input enable.
	separatorInput enable.
	startButton enable.
	stopButton disable.
	backButton disable.
	nextButton disable.
	runButton disable.
	letterPanel data: ''
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> stopButton [
	^ stopButton
]

{ #category : 'events' }
OPFsmSimulator >> watchRecognizer: aRecognizer [

	aRecognizer
		when: OPFsmRecognizerEvent
		do: [ :ann |
				aRecognizer canContinue ifTrue: [
						nextButton enable.
						runButton enable ].
				aRecognizer isPathEmpty ifFalse: [ backButton enable ].
				(ann isKindOf: OPFsmRecognizerFailure) not & ann place isState ifTrue: [
					self letterPanel changeBoxAt: aRecognizer inputPosition - 1 to: #success ].
				ann place isTransition ifTrue: [ self letterPanel changeBoxAt: aRecognizer inputPosition - 1 to: #processed ] ]
		for: self.
	aRecognizer
		when: OPFsmRecognizerSuccess
		do: [ :ann |
				highlightedPlace := ann place.
				highlightRole := #success.
				self highlighter highlightStrokeOfModel: ann place color: (self highlightColorForRole: #success) ]
		for: self.
	aRecognizer
		when: OPFsmRecognizerFailure
		do: [ :ann |
				highlightedPlace := ann place.
				highlightRole := #failure.
				self highlighter highlightStrokeOfModel: ann place color: (self highlightColorForRole: #failure).
				self letterPanel changeBoxAt: aRecognizer inputPosition - 1 to: #failure ]
		for: self.
	aRecognizer
		when: OPFsmRecognizerLeave
		do: [ :ann |
				highlightedPlace == ann place ifTrue: [
						highlightedPlace := nil.
						highlightRole := nil ].
				self highlighter restoreModel: ann place ]
		for: self.
	aRecognizer
		when: OPFsmRecognizerEnter
		do: [ :ann |
				highlightedPlace := ann place.
				highlightRole := #enter.
				self highlighter highlightStrokeOfModel: ann place color: (self highlightColorForRole: #enter) ]
		for: self
]
