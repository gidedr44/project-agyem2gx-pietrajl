require_relative '../nodes/UnaryNode'

class FloatToInt < UnaryNode
  def visit(visitor)
    visitor.visit_float_to_int(self)
  end
end

class IntToFloat < UnaryNode
  def visit(visitor)
    visitor.visit_int_to_float(self)
  end
end