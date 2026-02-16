# frozen_string_literal: true

module RailsModeler
  class Configuration
    attr_accessor :excluded_models, :output_path, :show_attributes, :title

    def initialize
      @excluded_models = []
      @output_path = "docs/schema.mmd"
      @show_attributes = true
      @title = "Schema"
    end
  end
end
