class Int_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value
  end
  
  def visit(visitor)
    visitor.visit_int(self)
  end

  def numeric?
    true # Integers are numeric
  end
end