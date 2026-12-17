"
Model command exporting the active Finite State Machine diagram model to a GraphML file.
"
Class {
	#name : 'OPFsmExportXmlCommand',
	#superclass : 'OPFsmCommand',
	#category : 'OpenPonk-FSM-Commands',
	#package : 'OpenPonk-FSM',
	#tag : 'Commands'
}

{ #category : 'activation' }
OPFsmExportXmlCommand class >> modelMenuActivation [

	<classAnnotation>
	^ OPModelMenuActivation byItemOf: OPModelBasicMenuGroup order: 10 for: OPEditor
]

{ #category : 'accessing' }
OPFsmExportXmlCommand >> defaultMenuIcon [
	"Answers the icon form for the FSM export command."

	^ OPCoreIcons opDiagramIcon
]

{ #category : 'accessing' }
OPFsmExportXmlCommand >> defaultMenuItemName [
	"Answers the display name of the FSM GraphML export command."

	^ 'Export as GraphML...'
]

{ #category : 'execution' }
OPFsmExportXmlCommand >> execute [
	"Exports the FSM domain model to a GraphML file."

	OPFsmGraphML exportPackage: self model
]
