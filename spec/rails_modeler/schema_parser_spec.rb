# frozen_string_literal: true

require "spec_helper"

RSpec.describe RailsModeler::SchemaParser do
  let(:parser) { described_class.new }
  let(:fixture_path) { File.expand_path("../../fixtures/schema.rb", __FILE__) }

  describe "#parse" do
    subject(:tables) { parser.parse(fixture_path) }

    it "parses all tables" do
      expect(tables.keys).to include("authors", "articles", "comments", "tags", "profiles")
    end

    it "extracts column names and types for authors" do
      columns = tables["authors"]
      names = columns.map(&:name)

      expect(names).to include("name", "email", "created_at", "updated_at")
    end

    it "extracts correct types" do
      columns = tables["authors"]
      name_col = columns.find { |c| c.name == "name" }
      email_col = columns.find { |c| c.name == "email" }

      expect(name_col.type).to eq("string")
      expect(email_col.type).to eq("string")
    end

    it "extracts integer foreign keys" do
      columns = tables["articles"]
      author_id = columns.find { |c| c.name == "author_id" }

      expect(author_id).not_to be_nil
      expect(author_id.type).to eq("integer")
    end

    it "does not include index entries as columns" do
      columns = tables["articles"]
      names = columns.map(&:name)

      expect(names).not_to include("index_articles_on_author_id")
    end

    it "returns empty hash for non-existent file" do
      result = parser.parse("/nonexistent/schema.rb")
      expect(result).to eq({})
    end
  end
end
