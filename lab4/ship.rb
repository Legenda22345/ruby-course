require 'set'

module SeaBattle
  class Ship
    attr_reader :cells

    def initialize(cells)
      @cells = cells.map { |cell| cell.dup.freeze }.freeze
      @hits = Set.new
    end

    def hit!(row, column)
      @hits.add([row, column]) if @cells.include?([row, column])
    end

    def sunk?
      @hits.size == @cells.size
    end
  end
end