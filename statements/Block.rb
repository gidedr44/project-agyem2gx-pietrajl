class Block
    attr_reader :sequence

    def initialize
        @sequence = sequence
    end

    def visit(visitor)
        visitor.visit_block(self)
    end
end