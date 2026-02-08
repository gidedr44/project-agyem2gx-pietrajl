class FloatToInt
  attr_reader :operand  
  
  def initialize(operand)  # Takes only one operand
    @operand = operand  # The float value to convert to int
  end
  
  def visit(visitor)
    visitor.visit_float_to_int(self)
  end
end