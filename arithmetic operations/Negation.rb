class Negate
  attr_reader :value
  
  def initialize(value)
    @value = value # value to negate (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_negate(self) # tell visitor to handle unary negation
  end
end