Class {
	#name : 'ButtonPresenter',
	#superclass : 'BasePresenter',
	#category : 'SpecComponentsLibrary-BaseComponents',
	#package : 'SpecComponentsLibrary',
	#tag : 'BaseComponents'
}

{ #category : 'style' }
ButtonPresenter >> fontColor: aColor [

	self color: aColor

]

{ #category : 'initialization' }
ButtonPresenter >> initializePresenters [

	| tmp1 |
	super initializePresenters.
	tmp1 := SpButtonPresenter new.
	self focusOrder add: tmp1.
	self mainPresenter: tmp1
]

{ #category : 'accessing' }
ButtonPresenter >> label [

	^ self mainPresenter label
]

{ #category : 'accessing' }
ButtonPresenter >> label: arg1 [

	self mainPresenter label: arg1
]

{ #category : 'events' }
ButtonPresenter >> onClick: arg1 [

	self mainPresenter action: arg1
]
