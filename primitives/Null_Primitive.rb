class Null_Primitive
  def visit(visitor)
    visitor.visit_null(self) # tell visitor to handle null primitive
  end

  def numeric?
    false  # Just checks if its a number
  end

  def raw_value
    nil
  end
end