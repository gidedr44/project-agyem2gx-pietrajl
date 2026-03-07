# Converts a source string into a list of Tokens
# Strategy: maintain a cursor @i. On each iteration
require_relative 'Token'

class Lexer

  # Single-character tokens that are never part of a multi-char token
  SIMPLE_TOKENS = {
    '(' => :lparen,
    ')' => :rparen,
    ';' => :semicolon,
    '%' => :percent,
    '^' => :caret,
    '~' => :tilde,
  }

  # Keywords → token types
  KEYWORDS = {
    'true' => :true_literal,
    'false' => :false_literal,
    'null' => :null_literal,
    'print' => :print,
  }

  def initialize(source)
    @source = source
    @i      = 0           # current cursor position
    @tokens = []
  end

  # Public entry point, lex the entire source and return the token list.
  def tokenize
    while @i < @source.length
      skip_whitespace
      break if @i >= @source.length

      token = next_token
      @tokens << token if token
    end
    @tokens
  end

  private

  # helpers 

  # Returns true if the character at the current cursor matches pattern
  # pattern can be a String or Regexp
  def has?(pattern)
    return false if @i >= @source.length
    ch = @source[@i]
    pattern.is_a?(Regexp) ? ch =~ pattern : ch == pattern
  end

  # Returns the character at @i + offset without advancing
  def peek(offset = 0)
    @source[@i + offset]
  end

  # Advances the cursor by n positions
  def advance(n = 1)
    @i += n
  end

  # Builds and returns a Token, advancing @i past the captured text
  def emit_token(type, start_i, end_i)
    text = @source[start_i..end_i]
    advance(end_i - start_i + 1 - (@i - start_i))   # position @i just after end_i
    @i = end_i + 1
    Token.new(type, text, start_i, end_i)
  end

  def skip_whitespace
    advance while @i < @source.length && @source[@i] =~ /\s/
  end

  # tokenisers

  def next_token
    start_i = @i
    ch      = @source[@i]

    # string literal
    if ch == '"'
      return lex_string(start_i)
    end

    # numeric literal
    if ch =~ /[0-9]/
      return lex_number(start_i)
    end

    # identifier / keyword
    if ch =~ /[a-zA-Z_]/
      return lex_word(start_i)
    end

    # casting postfix — checked BEFORE dot becomes an error
    # .to_i  /  .to_f
    if ch == '.' && peek(1) =~ /[a-zA-Z]/
      return lex_dot_cast(start_i)
    end

    # two-character tokens
    two = @source[@i, 2]
    case two
    when '**'
      @i += 2; return Token.new(:double_star, '**', start_i, start_i + 1)
    when '<<'
      @i += 2; return Token.new(:left_shift, '<<', start_i, start_i + 1)
    when '>>'
      @i += 2; return Token.new(:right_shift, '>>', start_i, start_i + 1)
    when '<='
      @i += 2; return Token.new(:lte, '<=', start_i, start_i + 1)
    when '>='
      @i += 2; return Token.new(:gte, '>=', start_i, start_i + 1)
    when '=='
      @i += 2; return Token.new(:eq, '==', start_i, start_i + 1)
    when '!='
      @i += 2; return Token.new(:neq, '!=', start_i, start_i + 1)
    when '&&'
      @i += 2; return Token.new(:and, '&&', start_i, start_i + 1)
    when '||'
      @i += 2; return Token.new(:or, '||', start_i, start_i + 1)
    end

    # single character tokens
    if SIMPLE_TOKENS.key?(ch)
      type = SIMPLE_TOKENS[ch]
      @i += 1
      return Token.new(type, ch, start_i, start_i)
    end

    case ch
    when '+'
      @i += 1; return Token.new(:plus, '+', start_i, start_i)
    when '-'
      @i += 1; return Token.new(:minus, '-', start_i, start_i)
    when '*'
      @i += 1; return Token.new(:star, '*', start_i, start_i)
    when '/'
      @i += 1; return Token.new(:slash, '/', start_i, start_i)
    when '<'
      @i += 1; return Token.new(:lt, '<', start_i, start_i)
    when '>'
      @i += 1; return Token.new(:gt, '>', start_i, start_i)
    when '!'
      @i += 1; return Token.new(:bang, '!', start_i, start_i)
    when '&'
      @i += 1; return Token.new(:ampersand, '&', start_i, start_i)
    when '|'
      @i += 1; return Token.new(:pipe, '|', start_i, start_i)
    when '='
      @i += 1; return Token.new(:assign, '=', start_i, start_i)
    end

    # unknown character
    raise "Unexpected character #{ch.inspect} at index #{start_i}"
  end

  def lex_string(start_i)
    @i += 1 # consume opening quote
    while @i < @source.length && @source[@i] != '"'
      @i += 1
    end
    raise "Unterminated string literal starting at index #{start_i}" if @i >= @source.length
    @i += 1 # consume closing quote
    end_i = @i - 1
    text  = @source[start_i..end_i]
    Token.new(:string_literal, text, start_i, end_i)
  end

  def lex_number(start_i)
    # consume digits
    @i += 1 while @i < @source.length && @source[@i] =~ /[0-9]/

    # check for decimal point followed by more digits to float
    if @i < @source.length && @source[@i] == '.' && @source[@i + 1] =~ /[0-9]/
      @i += 1 # consume "."
      @i += 1 while @i < @source.length && @source[@i] =~ /[0-9]/
      end_i = @i - 1
      Token.new(:float_literal, @source[start_i..end_i], start_i, end_i)
    else
      end_i = @i - 1
      Token.new(:integer_literal, @source[start_i..end_i], start_i, end_i)
    end
  end

  def lex_word(start_i)
    @i += 1 while @i < @source.length && @source[@i] =~ /[a-zA-Z0-9_]/
    end_i  = @i - 1
    text   = @source[start_i..end_i]
    type   = KEYWORDS.fetch(text, :identifier)
    Token.new(type, text, start_i, end_i)
  end

  def lex_dot_cast(start_i)
    @i += 1 # consume "."
    word_start = @i
    @i += 1 while @i < @source.length && @source[@i] =~ /[a-zA-Z0-9_]/
    end_i = @i - 1
    text  = @source[start_i..end_i]   # example ".to_i"
    case text
    when '.to_i'
      Token.new(:to_i, text, start_i, end_i)
    when '.to_f'
      Token.new(:to_f, text, start_i, end_i)
    else
      raise "Unknown postfix cast #{text.inspect} at index #{start_i}"
    end
  end
end