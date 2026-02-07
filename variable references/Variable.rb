class Variable
    attr_reader :var, :var_location

    def initialize
        @var = var
        @var_location = var_location
    end

    def visit(visitor)
        visitor.visit_variable(self)
    end
end