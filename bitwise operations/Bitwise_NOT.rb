class BitwiseNot
  attr_reader :value
  
  def initialize(value)
    @value = value # integer value (any AST node)
  end
  
  def visit(visitor)
    visitor.visit_bitwise_not(self) # tell visitor to handle bitwise not
  end
end