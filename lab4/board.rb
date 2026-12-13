require_relative 'errors'
require_relative 'ship'

module SeaBattle
  class Board
    SIZE = 10
    FLEET = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1].freeze

    attr_reader :ships, :grid, :shots

    def initialize(random: Random.new)
      @random = random
      place_fleet!
    end

    def shoot(row, column)
      unless (0...SIZE).cover?(row) && (0...SIZE).cover?(column)
        raise InvalidCoordinateError, 'Координата поза межами поля.'
      end
      raise RepeatedShotError, 'У цю клітинку вже стріляли. Оберіть іншу.' if @shots[row][column]

      @shots[row][column] = true
      ship = @grid[row][column]
      return :miss unless ship

      ship.hit!(row, column)
      ship.sunk? ? :sunk : :hit
    end

    def all_sunk?
      @ships.all?(&:sunk?)
    end

    def show(output: $stdout, reveal_ships: false)
      output.puts "   #{(1..SIZE).map { |number| number.to_s.rjust(2) }.join(' ')}"

      SIZE.times do |row|
        marks = SIZE.times.map do |column|
          if @shots[row][column]
            @grid[row][column] ? 'X' : 'o'
          elsif reveal_ships && @grid[row][column]
            'S'
          else
            '.'
          end
        end
        output.puts "#{('A'.ord + row).chr}  #{marks.map { |mark| mark.rjust(2) }.join(' ')}"
      end
    end

    private

    def place_fleet!
      200.times do
        @grid = Array.new(SIZE) { Array.new(SIZE) }
        @shots = Array.new(SIZE) { Array.new(SIZE, false) }
        @ships = []

        FLEET.each do |length|
          candidates = available_placements(length)
          break if candidates.empty?

          cells = candidates[@random.rand(candidates.length)]
          ship = Ship.new(cells)
          cells.each { |row, column| @grid[row][column] = ship }
          @ships << ship
        end

        return if @ships.length == FLEET.length
      end

      raise PlacementError, 'Не вдалося розмістити кораблі. Спробуйте почати нову гру.'
    end

    def available_placements(length)
      directions = length == 1 ? [[0, 1]] : [[0, 1], [1, 0]]

      SIZE.times.flat_map do |row|
        SIZE.times.flat_map do |column|
          directions.filter_map do |row_step, column_step|
            cells = length.times.map { |step| [row + step * row_step, column + step * column_step] }
            cells if can_place?(cells)
          end
        end
      end
    end

    def can_place?(cells)
      cells.all? do |row, column|
        next false unless (0...SIZE).cover?(row) && (0...SIZE).cover?(column)

        (-1..1).all? do |row_offset|
          (-1..1).all? do |column_offset|
            neighbor_row = row + row_offset
            neighbor_column = column + column_offset
            next true unless (0...SIZE).cover?(neighbor_row) && (0...SIZE).cover?(neighbor_column)

            @grid[neighbor_row][neighbor_column].nil?
          end
        end
      end
    end
  end
end