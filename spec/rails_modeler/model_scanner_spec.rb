# frozen_string_literal: true

require "spec_helper"

RSpec.describe RailsModeler::ModelScanner do
  let(:configuration) { RailsModeler::Configuration.new }
  let(:scanner) { described_class.new(configuration) }

  describe "#scan" do
    it "returns all ActiveRecord model classes" do
      models = scanner.scan
      model_names = models.map(&:name)

      expect(model_names).to include("Author", "Article", "Comment", "Tag", "Profile")
    end

    it "returns models sorted by name" do
      models = scanner.scan
      expect(models.map(&:name)).to eq(models.map(&:name).sort)
    end

    it "excludes models listed in configuration" do
      configuration.excluded_models = ["Comment", "Tag"]
      models = scanner.scan
      model_names = models.map(&:name)

      expect(model_names).not_to include("Comment", "Tag")
      expect(model_names).to include("Author", "Article")
    end
  end
end
