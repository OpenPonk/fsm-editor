"
Handles the import and export of FSM diagrams to and from GraphML format.
"
Class {
	#name : 'OPFsmGraphML',
	#superclass : 'Object',
	#category : 'OpenPonk-FSM-Serialization',
	#package : 'OpenPonk-FSM',
	#tag : 'Serialization'
}

{ #category : 'exporting' }
OPFsmGraphML class >> exportPackage: aModel [

	| baseName |
	baseName := aModel name.
	(baseName isNil or: [ baseName trimBoth isEmpty ]) ifTrue: [ baseName := 'export' ].
	OPExportFileDialog
		exportBlock: [ self new export: aModel ]
		defaultFileName: (FileNameSanitizer sanitize: baseName trimBoth) , '.graphml'
		extensions: #( graphml xml )
		named: 'GraphML files'
		title: 'Choose a GraphML file to export to'
]

{ #category : 'importing' }
OPFsmGraphML class >> importFile: aFile intoModel: aModel inEditor: anEditor [

	| importer parsedModel oldElements |
	importer := self new.
	parsedModel := [ importer parseModelFrom: aFile ]
		               on: Error
		               do: [ :error |
				               UIManager default abort: 'Failed to import GraphML: ' , error messageText.
				               ^ self ].
	(aModel elements isNotEmpty and: [
			 (UIManager default
				  confirm: 'Importing GraphML will replace the current model''s contents. Continue?'
				  label: 'Import from GraphML') not ]) ifTrue: [ ^ self ].
	oldElements := aModel elements copy.
	importer replaceModel: aModel withParsedModel: parsedModel.
	self updateModelAfterImport: anEditor removingViewModelsFor: oldElements.
	InformativeNotification signal: 'Imported from ' , aFile fullName
]

{ #category : 'importing' }
OPFsmGraphML class >> importToModel: aModel inEditor: anEditor [
	"Imports GraphML model data into aModel and refreshes the diagram controller and layout in anEditor."

	(StOpenFilePresenter newApplication: OPApplication current)
		title: 'Choose a GraphML file to import from';
		okAction: [ :file | self importFile: file intoModel: aModel inEditor: anEditor ];
		extensions: #( graphml xml ) named: 'GraphML files';
		open
]

{ #category : 'importing' }
OPFsmGraphML class >> updateModelAfterImport: anEditor [

	self updateModelAfterImport: anEditor removingViewModelsFor: #(  )
]

{ #category : 'importing' }
OPFsmGraphML class >> updateModelAfterImport: anEditor removingViewModelsFor: oldElements [

	| diagramController projectController activeModel openDiagrams removedElements |
	diagramController := anEditor diagramController.
	projectController := diagramController projectController.
	activeModel := diagramController model.
	openDiagrams := IdentitySet new.
	removedElements := IdentitySet withAll: oldElements.

	projectController controllers
		select: [ :eachDiagramController | eachDiagramController model == activeModel ]
		thenDo: [ :eachDiagramController |
				| staleController |
				eachDiagramController deselectAll.
				eachDiagramController diagramElement ifExists: [ :activeDiagram | openDiagrams add: activeDiagram ].
				[
					staleController := eachDiagramController controllers
						                   detect: [ :eachController | eachController diagramElement isDiagramOnly not ]
						                   ifNone: [ nil ].
					staleController isNotNil ] whileTrue: [
						staleController model ifNotNil: [ :eachModelElement | removedElements add: eachModelElement ].
						staleController removeControllerAndDiagramElement ].
				eachDiagramController updateCanvas ].

	(projectController project diagramsOf: activeModel)
		reject: [ :eachDiagram | openDiagrams includes: eachDiagram ]
		thenDo: [ :eachClosedDiagram |
				| staleElement |
				[
					staleElement := eachClosedDiagram ownedElements
						                detect: [ :eachDiagramElement | eachDiagramElement isDiagramOnly not ]
						                ifNone: [ nil ].
					staleElement isNotNil ] whileTrue: [
						staleElement modelElement ifNotNil: [ :eachModelElement | removedElements add: eachModelElement ].
						staleElement remove ] ].

	removedElements do: [ :eachRemovedElement | projectController viewModelRegistry removeViewModelFor: eachRemovedElement ].

	anEditor workbench projectTree refresh.
	diagramController showAllElements.
	diagramController layouter defaultLayout.
	projectController undoManager clear
]

{ #category : 'import' }
OPFsmGraphML >> applyLegacyMatchBlockSource: aSourceString to: anEdge [
	"Translate legacy v1 GraphML/.opp Smalltalk matchBlock snippets without compiling or evaluating code.
	OpenPonk v1 persisted OPFsmTransition>>#matchBlock as raw Smalltalk source, primarily so the built-in
	Decimal example could keep compact 'd' edge labels while matching digits via '^[0-9]$' asRegex.
	To eliminate arbitrary code execution while keeping existing saved v1 models working, inspect the source
	purely statically via OCParser: recognize only the default comma-split block and literal regex matches,
	and safely fall back to default name-based matching with a warning on any other expression."

	| trimmedSource ast |
	trimmedSource := aSourceString trimBoth.
	trimmedSource ifEmpty: [ ^ self ].
	ast := [ OCParser parseExpression: trimmedSource ]
		       on: Error
		       do: [ nil ].
	(ast isNotNil and: [ self isDefaultMatchBlockAst: ast ]) ifTrue: [ ^ self ].
	ast ifNotNil: [
			(self regexPatternFromLegacyMatchBlockAst: ast) ifNotNil: [ :regexPattern |
					anEdge matchRegex: regexPattern.
					^ self ] ].
	InformativeNotification signal: (String streamContents: [ :stream |
				 stream nextPutAll: 'Ignored unsupported custom matchBlock on transition '''.
				 stream nextPutAll: anEdge name.
				 stream nextPutAll: '''; using default name matching instead.' ])
]

{ #category : 'import' }
OPFsmGraphML >> applyMatchingFrom: edgeData to: anEdge [

	edgeData at: #matchRegex ifPresent: [ :pattern |
			pattern ifNotEmpty: [ anEdge matchRegex: pattern ].
			^ self ].
	edgeData at: #matchBlock ifPresent: [ :source | self applyLegacyMatchBlockSource: source to: anEdge ]
]

{ #category : 'export' }
OPFsmGraphML >> export: aModel [
	^ (MustacheTemplate on: self template)
		value:
			{(#dateTime -> DateAndTime now truncated).
			(#model -> aModel).
			(#states
				->
					(aModel states
						collect: [ :each | 
							Dictionary
								with: #uuid -> each uuid
								with: #name -> each name
								with: #graphmlType -> each graphmlType ]))} asDictionary
]

{ #category : 'import' }
OPFsmGraphML >> import: aXml [

	^ self parseModelFrom: aXml
]

{ #category : 'import' }
OPFsmGraphML >> import: aXml into: aModel [

	| parsedModel |
	parsedModel := self parseModelFrom: aXml.
	^ self replaceModel: aModel withParsedModel: parsedModel
]

{ #category : 'import' }
OPFsmGraphML >> isArgumentOrAsStringAst: anAstNode named: argumentName [

	(anAstNode isVariable and: [ anAstNode name = argumentName ]) ifTrue: [ ^ true ].
	^ anAstNode isMessage and: [
		  anAstNode selector = #asString and: [ anAstNode receiver isVariable and: [ anAstNode receiver name = argumentName ] ] ]
]

{ #category : 'import' }
OPFsmGraphML >> isDefaultMatchBlockAst: anAstNode [
	"Recognize legacy v1 default matchBlock: [ :arg | (self name splitOn: ',') includes: arg asString ]."

	| argumentName statement receiver receiverMessage |
	(anAstNode isBlock and: [ anAstNode arguments size = 1 and: [ anAstNode body statements size = 1 ] ]) ifFalse: [ ^ false ].
	argumentName := anAstNode arguments first name.
	statement := anAstNode body statements first.
	(statement isMessage and: [ statement selector = #includes: ]) ifFalse: [ ^ false ].
	receiver := statement receiver.
	(receiver isMessage and: [ receiver selector = #splitOn: ]) ifFalse: [ ^ false ].
	(receiver arguments first isLiteralNode and: [ receiver arguments first value = ',' ]) ifFalse: [ ^ false ].
	receiverMessage := receiver receiver.
	(receiverMessage isMessage and: [
		 receiverMessage selector = #name and: [ receiverMessage receiver isVariable and: [ receiverMessage receiver name = #self ] ] ])
		ifFalse: [ ^ false ].
	^ self isArgumentOrAsStringAst: statement arguments first named: argumentName
]

{ #category : 'import' }
OPFsmGraphML >> nodeForType: aType [
	aType = #initial
		ifTrue: [ ^ OPFsmInitialState new ].
	aType = #final
		ifTrue: [ ^ OPFsmState new
				beFinal;
				yourself ].
	^ OPFsmState new
]

{ #category : 'import' }
OPFsmGraphML >> parseEdge: anEdgeElement into: parsedModel nodes: nodes [

	| edgeData edge |
	edgeData := (anEdgeElement / #data collect: [ :data | (data attributeAt: #key) -> data stringValue ]) asDictionary.
	edge := OPFsmTransition new.
	edge
		uuid: (self parseUuid: (anEdgeElement attributeAt: #id) label: 'edge');
		name: (edgeData at: #name);
		source: (nodes at: (self parseUuid: (anEdgeElement attributeAt: #source) label: 'edge source'));
		target: (nodes at: (self parseUuid: (anEdgeElement attributeAt: #target) label: 'edge target')).
	self applyMatchingFrom: edgeData to: edge.
	parsedModel add: edge
]

{ #category : 'import' }
OPFsmGraphML >> parseModelFrom: aXml [

	| doc graphs graph graphData parsedModel nodes |
	doc := XMLDOMParser parse: aXml.
	graphs := doc root / #graph.
	graphs ifEmpty: [ self error: 'Missing <graph> element in GraphML' ].
	graph := graphs first.
	graphData := (graph / #data collect: [ :each | (each attributeAt: #key) -> each stringValue ]) asDictionary.
	parsedModel := OPFsm new.
	parsedModel uuid: (self parseUuid: (graph attributeAt: #id) label: 'graph').
	parsedModel name: (graphData at: #name).
	nodes := Dictionary new.
	graph / #node do: [ :each | self parseNode: each into: parsedModel nodes: nodes ].
	graph / #edge do: [ :each | self parseEdge: each into: parsedModel nodes: nodes ].
	^ parsedModel
]

{ #category : 'import' }
OPFsmGraphML >> parseNode: aNodeElement into: parsedModel nodes: nodes [

	| nodeData nodeUuid node |
	nodeData := (aNodeElement / #data collect: [ :data | (data attributeAt: #key) -> data stringValue ]) asDictionary.
	nodeUuid := self parseUuid: (aNodeElement attributeAt: #id) label: 'node'.
	(nodes includesKey: nodeUuid) ifTrue: [ self error: 'Duplicate node UUID in GraphML: ' , nodeUuid asString ].
	node := self nodeForType: (nodeData at: #'node-type').
	node uuid: nodeUuid.
	node name: (nodeData at: #name).
	nodes at: nodeUuid put: node.
	parsedModel add: node
]

{ #category : 'import' }
OPFsmGraphML >> parseUuid: aString label: aLabel [

	(aString isNil or: [ aString isEmpty ]) ifTrue: [
			self error: (String streamContents: [ :stream |
						 stream nextPutAll: 'Missing '.
						 stream nextPutAll: aLabel.
						 stream nextPutAll: ' UUID in GraphML' ]) ].
	^ [ UUID fromString: aString ]
		  on: Error
		  do: [
				  self error: (String streamContents: [ :stream |
							   stream nextPutAll: 'Invalid '.
							   stream nextPutAll: aLabel.
							   stream nextPutAll: ' UUID in GraphML: '.
							   stream nextPutAll: aString asString ]) ]
]

{ #category : 'import' }
OPFsmGraphML >> regexPatternFromLegacyMatchBlockAst: anAstNode [
	"Recognize legacy v1 regex matchBlock: [ :arg | '<pattern>' asRegex matches: arg (asString) ].
	Used strictly for static, non-executing backward compatibility with v1 Decimal example saves."

	| argumentName statement receiver |
	(anAstNode isBlock and: [ anAstNode arguments size = 1 and: [ anAstNode body statements size = 1 ] ]) ifFalse: [ ^ nil ].
	argumentName := anAstNode arguments first name.
	statement := anAstNode body statements first.
	(statement isMessage and: [ statement selector = #matches: ]) ifFalse: [ ^ nil ].
	receiver := statement receiver.
	(receiver isMessage and: [ receiver selector = #asRegex ]) ifFalse: [ ^ nil ].
	(receiver receiver isLiteralNode and: [ receiver receiver value isString ]) ifFalse: [ ^ nil ].
	(self isArgumentOrAsStringAst: statement arguments first named: argumentName) ifFalse: [ ^ nil ].
	^ receiver receiver value
]

{ #category : 'import' }
OPFsmGraphML >> replaceModel: aModel withParsedModel: parsedModel [

	| importedStates importedTransitions |
	importedStates := parsedModel states copy.
	importedTransitions := parsedModel transitions copy.
	importedStates do: [ :eachState |
			eachState unsubscribe: parsedModel.
			eachState uuid: UUID new ].
	importedTransitions do: [ :eachTransition |
			eachTransition unsubscribe: parsedModel.
			eachTransition uuid: UUID new ].
	aModel silentlyDo: [
			aModel removeAll.
			aModel name: parsedModel name.
			aModel addAll: importedStates.
			aModel addAll: importedTransitions ].
	aModel announce: (OPModelContentReplaced model: aModel).
	aModel changed.
	^ aModel
]

{ #category : 'export' }
OPFsmGraphML >> template [

	<script: '(XMLDOMParser parse: self new template) inspect'>
	^ '<?xml version="1.0" encoding="UTF-8"?>
<graphml
	xmlns="http://graphml.graphdrawing.org/xmlns"  
	xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
	xsi:schemaLocation="http://graphml.graphdrawing.org/xmlns
	http://graphml.graphdrawing.org/xmlns/1.0/graphml.xsd">

	<key id="name" attr.name="element name" attr.type="string" for="all" />
	<key id="generated" attr.name="generation datetime" attr.type="string" for="graph" />
	<key id="node-type" attr.name="node type" attr.type="string" for="node" />
	<key id="matchRegex" attr.name="matching regex pattern" attr.type="string" for="edge" />

	<graph id="{{model.uuid}}" edgedefault="directed">
		<data key="name">{{model.name}}</data>
		<data key="generated">{{dateTime}}</data>
		{{# states }}
		<node id="{{uuid}}">
			<data key="name">{{name}}</data>
			<data key="node-type">{{graphmlType}}</data>
		</node>
		{{/ states }}
		{{# model.transitions }}
		<edge id="{{uuid}}" source="{{source.uuid}}" target="{{target.uuid}}">
			<data key="name">{{name}}</data>
			{{# matchRegex }}<data key="matchRegex">{{.}}</data>{{/ matchRegex }}
		</edge>
		{{/ model.transitions }}
	</graph>
</graphml>'
]
