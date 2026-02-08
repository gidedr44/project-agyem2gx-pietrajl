class Float_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value # Ruby float value
  end
  
  def visit(visitor)
    visitor.visit_float(self) # tell visitor to handle float primitive
  end

  def numeric?
    true # floats are numeric
  end
end