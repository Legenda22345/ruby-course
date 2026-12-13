require 'json'
require_relative 'storage'

module ExpenseTrackerApp
  class ImportError < StandardError; end

  class Tracker
    attr_reader :expenses

    def initialize(storage)
      @storage = storage
      @expenses = storage.load
    end

    def add(date:, amount_in_kopecks:, category:, description:)
      next_id = (@expenses.map(&:id).max || 0) + 1
      expense = Expense.new(
        id: next_id,
        date: date,
        amount_in_kopecks: amount_in_kopecks,
        category: category,
        description: description
      )
      persist(@expenses + [expense])
      expense
    end

    def delete(id)
      expense = @expenses.find { |item| item.id == id }
      return nil unless expense

      persist(@expenses.reject { |item| item.id == id })
      expense
    end

    def import_file(path)
      content = File.read(path, encoding: 'UTF-8')
      records = JSON.parse(content)
      raise ImportError, 'файл імпорту має містити масив записів' unless records.is_a?(Array)

      imported = records.each_with_index.map do |record, index|
        Expense.from_hash(record)
      rescue ValidationError => error
        raise ImportError, "некоректний запис №#{index + 1}: #{error.message}"
      end

      ids = @expenses.map(&:id) + imported.map(&:id)
      raise ImportError, 'id у файлі імпорту повторюються або вже існують' unless ids.uniq.length == ids.length

      persist(@expenses + imported) unless imported.empty?
      imported.length
    rescue JSON::ParserError, SystemCallError, IOError, ArgumentError, Encoding::InvalidByteSequenceError => error
      raise ImportError, "не вдалося імпортувати файл: #{error.message}"
    end

    def filter(category: nil, start_date: nil, end_date: nil)
      if category && !Expense::CATEGORIES.include?(category)
        raise ValidationError, "категорія має бути однією з: #{Expense::CATEGORIES.join(', ')}"
      end
      if start_date.nil? != end_date.nil?
        raise ValidationError, 'для періоду введіть обидві дати'
      end

      if start_date
        Expense.parse_date(start_date)
        Expense.parse_date(end_date)
        raise ValidationError, 'початкова дата пізніша за кінцеву' if start_date > end_date
      end

      @expenses.select do |expense|
        (category.nil? || expense.category == category) &&
          (start_date.nil? || (start_date <= expense.date && expense.date <= end_date))
      end.sort_by { |expense| [expense.date, expense.id] }
    end

    def total(expenses = @expenses)
      expenses.sum(&:amount_in_kopecks)
    end

    def totals_by_category
      Expense::CATEGORIES.to_h do |category|
        [category, total(@expenses.select { |expense| expense.category == category })]
      end
    end

    def largest
      return [] if @expenses.empty?

      maximum = @expenses.map(&:amount_in_kopecks).max
      @expenses.select { |expense| expense.amount_in_kopecks == maximum }
               .sort_by { |expense| [expense.date, expense.id] }
    end

    private

    def persist(new_expenses)
      @storage.save(new_expenses)
      @expenses = new_expenses
    end
  end
end