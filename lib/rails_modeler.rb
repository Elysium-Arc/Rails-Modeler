# frozen_string_literal: true

require_relative "rails_modeler/version"
require_relative "rails_modeler/configuration"
require_relative "rails_modeler/model_scanner"
require_relative "rails_modeler/association_extractor"
require_relative "rails_modeler/schema_parser"
require_relative "rails_modeler/mermaid_generator"

if defined?(Rails)
  require_relative "rails_modeler/engine"
  require_relative "rails_modeler/railtie"
end

module RailsModeler
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end

    def generate
      models = ModelScanner.new(configuration).scan
      associations = AssociationExtractor.new.extract(models)
      attributes = SchemaParser.new.parse

      MermaidGenerator.new(configuration).generate(
        associations: associations,
        attributes: attributes,
        models: models
      )
    end
  end
end
