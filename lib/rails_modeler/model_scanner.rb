# frozen_string_literal: true

module RailsModeler
  class ModelScanner
    def initialize(configuration)
      @configuration = configuration
    end

    def scan
      eager_load_models!
      collect_models
    end

    private

    def eager_load_models!
      Rails.application.eager_load! if defined?(Rails) && Rails.application
    end

    def collect_models
      base_class = defined?(ApplicationRecord) ? ApplicationRecord : ActiveRecord::Base

      base_class.descendants.reject do |model|
        model.abstract_class? ||
          @configuration.excluded_models.include?(model.name) ||
          model.name.nil?
      end.sort_by(&:name)
    end
  end
end
