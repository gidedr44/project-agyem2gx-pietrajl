require_relative 'Nodes'

class Parser

  # Maps token type => node class for each group of left-associative binary operators
  # Using a hash here avoids repeating the same if/elsif chain in every level method
  # Each level method just looks up the current token in its table

  LEVEL0_OPS = { or: Or }
  LEVEL1_OPS = { and: And }
  LEVEL2_OPS = { eq: Equals,
                 neq: NotEquals }
  LEVEL3_OPS = { lt: LessThan,
                 lte: LessThanOrEqual,
                 gt: GreaterThan,
                 gte: GreaterThanOrEqual }
  LEVEL4_OPS = { pipe: BitwiseOr,
                 caret: BitwiseXor }
  LEVEL5_OPS = { ampersand: BitwiseAnd }
  LEVEL6_OPS = { left_shift:  LeftShift,
                 right_shift: RightShift }
  LEVEL7_OPS = { plus: Add,
                 minus: Subtract }
  LEVEL8_OPS = { star: Multiply,
                 slash: Divide,
                 percent: Modulo }

  def initialize(tokens)
    @tokens = tokens
    @i      = 0
  end

  # Runs through the tokens and returns the root of the AST
  def parse
    node = block
    if @i < @tokens.length
      tok = @tokens[@i]
      raise "Unexpected token #{tok.text.inspect} at index #{tok.start_index}"
    end
    node
  end

  private

  # utility methods

  # Returns true if the current token has the given type.
  def has(type)
    @i < @tokens.length && @tokens[@i].type == type
  end

  # Returns the current token and moves forward one token
  def advance
    tok = @tokens[@i]
    @i += 1
    tok
  end

  # Consumes a token of the expected type, or raises a clear error
  def expect(type)
    if has(type)
      advance
    elsif @i >= @tokens.length
      raise "Expected #{type} but reached end of input"
    else
      tok = @tokens[@i]
      raise "Expected #{type} but found #{tok.text.inspect} at index #{tok.start_index}"
    end
  end

  # grammar rules

  # block = statement ";" block
  #       | statement
  def block
    stmts = [statement]
    while has(:semicolon)
      advance  # eat the ";"
      stmts << statement
    end
    return stmts[0] if stmts.length == 1
    Block.new(stmts)
  end

  # statement = "print" expression
  #           | IDENTIFIER "=" expression
  #           | expression
  def statement
    if has(:print)
      advance
      Print.new(expression)
    elsif has(:identifier) && @i + 1 < @tokens.length && @tokens[@i + 1].type == :assign
      id_tok = advance   # eat the identifier
      advance            # eat the "="
      Assignment.new(expression, id_tok.text)
    else
      expression
    end
  end

  # expression = level0
  def expression
    level0
  end

  # each method follows the same pattern from the lecture:
  #   1 call the next level down to get the left side
  #   2 loop while the current token is one of our operators
  #   3 look up the node class in the hash, build the node, accumulate into left
  # This replaces the if/elsif chain we would otherwise need in each method.

  # level0 = level0 "||" level1 | level1
  def level0
    left = level1
    while LEVEL0_OPS.key?(@tokens[@i]&.type)
      op = advance
      right = level1
      left  = LEVEL0_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level1 = level1 "&&" level2 | level2
  def level1
    left = level2
    while LEVEL1_OPS.key?(@tokens[@i]&.type)
      op = advance
      right = level2
      left  = LEVEL1_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level2 = level2 "==" level3 | level2 "!=" level3 | level3
  def level2
    left = level3
    while LEVEL2_OPS.key?(@tokens[@i]&.type)
      op = advance
      right = level3
      left  = LEVEL2_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level3 = level3 "<" level4 | level3 "<=" level4 | ... | level4
  def level3
    left = level4
    while LEVEL3_OPS.key?(@tokens[@i]&.type)
      op = advance
      right = level4
      left  = LEVEL3_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level4 = level4 "|" level5 | level4 "^" level5 | level5
  def level4
    left = level5
    while LEVEL4_OPS.key?(@tokens[@i]&.type)
      op    = advance
      right = level5
      left  = LEVEL4_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level5 = level5 "&" level6 | level6
  def level5
    left = level6
    while LEVEL5_OPS.key?(@tokens[@i]&.type)
      op    = advance
      right = level6
      left  = LEVEL5_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level6 = level6 "<<" level7 | level6 ">>" level7 | level7
  def level6
    left = level7
    while LEVEL6_OPS.key?(@tokens[@i]&.type)
      op    = advance
      right = level7
      left  = LEVEL6_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level7 = level7 "+" level8 | level7 "-" level8 | level8
  def level7
    left = level8
    while LEVEL7_OPS.key?(@tokens[@i]&.type)
      op    = advance
      right = level8
      left  = LEVEL7_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level8 = level8 "*" level9 | level8 "/" level9 | level8 "%" level9 | level9
  def level8
    left = level9
    while LEVEL8_OPS.key?(@tokens[@i]&.type)
      op    = advance
      right = level9
      left  = LEVEL8_OPS[op.type].new(left, right, left.start_index, right.end_index)
    end
    left
  end

  # level9 = level10 "**" level9 | level10
  # Right-associative — safe to recurse directly, no infinite recursion risk.
  def level9
    base = level10
    if has(:double_star)
      advance
      exp = level9  # recurse right
      Exponentiate.new(base, exp, base.start_index, exp.end_index)
    else
      base
    end
  end

  # level10 = "-" level10 | "!" level10 | "~" level10 | level11
  # Right-associative unary — also safe to recurse directly.
  def level10
    if has(:minus)
      tok   = advance
      inner = level10
      Negate.new(inner, tok.start_index, inner.end_index)
    elsif has(:bang)
      tok   = advance
      inner = level10
      Not.new(inner, tok.start_index, inner.end_index)
    elsif has(:tilde)
      tok   = advance
      inner = level10
      BitwiseNot.new(inner, tok.start_index, inner.end_index)
    else
      level11
    end
  end

  # level11 = levelN ".to_i" | levelN ".to_f" | levelN
  def level11
    node = levelN
    if has(:to_i)
      tok = advance
      FloatToInt.new(node, node.start_index, tok.end_index)
    elsif has(:to_f)
      tok = advance
      IntToFloat.new(node, node.start_index, tok.end_index)
    else
      node
    end
  end

  # levelN = INTEGER | FLOAT | "true" | "false" | "null" | IDENTIFIER | "(" expression ")"
  def levelN
    if @i >= @tokens.length
      raise "Unexpected end of input — expected an expression"
    end

    tok = @tokens[@i]

    if has(:integer_literal)
      advance
      Int_Primitive.new(tok.text.to_i, tok.start_index, tok.end_index)

    elsif has(:float_literal)
      advance
      Float_Primitive.new(tok.text.to_f, tok.start_index, tok.end_index)

    elsif has(:true_literal)
      advance
      Boolean_Primitive.new(true, tok.start_index, tok.end_index)

    elsif has(:false_literal)
      advance
      Boolean_Primitive.new(false, tok.start_index, tok.end_index)

    elsif has(:null_literal)
      advance
      Null_Primitive.new(tok.start_index, tok.end_index)

    elsif has(:string_literal)
      advance
      raw = tok.text[1..-2] # strip surrounding quotes
      String_Primitive.new(raw, tok.start_index, tok.end_index)

    elsif has(:identifier)
      advance
      Variable.new(tok.text, tok.start_index, tok.end_index)

    elsif has(:lparen)
      advance # eat "("
      inner = expression
      expect(:rparen) # eat ")" or raise an error
      inner

    else
      raise "Unexpected token #{tok.text.inspect} at index #{tok.start_index}"
    end
  end

end