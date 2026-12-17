"
Verifies the population, state, and execution of Commander 1 model commands within the FSM editor toolbar menu.
"
Class {
	#name : 'OPFsmModelMenuTest',
	#superclass : 'TestCase',
	#instVars : [
		'toolbarPresenter',
		'mockWorkbench'
	],
	#category : 'OpenPonk-FSM-Tests-Plugin',
	#package : 'OpenPonk-FSM-Tests',
	#tag : 'Plugin'
}

{ #category : 'running' }
OPFsmModelMenuTest >> setUp [
	| mockProjectController |
	super setUp.
	mockWorkbench := Mock new.
	mockProjectController := Mock new.
	mockProjectController stub undoManager willReturn: OPUndoManager new.
	mockWorkbench stub projectController willReturn: mockProjectController.
	mockWorkbench stub workbench willReturn: mockWorkbench.
	toolbarPresenter := OPWorkbenchToolbar newApplication: SpApplication defaultApplication.
	toolbarPresenter owner: mockWorkbench
]

{ #category : 'running' }
OPFsmModelMenuTest >> tearDown [
	toolbarPresenter := nil.
	mockWorkbench := nil.
	super tearDown
]

{ #category : 'tests' }
OPFsmModelMenuTest >> testModelMenuActivationsDefineExpectedGroupAndOrder [

	| expectedOrders |
	expectedOrders := {
		                  (OPFsmExportXmlCommand -> 10).
		                  (OPFsmImportXmlCommand -> 20).
		                  (OPFsmOpenSimulatorCommand -> 30) }.
	expectedOrders do: [ :eachPair |
			| activation |
			activation := eachPair key modelMenuActivation.
			self assert: activation class identicalTo: OPModelMenuActivation.
			self assert: activation menuGroup identicalTo: OPModelBasicMenuGroup.
			self assert: activation menuItemOrder equals: eachPair value.
			self assert: activation activeContext equals: OPEditor asAnnotationContext ]
]

{ #category : 'tests' }
OPFsmModelMenuTest >> testModelMenuContainsFsmCommanderActivationsWhenFsmEditorFocused [
	"Verifies that the Model menu contains FSM Commander 1 commands when an FSM editor is focused."

	| fsmPlugin testEditor modelMenuItem subMenuLabels |
	fsmPlugin := OPPluginRegistry default plugins detect: [ :eachPluginCandidate | eachPluginCandidate isKindOf: OPFsmPlugin ].
	testEditor := (OPEditor on: fsmPlugin)
		              workbench: mockWorkbench;
		              yourself.

	toolbarPresenter focusedEditor: testEditor.
	modelMenuItem := toolbarPresenter menu menuGroups first menuItems detect: [ :eachMenuItem | eachMenuItem name = 'Model' ].
	subMenuLabels := modelMenuItem subMenu menuGroups flatCollect: [ :eachGroup |
		                 eachGroup menuItems collect: [ :eachItem | eachItem name ] ].

	self assertCollection: subMenuLabels includesAll: #( 'Export as GraphML...' 'Import from GraphML...' 'Open Simulator' )
]

{ #category : 'tests' }
OPFsmModelMenuTest >> testXmlCommandsExecuteDelegatesToFsmGraphML [
	"Verifies menu names, icons, and execution delegation of FSM GraphML export and import commands."

	| targetModel mockDiagramController mockEditor toolContext exportedModel importedModel importedEditor exportCommand importCommand |
	targetModel := OPFsm named: 'Menu Command Automaton'.
	mockDiagramController := Mock new.
	mockDiagramController stub model willReturn: targetModel.
	mockEditor := Mock new.
	mockEditor stub diagramController willReturn: mockDiagramController.

	exportedModel := nil.
	importedModel := nil.
	importedEditor := nil.
	(OPFsmGraphML stub exportPackage: Any) will: [ :aModel | exportedModel := aModel ].
	(OPFsmGraphML stub importToModel: Any inEditor: Any) will: [ :aModel :anEditor |
			importedModel := aModel.
			importedEditor := anEditor ].

	exportCommand := OPFsmExportXmlCommand new.
	self assert: exportCommand defaultMenuItemName equals: 'Export as GraphML...'.
	self assert: exportCommand defaultMenuIcon bits equals: OPCoreIcons opDiagramIcon bits.
	importCommand := OPFsmImportXmlCommand new.
	self assert: importCommand defaultMenuItemName equals: 'Import from GraphML...'.
	self assert: importCommand defaultMenuIcon bits equals: OPCoreIcons opDiagramIcon bits.

	toolContext := CmdSimpleToolContext for: mockEditor.
	CmdCommandActivator new
		command: exportCommand;
		context: toolContext;
		executeCommand.
	self assert: exportedModel identicalTo: targetModel.

	CmdCommandActivator new
		command: importCommand;
		context: toolContext;
		executeCommand.
	self assert: importedModel identicalTo: targetModel.
	self assert: importedEditor identicalTo: mockEditor
]
