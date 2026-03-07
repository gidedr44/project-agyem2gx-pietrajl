require_relative 'Nodes'

class Parser

  def initialize(tokens)
    @tokens = tokens
    @pos    = 0
  end

  # public entry point 

  # Parse the full token stream and return the root AST node.
  def parse
    node = block
    unless @pos >= @tokens.length
      tok = current
      raise "Unexpected token #{tok.text.inspect} at index #{tok.start_index}"
    end
    node
  end

  private

  # cursor helpers 

  def current
    @tokens[@pos]
  end

  # Returns true if the current token has the given type.
  def has?(type)
    @pos < @tokens.length && current.type == type
  end

  # Advance and return the consumed token.
  def advance
    tok  = @tokens[@pos]
    @pos += 1
    tok
  end

  # Consume a token of the expected type or raise a descriptive error.
  def expect(type)
    unless has?(type)
      if @pos >= @tokens.length
        raise "Expected #{type} but reached end of input"
      else
        tok = current
        raise "Expected #{type} but found #{tok.text.inspect} at index #{tok.start_index}"
      end
    end
    advance
  end

  # grammar rules 

  # <block> ::= <statement> ( ";" <statement> )*
  def block
    stmts = [statement]
    while has?(:semicolon)
      advance   # consume ";"
      stmts << statement
    end
    return stmts[0] if stmts.length == 1
    Block.new(stmts)
  end

  # <statement> ::= <print_stmt> | <assign_stmt> | <expression>
  def statement
    if has?(:print)
      print_stmt
    elsif has?(:identifier) && @pos + 1 < @tokens.length && @tokens[@pos + 1].type == :assign
      assign_stmt
    else
      expression
    end
  end

  # <print_stmt> ::= "print" <expression>
  def print_stmt
    tok   = expect(:print)
    start = tok.start_index
    expr  = expression
    Print.new(expr)
  end

  # <assign_stmt> ::= IDENTIFIER "=" <expression>
  def assign_stmt
    id_tok = expect(:identifier)
    expect(:assign)
    expr   = expression
    Assignment.new(expr, id_tok.text)
  end

  # <expression> ::= <level0>
  def expression
    level0
  end

  # level0: || (left-associative)
  def level0
    left = level1
    while has?(:or)
      op    = advance
      right = level1
      left  = Or.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level1: && (left-associative)
  def level1
    left = level2
    while has?(:and)
      op    = advance
      right = level2
      left  = And.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level2: == != (left-associative)
  def level2
    left = level3
    while has?(:eq) || has?(:neq)
      op    = advance
      right = level3
      klass = op.type == :eq ? Equals : NotEquals
      left  = klass.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level3: < <= > >= (left-associative)
  def level3
    left = level4
    while has?(:lt) || has?(:lte) || has?(:gt) || has?(:gte)
      op    = advance
      right = level4
      klass = case op.type
              when :lt  then LessThan
              when :lte then LessThanOrEqual
              when :gt  then GreaterThan
              when :gte then GreaterThanOrEqual
              end
      left  = klass.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level4: | ^ (left-associative)
  def level4
    left = level5
    while has?(:pipe) || has?(:caret)
      op    = advance
      right = level5
      klass = op.type == :pipe ? BitwiseOr : BitwiseXor
      left  = klass.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level5: & (left-associative)
  def level5
    left = level6
    while has?(:ampersand)
      advance
      right = level6
      left  = BitwiseAnd.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level6: << >> (left-associative)
  def level6
    left = level7
    while has?(:left_shift) || has?(:right_shift)
      op    = advance
      right = level7
      klass = op.type == :left_shift ? LeftShift : RightShift
      left  = klass.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level7: + - (left-associative)
  def level7
    left = level8
    while has?(:plus) || has?(:minus)
      op    = advance
      right = level8
      klass = op.type == :plus ? Add : Subtract
      left  = klass.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level8: * / % (left-associative)
  def level8
    left = level9
    while has?(:star) || has?(:slash) || has?(:percent)
      op    = advance
      right = level9
      klass = case op.type
              when :star    then Multiply
              when :slash   then Divide
              when :percent then Modulo
              end
      left  = klass.new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level9: ** (right-associative — direct recursion is safe)
  def level9
    base = level10
    if has?(:double_star)
      advance
      exp  = level9   # right-recursive
      Exponentiate.new(base, exp, base.start_index, exp.end_index)
    else
      base
    end
  end

  # level10: unary prefix - ! ~ (right-associative)
  def level10
    if has?(:minus)
      tok  = advance
      inner = level10
      Negate.new(inner, tok.start_index, inner.end_index)
    elsif has?(:bang)
      tok  = advance
      inner = level10
      Not.new(inner, tok.start_index, inner.end_index)
    elsif has?(:tilde)
      tok  = advance
      inner = level10
      BitwiseNot.new(inner, tok.start_index, inner.end_index)
    else
      level11
    end
  end

  # level11: postfix cast .to_i / .to_f
  def level11
    node = level12
    if has?(:to_i)
      tok  = advance
      FloatToInt.new(node, node.start_index, tok.end_index)
    elsif has?(:to_f)
      tok  = advance
      IntToFloat.new(node, node.start_index, tok.end_index)
    else
      node
    end
  end

  # level12: atoms
  def level12
    tok = current

    if tok.nil?
      raise "Unexpected end of input — expected an expression"
    end

    case tok.type

    when :integer_literal
      advance
      Int_Primitive.new(tok.text.to_i, tok.start_index, tok.end_index)

    when :float_literal
      advance
      Float_Primitive.new(tok.text.to_f, tok.start_index, tok.end_index)

    when :true_literal
      advance
      Boolean_Primitive.new(true, tok.start_index, tok.end_index)

    when :false_literal
      advance
      Boolean_Primitive.new(false, tok.start_index, tok.end_index)

    when :null_literal
      advance
      Null_Primitive.new(tok.start_index, tok.end_index)

    when :string_literal
      advance
      # Strip surrounding quotes to get the raw string value
      raw = tok.text[1..-2]
      String_Primitive.new(raw, tok.start_index, tok.end_index)

    when :identifier
      advance
      Variable.new(tok.text, tok.start_index, tok.end_index)

    when :lparen
      advance  # consume '('
      inner = expression
      expect(:rparen)
      inner

    else
      raise "Unexpected token #{tok.text.inspect} at index #{tok.start_index}"
    end
  end

end