class Null_Primitive
  def visit(visitor)
    visitor.visit_null(self) # tell visitor to handle null primitive
  end
  def raw_value
    nil
  end
end