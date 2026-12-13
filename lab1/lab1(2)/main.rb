def play_game(secret_number = rand(1..100), input: $stdin, output: $stdout)
  attempts = 0
  output.puts 'Вгадайте число від 1 до 100.'

  loop do
    output.print 'Ваше припущення: '
    line = input.gets
    return if line.nil?

    guess_text = line.strip
    unless guess_text.match?(/\A\d+\z/) && (1..100).cover?(guess_text.to_i)
      output.puts 'Введіть ціле число від 1 до 100.'
      next
    end

    guess = guess_text.to_i
    attempts += 1

    if guess < secret_number
      output.puts 'Більше!'
    elsif guess > secret_number
      output.puts 'Менше!'
    else
      output.puts "Вгадано! Кількість спроб: #{attempts}"
      return attempts
    end
  end
end

play_game if __FILE__ == $PROGRAM_NAME