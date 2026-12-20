"
Verifies view model metadata, class mappings, children collections, dependent elements, and icons for finite-state machine view models.
"
Class {
	#name : 'OPFsmViewModelTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-FSM-Tests-ViewModels',
	#package : 'OpenPonk-FSM-Tests',
	#tag : 'ViewModels'
}

{ #category : 'tests' }
OPFsmViewModelTest >> testRelatedElementsAndVertexDependentElementsPreserveOrderAndDeduplicateSelfLoops [

	| fsm stateA stateB transitionIn1 transitionIn2 selfLoop transitionOut1 transitionOut2 stateViewModel expectedOrder |
	fsm := OPFsm named: 'Machine'.
	stateA := OPFsmState named: 'A'.
	stateB := OPFsmState named: 'B'.
	transitionIn1 := (stateB => stateA)
		                 name: 'in1';
		                 yourself.
	transitionIn2 := (stateB => stateA)
		                 name: 'in2';
		                 yourself.
	selfLoop := (stateA => stateA)
		            name: 'loop';
		            yourself.
	transitionOut1 := (stateA => stateB)
		                  name: 'out1';
		                  yourself.
	transitionOut2 := (stateA => stateB)
		                  name: 'out2';
		                  yourself.
	fsm addAll: {
			stateA.
			stateB.
			transitionIn1.
			transitionIn2.
			selfLoop.
			transitionOut1.
			transitionOut2 }.

	expectedOrder := {
		                 transitionIn1.
		                 transitionIn2.
		                 selfLoop.
		                 transitionOut1.
		                 transitionOut2 }.
	self assert: stateA relatedElements isSequenceable description: 'FSM vertex relatedElements must be sequenceable'.
	self assert: stateA relatedElements asArray equals: expectedOrder.

	stateViewModel := OPFsmStateViewModel new model: stateA.
	self assert: stateViewModel dependentElements isSequenceable description: 'FSM vertex dependentElements must be sequenceable'.
	self assert: stateViewModel dependentElements asArray equals: expectedOrder
]

{ #category : 'tests' }
OPFsmViewModelTest >> testSelfLoopTransitionIsNotDuplicatedInChildrenModels [

	| fsm state selfLoop stateViewModel children |
	fsm := OPFsm named: 'SelfLoopMachine'.
	state := OPFsmState named: 'loop'.
	selfLoop := (state => state)
		            name: 'stay';
		            yourself.
	fsm addAll: {
			state.
			selfLoop }.
	stateViewModel := OPFsmStateViewModel new model: state.

	children := stateViewModel childrenModels.

	self assert: children size equals: 1.
	self assertCollection: children hasSameElements: { selfLoop }
]

{ #category : 'tests' }
OPFsmViewModelTest >> testViewModelChildrenAndIcons [

	| fsm initialState regularState finalState transition fsmViewModel initialViewModel regularViewModel finalViewModel transitionViewModel |
	fsm := OPFsm named: 'Machine'.
	fsmViewModel := OPFsmViewModel new model: fsm.
	self assertEmpty: fsmViewModel childrenModels.
	self assert: fsmViewModel modelRootViewModel identicalTo: fsmViewModel.
	self assert: fsmViewModel icon bits equals: OPFsmIcons opFsmDiagramIcon bits.

	initialState := OPFsmInitialState named: 'start'.
	regularState := OPFsmState named: 'middle'.
	finalState := (OPFsmState named: 'end')
		              beFinal;
		              yourself.
	transition := (initialState => regularState)
		              name: 'go';
		              yourself.
	fsm addAll: {
			initialState.
			regularState.
			finalState.
			transition }.

	self assertCollection: fsmViewModel childrenModels hasSameElements: {
			initialState.
			regularState.
			finalState }.

	initialViewModel := OPFsmInitialStateViewModel new model: initialState.
	regularViewModel := OPFsmStateViewModel new model: regularState.
	finalViewModel := OPFsmStateViewModel new model: finalState.
	self assert: initialViewModel icon bits equals: OPFsmIcons opFsmInitialStateIcon bits.
	self assert: regularViewModel icon bits equals: OPFsmIcons opFsmRegularStateIcon bits.
	self assert: finalViewModel icon bits equals: OPFsmIcons opFsmFinalStateIcon bits.
	self assertCollection: initialViewModel childrenModels hasSameElements: { transition }.
	self assertCollection: initialViewModel dependentElements hasSameElements: { transition }.
	self assertCollection: regularViewModel dependentElements hasSameElements: { transition }.

	transitionViewModel := OPFsmTransitionViewModel new model: (OPFsmTransition new
			                        name: 'next';
			                        yourself).
	self assert: transitionViewModel icon bits equals: OPFsmIcons opFsmTransitionIcon bits.
	transitionViewModel attachModelFrom: regularViewModel to: finalViewModel.
	self assert: transitionViewModel model source identicalTo: regularState.
	self assert: transitionViewModel model target identicalTo: finalState
]

{ #category : 'tests' }
OPFsmViewModelTest >> testViewModelMetadataAndClassMappings [

	self assert: OPFsmVertexViewModel isAbstract description: 'Base vertex view model must report as abstract'.
	self deny: OPFsmStateViewModel isAbstract description: 'State view model must not report as abstract'.
	self deny: OPFsmInitialStateViewModel isAbstract description: 'Initial state view model must not report as abstract'.
	self deny: OPFsmViewModel isAbstract description: 'Diagram view model must not report as abstract'.
	self deny: OPFsmTransitionViewModel isAbstract description: 'Transition view model must not report as abstract'.

	self assert: OPFsmViewModel modelClass identicalTo: OPFsm.
	self assert: OPFsmViewModel commonModelClassPrefix equals: 'OPFsm'.
	self assert: OPFsmVertexViewModel modelClass identicalTo: OPFsmVertex.
	self assert: OPFsmStateViewModel modelClass identicalTo: OPFsmState.
	self assert: OPFsmInitialStateViewModel modelClass identicalTo: OPFsmInitialState.
	self assert: OPFsmTransitionViewModel modelClass identicalTo: OPFsmTransition
]
