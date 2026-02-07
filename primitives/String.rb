class String
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value
  end
  
  def visit(visitor)
    visitor.visit_string(self)
  end
end