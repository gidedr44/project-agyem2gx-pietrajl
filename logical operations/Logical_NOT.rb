class Not
  attr_reader :value
  
  def initialize(value)
    @value = value # boolean value to negate (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_not(self) # tell visitor to handle logical not
  end
end