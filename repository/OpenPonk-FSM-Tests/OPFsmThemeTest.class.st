"
Tests light and dark diagram theme rendering, live theme switching, selection preservation, adornment refresh, and simulator highlight adaptation for FSM diagrams.
"
Class {
	#name : 'OPFsmThemeTest',
	#superclass : 'TestCase',
	#instVars : [
		'existingWindows'
	],
	#category : 'OpenPonk-FSM-Tests-DiagramElements',
	#package : 'OpenPonk-FSM-Tests',
	#tag : 'DiagramElements'
}

{ #category : 'helpers' }
OPFsmThemeTest >> adornmentIconsFor: aShape in: aCanvas [

	^ aCanvas shapes select: [ :each | each model == aShape and: [ each class ~= RSBox ] ]
]

{ #category : 'helpers' }
OPFsmThemeTest >> assertAdornmentIcons: adornmentIcons haveInkColor: expectedColor [

	self assert: adornmentIcons size equals: 2.
	self assert: (adornmentIcons detect: [ :each | each class = RSCircle ]) borderColor equals: expectedColor.
	self assert: (adornmentIcons detect: [ :each | each class = RSSVGPath ]) color equals: expectedColor
]

{ #category : 'running' }
OPFsmThemeTest >> setUp [

	super setUp.
	existingWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet
]

{ #category : 'running' }
OPFsmThemeTest >> tearDown [

	| currentWindows |
	existingWindows ifNotNil: [
			currentWindows := (self currentWorld submorphs select: [ :eachMorph | eachMorph isSystemWindow ]) asIdentitySet.
			(currentWindows difference: existingWindows) do: #delete.
			existingWindows := nil ].
	super tearDown
]

{ #category : 'tests' }
OPFsmThemeTest >> testShapesAndTransitionsRenderAndSwitchThemeLiveIncludingSelection [

	| lightTheme darkTheme canvas diagram initialModel regularModel finalModel transitionModel loopModel initialShape regularShape finalShape transitionShape loopShape initialSelectable finalSelectable transitionSelectable unrenderedState unrenderedTransition |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	canvas := RSCanvas new.
	canvas @ OPRSSelectableCanvas.
	diagram := OPOpenPonkDiagram new.
	diagram canvas: canvas.

	initialModel := OPFsmInitialState named: 'Start'.
	regularModel := OPFsmState named: (String cr join: #( 'Idle' 'State' )).
	finalModel := (OPFsmState named: 'Done')
		              beFinal;
		              yourself.
	transitionModel := OPFsmTransition from: initialModel to: finalModel.
	transitionModel name: 'go'.
	loopModel := OPFsmTransition from: finalModel to: finalModel.
	loopModel name: 'stay'.

	initialShape := (OPFsmInitialStateShape in: diagram)
		                modelElement: initialModel;
		                yourself.
	regularShape := (OPFsmStateShape in: diagram)
		                modelElement: regularModel;
		                yourself.
	finalShape := (OPFsmStateShape in: diagram)
		              modelElement: finalModel;
		              yourself.
	transitionShape := (OPFsmTransitionShape in: diagram)
		                   modelElement: transitionModel;
		                   source: initialShape;
		                   target: finalShape;
		                   yourself.
	loopShape := (OPFsmTransitionShape in: diagram)
		             modelElement: loopModel;
		             source: finalShape;
		             target: finalShape;
		             yourself.

	unrenderedState := OPFsmStateShape forModelElement: (OPFsmState named: 'Unrendered').
	unrenderedState updateRenderFromTheme.
	unrenderedTransition := OPFsmTransitionShape forModelElement: transitionModel.
	unrenderedTransition updateRenderFromTheme.
	initialSelectable := nil.
	finalSelectable := nil.
	transitionSelectable := nil.

	OPDiagramTheme use: lightTheme during: [
			initialShape renderIn: canvas.
			regularShape renderIn: canvas.
			finalShape renderIn: canvas.
			transitionShape renderIn: canvas.
			loopShape renderIn: canvas.

			self assert: initialShape roassalShape color equals: lightTheme inkColor.
			self assert: regularShape roassalShape color equals: lightTheme surfaceColor.
			self assert: regularShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: regularShape attachedShapes first children first color equals: lightTheme textColor.
			self assert: regularShape attachedShapes first children second color equals: lightTheme textColor.
			self assert: regularShape attachedShapes second borderColor equals: Color transparent.

			self assert: finalShape roassalShape color equals: lightTheme surfaceColor.
			self assert: finalShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: finalShape attachedShapes second borderColor equals: lightTheme inkColor.

			self assert: transitionShape roassalShape color equals: lightTheme inkColor.
			self assert: transitionShape roassalShape markerEnd shape paint equals: lightTheme inkColor.
			self assert: transitionShape ownedElements first roassalShape color equals: lightTheme textColor.
			self assert: loopShape roassalShape color equals: lightTheme inkColor.
			self assert: loopShape roassalShape markerEnd shape paint equals: lightTheme inkColor.

			initialSelectable := initialShape roassalShape propertyAt: OPRSSelectable.
			finalSelectable := finalShape roassalShape propertyAt: OPRSSelectable.
			transitionSelectable := transitionShape roassalShape propertyAt: OPRSSelectable.
			initialSelectable announceHighlight: initialShape roassalShape source: canvas.
			finalSelectable announceHighlight: finalShape roassalShape source: canvas.
			transitionSelectable announceHighlight: transitionShape roassalShape source: canvas ].

	OPDiagramTheme use: darkTheme during: [
			diagram updateRenderFromTheme.

			self assert: regularShape roassalShape color equals: darkTheme surfaceColor.
			self assert: regularShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: regularShape attachedShapes first children first color equals: darkTheme textColor.
			self assert: regularShape attachedShapes first children second color equals: darkTheme textColor.
			self assert: regularShape attachedShapes second borderColor equals: Color transparent.

			self assert: initialShape roassalShape color equals: darkTheme selectionColor.
			self assert: finalShape roassalShape color equals: darkTheme surfaceColor.
			self assert: finalShape roassalShape borderColor equals: darkTheme selectionColor.
			self assert: finalShape attachedShapes first children first color equals: darkTheme textColor.
			self assert: finalShape attachedShapes second borderColor equals: darkTheme inkColor.

			self assert: transitionShape roassalShape color equals: darkTheme selectionColor.
			self assert: transitionShape roassalShape markerEnd shape paint equals: darkTheme selectionColor.
			self assert: transitionShape ownedElements first roassalShape color equals: darkTheme textColor.
			self assert: loopShape roassalShape color equals: darkTheme inkColor.
			self assert: loopShape roassalShape markerEnd shape paint equals: darkTheme inkColor.

			initialSelectable announceUnHightlight: initialShape roassalShape source: canvas.
			finalSelectable announceUnHightlight: finalShape roassalShape source: canvas.
			transitionSelectable announceUnHightlight: transitionShape roassalShape source: canvas.

			self assert: initialShape roassalShape color equals: darkTheme inkColor.
			self assert: finalShape roassalShape borderColor equals: darkTheme inkColor.
			self assert: transitionShape roassalShape color equals: darkTheme inkColor.
			self assert: transitionShape roassalShape markerEnd shape paint equals: darkTheme inkColor ].

	OPDiagramTheme use: lightTheme during: [
			diagram updateRenderFromTheme.
			self assert: initialShape roassalShape color equals: lightTheme inkColor.
			self assert: regularShape roassalShape color equals: lightTheme surfaceColor.
			self assert: regularShape roassalShape borderColor equals: lightTheme inkColor.
			self assert: finalShape attachedShapes second borderColor equals: lightTheme inkColor.
			self assert: transitionShape roassalShape color equals: lightTheme inkColor.
			self assert: transitionShape ownedElements first roassalShape color equals: lightTheme textColor ]
]

{ #category : 'tests' }
OPFsmThemeTest >> testSimulatorHighlightsUseDiagramThemeAndRefreshOnThemeChange [

	| lightTheme darkTheme fsmModel project projectController diagramController zeroState zeroShape simulator window |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	fsmModel := OPFsmExamples exampleDivisibility.
	project := OPProject named: 'FSM Simulator Theme Test'.
	project addModel: fsmModel.
	projectController := OPProjectController forProject: project.
	diagramController := OPFsmController new.
	projectController addDiagramController: diagramController.
	diagramController canvasPresenter: OPHeadlessCanvasPresenter new.
	diagramController diagramElement: (OPOpenPonkDiagram forModelElement: fsmModel).
	diagramController model: fsmModel.
	diagramController showAllElements.
	zeroState := fsmModel states detect: [ :eachState | eachState name = '%3=0' ].
	zeroShape := diagramController roassalShapeForModel: zeroState.

	simulator := OPFsmSimulator newApplication: OPApplication current.
	simulator instVarNamed: #diagramController put: diagramController.
	window := simulator open.
	[
		OPDiagramTheme use: darkTheme during: [
				diagramController diagramElement updateRenderFromTheme.
				simulator input text: '1, 1'.
				simulator startAction.
				self assert: zeroShape borderColor equals: darkTheme warningColor.

				5 timesRepeat: [ simulator nextAction ].
				self assert: zeroShape borderColor equals: darkTheme successColor ].

		OPDiagramTheme use: lightTheme during: [
				OPDiagramTheme announceThemeChanged.
				self assert: zeroShape borderColor equals: lightTheme successColor ].

		OPDiagramTheme use: darkTheme during: [
				simulator stopAction.
				simulator input text: '9'.
				simulator startAction.
				simulator nextAction.
				self assert: zeroShape borderColor equals: darkTheme errorColor ].

		diagramController diagramElement: OPNoShape instance.
		OPDiagramTheme use: lightTheme during: [ self assert: simulator diagramTheme equals: lightTheme ] ] ensure: [
		window isOpen ifTrue: [ window close ] ].

	self
		deny: (OPDiagramTheme announcer subscriptions subscriptions anySatisfy: [ :each | each subscriber == simulator ])
		description: 'Closing OPFsmSimulator window must unsubscribe from OPDiagramTheme announcer'
]

{ #category : 'tests' }
OPFsmThemeTest >> testSimulatorThemeSubscriptionOnUnopenedWindowIsWeak [

	| simulator unopenedWindow subscriptions subscription |
	simulator := OPFsmSimulator newApplication: OPApplication current.
	[
		unopenedWindow := simulator asWindow.
		self assert: unopenedWindow presenter identicalTo: simulator.
		subscriptions := OPDiagramTheme announcer subscriptions subscriptions select: [ :each | each subscriber == simulator ].
		self assert: subscriptions size equals: 1.
		subscription := subscriptions anyOne.
		self assert: subscription class identicalTo: WeakAnnouncementSubscription.
		self assert: subscription announcementClass identicalTo: OPThemeChanged.
		self assert: subscription subscriber identicalTo: simulator.
		self assert: subscription action class identicalTo: WeakMessageSend.
		self assert: subscription action receiver identicalTo: simulator.
		self assert: subscription action selector equals: #refreshTheme ] ensure: [ OPDiagramTheme announcer unsubscribe: simulator ]
]

{ #category : 'tests' }
OPFsmThemeTest >> testVertexAdornmentsUseDiagramThemeAndRefreshLive [

	| lightTheme darkTheme fsmModel stateModel project projectController diagramController canvas diagram stateController stateShape selectable |
	lightTheme := OPDiagramTheme light.
	darkTheme := OPDiagramTheme dark.
	fsmModel := OPFsm named: 'Adornment Theme Test'.
	stateModel := OPFsmState named: 'S1'.
	fsmModel add: stateModel.
	project := OPProject named: 'FSM Adornment Theme'.
	project addModel: fsmModel.
	projectController := OPProjectController forProject: project.
	diagramController := OPFsmController new.
	projectController addDiagramController: diagramController.
	diagramController model: fsmModel.
	diagram := OPOpenPonkDiagram forModelElement: fsmModel.
	canvas := RSCanvas new.
	canvas @ OPRSSelectableCanvas.
	diagram canvas: canvas.
	diagramController diagramElement: diagram.
	diagramController canvasPresenter: (OPHeadlessCanvasPresenter new
			 canvas: canvas;
			 yourself).
	stateShape := nil.
	selectable := nil.

	OPDiagramTheme use: lightTheme during: [
			stateController := diagramController showWithoutDependentInDiagramModel: stateModel.
			stateShape := stateController diagramElement.
			selectable := stateShape roassalShape propertyAt: OPRSSelectable.
			selectable announceHighlight: stateShape roassalShape source: canvas.
			self assertAdornmentIcons: (self adornmentIconsFor: stateShape roassalShape in: canvas) haveInkColor: lightTheme inkColor ].

	OPDiagramTheme use: darkTheme during: [
			diagram updateRenderFromTheme.
			self assertAdornmentIcons: (self adornmentIconsFor: stateShape roassalShape in: canvas) haveInkColor: darkTheme inkColor.

			selectable announceUnHightlight: stateShape roassalShape source: canvas.
			self assertEmpty: (self adornmentIconsFor: stateShape roassalShape in: canvas) ].

	OPDiagramTheme use: lightTheme during: [
			selectable announceHighlight: stateShape roassalShape source: canvas.
			self assertAdornmentIcons: (self adornmentIconsFor: stateShape roassalShape in: canvas) haveInkColor: lightTheme inkColor.
			stateShape removeRender.
			self assertEmpty: canvas shapes ]
]
