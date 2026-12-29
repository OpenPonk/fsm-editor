"
A DCFsmController is a diagram controller for FSM. Manages the lifecycle of the FSM diagram, applies layouts, and initializes the palette.
"
Class {
	#name : 'OPFsmController',
	#superclass : 'OPDiagramController',
	#category : 'OpenPonk-FSM-Controllers',
	#package : 'OpenPonk-FSM',
	#tag : 'Controllers'
}

{ #category : 'accessing' }
OPFsmController class >> viewModelClass [

	^ OPFsmViewModel
]

{ #category : 'connecting' }
OPFsmController >> canBeTargetFor: aController [
	^ (super canBeTargetFor: aController)
		or: [ aController isKindOf: OPFsmVertexController ]
]

{ #category : 'accessing' }
OPFsmController >> controllerFactory [

	^ super controllerFactory
		  register: OPFsmInitialStateController forModel: OPFsmInitialState;
		  register: OPFsmStateController forModel: OPFsmState;
		  register: OPFsmTransitionController forModel: OPFsmTransition
]

{ #category : 'ui interaction' }
OPFsmController >> initializePalette: aPalette [
	aPalette
		newCreationTool: 'Initial state'
			factory: [ OPFsmInitialStateController new ]
			icon: OPFsmIcons opFsmInitialStateIcon;
		newSeparator;
		newCreationTool: 'State' factory: [ OPFsmStateController new ] icon: OPFsmIcons opFsmRegularStateIcon;
		newCreationTool: 'Final state'
			factory: [ OPFsmFinalStateController new ]
			icon: OPFsmIcons opFsmFinalStateIcon;
		newSeparator;
		newConnectionCreationTool: 'Transition'
			factory: [ OPFsmTransitionController new ]
			icon: OPFsmIcons opFsmTransitionIcon
]

{ #category : 'controllers management' }
OPFsmController >> newControllerFor: aModel [
	"IncomingTransition identifies itself as transition, but is not"

	aModel isDiagramElement ifTrue: [ ^ super newControllerFor: aModel ].
	^ super newControllerFor: (aModel isTransition
			   ifTrue: [ aModel asTransition ]
			   ifFalse: [ aModel ])
]
