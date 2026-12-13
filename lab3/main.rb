STARTING_BOARD = [
  [1, 2, 0, 4],
  [0, 4, 1, 0],
  [0, 1, 4, 0],
  [4, 0, 0, 1]
].map(&:freeze).freeze

DIGITS = (1..4).to_a.freeze

def show_board(board, output = $stdout)
  output.puts '    1 2   3 4'
  output.puts '  +-----+-----+'

  board.each_with_index do |row, index|
    cells = row.map { |number| number.zero? ? '.' : number.to_s }
    output.puts "#{index + 1} | #{cells[0]} #{cells[1]} | #{cells[2]} #{cells[3]} |"
    output.puts '  +-----+-----+' if index == 1 || index == 3
  end
end

def parse_move(line)
  parts = line.split
  return nil unless parts.length == 3
  return nil unless parts[0].match?(/\A[1-4]\z/) && parts[1].match?(/\A[1-4]\z/)
  return nil unless parts[2].match?(/\A[0-4]\z/)

  [parts[0].to_i - 1, parts[1].to_i - 1, parts[2].to_i]
end

def valid_number?(board, row, column, number)
  return false unless DIGITS.include?(number)

  4.times do |index|
    return false if index != column && board[row][index] == number
    return false if index != row && board[index][column] == number
  end

  block_row = (row / 2) * 2
  block_column = (column / 2) * 2

  (block_row...block_row + 2).each do |r|
    (block_column...block_column + 2).each do |c|
      return false if (r != row || c != column) && board[r][c] == number
    end
  end

  true
end

def won?(board)
  return false if board.flatten.include?(0)

  4.times do |index|
    return false unless board[index].sort == DIGITS
    return false unless board.map { |row| row[index] }.sort == DIGITS
  end

  [0, 2].each do |top|
    [0, 2].each do |left|
      block = board[top, 2].flat_map { |row| row[left, 2] }
      return false unless block.sort == DIGITS
    end
  end

  true
end

def play_game(input: $stdin, output: $stdout)
  board = STARTING_BOARD.map(&:dup)
  output.puts 'Судоку 4x4. Заповніть порожні клітинки числами від 1 до 4.'
  output.puts 'Введіть: рядок стовпець число. Наприклад: 1 3 3.'
  output.puts 'Число 0 стирає ваш запис. Для виходу введіть q.'
  show_board(board, output)

  loop do
    output.print 'Ваш хід: '
    line = input.gets
    if line.nil? || %w[q exit вихід вихід выход].include?(line.strip.downcase)
      output.puts 'Гру завершено.'
      return :quit
    end

    move = parse_move(line)
    unless move
      output.puts 'Помилка: введіть три числа - рядок 1-4, стовпець 1-4, число 0-4.'
      next
    end

    row, column, number = move
    unless STARTING_BOARD[row][column].zero?
      output.puts 'Помилка: початкове число змінювати не можна.'
      next
    end

    if number.zero?
      board[row][column] = 0
      output.puts 'Клітинку очищено.'
    elsif valid_number?(board, row, column, number)
      board[row][column] = number
    else
      output.puts 'Помилка: це число вже є в рядку, стовпці або блоці 2x2.'
      next
    end

    show_board(board, output)
    if won?(board)
      output.puts 'Вітаємо! Ви заповнили судоку!'
      return :won
    end
  end
end

play_game if __FILE__ == $PROGRAM_NAME