Class {
	#name : 'BasePresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'styleProperties',
		'mainPresenter',
		'appliedStyleName',
		'styledApplication'
	],
	#category : 'SpecComponentsLibrary-BaseComponents',
	#package : 'SpecComponentsLibrary',
	#tag : 'BaseComponents'
}

{ #category : 'style' }
BasePresenter >> backgroundColor: arg1 [

	self
		setGeneratedStyleProperty: #backgroundColor value: arg1;
		generateAndApplyStyle
]

{ #category : 'style' }
BasePresenter >> bold [

	self bold: true

]

{ #category : 'style' }
BasePresenter >> bold: aBoolean [

	self setGeneratedStyleProperty: #bold value: aBoolean.
	self generateAndApplyStyle

]

{ #category : 'style' }
BasePresenter >> borderColor: arg1 [

	self
		setGeneratedStyleProperty: #borderColor value: arg1;
		generateAndApplyStyle
]

{ #category : 'style' }
BasePresenter >> borderWidth: arg1 [

	self
		setGeneratedStyleProperty: #borderWidth value: arg1;
		generateAndApplyStyle
]

{ #category : 'style' }
BasePresenter >> buildAdapterWithLayout: aSpecLayout [
	"By build time I know my final owner/application; make sure my style is there."

	self styleProperties ifNotEmpty: [ self generateAndApplyStyle ].
	^ super buildAdapterWithLayout: aSpecLayout

]

{ #category : 'style' }
BasePresenter >> color: aColor [

	self setGeneratedStyleProperty: #color value: aColor.
	self generateAndApplyStyle

]

{ #category : 'layout' }
BasePresenter >> defaultLayout [

	| tmp2 |
	self generateAndApplyStyle.
	tmp2 := SpBoxLayout newTopToBottom.
	tmp2 add: mainPresenter.
	^ tmp2 yourself
]

{ #category : 'reflective operations' }
BasePresenter >> doesNotUnderstand: arg1 [

	^ arg1 sendTo: mainPresenter
]

{ #category : 'style' }
BasePresenter >> fontFamily: arg1 [

	self
		setGeneratedStyleProperty: #name value: arg1;
		generateAndApplyStyle
]

{ #category : 'style' }
BasePresenter >> fontSize: arg1 [

	self
		setGeneratedStyleProperty: #fontSize value: arg1;
		generateAndApplyStyle
]

{ #category : 'style' }
BasePresenter >> generateAndApplyStyle [
	"Install (or replace) my generated style in the stylesheet that mainPresenter's adapter reads,
	 and re-apply it to the live widget if there is one."

	| app |
	mainPresenter ifNil: [ ^ self ].
	app := mainPresenter application.
	(styledApplication notNil and: [ styledApplication ~~ app ]) ifTrue: [
		StyleManager removeStyleNamed: self styleName from: styledApplication ].
	StyleManager
		installStyleNamed: self styleName
		from: self styleProperties
		for: self
		in: app.
	styledApplication := app.
	self styleProperties
		ifEmpty: [ mainPresenter removeStyle: self styleName ]
		ifNotEmpty: [ mainPresenter addStyle: self styleName ].
	mainPresenter adapter ifNotNil: [ :anAdapter |
		self resetMorphEmphasisIn: anAdapter widget.
		(anAdapter respondsTo: #applyStyle) ifTrue: [ anAdapter applyStyle ] ]

]

{ #category : 'style' }
BasePresenter >> hResizing: arg1 [

	self
		setGeneratedStyleProperty: #hResizing value: arg1;
		generateAndApplyStyle
]

{ #category : 'style' }
BasePresenter >> height: arg1 [

	self
		setGeneratedStyleProperty: #height value: arg1;
		generateAndApplyStyle
]

{ #category : 'initialization' }
BasePresenter >> initializePresenters [
	"No SpNullApplication reset any more: styles are installed in the application the
	 mainPresenter really uses (see #generateAndApplyStyle), so a fresh default application
	 is not needed, and resetting it closed windows and split one presenter tree across
	 several applications."

]

{ #category : 'style' }
BasePresenter >> italic [

	self italic: true

]

{ #category : 'style' }
BasePresenter >> italic: aBoolean [

	self setGeneratedStyleProperty: #italic value: aBoolean.
	self generateAndApplyStyle

]

{ #category : 'accessing' }
BasePresenter >> mainPresenter [

	^ mainPresenter
]

{ #category : 'accessing' }
BasePresenter >> mainPresenter: aPresenter [
	"Sets the internal mainPresenter. If it has no owner yet, I become its owner, so it
	 resolves to the same application as I do (instead of a separate default application)."

	mainPresenter := aPresenter.
	(aPresenter notNil and: [ aPresenter owner isNil ])
		ifTrue: [ aPresenter owner: self ]

]

{ #category : 'style' }
BasePresenter >> notBold [

	self bold: false

]

{ #category : 'style' }
BasePresenter >> notItalic [

	self italic: false

]

{ #category : 'style' }
BasePresenter >> removeStyleProperty: aKey [
	"Back to the default for one property, e.g. #fontSize, #color, #width."

	self styleProperties removeKey: aKey ifAbsent: [ ^ self ].
	self generateAndApplyStyle

]

{ #category : 'style' }
BasePresenter >> resetMorphEmphasisIn: aMorph [
	"StringMorph>>privateSetContents: (run on every text change of a label) copies the emphasis of
	 the current font into the morph. While the label is bold that is 1 (italic: 2), and it stays:
	 after notBold the morph still draws the regular font emphasized, i.e. bold.
	 Bold / italic come from the style's font, so the morph's own emphasis is cleared before restyling."

	aMorph ifNil: [ ^ self ].
	aMorph allMorphsDo: [ :each |
		((each isKindOf: StringMorph) and: [ (each instVarNamed: 'emphasis') ~= 0 ])
			ifTrue: [ each emphasis: 0 ] ]

]

{ #category : 'style' }
BasePresenter >> setGeneratedStyleProperty: arg1 value: arg2 [

	self styleProperties at: arg1 put: arg2
]

{ #category : 'accessing' }
BasePresenter >> styleName [
	"Stable name of my generated style (one per presenter)."

	^ appliedStyleName ifNil: [ appliedStyleName := StyleManager nextStyleName ]

]

{ #category : 'accessing' }
BasePresenter >> styleProperties [

	styleProperties
		ifNil: [ styleProperties := Dictionary new ]
		ifNotNil: [ styleProperties ].
	^ styleProperties
]

{ #category : 'style' }
BasePresenter >> vResizing: arg1 [

	self
		setGeneratedStyleProperty: #vResizing value: arg1;
		generateAndApplyStyle
]

{ #category : 'style' }
BasePresenter >> width: arg1 [

	self
		setGeneratedStyleProperty: #width value: arg1;
		generateAndApplyStyle
]
