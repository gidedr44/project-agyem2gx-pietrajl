class Block
    attr_reader :sequence

    def initialize(sequence)
        @sequence = sequence # array of statements
    end

    def visit(visitor)
        visitor.visit_block(self)
    end
end