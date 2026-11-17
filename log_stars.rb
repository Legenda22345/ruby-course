require 'csv'

input_file = File.join(__dir__, 'data', 'app.log')
output_dir = File.join(__dir__, 'output')
output_file = File.join(output_dir, 'stats.csv')

stats = {
  'INFO' => 0,
  'WARN' => 0,
  'ERROR' => 0,
  'INVALID' => 0,
  'TOTAL' => 0
}

error_messages = Hash.new(0)

pattern = /\A\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2} (?<level>INFO|WARN|ERROR) (?<message>.+)\z/

File.foreach(input_file) do |line|
  stats['TOTAL'] += 1

  match = pattern.match(line.chomp)

  if match
    level = match[:level]
    message = match[:message]

    stats[level] += 1

    if level == 'ERROR'
      error_messages[message] += 1
    end
  else
    stats['INVALID'] += 1
  end
end

calculated_total = stats['INFO'] + stats['WARN'] +
                   stats['ERROR'] + stats['INVALID']

if calculated_total != stats['TOTAL']
  raise 'Помилка: кількість подій не збігається із загальною кількістю рядків!'
end

top_errors = error_messages.sort_by do |message, count|
  [-count, message]
end.first(3)

Dir.mkdir(output_dir) unless Dir.exist?(output_dir)

CSV.open(output_file, 'w') do |csv|
  csv << ['metric', 'count']

  stats.each do |metric, count|
    csv << [metric, count]
  end

  top_errors.each do |message, count|
    csv << ["top_error:#{message}", count]
  end
end

puts "Обробку журналу завершено успішно!"
puts "Результат збережено у: #{output_file}"