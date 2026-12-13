require 'json'
require 'securerandom'
require_relative 'expense'

module ExpenseTrackerApp
  class StorageError < StandardError; end

  class Storage
    def initialize(path)
      @path = File.expand_path(path)
    end

    def load
      return [] unless File.exist?(@path)

      content = File.read(@path, encoding: 'UTF-8')
      raise StorageError, 'файл даних порожній' if content.strip.empty?

      records = JSON.parse(content)
      raise StorageError, 'файл даних має містити масив записів' unless records.is_a?(Array)

      expenses = records.each_with_index.map do |record, index|
        Expense.from_hash(record)
      rescue ValidationError => error
        raise StorageError, "некоректний запис №#{index + 1}: #{error.message}"
      end

      ids = expenses.map(&:id)
      raise StorageError, 'файл даних містить повторні id' unless ids.uniq.length == ids.length

      expenses
    rescue JSON::ParserError, SystemCallError, IOError, Encoding::InvalidByteSequenceError => error
      raise StorageError, "не вдалося прочитати файл даних: #{error.message}"
    end

    def save(expenses)
      content = JSON.pretty_generate(expenses.map(&:to_h)) + "\n"
      temp_path = "#{@path}.tmp-#{Process.pid}-#{SecureRandom.hex(6)}"

      File.open(temp_path, File::WRONLY | File::CREAT | File::EXCL, 0o600) do |file|
        file.write(content)
        file.flush
        file.fsync
      end
      File.rename(temp_path, @path)
    rescue SystemCallError, IOError, JSON::GeneratorError => error
      raise StorageError, "не вдалося зберегти витрати: #{error.message}"
    ensure
      begin
        File.delete(temp_path) if temp_path && File.exist?(temp_path)
      rescue SystemCallError
      end
    end
  end
end
