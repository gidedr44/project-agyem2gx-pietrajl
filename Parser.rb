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

  # block/program = statement ";" block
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
  #           | "if" expression program else_part "end"
  #           | "while" expression program "end"
  #           | for_statement
  #           | function_statement
  #           | return_statement
  #           | expression
  def statement
    if has(:print)
      advance
      Print.new(expression)
    elsif has(:identifier) && @i + 1 < @tokens.length && @tokens[@i + 1].type == :assign
      id_tok = advance   # eat the identifier
      advance            # eat the "="
      Assignment.new(expression, id_tok.text)
    elsif has(:if)
      parse_if                
    elsif has(:while)
      parse_while
    elsif has(:for)
      parse_for
    elsif has(:function)
      parse_function_def
    elsif has(:return)
      parse_return
    else
      expression
    end
  end

  # "if" expression program else_part "end"
  def parse_if
    start_tok = advance
    condition = expression

    # Then block for statements before 'else' or 'end'
    then_stmts = []
    while !has(:else) && !has(:end)
      then_stmts << statement
      if has(:semicolon)
        advance
      end
    end
    then_block = then_stmts.size == 1 ? then_stmts.first : Block.new(then_stmts)

    # Else block, optional
    # else_part = "else" program
    #           | 
    else_block = nil
    if has(:else)
      advance
      else_stmts = []
      while !has(:end)
        else_stmts << statement
        if has(:semicolon)
          advance
        end
      end
      else_block = else_stmts.size == 1 ? else_stmts.first : Block.new(else_stmts)
    end

    expect(:end)
    If.new(condition, then_block, else_block,
          start_tok.start_index, @tokens[@i-1].end_index)
  end

  # "while" expression program "end"
  def parse_while
    start_tok = advance # remember where 'while' started
    condition = expression # parse the condition 

    # Collect body statements until we see the 'end' keyword
    body_stmts = []
    while !has(:end)
      body_stmts << statement # parse one statement like sum = sum + i
      # Consume semicolon if present, allows multiple statements per line
      if has(:semicolon)
        advance
      end
    end

    # Build a Block node from the collected statements
    body = body_stmts.size == 1 ? body_stmts.first : Block.new(body_stmts)

    expect(:end) # ensure the loop is closed with 'end'
    While.new(condition, body, start_tok.start_index, @tokens[@i-1].end_index)
  end

  # for_statement = "for" IDENTIFIER "in" expression ".." expression program "end"
  def parse_for
    start_tok = advance
    raise "Expected variable name after 'for'" unless has(:identifier)
    var_name = advance.text

    expect(:in)
    start_expr = expression
    expect(:range)        # '..' token
    end_expr = expression

    body_stmts = []
    while !has(:end)
      body_stmts << statement
      # Consume semicolon if present , also allows multiple statements per line
      if has(:semicolon)
        advance
      end
    end
    body = body_stmts.size == 1 ? body_stmts.first : Block.new(body_stmts)

    expect(:end)
    For.new(var_name, start_expr, end_expr, body,
            start_tok.start_index, @tokens[@i-1].end_index)
  end

  # function_statement = "function" IDENTIFIER "(" parameters ")" program "end"
  def parse_function_def
    start_tok = advance
    raise "Expected function name" unless has(:identifier)
    name = advance.text

    expect(:lparen)
    param_names = []
    unless has(:rparen)
      loop do
        raise "Expected parameter name" unless has(:identifier)
        param_names << advance.text
        break unless has(:comma)
        advance
      end
    end
    expect(:rparen)

    body_stmts = []
    while !has(:end)
      body_stmts << statement
      if has(:semicolon)
        advance
      end
    end
    body = body_stmts.size == 1 ? body_stmts.first : Block.new(body_stmts)

    expect(:end)
    FunctionDef.new(name, param_names, body,
                    start_tok.start_index, @tokens[@i-1].end_index)
  end

  # return_statement = "return" expression
  def parse_return
    start_tok = advance
    value = expression
    Return.new(value, start_tok.start_index, @tokens[@i - 1].end_index)
  end

  # expression = level0
  def expression
    level0
  end

  # LEFT-ASSOCIATIVE helper function
  # ops represents the LEVEL(?)_OPS hash for the cur level
  def left_associative(ops, next_lvl)
    left = next_lvl.call # parse left-hand side first
    while ops.key?(@tokens[@i]&.type) # loop as long as we see an op of that level
      op    = advance # eat the op token
      right = next_lvl.call # parse the right-hand side next
      left  = ops[op.type].new(left, right, left.start_index, right.end_index) # absorb them
    end
    left # return the fully accumulated node
  end

  # each method follows the same pattern from the lecture:
  #   1 call the next level down to get the left side
  #   2 loop while the current token is one of our operators
  #   3 look up the node class in the hash, build the node, accumulate into left
  # This replaces the if/elsif chain we would otherwise need in each method.

  # level0 = level0 "||" level1 | level1
  def level0 = left_associative(LEVEL0_OPS, method(:level1))

  # level1 = level1 "&&" level2 | level2
  def level1 = left_associative(LEVEL1_OPS, method(:level2))

  # level2 = level2 "==" level3 | level2 "!=" level3 | level3
  def level2 = left_associative(LEVEL2_OPS, method(:level3))

  # level3 = level3 "<" level4 | level3 "<=" level4 | ... | level4
  def level3 = left_associative(LEVEL3_OPS, method(:level4))

  # level4 = level4 "|" level5 | level4 "^" level5 | level5
  def level4 = left_associative(LEVEL4_OPS, method(:level5))

  # level5 = level5 "&" level6 | level6
  def level5 = left_associative(LEVEL5_OPS, method(:level6))

  # level6 = level6 "<<" level7 | level6 ">>" level7 | level7
  def level6 = left_associative(LEVEL6_OPS, method(:level7))

  # level7 = level7 "+" level8 | level7 "-" level8 | level8
  def level7 = left_associative(LEVEL7_OPS, method(:level8))

  # level8 = level8 "*" level9 | level8 "/" level9 | level8 "%" level9 | level9
  def level8 = left_associative(LEVEL8_OPS, method(:level9))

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
      id_tok = advance
      # After reading an identifier, look ahead to see if it's a function call
      if has(:lparen)
        # It's a function call! Parse arguments
        args = []
        advance # consume '('
        unless has(:rparen)
          loop do
            args << expression
            break unless has(:comma)
            advance
          end
        end
        expect(:rparen)
        FunctionCall.new(id_tok.text, args,
                        id_tok.start_index, @tokens[@i - 1].end_index)
      else
        # Just a variable reference
        Variable.new(id_tok.text, id_tok.start_index, id_tok.end_index)
      end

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