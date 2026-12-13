require_relative 'errors'

module SeaBattle
  module Coordinates
    module_function

    def parse(text)
      match = text.to_s.scrub.strip.upcase.match(/\A([A-J])\s*(10|[1-9])\z/)
      raise InvalidCoordinateError, 'Введіть координату від A1 до J10, наприклад B7.' unless match

      [match[1].ord - 'A'.ord, match[2].to_i - 1]
    end

    def label(row, column)
      "#{('A'.ord + row).chr}#{column + 1}"
    end
  end
end