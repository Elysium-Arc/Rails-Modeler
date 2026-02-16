# frozen_string_literal: true

require_relative "lib/rails_modeler/version"

Gem::Specification.new do |spec|
  spec.name = "rails_modeler"
  spec.version = RailsModeler::VERSION
  spec.authors = ["Mouad Imam"]
  spec.summary = "Generate Mermaid ER diagrams from Rails model associations"
  spec.description = "A Rails engine that introspects ActiveRecord models and db/schema.rb to generate Mermaid ER diagrams via a rake task."
  spec.homepage = "https://github.com/mouad-imam/rails_modeler"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"

  spec.files = Dir["lib/**/*", "LICENSE.txt", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "rails", ">= 6.0"

  spec.add_development_dependency "rspec", "~> 3.0"
  spec.add_development_dependency "rake", "~> 13.0"
end
