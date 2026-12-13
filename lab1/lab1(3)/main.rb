# frozen_string_literal: true

CHOICES = %w[камінь ножиці папір].freeze
CHOICE_ALIASES = {
  'камінь' => 'камінь', 'камінь' => 'камінь', 'камень' => 'камінь',
  'ножиці' => 'ножиці', 'ножиці' => 'ножиці', 'ножницы' => 'ножиці',
  'папір' => 'папір', 'папір' => 'папір', 'бумага' => 'папір'
}.freeze
EXIT_COMMANDS = %w[вихід вихід выход].freeze
WINNING_PAIRS = {
  'камінь' => 'ножиці',
  'ножиці' => 'папір',
  'папір' => 'камінь'
}.freeze

def play_game(input: $stdin, output: $stdout, random: Random.new)
  stats = { user_wins: 0, computer_wins: 0, draws: 0, rounds: 0 }
  remaining_choices = []
  output.puts 'Камінь, ножиці, папір. Для завершення введіть «вихід».'

  loop do
    output.print 'Ваш вибір: '
    line = input.gets
    break if line.nil?

    entered_choice = line.strip.downcase
    break if EXIT_COMMANDS.include?(entered_choice)

    user_choice = CHOICE_ALIASES[entered_choice]
    unless user_choice
      output.puts 'Введіть: камінь, ножиці або папір.'
      next
    end

    remaining_choices = CHOICES.shuffle(random: random) if remaining_choices.empty?
    computer_choice = remaining_choices.pop
    output.puts "Вибір комп'ютера: #{computer_choice.capitalize}"

    if user_choice == computer_choice
      stats[:draws] += 1
      output.puts 'Нічия!'
    elsif WINNING_PAIRS[user_choice] == computer_choice
      stats[:user_wins] += 1
      output.puts 'Ви перемогли!'
    else
      stats[:computer_wins] += 1
      output.puts "Комп'ютер переміг!"
    end

    stats[:rounds] += 1
    output.puts "Статистика: ваші перемоги - #{stats[:user_wins]}, " \
                "перемоги комп'ютера - #{stats[:computer_wins]}, " \
                "нічиї - #{stats[:draws]}, раундів - #{stats[:rounds]}"
  end

  stats
end

play_game if __FILE__ == $PROGRAM_NAME