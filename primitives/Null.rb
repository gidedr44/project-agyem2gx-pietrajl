class Null
  def visit(visitor)
    visitor.visit_null(self)
  end
end