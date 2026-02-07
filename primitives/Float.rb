class Float
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value
  end
  
  def visit(visitor)
    visitor.visit_float(self)
  end
end