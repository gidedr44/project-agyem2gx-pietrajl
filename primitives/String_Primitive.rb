class String_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value # Ruby string value
  end
  
  def visit(visitor)
    visitor.visit_string(self) # tell visitor to handle string primitive
  end

  def numeric?
    false  # Just checks if its a number
  end

end