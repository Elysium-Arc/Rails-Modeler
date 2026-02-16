# frozen_string_literal: true

namespace :rails_modeler do
  desc "Generate Mermaid ER diagram from model associations"
  task generate: :environment do
    diagram = RailsModeler.generate
    output_path = RailsModeler.configuration.output_path

    FileUtils.mkdir_p(File.dirname(output_path))
    File.write(output_path, diagram)

    puts "Mermaid ER diagram written to #{output_path}"
    puts diagram
  end
end
