class Assignment
    attr_reader :assigner, :assignee

    def initialize
        @assigner = assigner
        @assignee = assignee
    end

    def visit(visitor)
        visitor.visit_assign(self)
    end
end