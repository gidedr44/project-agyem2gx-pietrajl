class Evaluator

  # Arithmetic Operations

  def visit_add(node)
    left_val = node.left.visit(self) # get the left subtree, visit it, run eval
    right_val = node.right.visit(self) # get the right subtree, visit it, run eval

    if left_val.is_a?(Int) && right_val.is_a?(Int)

    elsif left_val.is_a?(Fraction) && right_val.is_a?(Fraction)

    elsif left_val.is_a?(Int) && right_val.is_a?(Fraction)

    elsif left_val.is_a?(Fraction) && right_val.is_a?(Int)

    else
      raise "+ can only work with fractions, floats, and ints"
    end

    # we need to add more to include floats ^
  end

  def visit_divide(node)
    
  end

  def visit_exponentiate(node)
    
  end

  def visit_modulo(node)
    
  end

  def visit_multiply(node)
    
  end

  def visit_negate(node)
    
  end

  def visit_subtract(node)
    
  end

  # Bitwise Operations

  def visit_bitwise_and(node)
    
  end

  def visit_bitwise_not(node)
    
  end

  def visit_bitwise_or(node)
    
  end

  def visit_bitwise_xor(node)
    
  end

  def visit_left_shift(node)
    
  end

  def visit_right_shift(node)
    
  end

  # Casting Operators

  def visit_float_to_int(node)
    
  end

  def visit_int_to_float(node)
    
  end

  # Logical Operations

  def visit_and(node)
    
  end

  def visit_not(node)
    
  end

  def visit_or(node)
    
  end

  # Primitives

  def visit_boolean(node)
    
  end

  def visit_float(node)
    
  end

  def visit_int(node)
    node
  end

  def visit_null(node)
    
  end

  def visit_string(node)
    
  end

  # Relational Operations

  def visit_equal(node)
    
  end

  def visit_greater_than_or_equal(node)
    
  end

  def visit_greater_than(node)
    
  end
  
  def visit_less_than_or_equal(node)
    
  end

  def visit_less_than(node)
    
  end

  def visit_not_equals(node)
    
  end

  # Statements

  def visit_assign(node)
    
  end

  def visit_block(node)
    
  end

  def visit_print(node)
    
  end

  # Variable References

  def visit_variable(node)
    
  end

end