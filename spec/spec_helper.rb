# frozen_string_literal: true

require "active_record"
require "rails_modeler"

ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")

ActiveRecord::Schema.define do
  create_table :authors, force: true do |t|
    t.string :name
    t.string :email
    t.timestamps
  end

  create_table :articles, force: true do |t|
    t.string :title
    t.text :body
    t.integer :author_id
    t.timestamps
  end

  create_table :comments, force: true do |t|
    t.text :body
    t.integer :commentable_id
    t.string :commentable_type
    t.timestamps
  end

  create_table :tags, force: true do |t|
    t.string :name
    t.timestamps
  end

  create_table :articles_tags, id: false, force: true do |t|
    t.integer :article_id
    t.integer :tag_id
  end

  create_table :profiles, force: true do |t|
    t.integer :author_id
    t.string :bio
    t.timestamps
  end
end

# Test models
class Author < ActiveRecord::Base
  has_many :articles
  has_one :profile
  has_many :comments, as: :commentable
end

class Article < ActiveRecord::Base
  belongs_to :author
  has_many :comments, as: :commentable
  has_and_belongs_to_many :tags
end

class Comment < ActiveRecord::Base
  belongs_to :commentable, polymorphic: true
end

class Tag < ActiveRecord::Base
  has_and_belongs_to_many :articles
end

class Profile < ActiveRecord::Base
  belongs_to :author
end

RSpec.configure do |config|
  config.before(:each) do
    RailsModeler.reset_configuration!
  end
end
