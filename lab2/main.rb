RAISINS = %w[o о].freeze

def cut(cake)
  return [] unless cake.is_a?(String)

  rows = cake.lines.map(&:strip).reject(&:empty?)
  return [] if rows.empty?

  width = rows.first.length
  return [] if width.zero? || rows.any? { |row| row.length != width || !row.match?(/\A[.oо]+\z/) }

  grid = rows.map(&:chars)
  raisin_count = grid.sum { |row| row.count { |cell| RAISINS.include?(cell) } }
  area = grid.length * width
  return [] unless (2..9).cover?(raisin_count) && (area % raisin_count).zero?

  occupied = Array.new(grid.length) { Array.new(width, false) }
  find_cut(grid, occupied, area / raisin_count, raisin_count, []) || []
end

def find_cut(grid, occupied, piece_area, pieces_left, pieces)
  return pieces.dup if pieces_left.zero?

  height = grid.length
  width = grid.first.length
  first_free = nil

  height.times do |row|
    width.times do |col|
      next if occupied[row][col]

      first_free = [row, col]
      break
    end
    break if first_free
  end

  return nil unless first_free

  top, left = first_free

  piece_area.downto(1) do |piece_width|
    next unless (piece_area % piece_width).zero?

    piece_height = piece_area / piece_width
    next if left + piece_width > width || top + piece_height > height

    cells = (top...top + piece_height).flat_map do |row|
      (left...left + piece_width).map { |col| [row, col] }
    end
    next if cells.any? { |row, col| occupied[row][col] }
    next unless cells.count { |row, col| RAISINS.include?(grid[row][col]) } == 1

    cells.each { |row, col| occupied[row][col] = true }
    piece = (top...top + piece_height).map { |row| grid[row][left, piece_width].join }.join("\n")
    pieces << piece

    solution = find_cut(grid, occupied, piece_area, pieces_left - 1, pieces)
    return solution if solution

    pieces.pop
    cells.each { |row, col| occupied[row][col] = false }
  end

  nil
end

if __FILE__ == $PROGRAM_NAME
  puts 'Введіть рядки пирога (крапки та o). Порожній рядок завершує ввід:'
  rows = []

  while (line = $stdin.gets)
    line = line.strip
    break if line.empty?

    rows << line
  end

  pieces = cut(rows.join("\n"))

  if pieces.empty?
    puts 'Результат: []'
  else
    puts 'Результат:'
    puts '['
    pieces.each_with_index do |piece, index|
      piece.each_line { |row| puts "  #{row.chomp}" }
      puts ',' if index < pieces.length - 1
    end
    puts ']'
  end
end