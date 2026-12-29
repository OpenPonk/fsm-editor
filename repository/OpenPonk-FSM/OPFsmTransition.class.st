"
Model representing a transition in an FSM diagram.
Connects a source state to a target state and defines the matching conditions (input symbols) for traversal.
"
Class {
	#name : 'OPFsmTransition',
	#superclass : 'OPDirectedAssociation',
	#instVars : [
		'matchBlock',
		'matchRegex'
	],
	#category : 'OpenPonk-FSM-Models',
	#package : 'OpenPonk-FSM',
	#tag : 'Models'
}

{ #category : 'testing' }
OPFsmTransition class >> isValidMatchRegex: aString [

	(aString isNil or: [ aString isEmpty ]) ifTrue: [ ^ true ].
	[ aString asRegex ]
		on: RegexSyntaxError
		do: [ ^ false ].
	^ true
]

{ #category : 'comparing' }
OPFsmTransition >> = otherTransition [
	^ (otherTransition respondsTo: #isTransition)
		and: [ otherTransition isTransition
				and: [ otherTransition represents: self ] ]
]

{ #category : 'converting' }
OPFsmTransition >> asTransition [
	^ self
]

{ #category : 'initialization' }
OPFsmTransition >> defaultMatchBlock [

	^ [ :aValue | (self name splitOn: ',') includes: aValue asString ]
]

{ #category : 'removing' }
OPFsmTransition >> detach [
	super detach.
	source := nil.
	target := nil
]

{ #category : 'initialization' }
OPFsmTransition >> initialize [

	super initialize.
	matchBlock := self defaultMatchBlock
]

{ #category : 'testing' }
OPFsmTransition >> isState [
	^ false
]

{ #category : 'testing' }
OPFsmTransition >> isTransition [
	^ true
]

{ #category : 'accessing' }
OPFsmTransition >> matchBlock [
	^ matchBlock
]

{ #category : 'accessing' }
OPFsmTransition >> matchBlock: aOneArgBlock [

	matchRegex := nil.
	matchBlock := aOneArgBlock.
	self changed
]

{ #category : 'accessing' }
OPFsmTransition >> matchRegex [

	^ matchRegex
]

{ #category : 'accessing' }
OPFsmTransition >> matchRegex: aRegexString [

	| compiledRegex |
	(aRegexString isNil or: [ aRegexString isEmpty ]) ifTrue: [
			matchRegex := nil.
			matchBlock := self defaultMatchBlock.
			self changed.
			^ self ].
	compiledRegex := aRegexString asRegex.
	matchRegex := aRegexString.
	matchBlock := [ :aValue | compiledRegex matches: aValue asString ].
	self changed
]

{ #category : 'testing' }
OPFsmTransition >> matches: aValue [
	^ matchBlock value: aValue
]

{ #category : 'comparing' }
OPFsmTransition >> represents: otherTransition [
	^ super = otherTransition
]
