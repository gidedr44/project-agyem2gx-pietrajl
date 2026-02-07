class BitwiseNot
  attr_reader :operand
  
  def initialize(operand)
    @operand = operand
  end
  
  def visit(visitor)
    visitor.visit_bitwise_not(self)
  end
end