require 'date'

module ExpenseTrackerApp
  class ValidationError < StandardError; end

  class Expense
    CATEGORIES = %w[food transport study entertainment other].freeze
    FIELDS = %w[id date amount_in_kopecks category description].freeze

    attr_reader :id, :date, :amount_in_kopecks, :category, :description

    def self.from_hash(record)
      raise ValidationError, 'запис має бути JSON-об’єктом' unless record.is_a?(Hash)

      missing = FIELDS.reject { |field| record.key?(field) }
      raise ValidationError, "відсутні поля: #{missing.join(', ')}" unless missing.empty?

      new(
        id: record['id'],
        date: record['date'],
        amount_in_kopecks: record['amount_in_kopecks'],
        category: record['category'],
        description: record['description']
      )
    end

    def self.parse_date(value)
      unless value.is_a?(String) && value.match?(/\A\d{4}-\d{2}-\d{2}\z/)
        raise ValidationError, 'дата має бути у форматі YYYY-MM-DD'
      end

      parsed = Date.iso8601(value)
      raise ValidationError, 'дата не існує в календарі' if parsed.year < 1

      parsed
    rescue Date::Error
      raise ValidationError, 'дата не існує в календарі'
    end

    def initialize(id:, date:, amount_in_kopecks:, category:, description:)
      raise ValidationError, 'id має бути додатним цілим числом' unless id.is_a?(Integer) && id.positive?
      self.class.parse_date(date)
      unless amount_in_kopecks.is_a?(Integer) && amount_in_kopecks.positive?
        raise ValidationError, 'сума має бути додатним цілим числом копійок'
      end
      raise ValidationError, "категорія має бути однією з: #{CATEGORIES.join(', ')}" unless CATEGORIES.include?(category)
      raise ValidationError, 'опис має бути текстом' unless description.is_a?(String)

      description = description.strip
      raise ValidationError, 'опис не може бути порожнім' if description.empty?
      raise ValidationError, 'опис не може бути довшим за 200 символів' if description.length > 200

      @id = id
      @date = date
      @amount_in_kopecks = amount_in_kopecks
      @category = category
      @description = description
      freeze
    end

    def to_h
      {
        'id' => @id,
        'date' => @date,
        'amount_in_kopecks' => @amount_in_kopecks,
        'category' => @category,
        'description' => @description
      }
    end
  end
end