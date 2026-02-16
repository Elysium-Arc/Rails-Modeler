# frozen_string_literal: true

module RailsModeler
  class SchemaParser
    Column = Struct.new(:name, :type, keyword_init: true)

    def parse(schema_path = nil)
      schema_path ||= default_schema_path
      return {} unless schema_path && File.exist?(schema_path)

      content = File.read(schema_path)
      parse_tables(content)
    end

    private

    def default_schema_path
      return nil unless defined?(Rails) && Rails.root

      Rails.root.join("db", "schema.rb").to_s
    end

    def parse_tables(content)
      tables = {}

      content.scan(/create_table\s+"(\w+)".*?end/m).each do |match|
        table_name = match[0]
        table_block = content[/create_table\s+"#{table_name}".*?end/m]
        tables[table_name] = parse_columns(table_block)
      end

      tables
    end

    def parse_columns(table_block)
      columns = []

      # Match: t.type "name" patterns
      table_block.scan(/t\.(\w+)\s+"(\w+)"/).each do |type, name|
        next if type == "index"

        columns << Column.new(name: name, type: type)
      end

      columns
    end
  end
end
