class FloatToInt
    attr_reader :float, :int

    def initialize(float, int)
        @float = float
        @int = int
    end

    def visit(visitor)
        visitor.visit_float_to_int(self)
    end
end