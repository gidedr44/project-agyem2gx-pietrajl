class Boolean_Primitive
  attr_reader :raw_value, :start_index, :end_index
  
  def initialize(raw_value, start_index = nil, end_index = nil)
    @raw_value = raw_value  # Ruby boolean value
    @start_index = start_index
    @end_index = end_index
  end
  
  def visit(visitor)
    visitor.visit_boolean(self) # tell visitor to handle Boolean primitive
  end

  def numeric?
    false
  end
end

class Float_Primitive
  attr_reader :raw_value, :start_index, :end_index
  
  def initialize(raw_value, start_index = nil, end_index = nil)
    @raw_value = raw_value  # Ruby boolean value
    @start_index = start_index
    @end_index = end_index
  end
  
  def visit(visitor)
    visitor.visit_float(self) # tell visitor to handle Float primitive
  end

  def numeric?
    true
  end
end

class Int_Primitive
  attr_reader :raw_value, :start_index, :end_index
  
  def initialize(raw_value, start_index = nil, end_index = nil)
    @raw_value = raw_value  # Ruby boolean value
    @start_index = start_index
    @end_index = end_index
  end
  
  def visit(visitor)
    visitor.visit_int(self) # tell visitor to handle Integer primitive
  end

  def numeric?
    true
  end
end

class Null_Primitive
  attr_reader :start_index, :end_index

  def initialize(start_index = nil, end_index = nil)
    @start_index = start_index
    @end_index = end_index
  end

  def visit(visitor)
    visitor.visit_null(self) # tell visitor to handle null primitive
  end

  def numeric?
    false
  end

  def raw_value
    nil
  end
end

class String_Primitive
  attr_reader :raw_value, :start_index, :end_index
  
  def initialize(raw_value, start_index = nil, end_index = nil)
    @raw_value = raw_value  # Ruby boolean value
    @start_index = start_index
    @end_index = end_index
  end
  
  def visit(visitor)
    visitor.visit_string(self) # tell visitor to handle string primitive
  end

  def numeric?
    false
  end
end