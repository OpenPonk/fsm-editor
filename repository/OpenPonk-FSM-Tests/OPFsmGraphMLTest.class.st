"
Verifies GraphML export, import, transition matching roundtrip, template structure, and boundary error handling for finite-state machine models.
"
Class {
	#name : 'OPFsmGraphMLTest',
	#superclass : 'TestCase',
	#instVars : [
		'graphML'
	],
	#category : 'OpenPonk-FSM-Tests-Serialization',
	#package : 'OpenPonk-FSM-Tests',
	#tag : 'Serialization'
}

{ #category : 'running' }
OPFsmGraphMLTest >> setUp [

	super setUp.
	graphML := OPFsmGraphML new
]

{ #category : 'running' }
OPFsmGraphMLTest >> tearDown [

	graphML := nil.
	super tearDown
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testExportAndImportEmptyModelAndSpecialXmlCharacters [

	| emptyModel importedEmpty specialModel initialState regularState finalState transitionComma transitionRegex exportedXml importedSpecial importedStatesByUuid importedTransitionComma importedTransitionRegex |
	emptyModel := OPFsmExamples emptyModel.
	importedEmpty := graphML import: (graphML export: emptyModel).
	self assert: importedEmpty uuid equals: emptyModel uuid.
	self assert: importedEmpty name equals: 'New StateMachine Diagram'.
	self assertEmpty: importedEmpty states.
	self assertEmpty: importedEmpty transitions.

	specialModel := OPFsm named: 'FSM & <Special> "Quotes" ''Single'''.
	initialState := OPFsmInitialState named: ''.
	regularState := OPFsmState named: 'A & B < C'.
	finalState := (OPFsmState named: 'Done "''>')
		              beFinal;
		              yourself.
	transitionComma := (initialState => regularState)
		                   name: 'a,b & <1>';
		                   yourself.
	transitionRegex := (regularState => finalState)
		                   name: 'safe';
		                   matchRegex: '^[a-z<&]+$';
		                   yourself.
	specialModel addAll: {
			initialState.
			regularState.
			finalState.
			transitionComma.
			transitionRegex }.

	exportedXml := graphML export: specialModel.
	self
		deny: (exportedXml includesSubstring: 'matchBlock')
		description: 'v2 FSM GraphML export must not embed Smalltalk matchBlock code'.
	self
		assert: (exportedXml includesSubstring: 'key="matchRegex"')
		description: 'v2 FSM GraphML export must emit matchRegex when configured'.

	importedSpecial := graphML import: exportedXml.
	self assert: importedSpecial uuid equals: specialModel uuid.
	self assert: importedSpecial name equals: 'FSM & <Special> "Quotes" ''Single'''.
	self assert: importedSpecial states size equals: 3.
	self assert: importedSpecial transitions size equals: 2.

	importedStatesByUuid := (importedSpecial states collect: [ :each | each uuid -> each ]) asDictionary.
	self assert: (importedStatesByUuid at: initialState uuid) class identicalTo: OPFsmInitialState.
	self assert: (importedStatesByUuid at: initialState uuid) name equals: ''.
	self assert: (importedStatesByUuid at: regularState uuid) name equals: 'A & B < C'.
	self
		assert: (importedStatesByUuid at: regularState uuid) isNormal
		description: 'Regular state must remain normal after GraphML import'.
	self assert: (importedStatesByUuid at: finalState uuid) name equals: 'Done "''>'.
	self assert: (importedStatesByUuid at: finalState uuid) isFinal description: 'Final state must remain final after GraphML import'.

	importedTransitionComma := importedSpecial transitions detect: [ :each | each uuid = transitionComma uuid ].
	self assert: importedTransitionComma name equals: 'a,b & <1>'.
	self assert: importedTransitionComma matchRegex isNil description: 'Default transition must not gain a matchRegex'.
	self assert: importedTransitionComma source identicalTo: (importedStatesByUuid at: initialState uuid).
	self assert: importedTransitionComma target identicalTo: (importedStatesByUuid at: regularState uuid).
	self
		assert: (importedTransitionComma matches: 'a')
		description: 'Comma-separated transition must match first branch after import'.
	self
		assert: (importedTransitionComma matches: 'b & <1>')
		description: 'Comma-separated transition must match second branch with XML characters after import'.

	importedTransitionRegex := importedSpecial transitions detect: [ :each | each uuid = transitionRegex uuid ].
	self assert: importedTransitionRegex matchRegex equals: '^[a-z<&]+$'.
	self assert: (importedTransitionRegex matches: 'a<b&c') description: 'Regex with XML characters must roundtrip cleanly'.
	self deny: (importedTransitionRegex matches: '9') description: 'Regex transition must reject non-matching input after import'
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testExportAndImportRoundtripWithDefaultAndCustomMatchBlocks [

	| originalDivisibility importedDivisibility importedOneTransition recognizer events originalDecimal decimalXml importedDecimal importedDigitTransition importedPlusTransition |
	originalDivisibility := OPFsmExamples exampleDivisibility.
	importedDivisibility := graphML import: (graphML export: originalDivisibility).
	self assert: importedDivisibility class identicalTo: OPFsm.
	self assert: importedDivisibility uuid equals: originalDivisibility uuid.
	self assert: importedDivisibility name equals: originalDivisibility name.
	self assert: importedDivisibility states size equals: 4.
	self assert: importedDivisibility transitions size equals: 7.
	self assert: (importedDivisibility states count: #isInitial) equals: 1.
	self assert: (importedDivisibility states count: #isFinal) equals: 1.
	self assert: (importedDivisibility states count: #isNormal) equals: 2.

	importedOneTransition := importedDivisibility transitions detect: [ :each | each name = '1' ].
	self assert: (importedOneTransition matches: '1') description: 'Imported default transition must match its own label'.
	self deny: (importedOneTransition matches: '0') description: 'Imported default transition must reject non-matching input'.

	recognizer := OPFsmRecognizer new.
	events := OrderedCollection new.
	recognizer when: OPFsmRecognizerEvent do: [ :event | events add: event ] for: self.
	[
		recognizer input: '11' startingAt: (importedDivisibility states detect: #isInitial).
		5 timesRepeat: [ recognizer next ].
		self assert: events last class identicalTo: OPFsmRecognizerSuccess.

		events removeAll.
		recognizer input: '10' startingAt: (importedDivisibility states detect: #isInitial).
		5 timesRepeat: [ recognizer next ].
		self assert: events last class identicalTo: OPFsmRecognizerFailure ] ensure: [ recognizer unsubscribe: self ].

	originalDecimal := OPFsmExamples exampleDecimal.
	decimalXml := graphML export: originalDecimal.
	self
		deny: (decimalXml includesSubstring: 'matchBlock')
		description: 'Exported Decimal example must use declarative matchRegex instead of matchBlock'.
	self
		assert: (decimalXml includesSubstring: '<data key="matchRegex">^[0-9]$</data>')
		description: 'Exported Decimal example must serialize digit matchRegex'.

	importedDecimal := graphML import: decimalXml.
	self assert: importedDecimal states size equals: 6.
	self assert: importedDecimal transitions size equals: 11.
	importedDigitTransition := importedDecimal transitions detect: [ :each | each name = 'd' ].
	importedPlusTransition := importedDecimal transitions detect: [ :each | each name = '+' ].
	self assert: importedDigitTransition matchRegex equals: '^[0-9]$'.
	self assert: (importedDigitTransition matches: '7') description: 'Imported regex transition must match digits'.
	self deny: (importedDigitTransition matches: 'd') description: 'Imported regex transition must use matchRegex over literal label'.
	self assert: importedPlusTransition matchRegex isNil description: 'Default transition must have nil matchRegex'.
	self assert: (importedPlusTransition matches: '+') description: 'Imported default decimal transition must match +'.
	self deny: (importedPlusTransition matches: '-') description: 'Imported default decimal transition must reject -'
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testExportPackageFallsBackToDefaultExportFileName [

	| capturedFileNames |
	capturedFileNames := OrderedCollection new.
	(OPExportFileDialog stub
		 exportBlock: Any
		 defaultFileName: Any
		 extensions: Any
		 named: Any
		 title: Any) will: [ :exportBlock :defaultFileName :extensions :filterName :dialogTitle |
		capturedFileNames add: defaultFileName ].

	OPFsmGraphML exportPackage: (OPFsm named: '   ').
	OPFsmGraphML exportPackage: OPFsm new.

	self assert: capturedFileNames asArray equals: #( 'export.graphml' 'export.graphml' )
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testExportPackagePassesGraphMLExtensionsAndTitleToExportDialog [

	| modelWithSpecialName capturedBlock capturedFileName capturedExtensions capturedFilterName capturedTitle exportedXml |
	capturedBlock := nil.
	capturedFileName := nil.
	capturedExtensions := nil.
	capturedFilterName := nil.
	capturedTitle := nil.
	modelWithSpecialName := OPFsm named: 'My / Automaton'.
	(OPExportFileDialog stub
		 exportBlock: Any
		 defaultFileName: Any
		 extensions: Any
		 named: Any
		 title: Any) will: [ :exportBlock :defaultFileName :extensions :filterName :dialogTitle |
			capturedBlock := exportBlock.
			capturedFileName := defaultFileName.
			capturedExtensions := extensions.
			capturedFilterName := filterName.
			capturedTitle := dialogTitle ].

	OPFsmGraphML exportPackage: modelWithSpecialName.

	self assert: capturedFileName equals: (FileNameSanitizer sanitize: 'My / Automaton') , '.graphml'.
	self assert: capturedExtensions equals: #( graphml xml ).
	self assert: capturedFilterName equals: 'GraphML files'.
	self assert: capturedTitle equals: 'Choose a GraphML file to export to'.
	exportedXml := capturedBlock value.
	self assert: (exportedXml includesSubstring: '<graphml') description: 'Export block must generate GraphML XML'.
	self assert: (exportedXml includesSubstring: 'My / Automaton') description: 'Export block must include model name'
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testImportErrorBoundaryCases [

	| missingGraphXml missingUuidXml invalidUuidXml missingNameXml missingNodeTypeXml duplicateNodeXml danglingEdgeXml invalidRegexXml guardedModel originalUuid |
	self should: [ graphML import: '<graphml><broken' ] raise: XMLWellFormednessException.

	missingGraphXml := '<?xml version="1.0" encoding="UTF-8"?><graphml xmlns="http://graphml.graphdrawing.org/xmlns"></graphml>'.
	self should: [ graphML import: missingGraphXml ] raise: Error.

	missingUuidXml := '<?xml version="1.0" encoding="UTF-8"?><graphml xmlns="http://graphml.graphdrawing.org/xmlns"><graph id="" edgedefault="directed"><data key="name">Bad</data></graph></graphml>'.
	self should: [ graphML import: missingUuidXml ] raise: Error.

	invalidUuidXml := '<?xml version="1.0" encoding="UTF-8"?><graphml xmlns="http://graphml.graphdrawing.org/xmlns"><graph id="not-a-uuid" edgedefault="directed"><data key="name">Bad</data></graph></graphml>'.
	self should: [ graphML import: invalidUuidXml ] raise: Error.

	missingNameXml := String streamContents: [ :stream |
			                  stream nextPutAll: '<?xml version="1.0" encoding="UTF-8"?>'.
			                  stream nextPutAll: '<graphml xmlns="http://graphml.graphdrawing.org/xmlns">'.
			                  stream nextPutAll: '<graph id="'.
			                  stream nextPutAll: UUID new asString.
			                  stream nextPutAll: '" edgedefault="directed"></graph></graphml>' ].
	self should: [ graphML import: missingNameXml ] raise: KeyNotFound.

	missingNodeTypeXml := String streamContents: [ :stream |
			                      stream nextPutAll: '<?xml version="1.0" encoding="UTF-8"?>'.
			                      stream nextPutAll: '<graphml xmlns="http://graphml.graphdrawing.org/xmlns">'.
			                      stream nextPutAll: '<graph id="'.
			                      stream nextPutAll: UUID new asString.
			                      stream nextPutAll: '" edgedefault="directed"><data key="name">FSM</data>'.
			                      stream nextPutAll: '<node id="'.
			                      stream nextPutAll: UUID new asString.
			                      stream nextPutAll: '"><data key="name">S1</data></node></graph></graphml>' ].
	self should: [ graphML import: missingNodeTypeXml ] raise: KeyNotFound.

	duplicateNodeXml := String streamContents: [ :stream |
			                    | duplicateId |
			                    duplicateId := UUID new asString.
			                    stream nextPutAll: '<?xml version="1.0" encoding="UTF-8"?>'.
			                    stream nextPutAll: '<graphml xmlns="http://graphml.graphdrawing.org/xmlns">'.
			                    stream nextPutAll: '<graph id="'.
			                    stream nextPutAll: UUID new asString.
			                    stream nextPutAll: '" edgedefault="directed"><data key="name">Dup</data>'.
			                    stream nextPutAll: '<node id="'.
			                    stream nextPutAll: duplicateId.
			                    stream nextPutAll: '"><data key="name">S1</data><data key="node-type">regular</data></node>'.
			                    stream nextPutAll: '<node id="'.
			                    stream nextPutAll: duplicateId.
			                    stream nextPutAll:
				                    '"><data key="name">S2</data><data key="node-type">regular</data></node></graph></graphml>' ].
	self should: [ graphML import: duplicateNodeXml ] raise: Error.

	danglingEdgeXml := String streamContents: [ :stream |
			                   | nodeId |
			                   nodeId := UUID new asString.
			                   stream nextPutAll: '<?xml version="1.0" encoding="UTF-8"?>'.
			                   stream nextPutAll: '<graphml xmlns="http://graphml.graphdrawing.org/xmlns">'.
			                   stream nextPutAll: '<graph id="'.
			                   stream nextPutAll: UUID new asString.
			                   stream nextPutAll: '" edgedefault="directed"><data key="name">Broken</data>'.
			                   stream nextPutAll: '<node id="'.
			                   stream nextPutAll: nodeId.
			                   stream nextPutAll: '"><data key="name">Leaked</data><data key="node-type">regular</data></node>'.
			                   stream nextPutAll: '<edge id="'.
			                   stream nextPutAll: UUID new asString.
			                   stream nextPutAll: '" source="'.
			                   stream nextPutAll: nodeId.
			                   stream nextPutAll: '" target="'.
			                   stream nextPutAll: UUID new asString.
			                   stream nextPutAll: '"><data key="name">a</data></edge></graph></graphml>' ].
	self should: [ graphML import: danglingEdgeXml ] raise: KeyNotFound.

	invalidRegexXml := String streamContents: [ :stream |
			                   | nodeId |
			                   nodeId := UUID new asString.
			                   stream nextPutAll: '<?xml version="1.0" encoding="UTF-8"?>'.
			                   stream nextPutAll: '<graphml xmlns="http://graphml.graphdrawing.org/xmlns">'.
			                   stream nextPutAll: '<graph id="'.
			                   stream nextPutAll: UUID new asString.
			                   stream nextPutAll: '" edgedefault="directed"><data key="name">BadRegex</data>'.
			                   stream nextPutAll: '<node id="'.
			                   stream nextPutAll: nodeId.
			                   stream nextPutAll: '"><data key="name">S1</data><data key="node-type">regular</data></node>'.
			                   stream nextPutAll: '<edge id="'.
			                   stream nextPutAll: UUID new asString.
			                   stream nextPutAll: '" source="'.
			                   stream nextPutAll: nodeId.
			                   stream nextPutAll: '" target="'.
			                   stream nextPutAll: nodeId.
			                   stream nextPutAll: '"><data key="name">a</data><data key="matchRegex">[</data></edge></graph></graphml>' ].
	self should: [ graphML import: invalidRegexXml ] raise: RegexSyntaxError.

	guardedModel := OPFsm named: 'Protected'.
	guardedModel add: (OPFsmState named: 'KeepMe').
	originalUuid := guardedModel uuid.
	self should: [ graphML import: danglingEdgeXml into: guardedModel ] raise: KeyNotFound.
	self assert: guardedModel uuid equals: originalUuid.
	self assert: guardedModel name equals: 'Protected'.
	self assert: (guardedModel states collect: #name as: Array) equals: #( 'KeepMe' )
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testImportIntoSecondModelInSameProjectPreservesBothModelsOnOppSaveAndReload [

	| modelA modelB project memoryOppFile projectController reloadedProject |
	modelA := OPFsmExamples exampleDivisibility.
	modelB := OPFsm named: 'Model B'.
	project := OPProject named: 'MultiModelFsm'.
	project addModel: modelA.
	project addDiagram: (OPOpenPonkDiagram forModelElement: modelA).
	project addModel: modelB.
	project addDiagram: (OPOpenPonkDiagram forModelElement: modelB).

	graphML import: (graphML export: modelA) into: modelB.
	modelB name: 'Model B (edited)'.
	modelB add: (OPFsmState named: 'ExtraState').

	self deny: modelA uuid equals: modelB uuid.
	memoryOppFile := FileSystem memory root / 'fsm-two-models-test.opp'.
	[
		projectController := OPProjectController forProject: project.
		projectController saveProjectTo: memoryOppFile.
		reloadedProject := OPProjectController fromFile: memoryOppFile.
		self assert: reloadedProject models size equals: 2.
		self assertCollection: (reloadedProject models collect: [ :each | each name -> each states size ]) hasSameElements: {
				('Divisibility By Three' -> 4).
				('Model B (edited)' -> 5) } ] ensure: [ memoryOppFile ensureDelete ]
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testImportIntoTargetModelFromMemoryFile [

	| sourceModel xmlString memoryFile targetModel originalTargetUuid replacedEvents returnedModel sourceElementUuids targetElementUuids |
	sourceModel := OPFsmExamples exampleDivisibility.
	xmlString := graphML export: sourceModel.
	memoryFile := FileSystem memory root / 'fsm-divisibility-import.graphml'.
	memoryFile writeStreamDo: [ :stream | stream nextPutAll: xmlString ].

	targetModel := OPFsmExamples exampleDecimal.
	originalTargetUuid := targetModel uuid.
	replacedEvents := OrderedCollection new.
	targetModel announcer when: OPModelContentReplaced do: [ :event | replacedEvents add: event ] for: self.
	returnedModel := [ graphML import: memoryFile into: targetModel ] ensure: [ targetModel unsubscribe: self ].

	self assert: returnedModel identicalTo: targetModel.
	self assert: targetModel uuid equals: originalTargetUuid.
	self deny: targetModel uuid equals: sourceModel uuid.
	self assert: targetModel name equals: sourceModel name.
	self assert: targetModel states size equals: 4.
	self assert: (targetModel states count: #isInitial) equals: 1.
	self assert: targetModel transitions size equals: 7.
	self assertCollection: (targetModel states collect: #name) hasSameElements: (sourceModel states collect: #name).
	sourceElementUuids := sourceModel elements collect: #uuid.
	targetElementUuids := targetModel elements collect: #uuid.
	self denyCollection: targetElementUuids includesAny: sourceElementUuids.
	self assert: replacedEvents size equals: 1.
	self assert: replacedEvents first model identicalTo: targetModel
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testImportLegacyMatchBlockTranslatesRegexAndBlocksCodeExecution [

	| legacyXml notifications importedViaSerializer transitionsByName |
	legacyXml := String streamContents: [ :stream |
			             stream nextPutAll: '<?xml version="1.0" encoding="UTF-8"?>'.
			             stream nextPutAll: '<graphml xmlns="http://graphml.graphdrawing.org/xmlns">'.
			             stream nextPutAll: '<graph id="11111111-1111-1111-1111-111111111111" edgedefault="directed">'.
			             stream nextPutAll: '<data key="name">Legacy FSM</data>'.
			             stream nextPutAll:
				             '<node id="22222222-2222-2222-2222-222222222222"><data key="name">S1</data><data key="node-type">regular</data></node>'.
			             stream nextPutAll:
				             '<edge id="33333333-3333-3333-3333-333333333333" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">a,b</data>'.
			             stream nextPutAll:
				             '<data key="matchBlock">[ :aValue | (self name splitOn: '','') includes: aValue asString ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="44444444-4444-4444-4444-444444444444" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">d</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :aValue | ''^[0-9]$'' asRegex matches: aValue ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="55555555-5555-5555-5555-555555555555" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">hex</data>'.
			             stream nextPutAll:
				             '<data key="matchBlock">[ :input | ''^[a-f]+$'' asRegex matches: input asString ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="55555555-5555-5555-5555-555555555556" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">blank</data>'.
			             stream nextPutAll: '<data key="matchBlock">   </data></edge>'.
			             stream nextPutAll:
				             '<edge id="66666666-6666-6666-6666-666666666666" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">payload</data>'.
			             stream nextPutAll: '<data key="matchBlock">self name: ''RCE_EXECUTED''. [ :v | true ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="77777777-7777-7777-7777-777777777777" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">custom</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :value | value &lt; ''z'' ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="88888888-8888-8888-8888-888888888881" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">syntaxErr</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :a | +++</data></edge>'.
			             stream nextPutAll:
				             '<edge id="88888888-8888-8888-8888-888888888882" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">nearDefault1</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :a | (self name splitOn: '';'') includes: a ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="88888888-8888-8888-8888-888888888883" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">nearDefault2</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :a | (other name splitOn: '','') includes: a ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="88888888-8888-8888-8888-888888888884" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">nearDefault3</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :a | (self foo: '','') includes: a ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="88888888-8888-8888-8888-888888888885" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">nearRegex1</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :a | 123 asRegex matches: a ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="88888888-8888-8888-8888-888888888886" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">nearRegex2</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :a | ''^[0-9]$'' matches: a ]</data></edge>'.
			             stream nextPutAll:
				             '<edge id="88888888-8888-8888-8888-888888888887" source="22222222-2222-2222-2222-222222222222" target="22222222-2222-2222-2222-222222222222">'.
			             stream nextPutAll: '<data key="name">nearRegex3</data>'.
			             stream nextPutAll: '<data key="matchBlock">[ :a | ''^[0-9]$'' asRegex matches: other ]</data></edge>'.
			             stream nextPutAll: '</graph></graphml>' ].

	notifications := OrderedCollection new.
	importedViaSerializer := [ OPFsmModelSerializer new materializeModelFromString: legacyXml ]
		                         on: InformativeNotification
		                         do: [ :notification |
				                         notifications add: notification messageText.
				                         notification resume ].

	transitionsByName := (importedViaSerializer transitions collect: [ :each | each name -> each ]) asDictionary.
	self assert: (transitionsByName includesKey: 'payload') description: 'Malicious matchBlock payload must never be executed'.
	self deny: (transitionsByName includesKey: 'RCE_EXECUTED') description: 'RCE side effect must not occur on serializer load'.
	self assert: (transitionsByName at: 'a,b') matchRegex isNil description: 'Legacy default matchBlock must keep nil matchRegex'.
	self assert: ((transitionsByName at: 'a,b') matches: 'b') description: 'Legacy default matchBlock must keep comma-split matching'.
	self assert: (transitionsByName at: 'blank') matchRegex isNil description: 'Blank legacy matchBlock must keep default matcher'.

	self assert: (transitionsByName at: 'd') matchRegex equals: '^[0-9]$'.
	self assert: ((transitionsByName at: 'd') matches: '8') description: 'Translated legacy regex must match digits'.
	self deny: ((transitionsByName at: 'd') matches: 'd') description: 'Translated legacy regex must reject literal label'.

	self assert: (transitionsByName at: 'hex') matchRegex equals: '^[a-f]+$'.
	self assert: ((transitionsByName at: 'hex') matches: 'cafe') description: 'Translated asString regex must match hex'.

	#( 'payload' 'custom' 'syntaxErr' 'nearDefault1' 'nearDefault2' 'nearDefault3' 'nearRegex1' 'nearRegex2' 'nearRegex3' ) do: [
			:eachName |
			| transition |
			transition := transitionsByName at: eachName.
			self assert: transition matchRegex isNil description: 'Unsupported legacy matchBlock must fall back to default matcher'.
			self assert: (transition matches: eachName) description: 'Fallback matcher must match transition name' ].
	self deny: ((transitionsByName at: 'payload') matches: 'anything') description: 'Fallback matcher must not run payload block'.
	self assert: notifications size equals: 9
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testImportToModelInEditorUsesGraphMLFilterAndUpdatesEditor [

	| sourceModel memoryFile invalidFile targetModel originalTargetUuid project openDiagram closedDiagram projectController diagramController createNoteCommand closedNoteElement mockOpenDialog capturedTitle capturedExtensions capturedFilterName capturedOkAction openCalled mockProjectTree mockWorkbench mockEditor refreshedAll capturedNotifications confirmAnswers abortMessages oldState |
	sourceModel := OPFsmExamples exampleDivisibility.
	memoryFile := FileSystem memory root / 'fsm-import-dialog.graphml'.
	memoryFile writeStreamDo: [ :stream | stream nextPutAll: (graphML export: sourceModel) ].
	invalidFile := FileSystem memory root / 'fsm-import-broken.graphml'.
	invalidFile writeStreamDo: [ :stream | stream nextPutAll: '<graphml><broken' ].

	targetModel := OPFsm named: 'Initial FSM'.
	originalTargetUuid := targetModel uuid.
	project := OPProject named: 'FsmImportEditorTest'.
	project addModel: targetModel.
	openDiagram := OPOpenPonkDiagram forModelElement: targetModel.
	closedDiagram := OPOpenPonkDiagram forModelElement: targetModel.
	project addDiagram: openDiagram.
	project addDiagram: closedDiagram.
	projectController := OPProjectController forProject: project.
	diagramController := OPFsmController new.
	projectController addDiagramController: diagramController.
	diagramController model: targetModel.
	diagramController diagramElement: openDiagram.
	diagramController canvasPresenter: (OPHeadlessCanvasPresenter new
			 canvas: RSCanvas new;
			 yourself).

	capturedTitle := nil.
	capturedExtensions := nil.
	capturedFilterName := nil.
	capturedOkAction := nil.
	openCalled := false.
	capturedNotifications := OrderedCollection new.
	confirmAnswers := OrderedCollection new.
	abortMessages := OrderedCollection new.
	mockOpenDialog := Mock new.
	(StOpenFilePresenter stub newApplication: Any) willReturn: mockOpenDialog.
	(mockOpenDialog stub title: Any) will: [ :dialogTitle | capturedTitle := dialogTitle ].
	(mockOpenDialog stub extensions: Any named: Any) will: [ :extensions :filterName |
			capturedExtensions := extensions.
			capturedFilterName := filterName ].
	(mockOpenDialog stub okAction: Any) will: [ :actionBlock | capturedOkAction := actionBlock ].
	mockOpenDialog stub open will: [ openCalled := true ].
	(UIManager default stub confirm: Any label: Any) will: [ :question :label | confirmAnswers removeFirst ].
	(UIManager default stub abort: Any) will: [ :message | abortMessages add: message ].

	refreshedAll := 0.
	mockProjectTree := Mock new.
	mockProjectTree stub refresh will: [ refreshedAll := refreshedAll + 1 ].
	mockWorkbench := Mock new.
	mockWorkbench stub projectTree willReturn: mockProjectTree.
	mockEditor := Mock new.
	mockEditor stub workbench willReturn: mockWorkbench.
	mockEditor stub diagramController willReturn: diagramController.

	OPFsmGraphML importToModel: targetModel inEditor: mockEditor.

	self assert: openCalled description: 'importToModel:inEditor: must open the file dialog'.
	self assert: capturedTitle equals: 'Choose a GraphML file to import from'.
	self assert: capturedExtensions equals: #( graphml xml ).
	self assert: capturedFilterName equals: 'GraphML files'.

	"1. Empty model imports immediately without confirmation and clears undoManager"
	[ capturedOkAction value: memoryFile ]
		on: InformativeNotification
		do: [ :notification |
				capturedNotifications add: notification messageText.
				notification resume ].
	self assertCollection: capturedNotifications hasSameElements: { ('Imported from ' , memoryFile fullName) }.
	self assert: targetModel uuid equals: originalTargetUuid.
	self assert: targetModel name equals: sourceModel name.
	self assert: targetModel states size equals: 4.
	self assert: targetModel transitions size equals: 7.
	self assert: diagramController controllers size equals: 11.
	self deny: projectController undoManager canUndo description: 'Import must clear undo history after initial layout'.
	self assert: refreshedAll equals: 1.

	"Add a Note to both diagrams and an element shape to the closed diagram"
	createNoteCommand := OPCreateNodeCommand
		                     controllerClass: OPNoteController
		                     parentModel: targetModel
		                     diagramController: diagramController
		                     position: 40 @ 40.
	projectController undoManager inTransactionLabeled: 'Add note' do: [ projectController undoManager execute: createNoteCommand ].
	self assert: projectController undoManager canUndo description: 'Adding note must populate undo stack before replacement'.
	oldState := targetModel states detect: [ :each | each name = '%3=0' ].
	OPFsmStateShape in: closedDiagram forModelElement: oldState.
	closedNoteElement := OPNote new.
	closedNoteElement owningElement: closedDiagram.

	"2. Non-empty model with cancelled confirmation leaves model and diagrams untouched"
	confirmAnswers add: false.
	capturedOkAction value: ((FileSystem memory root / 'fsm-decimal-cancel.graphml')
			 writeStreamDo: [ :stream | stream nextPutAll: (graphML export: OPFsmExamples exampleDecimal) ];
			 yourself).
	self assert: targetModel name equals: sourceModel name.
	self assert: targetModel states size equals: 4.
	self assert: diagramController controllers size equals: 12.
	self assert: projectController undoManager canUndo description: 'Cancelled import must leave undo history intact'.

	"3. Invalid file aborts cleanly without confirmation and leaves model untouched"
	capturedOkAction value: invalidFile.
	self assert: abortMessages size equals: 1.
	self
		assert: (abortMessages first includesSubstring: 'Failed to import GraphML')
		description: 'Abort message must explain GraphML import failure'.
	self assert: targetModel states size equals: 4.

	"4. Non-empty model with confirmed replacement cleans old shapes/ViewModels, preserves OPNote, and clears undo"
	confirmAnswers add: true.
	[
		capturedOkAction value: ((FileSystem memory root / 'fsm-decimal-confirm.graphml')
				 writeStreamDo: [ :stream | stream nextPutAll: (graphML export: OPFsmExamples exampleDecimal) ];
				 yourself) ]
		on: InformativeNotification
		do: [ :notification | notification resume ].
	self assert: targetModel uuid equals: originalTargetUuid.
	self assert: targetModel name equals: 'Decimal number'.
	self assert: targetModel states size equals: 6.
	self assert: (targetModel states count: #isInitial) equals: 1.
	self assert: targetModel transitions size equals: 11.
	self assert: diagramController controllers size equals: 18.
	self
		deny: (projectController viewModelRegistry hasViewModelFor: oldState)
		description: 'Stale ViewModel for replaced state must be removed'.
	self assert: closedDiagram ownedElements size equals: 1.
	self assert: closedDiagram ownedElements first identicalTo: closedNoteElement.
	self deny: projectController undoManager canUndo description: 'Confirmed replacement must clear undo history'.

	"5. Direct updateModelAfterImport: entry point refreshes and keeps diagram in sync"
	OPFsmGraphML updateModelAfterImport: mockEditor.
	self assert: diagramController controllers size equals: 18.
	self assert: refreshedAll equals: 3
]

{ #category : 'tests' }
OPFsmGraphMLTest >> testNodeForTypeAndTemplate [

	| initialNode finalNode regularNode fallbackNode templateDocument |
	initialNode := graphML nodeForType: #initial.
	finalNode := graphML nodeForType: #final.
	regularNode := graphML nodeForType: #regular.
	fallbackNode := graphML nodeForType: #unknown.

	self assert: initialNode class identicalTo: OPFsmInitialState.
	self assert: finalNode class identicalTo: OPFsmState.
	self assert: finalNode isFinal description: 'Final node type must return a final state'.
	self assert: regularNode class identicalTo: OPFsmState.
	self assert: regularNode isNormal description: 'Regular node type must return a normal state'.
	self assert: fallbackNode class identicalTo: OPFsmState.
	self assert: fallbackNode isNormal description: 'Unknown node type must fall back to a normal state'.

	templateDocument := XMLDOMParser parse: graphML template.
	self assert: templateDocument root name equals: 'graphml'
]
