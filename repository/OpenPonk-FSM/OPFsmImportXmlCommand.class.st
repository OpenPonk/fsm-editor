"
Model command importing a Finite State Machine model structure from a GraphML file into the active editor.
"
Class {
	#name : 'OPFsmImportXmlCommand',
	#superclass : 'OPFsmCommand',
	#category : 'OpenPonk-FSM-Commands',
	#package : 'OpenPonk-FSM',
	#tag : 'Commands'
}

{ #category : 'activation' }
OPFsmImportXmlCommand class >> modelMenuActivation [

	<classAnnotation>
	^ OPModelMenuActivation byItemOf: OPModelBasicMenuGroup order: 20 for: OPEditor
]

{ #category : 'accessing' }
OPFsmImportXmlCommand >> defaultMenuIcon [
	"Answers the icon form for the FSM import command."

	^ OPCoreIcons opDiagramIcon
]

{ #category : 'accessing' }
OPFsmImportXmlCommand >> defaultMenuItemName [
	"Answers the display name of the FSM GraphML import command."

	^ 'Import from GraphML...'
]

{ #category : 'execution' }
OPFsmImportXmlCommand >> execute [
	"Imports GraphML model data into the active FSM domain model and updates the diagram."

	OPFsmGraphML importToModel: self model inEditor: self editor
]
