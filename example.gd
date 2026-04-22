extends TextEdit

@export_multiline() var some_multiline: String
@export_multiline("monospace") var monospaced: String
@export_multiline("no_wrap") var no_wrap: String
@export_custom(PROPERTY_HINT_EXPRESSION, "") var expression: String
