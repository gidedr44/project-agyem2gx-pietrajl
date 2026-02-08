class Translator

  # ! some of these visit functions don't need to be in the translator, and maybe just in evaluator
  #   so we can remove them as we see fit !

  # Arithmetic Operations

  def visit_add(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} + #{right_translation}" # RECURSION
  end

  def visit_divide(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} / #{right_translation}" # RECURSION
  end

  def visit_exponentiate(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} ** #{right_translation}" # RECURSION
  end

  def visit_modulo(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} % #{right_translation}" # RECURSION
  end

  def visit_multiply(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} * #{right_translation}" # RECURSION
  end

  def visit_negate(node)
    value_translation = node.value.visit(self)
    "-#{value_translation}"
  end

  def visit_subtract(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} - #{right_translation}" # RECURSION
  end

  # Bitwise Operations

  def visit_bitwise_and(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} & #{right_translation}" # RECURSION
  end

  def visit_bitwise_not(node)
    value_translation = node.value.visit(self)
    "~#{value_translation}"
  end

  def visit_bitwise_or(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} | #{right_translation}" # RECURSION
  end

  def visit_bitwise_xor(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} ^ #{right_translation}" # RECURSION
  end

  def visit_left_shift(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} << #{right_translation}" # RECURSION
  end

  def visit_right_shift(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} >> #{right_translation}" # RECURSION
  end

  # Casting Operators

  def visit_float_to_int(node)
    operand_translation = node.operand.visit(self)
    "#{operand_translation}.to_i"
  end

  def visit_int_to_float(node)
    operand_translation = node.operand.visit(self)
    "#{operand_translation}.to_f"
  end

  # Logical Operations

  def visit_and(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} && #{right_translation}" # RECURSION
  end

  def visit_not(node)
    value_translation = node.value.visit(self)
    "!#{value_translation}"
  end

  def visit_or(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} || #{right_translation}" # RECURSION
  end

    # Primitives

  def visit_boolean(node)
    node.raw_value.to_s
  end

  def visit_float(node)
    node.raw_value.to_s
  end

  def visit_int(node)
    node.raw_value.to_s
  end

  def visit_null(node)
    "nil"
  end

  def visit_string(node)
    "\"#{node.raw_value}\""
  end

  # Relational Operations

  def visit_equals(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} == #{right_translation}" # RECURSION
  end

  def visit_greater_than_or_equal(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} >= #{right_translation}" # RECURSION
  end

  def visit_greater_than(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} > #{right_translation}" # RECURSION
  end
  
  def visit_less_than_or_equal(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} <= #{right_translation}" # RECURSION
  end

  def visit_less_than(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} < #{right_translation}" # RECURSION
  end

  def visit_not_equals(node)
    left_translation = node.left.visit(self) # get the left subtree, visit it, run trans
    right_translation = node.right.visit(self) # get the right subtree, visit it, run trans
    "#{left_translation} != #{right_translation}" # RECURSION
  end

  # Statements

  def visit_assign(node)
    val = node.assigner.visit(self)
    "#{node.assignee} = #{val}"
  end

  def visit_block(node)
    node.sequence.map { |stmt| stmt.visit(self)}.join(";\n") # should join all the statements to represent multiple lines
  end

  def visit_print(node)
    "puts #{node.statement_to_print.visit(self)}"
  end

  # Variable References

  def visit_variable(node)
    node.name.to_s # return the variable name as a string
  end

end