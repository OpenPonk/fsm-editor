"
Metacello baseline for the OpenPonk Finite State Machine (FSM) editor plugin, defining its package dependencies and load configurations.
"
Class {
	#name : 'BaselineOfOpenPonkFsmEditor',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfOpenPonkFsmEditor',
	#package : 'BaselineOfOpenPonkFsmEditor'
}

{ #category : 'baselines' }
BaselineOfOpenPonkFsmEditor >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec baseline: 'Mustache' with: [ spec repository: 'github://noha/mustache:a8db6a2' ].
			spec baseline: 'OpenPonk' with: [ spec repository: 'github://OpenPonk/openponk' ].
			spec baseline: 'OpenPonkModel' with: [ spec repository: 'github://OpenPonk/openponk-model' ].
			spec baseline: 'OpenPonkSimulation' with: [
					spec
						repository: 'github://OpenPonk/simulation';
						loads: 'plugin' ].
			spec package: 'OpenPonk-FSM' with: [ spec requires: #( 'OpenPonkModel' 'OpenPonkSimulation' 'Mustache' ) ].
			spec package: 'OpenPonk-FSM-Tests' with: [ spec requires: #( 'OpenPonk-FSM' ) ].
			spec group: 'plugin' with: #( 'OpenPonk-FSM' 'OpenPonk-FSM-Tests' ).
			spec group: 'default' with: #( 'OpenPonk' 'plugin' ) ]
]
