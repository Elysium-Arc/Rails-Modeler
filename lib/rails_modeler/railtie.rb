# frozen_string_literal: true

module RailsModeler
  class Railtie < ::Rails::Railtie
    rake_tasks do
      load File.expand_path("../../tasks/rails_modeler.rake", __dir__)
    end
  end
end
