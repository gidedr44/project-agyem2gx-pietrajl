class Null_Primitive
  def visit(visitor)
    visitor.visit_null(self)
  end
end