require_relative 'board'
require_relative 'coordinates'

module SeaBattle
  class Game
    attr_reader :wins, :losses

    def initialize(input: $stdin, output: $stdout, random: Random.new)
      @input = input
      @output = output
      @random = random
      @wins = 0
      @losses = 0
    end

    def run
      loop do
        @output.puts "\nМорський бій | Перемоги: #{@wins} | Поразки: #{@losses}"
        @output.puts '1 - Нова гра, 2 - Правила, 3 - Вихід'
        @output.print 'Оберіть пункт: '
        choice = @input.gets
        return if choice.nil?

        case choice.scrub.strip
        when '1' then play_round
        when '2' then show_rules
        when '3'
          @output.puts 'До зустрічі!'
          return
        else
          @output.puts 'Помилка: оберіть 1, 2 або 3.'
        end
      end
    end

    private

    def show_rules
      @output.puts 'Стріляйте по полю комп’ютера, вводячи координату від A1 до J10.'
      @output.puts 'Кораблі: один на 4 клітинки, два на 3, три на 2 та чотири на 1.'
      @output.puts 'X - влучання, o - промах, . - невідома клітинка, S - ваш корабель.'
      @output.puts 'Хто першим знищить усі кораблі суперника, той переміг.'
      @output.puts 'Під час гри введіть q, щоб повернутися до меню.'
    end

    def show_boards(reveal_enemy: false)
      @output.puts "\nВаше поле:"
      @player_board.show(output: @output, reveal_ships: true)
      @output.puts "\nПоле комп’ютера:"
      @computer_board.show(output: @output, reveal_ships: reveal_enemy)
    end

    def result_text(result)
      { miss: 'промах', hit: 'влучання', sunk: 'корабель знищено!' }.fetch(result)
    end

    def play_round
      @player_board = Board.new(random: @random)
      @computer_board = Board.new(random: @random)
      remaining_computer_shots = (0...Board::SIZE * Board::SIZE).to_a.shuffle(random: @random)
      show_boards

      loop do
        @output.print "\nВаш постріл (наприклад, B7; q - меню): "
        line = @input.gets
        if line.nil? || line.scrub.strip.downcase == 'q'
          @output.puts 'Гру завершено без результату.'
          return
        end

        begin
          row, column = Coordinates.parse(line)
          result = @computer_board.shoot(row, column)
        rescue InvalidCoordinateError, RepeatedShotError => error
          @output.puts "Помилка: #{error.message}"
          next
        end

        @output.puts "Ви стріляли в #{Coordinates.label(row, column)}: #{result_text(result)}"
        if @computer_board.all_sunk?
          @wins += 1
          show_boards(reveal_enemy: true)
          @output.puts 'Вітаємо! Ви знищили всі кораблі комп’ютера і перемогли!'
          return
        end

        target = remaining_computer_shots.pop
        computer_row, computer_column = target.divmod(Board::SIZE)
        computer_result = @player_board.shoot(computer_row, computer_column)
        @output.puts "Комп’ютер стріляв у #{Coordinates.label(computer_row, computer_column)}: #{result_text(computer_result)}"
        show_boards

        next unless @player_board.all_sunk?

        @losses += 1
        @output.puts 'Комп’ютер знищив усі ваші кораблі. Ви програли.'
        return
      end
    rescue PlacementError => error
      @output.puts "Помилка: #{error.message}"
    end
  end
end