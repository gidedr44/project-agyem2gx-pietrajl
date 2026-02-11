require_relative 'nodes/BinaryNode'

class Assignment
  attr_reader :assigner, :assignee
  
  def initialize(assigner, assignee)
    @assigner = assigner  # Expression to evaluate
    @assignee = assignee  # Variable name (string)
  end
  
  def visit(visitor)
    visitor.visit_assign(self)
  end
end

class Block
  attr_reader :sequence
  
  def initialize(sequence)
    @sequence = sequence  # Array of statements
  end
  
  def visit(visitor)
    visitor.visit_block(self)
  end
end

class Print
  attr_reader :statement_to_print
  
  def initialize(statement_to_print)
    @statement_to_print = statement_to_print  # Expression to print
  end
  
  def visit(visitor)
    visitor.visit_print(self)
  end
end