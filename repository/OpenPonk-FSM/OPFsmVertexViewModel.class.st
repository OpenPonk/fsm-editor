"
Abstract view model for FSM vertices. Manages hierarchy logic and child dependencies for the workbench integration.
"
Class {
	#name : 'OPFsmVertexViewModel',
	#superclass : 'OPModelObjectViewModel',
	#category : 'OpenPonk-FSM-ViewModels',
	#package : 'OpenPonk-FSM',
	#tag : 'ViewModels'
}

{ #category : 'testing' }
OPFsmVertexViewModel class >> isAbstract [

	^ self = OPFsmVertexViewModel
]

{ #category : 'accessing' }
OPFsmVertexViewModel class >> modelClass [ ^ OPFsmVertex
]

{ #category : 'accessing' }
OPFsmVertexViewModel >> childrenModels [

	^ self model incoming asOrderedCollection
		  addAll: self model outgoing;
		  removeDuplicates;
		  yourself
]

{ #category : 'accessing' }
OPFsmVertexViewModel >> dependentElements [

	^ self model incoming asOrderedCollection
		  addAll: self model outgoing;
		  removeDuplicates;
		  yourself
]
