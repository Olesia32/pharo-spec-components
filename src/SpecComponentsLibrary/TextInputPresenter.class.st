Class {
	#name : 'TextInputPresenter',
	#superclass : 'BasePresenter',
	#instVars : [
		'isValidationField',
		'errorLabel',
		'validationRules',
		'isValid',
		'validationStatusModel'
	],
	#category : 'SpecComponentsLibrary-ValidatedInput',
	#package : 'SpecComponentsLibrary',
	#tag : 'ValidatedInput'
}

{ #category : 'adding' }
TextInputPresenter >> addValidationRule: arg1 message: arg2 [

	validationRules at: arg1 put: arg2
]

{ #category : 'adding' }
TextInputPresenter >> addValidationRules: arg1 [

	arg1 all do: [ :arg2 |
		self addValidationRule: arg2 key message: arg2 value ]
]

{ #category : 'initialization' }
TextInputPresenter >> connectPresenters [

	mainPresenter whenTextChangedDo: [ self validate ].
	self onValidationChangedDo: [ :arg1 |
			isValidationField ifTrue: [
					arg1
						ifTrue: [ self borderColor: '#green' ]
						ifFalse: [ self borderColor: '#red' ].
					self borderWidth: 1 ] ]
]

{ #category : 'layout' }
TextInputPresenter >> defaultLayout [

	| tmp1 |
	self generateAndApplyStyle.
	tmp1 := SpBoxLayout newTopToBottom.
	tmp1 add: mainPresenter.
	isValidationField ifTrue: [ tmp1 add: errorLabel ].
	^ tmp1 yourself
]

{ #category : 'initialization' }
TextInputPresenter >> initialize [

	super initialize
]

{ #category : 'initialization' }
TextInputPresenter >> initializePresenters [

	super initializePresenters.
	self mainPresenter: SpTextInputFieldPresenter new.
	errorLabel := LabelPresenter new.
	errorLabel owner: self.
	errorLabel
		text: '';
		color: '#red';
		fontSize: 10.
	errorLabel mainPresenter visibleIf: false.
	self focusOrder add: self mainPresenter.
	validationStatusModel := ValueHolder new.
	validationStatusModel contents: true.
	announcer := Announcer new.
	isValid := true.
	validationRules := Dictionary new.
	isValidationField := false

]

{ #category : 'accessing' }
TextInputPresenter >> isValid [

	^ isValid
]

{ #category : 'accessing' }
TextInputPresenter >> isValidationField [

	^ isValidationField
]

{ #category : 'accessing' }
TextInputPresenter >> isValidationField: arg1 [

	isValidationField := arg1.
	self defaultLayout
]

{ #category : 'events' }
TextInputPresenter >> onValidationChangedDo: arg1 [

	announcer
		when: ValidationStatusChanged
		do: [ :arg2 | arg1 value: arg2 newValue ]
		for: self
]

{ #category : 'accessing' }
TextInputPresenter >> placeholder: arg1 [

	mainPresenter placeholder: arg1
]

{ #category : 'accessing' }
TextInputPresenter >> text [

	^ mainPresenter text
]

{ #category : 'accessing' }
TextInputPresenter >> text: arg1 [

	mainPresenter text: arg1
]

{ #category : 'validation' }
TextInputPresenter >> validate [

	| tmp1 |
	isValidationField not ifTrue: [
			isValid := true.
			validationStatusModel contents: true.
			errorLabel mainPresenter visibleIf: false.
			^ true ].
	nil.
	tmp1 := self text.
	validationRules keysAndValuesDo: [ :arg1 :arg2 |
			(arg1 value: tmp1) ifFalse: [
					isValid := false.
					validationStatusModel contents: false.
					announcer announce:
						(ValidationStatusChanged new newValue: isValid).
					errorLabel text: arg2.
					errorLabel mainPresenter visibleIf: true.
					^ false ] ].
	isValid := true.
	validationStatusModel contents: true.
	announcer announce: (ValidationStatusChanged new newValue: isValid).
	errorLabel text: ''.
	errorLabel mainPresenter visibleIf: false.
	^ true
]
