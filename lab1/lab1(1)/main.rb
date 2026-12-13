def word_stats(text)
  words = text.scan(/[\p{L}\p{N}]+(?:['’][\p{L}\p{N}]+)*/u)

  {
    word_count: words.length,
    longest_word: words.max_by(&:length),
    unique_word_count: words.map(&:downcase).uniq.length
  }
end

if __FILE__ == $PROGRAM_NAME
  print 'Введіть рядок тексту: '
  text = $stdin.gets

  if text
    stats = word_stats(text)
    puts "Кількість слів: #{stats[:word_count]}"
    puts "Найдовше слово: #{stats[:longest_word] || 'немає'}"
    puts "Кількість унікальних слів: #{stats[:unique_word_count]}"
  else
    puts "Текст не введено."
  end
end