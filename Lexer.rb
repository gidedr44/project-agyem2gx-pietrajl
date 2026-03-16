require_relative 'Token'

class Lexer

  KEYWORDS = {
    'true'  => :true_literal,
    'false' => :false_literal,
    'null'  => :null_literal,
    'print' => :print,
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

      # string literal
      if has('"')
        capture           # opening quote
        while @position < @source.length && !has('"')
          capture
        end
        if @position >= @source.length
          raise "Unterminated string literal starting at index #{@start}"
        end
        capture           # closing quote
        token = emit_token(:string_literal)
        tokens.push(token)

      # number: integer or float
      elsif has_digit
        while has_digit
          capture
        end
        if has('.') && has_digit2
          capture         # consume the '.'
          while has_digit
            capture
          end
          token = emit_token(:float_literal)
          tokens.push(token)
        else
          token = emit_token(:integer_literal)
          tokens.push(token)
        end

      # identifier or keyword
      elsif has_letter
        while has_letter || has_digit
          capture
        end
        # check if the buffered word is a keyword
        word = @buffer
        type = KEYWORDS.fetch(word, :identifier)
        token = emit_token(type)
        tokens.push(token)

      # dot cast: .to_i or .to_f
      elsif has('.') && has_letter2
        capture           # consume '.'
        while has_letter || has_digit
          capture
        end
        case @buffer
        when '.to_i'
          token = emit_token(:to_i)
          tokens.push(token)
        when '.to_f'
          token = emit_token(:to_f)
          tokens.push(token)
        else
          raise "Unknown cast #{@buffer.inspect} at index #{@start}"
        end

      # two-character operators — check the second character before capturing
      elsif has('*') && has2('*')
        capture; capture
        token = emit_token(:double_star)
        tokens.push(token)

      elsif has('<') && has2('<')
        capture; capture
        token = emit_token(:left_shift)
        tokens.push(token)

      elsif has('>') && has2('>')
        capture; capture
        token = emit_token(:right_shift)
        tokens.push(token)

      elsif has('<') && has2('=')
        capture; capture
        token = emit_token(:lte)
        tokens.push(token)

      elsif has('>') && has2('=')
        capture; capture
        token = emit_token(:gte)
        tokens.push(token)

      elsif has('=') && has2('=')
        capture; capture
        token = emit_token(:eq)
        tokens.push(token)

      elsif has('!') && has2('=')
        capture; capture
        token = emit_token(:neq)
        tokens.push(token)

      elsif has('&') && has2('&')
        capture; capture
        token = emit_token(:and)
        tokens.push(token)

      elsif has('|') && has2('|')
        capture; capture
        token = emit_token(:or)
        tokens.push(token)

      # single-character operators and punctuation
      elsif has('+')
        capture
        token = emit_token(:plus)
        tokens.push(token)

      elsif has('-')
        capture
        token = emit_token(:minus)
        tokens.push(token)

      elsif has('*')
        capture
        token = emit_token(:star)
        tokens.push(token)

      elsif has('/')
        capture
        token = emit_token(:slash)
        tokens.push(token)

      elsif has('%')
        capture
        token = emit_token(:percent)
        tokens.push(token)

      elsif has('<')
        capture
        token = emit_token(:lt)
        tokens.push(token)

      elsif has('>')
        capture
        token = emit_token(:gt)
        tokens.push(token)

      elsif has('!')
        capture
        token = emit_token(:bang)
        tokens.push(token)

      elsif has('&')
        capture
        token = emit_token(:ampersand)
        tokens.push(token)

      elsif has('|')
        capture
        token = emit_token(:pipe)
        tokens.push(token)

      elsif has('^')
        capture
        token = emit_token(:caret)
        tokens.push(token)

      elsif has('~')
        capture
        token = emit_token(:tilde)
        tokens.push(token)

      elsif has('=')
        capture
        token = emit_token(:assign)
        tokens.push(token)

      elsif has('(')
        capture
        token = emit_token(:lparen)
        tokens.push(token)

      elsif has(')')
        capture
        token = emit_token(:rparen)
        tokens.push(token)

      elsif has(';')
        capture
        token = emit_token(:semicolon)
        tokens.push(token)

      else
        raise "Unexpected character #{@source[@position].inspect} at index #{@position}"
      end

    end

    tokens
  end

  #helper methods 

  # Returns true if the current character equals ch
  def has(ch)
    @position < @source.length && @source[@position] == ch
  end

  # Returns true if the next character (one ahead) equals ch
  def has2(ch)
    @position + 1 < @source.length && @source[@position + 1] == ch
  end

  # Returns true if the current character is a digit
  def has_digit
    return false if @position >= @source.length
    ch = @source[@position]
    ch >= '0' && ch <= '9'
  end

  # Returns true if the next character (one ahead) is a digit
  def has_digit2
    return false if @position + 1 >= @source.length
    ch = @source[@position + 1]
    ch >= '0' && ch <= '9'
  end

  # Returns true if the current character is a letter or underscore
  def has_letter
    return false if @position >= @source.length
    ch = @source[@position]
    (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || ch == '_'
  end

  # Returns true if the next character (one ahead) is a letter or underscore
  def has_letter2
    return false if @position + 1 >= @source.length
    ch = @source[@position + 1]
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