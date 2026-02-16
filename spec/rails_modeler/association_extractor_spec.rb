# frozen_string_literal: true

require "spec_helper"

RSpec.describe RailsModeler::AssociationExtractor do
  let(:extractor) { described_class.new }
  let(:models) { [Author, Article, Comment, Tag, Profile] }

  describe "#extract" do
    subject(:associations) { extractor.extract(models) }

    it "returns a hash keyed by model name" do
      expect(associations.keys).to match_array(%w[Author Article Comment Tag Profile])
    end

    it "extracts has_many associations" do
      author_assocs = associations["Author"]
      has_many_articles = author_assocs.find { |a| a.type == :has_many && a.target == "Article" }

      expect(has_many_articles).not_to be_nil
      expect(has_many_articles.foreign_key).to eq("author_id")
    end

    it "extracts belongs_to associations" do
      article_assocs = associations["Article"]
      belongs_to_author = article_assocs.find { |a| a.type == :belongs_to && a.target == "Author" }

      expect(belongs_to_author).not_to be_nil
    end

    it "extracts has_one associations" do
      author_assocs = associations["Author"]
      has_one_profile = author_assocs.find { |a| a.type == :has_one && a.target == "Profile" }

      expect(has_one_profile).not_to be_nil
    end

    it "extracts has_and_belongs_to_many associations" do
      article_assocs = associations["Article"]
      habtm_tags = article_assocs.find { |a| a.type == :has_and_belongs_to_many && a.target == "Tag" }

      expect(habtm_tags).not_to be_nil
    end

    it "detects polymorphic belongs_to" do
      comment_assocs = associations["Comment"]
      poly = comment_assocs.find { |a| a.polymorphic }

      expect(poly).not_to be_nil
      expect(poly.polymorphic_name).to eq("commentable")
    end

    it "detects polymorphic has_many (as:)" do
      author_assocs = associations["Author"]
      poly_has_many = author_assocs.find { |a| a.type == :has_many && a.target == "Comment" }

      expect(poly_has_many).not_to be_nil
      expect(poly_has_many.polymorphic_name).to eq("commentable")
    end
  end
end
