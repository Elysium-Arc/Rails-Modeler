# frozen_string_literal: true

module RailsModeler
  class AssociationExtractor
    Association = Struct.new(:type, :target, :foreign_key, :polymorphic, :polymorphic_name, keyword_init: true)

    def extract(models)
      models.each_with_object({}) do |model, result|
        result[model.name] = extract_associations(model, models)
      end
    end

    private

    def extract_associations(model, known_models)
      known_model_names = known_models.map(&:name)

      model.reflect_on_all_associations.filter_map do |reflection|
        association = build_association(reflection)
        next nil unless association
        next nil unless association.polymorphic || known_model_names.include?(association.target)

        association
      end
    end

    def build_association(reflection)
      if reflection.options[:polymorphic]
        return build_polymorphic_belongs_to(reflection)
      end

      target = resolve_target(reflection)
      return nil unless target

      Association.new(
        type: reflection.macro,
        target: target,
        foreign_key: reflection.foreign_key.to_s,
        polymorphic: false,
        polymorphic_name: reflection.options[:as]&.to_s
      )
    end

    def build_polymorphic_belongs_to(reflection)
      Association.new(
        type: :belongs_to,
        target: nil,
        foreign_key: reflection.foreign_key.to_s,
        polymorphic: true,
        polymorphic_name: reflection.name.to_s
      )
    end

    def resolve_target(reflection)
      reflection.klass.name
    rescue NameError
      nil
    end
  end
end
