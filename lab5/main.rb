require_relative 'tracker'

module ExpenseTrackerApp
  class Console
    def initialize(tracker, input: $stdin, output: $stdout)
      @tracker = tracker
      @input = input
      @output = output
    end

    def run
      loop do
        show_menu
        choice = ask('Оберіть пункт: ')
        return if choice.nil?

        begin
          case choice.strip
          when '1' then add_expense
          when '2' then show_all
          when '3' then show_filtered
          when '4' then delete_expense
          when '5' then show_statistics
          when '6' then import_expenses
          when '7'
            @output.puts 'Роботу завершено.'
            return
          else
            @output.puts 'Помилка: оберіть пункт меню від 1 до 7.'
          end
        rescue ValidationError, ImportError, StorageError => error
          @output.puts "Помилка: #{error.message}"
        end
      end
    end

    private

    def ask(prompt)
      @output.print prompt
      @input.gets&.scrub&.chomp
    end

    def show_menu
      @output.puts "\nExpenseTracker"
      @output.puts '1 — Додати витрату'
      @output.puts '2 — Переглянути всі витрати'
      @output.puts '3 — Фільтрувати за категорією та періодом'
      @output.puts '4 — Видалити витрату за id'
      @output.puts '5 — Статистика'
      @output.puts '6 — Імпорт із JSON-файла'
      @output.puts '7 — Вихід'
    end

    def add_expense
      date = ask('Дата (YYYY-MM-DD): ')
      return if date.nil?
      Expense.parse_date(date.strip)

      amount_text = ask('Сума в копійках (ціле число): ')
      return if amount_text.nil?

      unless amount_text.strip.match?(/\A[1-9]\d*\z/)
        raise ValidationError, 'сума має бути додатним цілим числом копійок'
      end

      category = ask("Категорія (#{Expense::CATEGORIES.join(', ')}): ")
      return if category.nil?
      unless Expense::CATEGORIES.include?(category.strip)
        raise ValidationError, "категорія має бути однією з: #{Expense::CATEGORIES.join(', ')}"
      end

      description = ask('Опис (до 200 символів): ')
      return if description.nil?

      expense = @tracker.add(
        date: date.strip,
        amount_in_kopecks: amount_text.strip.to_i,
        category: category.strip,
        description: description
      )
      @output.puts "Витрату з id #{expense.id} збережено."
    end

    def show_all
      print_table(@tracker.filter)
    end

    def show_filtered
      category = ask('Категорія (Enter - усі): ')
      return if category.nil?

      start_date = ask('Початкова дата (YYYY-MM-DD, Enter - без періоду): ')
      return if start_date.nil?

      end_date = ask('Кінцева дата (YYYY-MM-DD, Enter - без періоду): ')
      return if end_date.nil?

      category = category.strip.empty? ? nil : category.strip
      start_date = start_date.strip.empty? ? nil : start_date.strip
      end_date = end_date.strip.empty? ? nil : end_date.strip
      print_table(@tracker.filter(category: category, start_date: start_date, end_date: end_date))
    end

    def delete_expense
      id_text = ask('Введіть id витрати: ')
      return if id_text.nil?

      raise ValidationError, 'id має бути додатним цілим числом' unless id_text.strip.match?(/\A[1-9]\d*\z/)

      id = id_text.to_i
      expense = @tracker.expenses.find { |item| item.id == id }
      unless expense
        @output.puts "Витрату з id #{id} не знайдено."
        return
      end

      answer = ask("Видалити витрату #{id} (#{expense.description})? Введіть y для підтвердження: ")
      return if answer.nil?

      unless answer.strip.downcase == 'y'
        @output.puts 'Видалення скасовано.'
        return
      end

      @tracker.delete(id)
      @output.puts "Витрату з id #{id} видалено."
    end

    def show_statistics
      @output.puts "Загальна сума: #{money(@tracker.total)}"
      @output.puts 'Суми за категоріями:'
      @tracker.totals_by_category.each do |category, amount|
        @output.puts "  #{category}: #{money(amount)}"
      end

      largest = @tracker.largest
      if largest.empty?
        @output.puts 'Найбільшої витрати немає: список порожній.'
      else
        @output.puts 'Найбільша витрата (усі записи з найбільшою сумою):'
        print_table(largest)
      end

      start_date = ask('Початкова дата для суми за період (Enter - пропустити): ')
      return if start_date.nil? || start_date.strip.empty?

      end_date = ask('Кінцева дата для суми за період: ')
      return if end_date.nil?

      period_expenses = @tracker.filter(start_date: start_date.strip, end_date: end_date.strip)
      if period_expenses.empty?
        @output.puts 'За цей період витрат немає.'
      end
      @output.puts "Сума за період #{start_date.strip} — #{end_date.strip}: #{money(@tracker.total(period_expenses))}"
    end

    def import_expenses
      path = ask('Шлях до JSON-файла: ')
      return if path.nil?

      raise ValidationError, 'введіть шлях до файла' if path.strip.empty?

      count = @tracker.import_file(path.strip)
      @output.puts "Імпортовано записів: #{count}."
    end

    def print_table(expenses)
      if expenses.empty?
        @output.puts 'Витрат не знайдено.'
        @output.puts "Сума: #{money(0)}"
        return
      end

      @output.puts format('%-5s %-10s %14s %-13s %s', 'ID', 'Дата', 'Сума', 'Категорія', 'Опис')
      expenses.each do |expense|
        @output.puts format(
          '%-5d %-10s %14s %-13s %s',
          expense.id, expense.date, money(expense.amount_in_kopecks), expense.category, expense.description
        )
      end
      @output.puts "Сума: #{money(@tracker.total(expenses))}"
    end

    def money(kopecks)
      format('%d.%02d грн', kopecks / 100, kopecks % 100)
    end
  end
end

if __FILE__ == $PROGRAM_NAME
  begin
    storage = ExpenseTrackerApp::Storage.new(File.join(__dir__, 'expenses.json'))
    tracker = ExpenseTrackerApp::Tracker.new(storage)
    ExpenseTrackerApp::Console.new(tracker).run
  rescue ExpenseTrackerApp::StorageError => error
    warn "Запуск зупинено: #{error.message}. Файл даних не перезаписано."
    exit 1
  end
end