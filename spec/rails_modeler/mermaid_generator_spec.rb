# frozen_string_literal: true

require "spec_helper"

RSpec.describe RailsModeler::MermaidGenerator do
  let(:configuration) { RailsModeler::Configuration.new }
  let(:generator) { described_class.new(configuration) }

  let(:models) { [Author, Article] }
  let(:associations) do
    {
      "Author" => [
        RailsModeler::AssociationExtractor::Association.new(
          type: :has_many, target: "Article", foreign_key: "author_id",
          polymorphic: false, polymorphic_name: nil
        )
      ],
      "Article" => [
        RailsModeler::AssociationExtractor::Association.new(
          type: :belongs_to, target: "Author", foreign_key: "author_id",
          polymorphic: false, polymorphic_name: nil
        )
      ]
    }
  end

  let(:attributes) do
    {
      "authors" => [
        RailsModeler::SchemaParser::Column.new(name: "id", type: "integer"),
        RailsModeler::SchemaParser::Column.new(name: "name", type: "string")
      ],
      "articles" => [
        RailsModeler::SchemaParser::Column.new(name: "id", type: "integer"),
        RailsModeler::SchemaParser::Column.new(name: "title", type: "string"),
        RailsModeler::SchemaParser::Column.new(name: "author_id", type: "integer")
      ]
    }
  end

  describe "#generate" do
    it "starts with erDiagram" do
      output = generator.generate(associations: associations, attributes: attributes, models: models)
      expect(output.lines.first.strip).to eq("erDiagram")
    end

    it "includes entity blocks with attributes" do
      output = generator.generate(associations: associations, attributes: attributes, models: models)

      expect(output).to include("Author {")
      expect(output).to include("string name")
      expect(output).to include("integer id PK")
    end

    it "marks foreign keys" do
      output = generator.generate(associations: associations, attributes: attributes, models: models)

      expect(output).to include("integer author_id FK")
    end

    it "includes relationship lines" do
      output = generator.generate(associations: associations, attributes: {}, models: models)

      expect(output).to include("Author ||--o{ Article")
    end

    it "deduplicates bidirectional associations" do
      output = generator.generate(associations: associations, attributes: {}, models: models)
      relationship_lines = output.lines.select { |l| l.include?("Author") && l.include?("Article") && l.include?("--") }

      expect(relationship_lines.size).to eq(1)
    end

    it "omits attributes when show_attributes is false" do
      configuration.show_attributes = false
      output = generator.generate(associations: associations, attributes: attributes, models: models)

      expect(output).not_to include("Author {")
      expect(output).to include("Author ||--o{ Article")
    end

    context "with polymorphic associations" do
      let(:models) { [Author, Comment] }
      let(:associations) do
        {
          "Author" => [
            RailsModeler::AssociationExtractor::Association.new(
              type: :has_many, target: "Comment", foreign_key: "commentable_id",
              polymorphic: false, polymorphic_name: "commentable"
            )
          ],
          "Comment" => []
        }
      end

      it "labels polymorphic relationships" do
        output = generator.generate(associations: associations, attributes: {}, models: models)

        expect(output).to include("(polymorphic)")
      end
    end

    context "with has_and_belongs_to_many" do
      let(:models) { [Article, Tag] }
      let(:associations) do
        {
          "Article" => [
            RailsModeler::AssociationExtractor::Association.new(
              type: :has_and_belongs_to_many, target: "Tag", foreign_key: "article_id",
              polymorphic: false, polymorphic_name: nil
            )
          ],
          "Tag" => [
            RailsModeler::AssociationExtractor::Association.new(
              type: :has_and_belongs_to_many, target: "Article", foreign_key: "tag_id",
              polymorphic: false, polymorphic_name: nil
            )
          ]
        }
      end

      it "uses many-to-many connector" do
        output = generator.generate(associations: associations, attributes: {}, models: models)

        expect(output).to include("}o--o{")
      end

      it "deduplicates habtm pairs" do
        output = generator.generate(associations: associations, attributes: {}, models: models)
        relationship_lines = output.lines.select { |l| l.include?("--") }

        expect(relationship_lines.size).to eq(1)
      end
    end
  end
end
