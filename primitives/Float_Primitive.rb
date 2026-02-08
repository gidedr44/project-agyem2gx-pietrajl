class Float_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value
  end
  
  def visit(visitor)
    visitor.visit_float(self)
  end

  def numeric?
    true
  end
end