# Represents a single lexical unit from source code
class Token
  attr_reader :type, :text, :start_index, :end_index

  def initialize(type, text, start_index, end_index)
    @type        = type # Symbol identifying the kind of token (e.g. :integer_literal, :plus)
    @text        = text # The exact source text that produced this token
    @start_index = start_index # Index of the first character in the source string
    @end_index   = end_index # Index of the last character in the source string
  end

  def to_s
    "Token(#{@type}, #{@text.inspect}, #{@start_index}..#{@end_index})"
  end
end