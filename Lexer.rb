require_relative 'Token'

class Lexer

  KEYWORDS = {
    'true'  => :true_literal,
    'false' => :false_literal,
    'null'  => :null_literal,
    'print' => :print,
    'if'       => :if,
    'else'     => :else,
    'end'      => :end,      
    'while'    => :while,
    'for'      => :for,
    'in'       => :in,      
    'function' => :function,
    'return'   => :return,
  }

  TWO_CHAR_OPS = {
    '**' => :double_star,
    '<<' => :left_shift,
    '>>' => :right_shift,
    '<=' => :lte,
    '>=' => :gte,
    '==' => :eq,
    '!=' => :neq,
    '&&' => :and,
    '||' => :or,
    '..' => :range,
  }

  ONE_CHAR_OPS = {
    '+' => :plus,
    '-' => :minus,
    '*' => :star,
    '/' => :slash,
    '%' => :percent,
    '<' => :lt,
    '>' => :gt,
    '!' => :bang,
    '&' => :ampersand,
    '|' => :pipe,
    '^' => :caret,
    '~' => :tilde,
    '=' => :assign,
    '(' => :lparen,
    ')' => :rparen,
    ';' => :semicolon,
    ','  => :comma,
  }

  def initialize(source)
    @source   = source
    @position = 0
    @buffer   = ""
    @start    = 0   # tracks where the current token started
  end

  # Loops over the source and returns the completed list of tokens.
  def lex
    tokens = []

    while @position < @source.length

      # skip whitespace
      if has_whitespace
        @position += 1
        next
      end

      @start = @position  # mark where this token begins

      # go through and check using all helper functions
      # each helper consumes characters, fills the buffer, and returns a token
      token = 
        if has('"') then lex_string
        elsif has_digit then lex_number
        elsif has_letter then lex_identifier
        elsif has('.') && has_letter(1) then lex_cast
        else lex_operator
        end
      
      tokens.push(token)
    end

    tokens

  end

  # --- LEXER helper methods ---

  # Consumes a ", raises an error if the string is never closed with another "
  def lex_string
    capture # eat opening "
    while @position < @source.length && !has('"')
      capture # eat everything inside
    end
    raise "Unterminated string literal starting at index #{@start}" if @position >= @source.length
    capture # eat the closing "
    emit_token(:string_literal)
  end

  # Consumes an integer or float literal
  def lex_number
    capture while has_digit # eat all leading digits
    if has('.') && has_digit(1)
      capture # eat .
      capture while has_digit # eat rest of the float's fractional digits
      emit_token(:float_literal)
    else
      emit_token(:integer_literal) # if it doesn't have a . then its an integer
    end
  end

  # Consumes an identifier or keyword
  def lex_identifier
    capture while has_letter || has_digit # eat the full thing
    type = KEYWORDS.fetch(@buffer, :identifier) # keyword or identifier
    emit_token(type)
  end

  # Consumes a dot-cast expression (.to_i or .to_f)
  def lex_cast
    capture # eat the .
    capture while has_letter || has_digit # eat the method name
    case @buffer
    when '.to_i' then emit_token(:to_i)
    when '.to_f' then emit_token(:to_f)
    else raise "Unknown cast #{@buffer.inspect} at index #{@start}"
    end
  end

  # Consumes an operator token by checking the hash tables
  # two-character operators like (**, ==) are tested first so they aren't treated as one-char operators
  def lex_operator

    two = @source[@position, 2] # 1. check the two-char table first
    if TWO_CHAR_OPS.key?(two)
      capture; capture # eat the double char op
      return emit_token(TWO_CHAR_OPS[two])
    end

    one = @source[@position] # 2. check the one-char table last
    if ONE_CHAR_OPS.key?(one)
      capture # eat the single char op
      return emit_token(ONE_CHAR_OPS[one])
    end

    # 3. if nothing matches raise an error
    raise "Unexpected character #{one.inspect} at index #{@position}"
  end

  # --- INSPECTING helper methods ---

  # Returns true if the current character at position + offset equals the ch
  def has(ch, offset = 0)
    idx = @position + offset
    idx < @source.length && @source[idx] == ch
  end

  # Returns true if the current character at position + offset is a digit (0-9)
  def has_digit(offset = 0)
    idx = @position + offset
    return false if idx >= @source.length
    ch = @source[idx]
    ch >= '0' && ch <= '9'
  end

  # Returns true if the current character is a letter or underscore
  def has_letter(offset = 0)
    idx = @position + offset
    return false if idx >= @source.length
    ch = @source[idx]
    (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || ch == '_'
  end

  # Returns true if the current character is whitespace
  def has_whitespace
    return false if @position >= @source.length
    ch = @source[@position]
    ch == ' ' || ch == "\t" || ch == "\n" || ch == "\r"
  end

  # Consumes the current character into the buffer and advances
  def capture
    @buffer += @source[@position]
    @position += 1
  end

  # Builds a Token from the buffer, then clears the buffer and returns the token
  # start_index is @start (set before the first capture of this token)
  # end_index is @position - 1 (the last character just captured)
  def emit_token(type)
    token = Token.new(type, @buffer, @start, @position - 1)
    @buffer = ""
    token
  end

end