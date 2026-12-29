"
Verifies the headless finite-state machine simulator presenter, terminal panel widgets, command activation and execution, preconditions, stepping controls, and hidden element handling.
"
Class {
	#name : 'OPFsmSimulatorTest',
	#superclass : 'OPAbstractUITest',
	#instVars : [
		'project',
		'projectController',
		'diagramController',
		'model',
		'simulator',
		'existingWindows'
	],
	#category : 'OpenPonk-FSM-Tests-Simulations',
	#package : 'OpenPonk-FSM-Tests',
	#tag : 'Simulations'
}

{ #category : 'running' }
OPFsmSimulatorTest >> setUp [

	super setUp.
	existingWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
	model := OPFsmExamples exampleDivisibility.
	project := OPProject named: 'FSM Simulator Test'.
	project addModel: model.
	projectController := OPProjectController forProject: project.
	diagramController := OPFsmController new.
	projectController addDiagramController: diagramController.
	diagramController canvasPresenter: OPHeadlessCanvasPresenter new.
	diagramController diagramElement: (OPOpenPonkDiagram forModelElement: model).
	diagramController model: model.
	diagramController showAllElements.
	simulator := OPFsmSimulator newApplication: SpApplication defaultApplication.
	simulator diagramController: diagramController.
	simulator build
]

{ #category : 'running' }
OPFsmSimulatorTest >> tearDown [

	| currentWindows |
	OPSimulationRegistry default closeAll.
	simulator ifNotNil: [ simulator closed ].
	simulator := nil.
	diagramController := nil.
	projectController := nil.
	project := nil.
	model := nil.
	existingWindows ifNotNil: [
			currentWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
			(currentWindows difference: existingWindows) do: #delete.
			existingWindows := nil ].
	super tearDown
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testAsyncDeferredPlayFinishesImmediatelyWithoutEnteringStepDelayWait [

	| deferredQueue queuedSemaphore enteredDelayWait |
	deferredQueue := OrderedCollection new.
	queuedSemaphore := Semaphore new.
	enteredDelayWait := false.
	simulator uiDispatcher: [ :aBlock |
			deferredQueue addLast: aBlock.
			queuedSemaphore signal ].
	simulator playbackRunner
		delay: 5000;
		stepCycleWaiter: [ :elapsedMs :delayMs :waitSemaphore |
				enteredDelayWait := true.
				waitSemaphore waitTimeoutMilliseconds: 5000 ].
	[
		simulator input text: '0'.
		simulator startButton click.
		simulator nextButton click.
		simulator nextButton click.
		self assert: simulator recognizer canContinue description: 'One final recognition step must remain before Play'.

		simulator runButton click.
		self deny: (queuedSemaphore waitTimeoutSeconds: 2) description: 'Play must queue the final step on the UI dispatcher'.
		deferredQueue removeFirst value.
		self deny: simulator recognizer canContinue description: 'Executing the final deferred step must finish recognition'.

		self
			deny: (queuedSemaphore waitTimeoutMilliseconds: 300)
			description: 'Playback must dispatch stopped notification immediately after the final step without waiting for delay'.
		[ deferredQueue isNotEmpty ] whileTrue: [ deferredQueue removeFirst value ].

		self deny: enteredDelayWait description: 'Final step completion must not enter the step delay wait'.
		self deny: simulator playbackRunner isRunning description: 'Playback runner must stop immediately after final step'.
		self assert: simulator runButton label equals: 'Play'.
		self assert: simulator backButton isEnabled description: 'Back button must re-enable immediately after final step' ] ensure: [
		simulator playbackRunner stop ]
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testBackAfterSingleSymbolFailureRestoresButtonsAndTerminalBox [

	| zeroState zeroShape firstBox diagramTheme boxTheme |
	zeroState := model states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.
	diagramTheme := simulator diagramTheme.

	simulator input text: '9'.
	simulator startButton click.
	simulator nextButton click.
	self deny: simulator nextButton isEnabled description: 'Next button must be disabled after failure on single symbol'.
	self assert: simulator backButton isEnabled description: 'Back button must be enabled after failure on single symbol'.
	self assert: zeroShape borderColor equals: diagramTheme errorColor.

	simulator backButton click.
	self assert: simulator nextButton isEnabled description: 'Next button must be re-enabled after stepping back from failure'.
	self assert: simulator runButton isEnabled description: 'Run button must be re-enabled after stepping back from failure'.
	self deny: simulator backButton isEnabled description: 'Back button must be disabled after returning to starting state'.
	self assert: zeroShape borderColor equals: diagramTheme warningColor.
	firstBox := simulator letterPanel adapter widget submorphs first.
	boxTheme := OPDiagramTheme forUITheme: firstBox theme.
	self assert: firstBox borderColor equals: boxTheme inkColor
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testEmptyInputEpsilonAcceptanceAndRejection [

	| events decimalModel decimalProject decimalProjectController decimalDiagramController decimalSimulator decimalEvents |
	events := OrderedCollection new.
	simulator recognizer when: OPFsmRecognizerSuccess do: [ :event | events add: #success -> event place name ] for: self.
	simulator recognizer when: OPFsmRecognizerFailure do: [ :event | events add: #failure -> event place name ] for: self.

	simulator input text: ''.
	self assert: simulator startButton isEnabled description: 'Empty input must allow starting simulation'.
	simulator startAction.
	simulator nextAction.
	self assert: events asArray equals: { (#success -> '%3=0') }.

	decimalModel := OPFsmExamples exampleDecimal.
	decimalProject := OPProject named: 'FSM Decimal Epsilon Test'.
	decimalProject addModel: decimalModel.
	decimalProjectController := OPProjectController forProject: decimalProject.
	decimalDiagramController := OPFsmController new.
	decimalProjectController addDiagramController: decimalDiagramController.
	decimalDiagramController canvasPresenter: OPHeadlessCanvasPresenter new.
	decimalDiagramController diagramElement: (OPOpenPonkDiagram forModelElement: decimalModel).
	decimalDiagramController model: decimalModel.
	decimalDiagramController showAllElements.
	decimalSimulator := OPFsmSimulator newApplication: SpApplication defaultApplication.
	[
		decimalSimulator diagramController: decimalDiagramController.
		decimalSimulator build.
		decimalEvents := OrderedCollection new.
		decimalSimulator recognizer
			when: OPFsmRecognizerSuccess
			do: [ :event | decimalEvents add: #success -> event place name ]
			for: self.
		decimalSimulator recognizer
			when: OPFsmRecognizerFailure
			do: [ :event | decimalEvents add: #failure -> event place name ]
			for: self.
		decimalSimulator input text: ''.
		decimalSimulator startAction.
		decimalSimulator nextAction.
		self assert: decimalEvents asArray equals: { (#failure -> 'Z') } ] ensure: [ decimalSimulator closed ]
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testFailureMidInputDisablesNextAndRunButtons [

	| zeroState zeroShape diagramTheme firstBox boxTheme |
	zeroState := model states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.
	diagramTheme := simulator diagramTheme.

	simulator input text: '9, 0'.
	simulator startAction.
	self assert: simulator nextButton isEnabled description: 'Next button must be enabled after starting simulation'.
	self assert: simulator runButton isEnabled description: 'Run button must be enabled after starting simulation'.
	self deny: simulator backButton isEnabled description: 'Back button must be disabled at initial step'.

	simulator nextAction.
	self deny: simulator nextButton isEnabled description: 'Next button must remain disabled after mid-input failure'.
	self deny: simulator runButton isEnabled description: 'Run button must remain disabled after mid-input failure'.
	self assert: simulator backButton isEnabled description: 'Back button must be enabled after mid-input failure'.
	self assert: zeroShape borderColor equals: diagramTheme errorColor.
	firstBox := simulator letterPanel adapter widget submorphs first.
	boxTheme := OPDiagramTheme forUITheme: firstBox theme.
	self assert: firstBox borderColor equals: boxTheme errorColor
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testIdleGuardsReopenAndResetFallbackOnBrokenPreconditions [

	| initialState unattachedSimulator abortMessages openedSimulator |
	self assert: simulator staleLabel label equals: 'Model changed — restart or stop to continue'.

	"Idle action guards and queued stepForward ticks must remain harmless no-ops"
	simulator backAction.
	simulator nextAction.
	simulator runAction.
	simulator stepForward.
	simulator resetAction.
	self deny: simulator stopButton isEnabled description: 'Idle reset must keep simulator stopped'.

	unattachedSimulator := OPFsmSimulator new.
	self assert: unattachedSimulator diagramTheme equals: OPDiagramTheme current.

	"Resetting a started simulator whose initial state was deleted falls back cleanly to stopAction"
	simulator input text: '1, 1'.
	simulator startAction.
	initialState := model states detect: #isInitial.
	model remove: initialState.
	self assert: simulator isStale description: 'Removing initial state must mark started simulator stale'.
	abortMessages := OrderedCollection new.
	(UIManager default stub abort: Any) will: [ :message | abortMessages add: message ].
	[ simulator resetAction ] ensure: [ UIManager default recoverFromGHMutation ].
	self assert: abortMessages asArray equals: #( 'No initial state has been defined.' ).
	self deny: simulator stopButton isEnabled description: 'Failed preconditions on reset must stop simulator cleanly'.
	self deny: simulator isStale description: 'Reset fallback to stop must clear stale state'.

	"Calling open on an already open simulator focuses it without error"
	openedSimulator := OPFsmSimulator newApplication: OPApplication current.
	openedSimulator diagramController: diagramController.
	[
		openedSimulator open.
		self assert: openedSimulator isOpen description: 'Simulator must report open after first open'.
		openedSimulator open.
		self assert: openedSimulator isOpen description: 'Re-calling open on already open simulator must keep it open' ] ensure: [
		openedSimulator close ]
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testInitialStateAndInputReactivity [

	self assert: simulator inputLabel label equals: 'Input:'.
	self assert: simulator separatorLabel label equals: 'Separated by:'.
	self assert: simulator separatorInput text equals: ','.
	self assert: simulator input text equals: ''.
	self assert: simulator letterPanel data equals: ''.
	self assert: simulator resetButton isEnabled description: 'Reset button must be enabled initially'.
	self
		assert: simulator startButton isEnabled
		description: 'Start button must be enabled even when input is empty to allow epsilon testing'.
	self deny: simulator stopButton isEnabled description: 'Stop button must be disabled initially'.
	self deny: simulator backButton isEnabled description: 'Back button must be disabled initially'.
	self deny: simulator nextButton isEnabled description: 'Next button must be disabled initially'.
	self deny: simulator runButton isEnabled description: 'Run button must be disabled initially'.

	simulator input text: '1, 0'.
	self assert: simulator startButton isEnabled description: 'Start button must remain enabled when input is non-empty'.
	simulator input text: ''.
	self assert: simulator startButton isEnabled description: 'Start button must remain enabled when input is cleared'
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testInputDataParsingWithAndWithoutSeparator [

	simulator input text: ' 1 , , 0 , 1 '.
	simulator separatorInput text: ','.
	self assert: simulator inputData asArray equals: #( '1' '0' '1' ).

	simulator input text: 'a; b ; ;c'.
	simulator separatorInput text: ';'.
	self assert: simulator inputData asArray equals: #( 'a' 'b' 'c' ).

	simulator input text: ' 101 '.
	simulator separatorInput text: ''.
	self assert: simulator inputData asArray equals: #( '1' '0' '1' )
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testModelChangesMarkStartedSimulatorStaleWhileLayoutAndOtherModelEditsDoNot [

	| otherModel otherViewModel modelViewModel zeroState zeroShape nonModelCommand window |
	otherModel := OPFsm named: 'Other Automaton'.
	project addModel: otherModel.
	otherViewModel := projectController viewModelRegistry viewModelFor: otherModel.
	modelViewModel := projectController viewModelRegistry viewModelFor: model.
	zeroState := model states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.

	simulator diagramController: diagramController.
	window := simulator asWindow.
	[ "Idle rename updates window title without marking stale"
		projectController undoManager execute: (OPPropertyChangeCommand
				 viewModel: modelViewModel
				 selector: #name:
				 oldValue: 'Divisibility'
				 newValue: 'Renamed Divisibility').
		self assert: window title equals: 'FSM Simulation — Renamed Divisibility'.
		self deny: simulator isStale description: 'Idle simulator must not become stale on model edits'.

		simulator input text: '1, 1'.
		simulator startAction.
		simulator nextAction.
		self deny: simulator isStale description: 'Started simulator must begin fresh'.

		"Non-model command and other-model edit must not invalidate active run"
		nonModelCommand := Mock new.
		(nonModelCommand stub affectsRootModel: Any) willReturn: false.
		nonModelCommand stub execute willReturn: nil.
		projectController undoManager execute: nonModelCommand.
		projectController undoManager execute: (OPPropertyChangeCommand
				 viewModel: otherViewModel
				 selector: #name:
				 oldValue: 'Other Automaton'
				 newValue: 'Changed Other').
		self deny: simulator isStale description: 'Layout and unrelated model edits must not mark FSM simulator stale'.

		"Model edit while started stops run, clears highlights, disables stepping, and shows stale state"
		projectController undoManager execute: (OPPropertyChangeCommand
				 viewModel: modelViewModel
				 selector: #name:
				 oldValue: 'Renamed Divisibility'
				 newValue: 'Edited Divisibility').
		self assert: simulator isStale description: 'Root model edit while started must mark FSM simulator stale'.
		self assert: window title equals: 'FSM Simulation — Edited Divisibility'.
		self assert: zeroShape borderColor equals: simulator diagramTheme inkColor.
		self deny: simulator nextButton isEnabled description: 'Next must be disabled while stale'.
		self deny: simulator backButton isEnabled description: 'Back must be disabled while stale'.
		self deny: simulator runButton isEnabled description: 'Play must be disabled while stale'.
		self assert: simulator stopButton isEnabled description: 'Stop must stay enabled while stale'.
		self assert: simulator restartButton isEnabled description: 'Restart must be available while stale'.

		"Restart clears stale state and resumes cleanly from updated model"
		simulator restartButton click.
		self deny: simulator isStale description: 'Restart must clear stale state'.
		self assert: simulator nextButton isEnabled description: 'Restart must re-enable Next'.
		self assert: zeroShape borderColor equals: simulator diagramTheme warningColor.

		"Direct non-undo model replacement (e.g., GraphML import) also marks stale; Stop clears stale state"
		model announce: (OPModelContentReplaced model: model).
		self assert: simulator isStale description: 'Direct model content replacement must mark started simulator stale'.
		simulator stopButton click.
		self deny: simulator isStale description: 'Stop must clear stale state'.
		self assert: simulator input isEnabled description: 'Stop must re-enable input field' ] ensure: [
		window isOpen ifTrue: [ window close ] ]
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testOpenOnDeduplicatesWindowAndClosesOnEditorClosed [

	| workbenchAnnouncer matchingEditor otherEditor firstSimulator secondSimulator zeroState zeroShape |
	workbenchAnnouncer := Announcer new.
	matchingEditor := Mock new.
	matchingEditor stub application willReturn: OPApplication current.
	otherEditor := Object new.
	diagramController
		editor: matchingEditor;
		workbenchAnnouncer: workbenchAnnouncer.
	zeroState := model states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.

	firstSimulator := OPFsmSimulator openOn: diagramController.
	[
		secondSimulator := OPFsmSimulator openOn: diagramController.
		self assert: secondSimulator identicalTo: firstSimulator.
		self assert: firstSimulator isOpen description: 'Opened simulator must report open'.
		self assert: firstSimulator window title equals: 'FSM Simulation — Divisibility By Three'.

		firstSimulator input text: '1, 1'.
		firstSimulator startAction.
		self assert: zeroShape borderColor equals: firstSimulator diagramTheme warningColor.

		workbenchAnnouncer announce: (OPEditorClosed new
				 editor: otherEditor;
				 yourself).
		self assert: firstSimulator isOpen description: 'Closing an unrelated editor must keep FSM simulator open'.

		workbenchAnnouncer announce: (OPEditorClosed new
				 editor: matchingEditor;
				 yourself).
		self deny: firstSimulator isOpen description: 'Closing the owning editor must close FSM simulator'.
		self assert: zeroShape borderColor equals: firstSimulator diagramTheme inkColor.
		self assert: (OPSimulationRegistry default guiFor: diagramController ifAbsent: [ nil ]) identicalTo: nil ] ensure: [
			firstSimulator close.
			OPSimulationRegistry default unregister: firstSimulator ]
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testOpenSimulatorCommandActivationAndExecution [

	| activation mockWorkbench editor command openedWindows simulatorWindow |
	activation := OPFsmOpenSimulatorCommand modelMenuActivation.
	self assert: activation menuGroup identicalTo: OPModelBasicMenuGroup.
	self assert: activation menuItemOrder equals: 30.

	mockWorkbench := Mock new.
	mockWorkbench stub projectController willReturn: projectController.
	editor := (OPEditor on: OPFsmPlugin new)
		          workbench: mockWorkbench;
		          yourself.
	editor instVarNamed: #diagramController put: diagramController.
	diagramController editor: editor.

	command := OPFsmOpenSimulatorCommand new.
	command prepareFullExecutionInContext: editor.
	command execute.

	openedWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet difference:
		                 existingWindows.
	self assert: openedWindows size equals: 1.
	simulatorWindow := openedWindows anyOne.
	self assert: simulatorWindow label equals: 'FSM Simulation — Divisibility By Three'
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testPlayPauseToggleStepDelayAndStopHighlightCleanup [

	| zeroState zeroShape waitingSemaphore completedSemaphore |
	zeroState := model states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.
	simulator uiDispatcher: [ :aBlock | aBlock value ].

	self assert: simulator delayDropList selectedItem value equals: 100.
	simulator delayDropList selectItem: (simulator delayDropList items detect: [ :each | each value = 500 ]).
	self assert: simulator playbackRunner delay equals: 500.

	simulator input text: '1, 1'.
	simulator startButton click.
	self assert: simulator runButton label equals: 'Play'.
	self assert: zeroShape borderColor equals: simulator diagramTheme warningColor.

	waitingSemaphore := Semaphore new.
	simulator playbackRunner stepCycleWaiter: [ :elapsedMs :delayMs :waitSemaphore |
			waitingSemaphore signal.
			waitSemaphore waitTimeoutMilliseconds: 5000 ].
	simulator runButton click.
	self deny: (waitingSemaphore waitTimeoutSeconds: 2) description: 'Play must start background stepping'.
	self assert: simulator runButton label equals: 'Pause'.
	self deny: simulator nextButton isEnabled description: 'Next must be disabled while playing'.
	self deny: simulator backButton isEnabled description: 'Back must be disabled while playing'.

	simulator runButton click.
	self deny: simulator playbackRunner isRunning description: 'Clicking Pause must halt playback immediately'.
	self assert: simulator runButton label equals: 'Play'.
	self assert: simulator nextButton isEnabled description: 'Pausing mid-run must re-enable Next'.
	self assert: simulator backButton isEnabled description: 'Pausing after a step must enable Back'.

	completedSemaphore := Semaphore new.
	simulator playbackRunner
		stepCycleWaiter: [ :elapsedMs :delayMs :waitSemaphore |  ];
		onStopped: [ :delayMs :maxSteps |
				simulator handlePlaybackStopped.
				completedSemaphore signal ].
	simulator runButton click.
	self deny: (completedSemaphore waitTimeoutSeconds: 2) description: 'Resuming Play must run to completion'.
	self assert: zeroShape borderColor equals: simulator diagramTheme successColor.
	self assert: simulator runButton label equals: 'Play'.
	self deny: simulator runButton isEnabled description: 'Play must be disabled after completion'.

	simulator stopButton click.
	self assert: zeroShape borderColor equals: simulator diagramTheme inkColor.
	self deny: simulator recognizer canContinue description: 'Stop must stop the recognizer'.
	self assertEmpty: simulator letterPanel adapter widget submorphs
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testPreconditionsNonInteractive [

	| abortedMessages emptyProject emptyProjectController emptyModel emptyDiagramController noTransitionProject noTransitionProjectController noTransitionModel noTransitionDiagramController isolatedInitialState |
	self assert: simulator preconditions description: 'Valid divisibility model must satisfy simulator preconditions'.

	abortedMessages := OrderedCollection new.
	(UIManager default stub abort: Any) will: [ :message | abortedMessages add: message ].
	[
		emptyModel := OPFsm named: 'Empty'.
		emptyProject := OPProject named: 'Empty Project'.
		emptyProject addModel: emptyModel.
		emptyProjectController := OPProjectController forProject: emptyProject.
		emptyDiagramController := OPFsmController new.
		emptyProjectController addDiagramController: emptyDiagramController.
		emptyDiagramController model: emptyModel.
		simulator instVarNamed: #diagramController put: emptyDiagramController.
		self deny: simulator preconditions description: 'Model without initial state must fail preconditions'.
		simulator startAction.
		self deny: simulator stopButton isEnabled description: 'Failed preconditions must not start simulation'.

		noTransitionModel := OPFsm named: 'NoOutgoing'.
		isolatedInitialState := OPFsmInitialState named: 'init'.
		noTransitionModel add: isolatedInitialState.
		noTransitionProject := OPProject named: 'NoOutgoing Project'.
		noTransitionProject addModel: noTransitionModel.
		noTransitionProjectController := OPProjectController forProject: noTransitionProject.
		noTransitionDiagramController := OPFsmController new.
		noTransitionProjectController addDiagramController: noTransitionDiagramController.
		noTransitionDiagramController model: noTransitionModel.
		simulator instVarNamed: #diagramController put: noTransitionDiagramController.
		self deny: simulator preconditions description: 'Initial state without outgoing transitions must fail preconditions' ] ensure: [
		UIManager default recoverFromGHMutation ].

	self
		assert: abortedMessages asArray
		equals:
		#( 'No initial state has been defined.' 'No initial state has been defined.' 'No outgoing transitions from initial state.' )
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testSimulationIgnoresHiddenDiagramElements [

	| hiddenState zeroState zeroShape diagramTheme |
	hiddenState := model states detect: [ :eachState | eachState name = '%3=1' ].
	zeroState := model states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.
	diagramTheme := simulator diagramTheme.
	diagramController hideModelFromDiagram: hiddenState.

	simulator input text: '1, 1'.
	simulator startAction.
	self assert: zeroShape borderColor equals: diagramTheme warningColor.
	5 timesRepeat: [ simulator nextAction ].
	self assert: zeroShape borderColor equals: diagramTheme successColor.

	simulator resetAction.
	self assert: zeroShape borderColor equals: diagramTheme warningColor.
	simulator stopAction.
	self assert: zeroShape borderColor equals: diagramTheme inkColor
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testSuccessfulStepByStepSimulationResetStopAndCompletedRunAction [

	| zeroState zeroShape boxes diagramTheme boxTheme |
	zeroState := model states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.
	diagramTheme := simulator diagramTheme.

	simulator input text: '1, 1'.
	simulator startButton click.
	self deny: simulator input isEnabled description: 'Input field must be disabled during simulation'.
	self deny: simulator separatorInput isEnabled description: 'Separator field must be disabled during simulation'.
	self deny: simulator startButton isEnabled description: 'Start button must be disabled during simulation'.
	self assert: simulator stopButton isEnabled description: 'Stop button must be enabled during simulation'.
	self assert: zeroShape borderColor equals: diagramTheme warningColor.

	boxes := simulator letterPanel adapter widget submorphs.
	self assert: boxes size equals: 2.
	boxTheme := OPDiagramTheme forUITheme: boxes first theme.

	simulator nextButton click.
	self assert: boxes first borderColor equals: boxTheme warningColor.
	self assert: simulator backButton isEnabled description: 'Back button must be enabled after first step'.

	4 timesRepeat: [ simulator nextButton click ].
	self assert: zeroShape borderColor equals: diagramTheme successColor.
	self assert: boxes first borderColor equals: boxTheme successColor.
	self assert: boxes second borderColor equals: boxTheme successColor.
	self deny: simulator nextButton isEnabled description: 'Next button must be disabled after reaching success'.
	self deny: simulator runButton isEnabled description: 'Play button must be disabled after reaching success'.

	simulator runButton performAction.
	self deny: simulator nextButton isEnabled description: 'Play action on completed recognizer must keep next disabled'.
	self assert: simulator backButton isEnabled description: 'Play action on completed recognizer must keep back enabled'.
	self deny: simulator runButton isEnabled description: 'Play action on completed recognizer must keep play disabled'.

	simulator resetButton click.
	self assert: zeroShape borderColor equals: diagramTheme warningColor.
	self deny: simulator backButton isEnabled description: 'Reset must return to starting step with back disabled'.
	self assert: simulator nextButton isEnabled description: 'Reset must re-enable next'.

	simulator stopButton click.
	self assert: zeroShape borderColor equals: diagramTheme inkColor.
	self assert: simulator input isEnabled description: 'Stop action must re-enable input field'.
	self assert: simulator separatorInput isEnabled description: 'Stop action must re-enable separator field'.
	self assert: simulator startButton isEnabled description: 'Stop action must re-enable start button'.
	self deny: simulator stopButton isEnabled description: 'Stop action must disable stop button'.
	self assertEmpty: simulator letterPanel adapter widget submorphs
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testTerminalBoxMorphDarkThemeColorScheme [

	| boxMorph |
	{
		PharoLightTheme new.
		PharoDarkTheme new.
		DarkBlueTheme new } do: [ :uiTheme |
			| expectedTheme |
			expectedTheme := OPDiagramTheme forUITheme: uiTheme.
			boxMorph := OPFsmTerminalBoxMorph new.
			boxMorph stub theme willReturn: uiTheme.
			boxMorph initializeColorScheme.
			self assert: boxMorph defaultBorderColor equals: expectedTheme inkColor.

			boxMorph normal.
			self assert: boxMorph color equals: uiTheme windowColor.
			self assert: boxMorph borderColor equals: expectedTheme inkColor.

			boxMorph processed.
			self assert: boxMorph color equals: (expectedTheme adaptFillColor: Color paleOrange).
			self assert: boxMorph borderColor equals: expectedTheme warningColor.
			self
				assert: (expectedTheme contrastRatioBetween: uiTheme textColor and: boxMorph color) >= 4.5
				description: 'Processed terminal box must preserve WCAG AA text contrast'.

			boxMorph failure.
			self assert: boxMorph color equals: (expectedTheme adaptFillColor: Color paleRed).
			self assert: boxMorph borderColor equals: expectedTheme errorColor.
			self
				assert: (expectedTheme contrastRatioBetween: uiTheme textColor and: boxMorph color) >= 4.5
				description: 'Failure terminal box must preserve WCAG AA text contrast'.

			boxMorph success.
			self assert: boxMorph color equals: (expectedTheme adaptFillColor: Color paleGreen).
			self assert: boxMorph borderColor equals: expectedTheme successColor.
			self
				assert: (expectedTheme contrastRatioBetween: uiTheme textColor and: boxMorph color) >= 4.5
				description: 'Success terminal box must preserve WCAG AA text contrast' ].

	boxMorph := OPFsmTerminalBoxMorph new.
	boxMorph stub theme willReturn: PharoLightTheme new.
	boxMorph initializeColorScheme.
	boxMorph success.
	boxMorph stub theme willReturn: DarkBlueTheme new.
	boxMorph themeChanged.
	self assert: boxMorph color equals: ((OPDiagramTheme forUITheme: DarkBlueTheme new) adaptFillColor: Color paleGreen).
	self assert: boxMorph borderColor equals: (OPDiagramTheme forUITheme: DarkBlueTheme new) successColor
]

{ #category : 'tests' }
OPFsmSimulatorTest >> testTerminalPanelPresenterMorphBoxAndAnnouncements [

	| dataEvent stateEvent boxMorph boxTheme panelMorph presenter receivedDataEvents receivedStateEvents |
	dataEvent := OPFsmTerminalDataChanged data: #( 'a' 'b' ).
	self assert: dataEvent data equals: #( 'a' 'b' ).

	stateEvent := OPFsmTerminalRecognizerStateChanged at: 2 to: #processed.
	self assert: stateEvent inputPosition equals: 2.
	self assert: stateEvent inputState equals: #processed.

	boxMorph := OPFsmTerminalBoxMorph new.
	boxTheme := OPDiagramTheme forUITheme: boxMorph theme.
	self assert: boxMorph defaultBorderWidth equals: 1.
	self assert: boxMorph defaultBounds equals: (0 @ 0 corner: 25 @ 25).
	self assert: boxMorph defaultColor equals: boxMorph theme windowColor.
	boxMorph terminal: 'x'.
	self assert: boxMorph submorphs size equals: 1.
	boxMorph processed.
	self assert: boxMorph borderColor equals: boxTheme warningColor.
	boxMorph failure.
	self assert: boxMorph borderColor equals: boxTheme errorColor.
	boxMorph success.
	self assert: boxMorph borderColor equals: boxTheme successColor.
	boxMorph normal.
	self assert: boxMorph borderColor equals: boxTheme inkColor.

	panelMorph := OPFsmTerminalPanelMorph new.
	self assert: panelMorph defaultColor equals: Color transparent.
	panelMorph data: #( 'a' 'b' 'c' ).
	self assert: panelMorph submorphs size equals: 3.
	panelMorph changeBoxAt: 2 to: #processed.
	self assert: panelMorph submorphs first borderColor equals: boxTheme successColor.
	self assert: panelMorph submorphs second borderColor equals: boxTheme warningColor.
	self assert: panelMorph submorphs third borderColor equals: boxTheme inkColor.

	presenter := OPFsmTerminalPanelPresenter newApplication: SpApplication defaultApplication.
	receivedDataEvents := OrderedCollection new.
	receivedStateEvents := OrderedCollection new.
	presenter whenDataChangedDo: [ :event | receivedDataEvents add: event ] for: self.
	presenter whenRecognizerStateChangedDo: [ :event | receivedStateEvents add: event ] for: self.
	[
		presenter data: #( '1' '0' ).
		presenter changeBoxAt: 1 to: #failure.
		self assert: presenter data equals: #( '1' '0' ).
		self assert: receivedDataEvents size equals: 1.
		self assert: receivedDataEvents first data equals: #( '1' '0' ).
		self assert: receivedStateEvents size equals: 1.
		self assert: receivedStateEvents first inputPosition equals: 1.
		self assert: receivedStateEvents first inputState equals: #failure ] ensure: [ presenter announcer unsubscribe: self ]
]
