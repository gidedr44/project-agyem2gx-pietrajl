class IntToFloat
  attr_reader :operand 
  
  def initialize(operand)  # Takes only one operand
    @operand = operand  # The int value to convert to float
  end
  
  def visit(visitor)
    visitor.visit_int_to_float(self)
  end
end