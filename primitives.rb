class Boolean_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value  # Ruby boolean value
  end
  
  def visit(visitor)
    visitor.visit_boolean(self)
  end

  def numeric?
    false
  end
end

class Float_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value  # Ruby float value
  end
  
  def visit(visitor)
    visitor.visit_float(self)
  end

  def numeric?
    true
  end
end

class Int_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value
  end
  
  def visit(visitor)
    visitor.visit_int(self)
  end

  def numeric?
    true
  end
end

class Null_Primitive
  def visit(visitor)
    visitor.visit_null(self)
  end

  def numeric?
    false
  end

  def raw_value
    nil
  end
end

class String_Primitive
  attr_reader :raw_value
  
  def initialize(raw_value)
    @raw_value = raw_value  # Ruby string value
  end
  
  def visit(visitor)
    visitor.visit_string(self)
  end

  def numeric?
    false
  end
end