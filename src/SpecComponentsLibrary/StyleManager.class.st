Class {
	#name : 'StyleManager',
	#superclass : 'Object',
	#classVars : [
		'GeneratedCounter',
		'GeneratedOwners'
	],
	#category : 'SpecComponentsLibrary-Style',
	#package : 'SpecComponentsLibrary',
	#tag : 'Style'
}

{ #category : 'generated styles' }
StyleManager class >> generatedPrefix [

	^ 'scGenerated'

]

{ #category : 'adding' }
StyleManager class >> installGeneratedStyleFrom: dict in: app [
	"Generates a unique style name and creates a STON style definition from the given dictionary of properties.
Parses it into a Spec style using SpStyleVariableSTONReader, and installs it into the application's style sheet (app styleSheet).
Returns the generated style name as a string."

	| styleManager styleName stonString parsed |
	styleManager := self new.
	styleName := '' , UUID new asString first: 8.
	stonString := styleManager stonFromProperties: dict.
	parsed := SpStyleVariableSTONReader fromString: '
.application [ .' , styleName , ' [ ' , stonString , ' ] ]'.
	parsed styles do: [ :style | app styleSheet addStyle: style ].
	^ styleName
]

{ #category : 'generated styles' }
StyleManager class >> installStyleNamed: aName from: aDictionary for: aPresenter in: anApplication [
	"Replace the style aName in anApplication's stylesheet with one built from aDictionary.
	 An empty dictionary just removes the style."

	| parsed |
	self owners at: aName put: aPresenter.
	self purgeDeadStylesIn: anApplication.
	self removeStyleNamed: aName from: anApplication.
	aDictionary isEmpty ifTrue: [ ^ self ].
	parsed := SpStyleVariableSTONReader fromString:
		'.application [ .' , aName , ' [ ' , (self new stonFromProperties: aDictionary) , ' ] ]'.
	parsed styles do: [ :each | anApplication styleSheet addStyle: each ]

]

{ #category : 'generated styles' }
StyleManager class >> nextStyleName [
	"Names start with letters, so the STON reader never sees a class name that starts with a digit
	 (a random UUID prefix could)."

	GeneratedCounter := (GeneratedCounter ifNil: [ 0 ]) + 1.
	^ self generatedPrefix , GeneratedCounter printString

]

{ #category : 'generated styles' }
StyleManager class >> owners [
	"Style name -> presenter that owns it. Values are weak, so a style whose presenter
	 was garbage-collected can be purged from the stylesheet."

	^ GeneratedOwners ifNil: [ GeneratedOwners := WeakValueDictionary new ]

]

{ #category : 'generated styles' }
StyleManager class >> purgeDeadStylesIn: anApplication [
	"Remove generated styles whose presenter no longer exists."

	| sheet prefix |
	sheet := anApplication styleSheet.
	prefix := self generatedPrefix.
	sheet styles: (sheet styles reject: [ :each |
		each isStyleClass and: [
			(each name beginsWith: prefix) and: [
				(self owners at: each name ifAbsent: [ nil ]) isNil ] ] ])

]

{ #category : 'generated styles' }
StyleManager class >> removeStyleNamed: aName from: anApplication [

	| sheet |
	anApplication ifNil: [ ^ self ].
	sheet := anApplication styleSheet.
	sheet styles: (sheet styles reject: [ :each |
		each isStyleClass and: [ each name = aName ] ])

]

{ #category : 'style' }
StyleManager >> stonFromProperties: dict [
	"Converts a dictionary of style properties into a STON-style string representation.
Groups the properties into logical Spec categories:

Font: for font-related attributes (fontSize, bold, italic, name)

Draw: for visual appearance (color, backgroundColor)

Geometry: for sizing and layout (width, height, etc.)

Container: for borders and padding

Each section is output as a STON block, ready to be parsed by Spec."

	| container font draw geometry text sections |
	container := OrderedCollection new.
	font := OrderedCollection new.
	draw := OrderedCollection new.
	geometry := OrderedCollection new.
	text := OrderedCollection new.
	sections := OrderedCollection new.

	dict keysAndValuesDo: [ :k :v |
			(k = #borderColor or: [ #( #borderWidth #padding ) includes: k ])
				ifTrue: [ container add: k -> v ].

			(k = #fontSize or: [
				 k = #bold or: [ #( #italic #name ) includes: k ] ]) ifTrue: [
					| targetKey |
					targetKey := k = #fontSize
						             ifTrue: [ #size ]
						             ifFalse: [ k ].
					font add: targetKey -> v ].
			(#( #color #backgroundColor ) includes: k) ifTrue: [
				draw add: k -> v ].

			(#( height width minHeight maxHeight hResizing vResizing )
				 includes: k) ifTrue: [ geometry add: k -> v ] ].

	container isEmpty ifFalse: [
		sections add: 'Container { ' , (self stonMap: container) , ' }' ].
	font isEmpty ifFalse: [
		sections add: 'Font { ' , (self stonMap: font) , ' }' ].
	draw isEmpty ifFalse: [
		sections add: 'Draw { ' , (self stonMap: draw) , ' }' ].
	geometry isEmpty ifFalse: [
		sections add: 'Geometry { ' , (self stonMap: geometry) , ' }' ].

	^ String streamContents: [ :stream |
			  sections doWithIndex: [ :part :i |
					  stream nextPutAll: part.
					  i < sections size ifTrue: [ stream nextPutAll: ', ' ] ] ]
]

{ #category : 'style' }
StyleManager >> stonMap: assocCollection [
	"Takes a collection of associations (key -> value) and returns a formatted string in STON syntax
	 for inclusion in a style block. Color objects are written as #RRGGBB."

	| strings |
	strings := assocCollection collect: [ :each |
		| keyStr value valStr |
		keyStr := each key storeString.
		value := each value.
		valStr := value isColor
			ifTrue: [ '#' , value asHexString ]
			ifFalse: [ value storeString ].
		((valStr beginsWith: '''') and: [ valStr endsWith: '''' ])
			ifTrue: [ valStr := valStr copyFrom: 2 to: valStr size - 1 ].
		keyStr , ': ' , valStr ].

	^ String streamContents: [ :s |
		strings doWithIndex: [ :str :i |
			s nextPutAll: str.
			i < strings size ifTrue: [ s nextPutAll: ', ' ] ] ]

]
