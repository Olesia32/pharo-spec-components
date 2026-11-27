Class {
	#name : 'LabelPresenter',
	#superclass : 'BasePresenter',
	#category : 'SpecComponentsLibrary-BaseComponents',
	#package : 'SpecComponentsLibrary',
	#tag : 'BaseComponents'
}

{ #category : 'initialization' }
LabelPresenter >> initializePresenters [

	| tmp1 |
	super initializePresenters.
	tmp1 := SpLabelPresenter new.
	self focusOrder add: tmp1.
	self mainPresenter: tmp1
]

{ #category : 'accessing' }
LabelPresenter >> text [

	^ mainPresenter label
]

{ #category : 'accessing' }
LabelPresenter >> text: arg1 [

	mainPresenter label: arg1
]
