# frozen_string_literal: true

module RailsModeler
  class MermaidGenerator
    RELATIONSHIP_MAP = {
      belongs_to: "}o--||",
      has_many: "||--o{",
      has_one: "||--o|",
      has_and_belongs_to_many: "}o--o{"
    }.freeze

    def initialize(configuration)
      @configuration = configuration
    end

    def generate(associations:, attributes: {}, models: [])
      lines = ["erDiagram"]

      if @configuration.show_attributes
        lines.concat(entity_blocks(models, attributes))
      end

      lines.concat(relationship_lines(associations))
      lines.join("\n")
    end

    private

    def entity_blocks(models, attributes)
      models.flat_map do |model|
        table_name = model.table_name
        columns = attributes[table_name] || []
        entity_block(model.name, columns)
      end
    end

    def entity_block(model_name, columns)
      return ["    #{model_name} {", "    }"] if columns.empty?

      lines = ["    #{model_name} {"]
      columns.each do |col|
        pk_marker = col.name == "id" ? " PK" : ""
        fk_marker = col.name.end_with?("_id") ? " FK" : ""
        lines << "        #{col.type} #{col.name}#{pk_marker}#{fk_marker}"
      end
      lines << "    }"
      lines
    end

    def relationship_lines(associations)
      rendered = Set.new
      lines = []

      associations.each do |model_name, assocs|
        assocs.each do |assoc|
          line = build_relationship(model_name, assoc, rendered)
          lines << line if line
        end
      end

      lines
    end

    def build_relationship(model_name, assoc, rendered)
      return nil if assoc.polymorphic && assoc.target.nil?

      connector = RELATIONSHIP_MAP[assoc.type]
      return nil unless connector

      key = dedupe_key(model_name, assoc)
      return nil if rendered.include?(key)

      rendered << key

      label = assoc.polymorphic_name ? "#{assoc.type} (polymorphic)" : assoc.type.to_s
      "    #{model_name} #{connector} #{assoc.target} : \"#{label}\""
    end

    def dedupe_key(model_name, assoc)
      pair = [model_name, assoc.target].sort
      "#{pair[0]}-#{pair[1]}"
    end
  end
end
