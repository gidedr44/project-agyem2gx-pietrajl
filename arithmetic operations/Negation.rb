class Negate
  attr_reader :operand
  
  def initialize(operand)
    @operand = operand
  end
  
  def visit(visitor)
    visitor.visit_negate(self)
  end
end