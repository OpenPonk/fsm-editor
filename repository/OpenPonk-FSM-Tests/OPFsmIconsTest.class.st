"
Tests per-theme icon caching, dark-theme monochrome adaptation, and provider resolution for FSM toolbar and palette icons.
"
Class {
	#name : 'OPFsmIconsTest',
	#superclass : 'TestCase',
	#category : 'OpenPonk-FSM-Tests-Icons',
	#package : 'OpenPonk-FSM-Tests',
	#tag : 'Icons'
}

{ #category : 'helpers' }
OPFsmIconsTest >> alphaValuesOf: aForm [

	| form32 width height values |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	width := form32 width.
	height := form32 height.
	values := ByteArray new: width * height.
	1 to: values size do: [ :index | values at: index put: ((form32 bits at: index) bitShift: -24) ].
	^ values
]

{ #category : 'helpers' }
OPFsmIconsTest >> assertHiDpiFormSetFor: aSelector inMapping: aFormMapping [

	| form1x formSet form2x |
	form1x := OPFsmIcons perform: aSelector.
	formSet := OPFsmIcons formSetAt: aSelector ifAbsent: [ nil ].
	self assert: formSet isNotNil description: 'Expected cached FormSet'.
	self assert: form1x extent equals: 16 @ 16.
	self assert: formSet extent equals: 16 @ 16.
	self assertCollection: (formSet forms collect: #extent) hasSameElements: {
			(16 @ 16).
			(32 @ 32) }.
	form2x := formSet forms detect: [ :each | each extent = (32 @ 32) ].
	self assert: (aFormMapping at: form1x ifAbsent: [ nil ]) identicalTo: form2x.
	^ {
		  form1x.
		  form2x }
]

{ #category : 'helpers' }
OPFsmIconsTest >> averageOpaqueLuminanceOf: aForm [

	| form32 bits opaqueCount luminanceSum |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	bits := form32 bits.
	opaqueCount := 0.
	luminanceSum := 0.0.
	1 to: bits size do: [ :index |
			| pixel alpha |
			pixel := bits at: index.
			alpha := pixel bitShift: -24.
			alpha > 16 ifTrue: [
					| red green blue |
					red := ((pixel bitShift: -16) bitAnd: 255) / 255.0.
					green := ((pixel bitShift: -8) bitAnd: 255) / 255.0.
					blue := (pixel bitAnd: 255) / 255.0.
					opaqueCount := opaqueCount + 1.
					luminanceSum := luminanceSum + (Color r: red g: green b: blue) luminance ] ].
	opaqueCount = 0 ifTrue: [ ^ 0.0 ].
	^ luminanceSum / opaqueCount
]

{ #category : 'helpers' }
OPFsmIconsTest >> hasWhiteMatteHalo: aForm [

	| form32 bits |
	form32 := aForm asFormOfDepth: 32.
	form32 unhibernate.
	bits := form32 bits.
	1 to: bits size do: [ :index |
			| pixel alpha red green blue |
			pixel := bits at: index.
			alpha := pixel bitShift: -24.
			(alpha between: 16 and: 200) ifTrue: [
					red := ((pixel bitShift: -16) bitAnd: 255) / 255.0.
					green := ((pixel bitShift: -8) bitAnd: 255) / 255.0.
					blue := (pixel bitAnd: 255) / 255.0.
					(red > 0.95 and: [ green > 0.95 and: [ blue > 0.95 ] ]) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'running' }
OPFsmIconsTest >> tearDown [

	OPIcons resetIcons.
	super tearDown
]

{ #category : 'tests' }
OPFsmIconsTest >> testAllIconsCachePerThemeAndAdaptInDarkThemes [

	| iconSelectors lightForms |
	iconSelectors := #( #opFsmDiagramIcon #opFsmFinalStateIcon #opFsmInitialStateIcon #opFsmRegularStateIcon #opFsmTransitionIcon ).
	lightForms := Dictionary new.
	OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
			OPIcons resetIcons.
			iconSelectors do: [ :selector |
					| firstForm secondForm |
					firstForm := OPFsmIcons perform: selector.
					secondForm := OPFsmIcons perform: selector.
					self assert: firstForm isForm description: (String streamContents: [ :stream |
								 stream nextPutAll: 'OPFsmIcons>>#'.
								 stream nextPutAll: selector asString.
								 stream nextPutAll: ' must return a Form' ]).
					self assert: secondForm identicalTo: firstForm.
					lightForms at: selector put: firstForm ] ].

	{
		PharoDarkTheme new.
		DarkBlueTheme new } do: [ :darkTheme |
			OPIconThemeAdapter useUITheme: darkTheme during: [
					iconSelectors do: [ :selector |
							| lightForm darkForm cachedDarkForm lightAlphas darkAlphas |
							lightForm := lightForms at: selector.
							darkForm := OPFsmIcons perform: selector.
							cachedDarkForm := OPFsmIcons perform: selector.
							self assert: cachedDarkForm identicalTo: darkForm.
							self assert: darkForm extent equals: lightForm extent.
							lightAlphas := self alphaValuesOf: lightForm.
							darkAlphas := self alphaValuesOf: darkForm.
							1 to: lightAlphas size do: [ :index |
							(lightAlphas at: index) = 0 ifTrue: [ self assert: (darkAlphas at: index) equals: 0 ] ].
							self assert: (self averageOpaqueLuminanceOf: darkForm) > 0.65 description: (String streamContents: [ :stream |
										 stream nextPutAll: 'Dark-adapted OPFsmIcons>>#'.
										 stream nextPutAll: selector asString.
										 stream nextPutAll: ' must achieve luminance above 0.65' ]) ] ] ]
]

{ #category : 'tests' }
OPFsmIconsTest >> testAllIconsHaveNormalizedHiDpiFormSetsAndScalingCanvasMappings [

	| iconSelectors formMapping sentinelKey sentinelValue registeredLightForms |
	iconSelectors := OPFsmIcons iconSelectors.
	formMapping := ScalingCanvas classPool at: #FormMapping.
	sentinelKey := Form extent: 1 @ 1 depth: 32.
	sentinelValue := Form extent: 2 @ 2 depth: 32.
	registeredLightForms := #(  ).
	formMapping at: sentinelKey put: sentinelValue.
	[
		OPIconThemeAdapter useUITheme: PharoLightTheme new during: [
				OPFsmIcons resetIcons.
				registeredLightForms := iconSelectors collect: [ :selector |
						                        | forms |
						                        forms := self assertHiDpiFormSetFor: selector inMapping: formMapping.
						                        self
							                        deny: (self hasWhiteMatteHalo: forms first)
							                        description: 'Light 1x form must not have white-matte halo'.
						                        self
							                        deny: (self hasWhiteMatteHalo: forms second)
							                        description: 'Light 2x form must not have white-matte halo'.
						                        forms first ] ].

		OPFsmIcons resetIcons.
		registeredLightForms do: [ :form1x |
			self deny: (formMapping includesKey: form1x) description: 'resetIcons must deregister ScalingCanvas mapping' ].
		self assert: (formMapping at: sentinelKey ifAbsent: [ nil ]) identicalTo: sentinelValue.

		{
			PharoDarkTheme new.
			DarkBlueTheme new } do: [ :darkTheme |
				OPIconThemeAdapter useUITheme: darkTheme during: [
						iconSelectors do: [ :selector |
								| forms |
								forms := self assertHiDpiFormSetFor: selector inMapping: formMapping.
								self assert: (self averageOpaqueLuminanceOf: forms first) > 0.65 description: 'Dark 1x luminance too low'.
								self assert: (self averageOpaqueLuminanceOf: forms second) > 0.65 description: 'Dark 2x luminance too low' ] ] ] ]
		ensure: [ formMapping removeKey: sentinelKey ifAbsent: [ ] ]
]

{ #category : 'tests' }
OPFsmIconsTest >> testInheritsFromOPIconsAndResolvesThroughIconProvider [

	| expectedSelectors provider |
	expectedSelectors := #( #opFsmDiagramIcon #opFsmFinalStateIcon #opFsmInitialStateIcon #opFsmRegularStateIcon
	                        #opFsmTransitionIcon ).
	self assert: OPFsmIcons superclass identicalTo: OPIcons.
	self assertCollection: OPFsmIcons iconSelectors hasSameElements: expectedSelectors.
	provider := OPIconProvider new.
	OPIconThemeAdapter useUITheme: PharoDarkTheme new during: [
			| resolvedIcon |
			resolvedIcon := provider iconNamed: #opFsmDiagramIcon ifAbsent: [ nil ].
			self assert: resolvedIcon isForm description: 'OPIconProvider must resolve OPFsmIcons selectors'.
			self assert: resolvedIcon identicalTo: OPFsmIcons opFsmDiagramIcon ]
]
