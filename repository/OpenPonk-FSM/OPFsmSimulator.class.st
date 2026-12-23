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
		'delayLabel',
		'delayDropList',
		'staleLabel',
		'restartButton',
		'playbackRunner',
		'diagramWatcher',
		'uiDispatcher',
		'isStarted',
		'isStale'
	],
	#category : 'OpenPonk-FSM-Simulations',
	#package : 'OpenPonk-FSM',
	#tag : 'Simulations'
}

{ #category : 'instance creation' }
OPFsmSimulator class >> openOn: aDiagramController [

	| simulator |
	simulator := OPSimulationRegistry default
		             guiFor: aDiagramController
		             ofClass: self
		             ifAbsentPut: [ self new openOn: aDiagramController ].
	simulator activate.
	^ simulator
]

{ #category : 'windows' }
OPFsmSimulator >> activate [

	self withWindowDo: [ :activeWindow | activeWindow window ifNotNil: [ :morph | morph activate ] ]
]

{ #category : 'actions' }
OPFsmSimulator >> backAction [

	(isStarted and: [ isStale not ]) ifFalse: [ ^ self ].
	playbackRunner stop.
	recognizer back.
	self updateButtonStates
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> backButton [
	^ backButton
]

{ #category : 'layout' }
OPFsmSimulator >> buildLayout [

	| boxLayout |
	boxLayout := SpBoxLayout newTopToBottom
		             spacing: 4;
		             yourself.
	isStale ifTrue: [
			boxLayout
				add: (SpBoxLayout newLeftToRight
						 spacing: 6;
						 add: staleLabel;
						 add: restartButton width: 90;
						 yourself)
				height: self class toolbarHeight ].
	boxLayout
		add: (SpBoxLayout newLeftToRight
				 add: inputLabel width: 50;
				 add: input;
				 add: separatorLabel width: 80;
				 add: separatorInput width: 60;
				 yourself)
		height: 25;
		add: (SpBoxLayout newLeftToRight
				 add: startButton;
				 add: stopButton;
				 add: resetButton;
				 yourself)
		height: self class toolbarHeight;
		add: (SpBoxLayout newLeftToRight
				 add: letterPanel;
				 yourself)
		height: self class toolbarHeight;
		add: (SpBoxLayout newLeftToRight
				 add: backButton;
				 add: nextButton;
				 add: runButton;
				 add: delayLabel width: 70;
				 add: delayDropList width: 75;
				 yourself)
		height: self class toolbarHeight;
		add: SpNullPresenter new.
	^ boxLayout
]

{ #category : 'private' }
OPFsmSimulator >> clearHighlights [

	highlighter ifNotNil: [ :activeHighlighter | activeHighlighter clearAll ]
]

{ #category : 'windows' }
OPFsmSimulator >> close [

	self withWindowDo: [ :activeWindow | activeWindow isOpen ifTrue: [ activeWindow close ] ]
]

{ #category : 'updating' }
OPFsmSimulator >> closed [

	OPDiagramTheme announcer unsubscribe: self.
	OPSimulationRegistry default unregister: self.
	playbackRunner stop.
	recognizer stop.
	recognizer unsubscribe: self.
	diagramWatcher stop.
	self clearHighlights.
	isStarted := false.
	isStale := false.
	diagramController := nil.
	highlighter := nil
]

{ #category : 'initialization' }
OPFsmSimulator >> connectPresenters [

	super connectPresenters.
	inputLabel label: 'Input:'.
	input whenTextChangedDo: [ :text | self updateButtonStates ].
	separatorLabel label: 'Separated by:'.
	separatorInput text: ','.
	staleLabel label: 'Model changed — restart or stop to continue'.
	restartButton
		label: 'Restart';
		iconName: #smallUpdate;
		help: 'Restart simulation from current model';
		action: [ self restartAction ].
	startButton
		label: 'Start';
		iconName: #smallDoIt;
		action: [ self startAction ].
	stopButton
		label: 'Stop';
		iconName: #stop;
		action: [ self stopAction ].
	resetButton
		label: 'Reset';
		iconName: #smallUpdate;
		action: [ self resetAction ].
	letterPanel data: ''.
	backButton
		label: 'Back';
		iconName: #back;
		action: [ self backAction ].
	nextButton
		label: 'Next';
		iconName: #forward;
		action: [ self nextAction ].
	runButton action: [ self runAction ].
	delayLabel label: 'Step delay:'.
	delayDropList
		display: [ :eachOption | eachOption key ];
		items: self delayOptions;
		whenSelectedItemChangedDo: [ :selectedOption | selectedOption ifNotNil: [ playbackRunner delay: selectedOption value ] ].
	delayDropList selectItem: (delayDropList items detect: [ :each | each value = playbackRunner delay ]).
	self updateButtonStates
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> delayDropList [

	^ delayDropList
]

{ #category : 'accessing' }
OPFsmSimulator >> delayOptions [

	^ {
		  ('0.1 s' -> 100).
		  ('0.25 s' -> 250).
		  ('0.5 s' -> 500).
		  ('1 s' -> 1000).
		  ('2 s' -> 2000).
		  ('5 s' -> 5000) }
]

{ #category : 'accessing' }
OPFsmSimulator >> diagramController: aDiagramController [

	diagramController := aDiagramController.
	highlighter := nil.
	diagramWatcher diagramController: aDiagramController.
	diagramController ifNotNil: [ diagramWatcher start ].
	self updateWindowTitle
]

{ #category : 'accessing' }
OPFsmSimulator >> diagramTheme [

	^ diagramController
		  ifNil: [ OPDiagramTheme current ]
		  ifNotNil: [ :controller |
		  controller diagramElement ifExists: [ :diagram | diagram diagramTheme ] else: [ OPDiagramTheme current ] ]
]

{ #category : 'private' }
OPFsmSimulator >> dispatchToUI: aBlock [

	uiDispatcher value: aBlock
]

{ #category : 'updating' }
OPFsmSimulator >> handleExternalModelChange [

	self updateWindowTitle.
	isStarted ifFalse: [ ^ self ].
	playbackRunner stop.
	recognizer stop.
	self clearHighlights.
	self updateStaleState: true
]

{ #category : 'updating' }
OPFsmSimulator >> handlePlaybackStarted [

	self updateButtonStates
]

{ #category : 'updating' }
OPFsmSimulator >> handlePlaybackStopped [

	self updateButtonStates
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
	isStarted := false.
	isStale := false.
	uiDispatcher := [ :aBlock | UIManager default defer: aBlock ].
	playbackRunner := OPSimulationPlaybackRunner new
		                  delay: 100;
		                  stepDispatcher: [ :aBlock | self dispatchToUI: aBlock ];
		                  canContinue: [ isStarted and: [ isStale not and: [ recognizer canContinue ] ] ];
		                  onStep: [ self stepForward ];
		                  onStarted: [ :delayMs :maxSteps | self handlePlaybackStarted ];
		                  onStopped: [ :delayMs :maxSteps | self handlePlaybackStopped ];
		                  yourself.
	diagramWatcher := OPSimulationDiagramWatcher new
		                  onModelChanged: [ self handleExternalModelChange ];
		                  onEditorClosed: [ self close ];
		                  yourself.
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
	runButton := self newButton.
	delayLabel := self newLabel.
	delayDropList := self newDropList.
	staleLabel := self newLabel.
	restartButton := self newButton.
	self refreshLayout
]

{ #category : 'initialization' }
OPFsmSimulator >> initializeWindow: aWindow [

	super initializeWindow: aWindow.
	OPDiagramTheme announcer unsubscribe: self.
	OPDiagramTheme announcer weak when: OPThemeChanged send: #refreshTheme to: self.
	aWindow
		initialExtent: 440 @ 300;
		title: self simulationWindowTitle;
		whenClosedDo: [ self closed ]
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

{ #category : 'testing' }
OPFsmSimulator >> isOpen [

	^ self hasWindow and: [ self window isOpen ]
]

{ #category : 'testing' }
OPFsmSimulator >> isStale [

	^ isStale
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> letterPanel [
	^ letterPanel
]

{ #category : 'actions' }
OPFsmSimulator >> nextAction [

	(isStarted and: [ isStale not and: [ playbackRunner isRunning not ] ]) ifFalse: [ ^ self ].
	self stepForward
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> nextButton [
	^ nextButton
]

{ #category : 'showing' }
OPFsmSimulator >> open [

	self isOpen ifTrue: [ ^ self takeKeyboardFocus ].
	super open
]

{ #category : 'windows' }
OPFsmSimulator >> openOn: aDiagramController [

	self diagramController: aDiagramController.
	aDiagramController editor ifNotNil: [ :editor | self application: editor application ].
	self open
]

{ #category : 'accessing' }
OPFsmSimulator >> playbackRunner [

	^ playbackRunner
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

{ #category : 'accessing' }
OPFsmSimulator >> recognizer [

	^ recognizer
]

{ #category : 'updating' }
OPFsmSimulator >> refreshButtonIcons [

	startButton icon: (self iconNamed: #smallDoIt).
	stopButton icon: (self iconNamed: #stop).
	resetButton icon: (self iconNamed: #smallUpdate).
	restartButton icon: (self iconNamed: #smallUpdate).
	backButton icon: (self iconNamed: #back).
	nextButton icon: (self iconNamed: #forward).
	self updatePlayPauseButton
]

{ #category : 'layout' }
OPFsmSimulator >> refreshLayout [

	self layout: self buildLayout
]

{ #category : 'updating' }
OPFsmSimulator >> refreshTheme [

	self refreshButtonIcons.
	highlighter ifNotNil: [ :activeHighlighter | activeHighlighter refreshAfterThemeChange ]
]

{ #category : 'actions' }
OPFsmSimulator >> resetAction [

	playbackRunner stop.
	self clearHighlights.
	self updateStaleState: false.
	isStarted ifFalse: [
			recognizer stop.
			recognizer reset.
			letterPanel data: ''.
			self updateButtonStates.
			^ self ].
	self preconditions ifFalse: [ ^ self stopAction ].
	recognizer input: self inputData startingAt: (diagramController model states detect: #isInitial).
	letterPanel data: self inputData.
	self updateButtonStates
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> resetButton [
	^ resetButton
]

{ #category : 'actions' }
OPFsmSimulator >> restartAction [

	self startAction
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> restartButton [

	^ restartButton
]

{ #category : 'actions' }
OPFsmSimulator >> runAction [

	(isStarted and: [ isStale not ]) ifFalse: [ ^ self ].
	playbackRunner isRunning ifTrue: [
			playbackRunner stop.
			^ self ].
	recognizer canContinue ifFalse: [
			self updateButtonStates.
			^ self ].
	playbackRunner start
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

{ #category : 'private' }
OPFsmSimulator >> simulationWindowTitle [

	| modelName |
	modelName := diagramController ifNotNil: [ :controller | controller model ifNotNil: [ :model | model name ] ].
	(modelName isNil or: [ modelName isEmpty ]) ifTrue: [ ^ 'FSM Simulation' ].
	^ 'FSM Simulation — ' , modelName
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> staleLabel [

	^ staleLabel
]

{ #category : 'actions' }
OPFsmSimulator >> startAction [

	playbackRunner stop.
	self preconditions ifFalse: [ ^ self ].
	isStarted := true.
	self updateStaleState: false.
	self clearHighlights.
	recognizer input: self inputData startingAt: (diagramController model states detect: #isInitial).
	letterPanel data: self inputData.
	self updateButtonStates
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> startButton [
	^ startButton
]

{ #category : 'private' }
OPFsmSimulator >> stepForward [

	(isStarted and: [ isStale not ]) ifFalse: [ ^ self ].
	recognizer next.
	self updateButtonStates
]

{ #category : 'actions' }
OPFsmSimulator >> stopAction [

	playbackRunner stop.
	recognizer stop.
	recognizer reset.
	self clearHighlights.
	isStarted := false.
	self updateStaleState: false.
	letterPanel data: ''.
	self updateButtonStates
]

{ #category : 'accessing - spec fields' }
OPFsmSimulator >> stopButton [
	^ stopButton
]

{ #category : 'accessing' }
OPFsmSimulator >> uiDispatcher: aBlock [

	uiDispatcher := aBlock
]

{ #category : 'updating' }
OPFsmSimulator >> updateButtonStates [

	| isPlaying canInteract |
	isPlaying := playbackRunner isRunning.
	canInteract := isStarted and: [ isStale not ].
	input enabled: isStarted not.
	separatorInput enabled: isStarted not.
	startButton enabled: (isStarted not and: [ input text isNotEmpty ]).
	stopButton enabled: isStarted.
	backButton enabled: (canInteract and: [ isPlaying not and: [ recognizer isPathEmpty not ] ]).
	nextButton enabled: (canInteract and: [ isPlaying not and: [ recognizer canContinue ] ]).
	runButton enabled: (canInteract and: [ isPlaying or: [ recognizer canContinue ] ]).
	self updatePlayPauseButton
]

{ #category : 'updating' }
OPFsmSimulator >> updatePlayPauseButton [

	playbackRunner isRunning
		ifTrue: [
				runButton
					label: 'Pause';
					icon: (self iconNamed: #testYellow);
					help: 'Pause simulation' ]
		ifFalse: [
				runButton
					label: 'Play';
					icon: (self iconNamed: #smallPrintIt);
					help: 'Play simulation continuously' ]
]

{ #category : 'updating' }
OPFsmSimulator >> updateStaleState: aBoolean [

	isStale = aBoolean ifTrue: [ ^ self ].
	isStale := aBoolean.
	self
		updateButtonStates;
		refreshLayout
]

{ #category : 'updating' }
OPFsmSimulator >> updateWindowTitle [

	self withWindowDo: [ :activeWindow | activeWindow title: self simulationWindowTitle ]
]

{ #category : 'events' }
OPFsmSimulator >> watchRecognizer: aRecognizer [

	aRecognizer
		when: OPFsmRecognizerEvent
		do: [ :ann |
				(ann isKindOf: OPFsmRecognizerFailure) not & ann place isState ifTrue: [
					self letterPanel changeBoxAt: aRecognizer inputPosition - 1 to: #success ].
				ann place isTransition ifTrue: [ self letterPanel changeBoxAt: aRecognizer inputPosition - 1 to: #processed ].
				self updateButtonStates ]
		for: self.
	aRecognizer
		when: OPFsmRecognizerSuccess
		do: [ :ann | self highlighter highlightStrokeOfModel: ann place color: [ :theme | theme successColor ] ]
		for: self.
	aRecognizer
		when: OPFsmRecognizerFailure
		do: [ :ann |
				self highlighter highlightStrokeOfModel: ann place color: [ :theme | theme errorColor ].
				self letterPanel changeBoxAt: aRecognizer inputPosition - 1 to: #failure ]
		for: self.
	aRecognizer when: OPFsmRecognizerLeave do: [ :ann | self highlighter restoreModel: ann place ] for: self.
	aRecognizer
		when: OPFsmRecognizerEnter
		do: [ :ann | self highlighter highlightStrokeOfModel: ann place color: [ :theme | theme warningColor ] ]
		for: self
]
