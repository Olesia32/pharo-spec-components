Extension { #name : 'SpFontStyle' }

{ #category : '*SpecComponentsLibrary' }
SpFontStyle >> calculateDefinedFont [
	"Ask LogicalFont for a font that already has the requested weight and slant.
	 The original implementation took whatever regular font LogicalFont returned
	 (usually the shared system font: StandardFonts defaultFont = listFont = menuFont = buttonFont)
	 and then sent it forceBold / forceItalicOrOblique, mutating it for the whole image."

	^ LogicalFont
		familyName: self calculateFontName
		pointSize: self calculateFontSize
		stretchValue: 5
		weightValue: (self isBold ifTrue: [ 700 ] ifFalse: [ 400 ])
		slantValue: (self isItalic ifTrue: [ 1 ] ifFalse: [ 0 ])

]
