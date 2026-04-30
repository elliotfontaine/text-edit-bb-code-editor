@tool
class_name BBCodeParser
extends RefCounted

## Slot types representing where a caret position falls within a tag.
enum Slot {
	OUTSIDE, ## Not inside any tag
	TAG_NAME, ## In the tag name, e.g. [b|] or [/b|]
	DIRECT_VALUE, ## After = with no key, e.g. [color=re|d]
	OPTION_KEY, ## In an option key, e.g. [img wid|th=100]
	OPTION_VALUE, ## In an option value, e.g. [img width=10|0]
	IN_QUOTES, ## Inside a quoted string (no completion)
}

# [^\[\]"']* stops at quotes so "str]i[ng" or 'str]i[ng' doesn't break the tag boundary
static var _tag_re := RegEx.create_from_string(r"\[/?[^\[\]\"']*(?:(?:\"[^\"]*\"|'[^']*')[^\[\]\"']*)*\]")
# Captures tag name right after [ or [/
static var _tagname_re := RegEx.create_from_string(r"^\[/?([a-zA-Z][a-zA-Z0-9_]*)")
# Single value with no key name — e.g. [color=RED]
static var _single_val_re := RegEx.create_from_string(r"^(\s*=\s*)(\"[^\"]*\"|'[^']*'|[^\s\]\"']+)")
# Named options: key=value (value may be double- or single-quoted)
static var _opts_re := RegEx.create_from_string(r"([a-zA-Z][a-zA-Z0-9_-]*)(\s*=\s*)(\"[^\"]*\"|'[^']*'|[^\s\]\"']+)")


## Parses a line and returns all complete BBCode tags found.
func parse_line(text: String) -> Array[ParsedTag]:
	var result: Array[ParsedTag] = []

	for tag_match in _tag_re.search_all(text):
		var tag := ParsedTag.new()
		tag.start = tag_match.get_start()
		tag.end = tag_match.get_end()
		var tag_str := tag_match.get_string()
		tag.is_closing = tag_str.begins_with("[/")

		var name_match := _tagname_re.search(tag_str)
		if name_match:
			tag.name = name_match.get_string(1)
			tag.name_start = tag.start + name_match.get_start(1)
			tag.name_end = tag.start + name_match.get_end(1)
		else:
			tag.name = ""
			tag.name_start = tag.start + (2 if tag.is_closing else 1)
			tag.name_end = tag.name_start

		var name_end_local: int = name_match.get_end() if name_match else (2 if tag.is_closing else 1)
		var opts_str := tag_str.substr(name_end_local)
		var opts_offset := tag.start + name_end_local

		var single_value := _single_val_re.search(opts_str)
		if single_value:
			var opt := ParsedOption.new()
			opt.eq_start = opts_offset + single_value.get_start(1)
			opt.eq_end = opts_offset + single_value.get_end(1)
			opt.value_start = opts_offset + single_value.get_start(2)
			opt.value_end = opts_offset + single_value.get_end(2)
			tag.options.append(opt)

		for opt_match in _opts_re.search_all(opts_str):
			var opt := ParsedOption.new()
			opt.key_start = opts_offset + opt_match.get_start(1)
			opt.key_end = opts_offset + opt_match.get_end(1)
			opt.eq_start = opts_offset + opt_match.get_start(2)
			opt.eq_end = opts_offset + opt_match.get_end(2)
			opt.value_start = opts_offset + opt_match.get_start(3)
			opt.value_end = opts_offset + opt_match.get_end(3)
			tag.options.append(opt)

		result.append(tag)

	return result


## Finds the completion slot at a given caret position within a parsed line.
func find_slot(tags: Array[ParsedTag], caret_col: int, line_text: String) -> CompletionContext:
	var context := CompletionContext.new()

	for tag in tags:
		if not tag.contains(caret_col):
			continue
		context.tag = tag

		# In tag name?
		#if caret_col >= tag.name_start and caret_col <= tag.name_end:
		if caret_col <= tag.name_end:
			context.slot = Slot.TAG_NAME
			context.token_start = tag.name_start
			context.token_end = tag.name_end
			return context

		# In one of the options?
		for opt in tag.options:
			if opt.key_start != -1 and caret_col >= opt.key_start and caret_col <= opt.key_end:
				context.slot = Slot.OPTION_KEY
				context.option = opt
				context.token_start = opt.key_start
				context.token_end = opt.key_end
				return context
			if caret_col >= opt.value_start and caret_col <= opt.value_end:
				context.option = opt
				context.slot = Slot.OPTION_VALUE if opt.key_start != -1 else Slot.DIRECT_VALUE
				context.token_start = opt.value_start
				context.token_end = opt.value_end
				return context

		# Inside the tag but between known elements — treat as OPTION_KEY (typing a new key).
		context.slot = Slot.OPTION_KEY
		context.token_start = caret_col
		context.token_end = caret_col
		return context

	return context


## Result of finding the slot at a caret position.
class CompletionContext:
	var slot: Slot = Slot.OUTSIDE
	## The enclosing tag (null if OUTSIDE)
	var tag: ParsedTag
	## The enclosing option (null if not in one)
	var option: ParsedOption
	## Start of the token under the caret (for replacement)
	var token_start: int = -1
	## End of the token under the caret (for replacement)
	var token_end: int = -1


## A parsed option within a tag — either a single value [color=red] or named options [img width=100].
class ParsedOption:
	var key_start: int = -1 ## -1 if single value (no key)
	var key_end: int = -1
	var eq_start: int
	var eq_end: int
	var value_start: int
	var value_end: int


## A parsed BBCode tag with its components and ranges.
class ParsedTag:
	var start: int ## Position of the opening [
	var end: int ## Position right after the closing ]
	var is_closing: bool ## True for [/b], false for [b]
	var name_start: int
	var name_end: int
	var name: String
	var options: Array[ParsedOption] = []


	func contains(col: int) -> bool:
		return col > start and col < end
