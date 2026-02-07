class IntToFloat
    attr_reader :int, :float

    def initialize(int, float)
        @int = int
        @float = float
    end

    def visit(visitor)
        visitor.visit_int_to_float(self)
    end
end