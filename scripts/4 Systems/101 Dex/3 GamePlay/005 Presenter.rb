# Calculs de présentation propres au Pokédex de Lethalmon.
module PokedexPresentation
  module_function

  # Libellé des groupes d'œufs d'une espèce, à partir de sa forme 0.
  # @param db_symbol [Symbol]
  # @return [String] chaîne vide si l'espèce ou sa forme 0 est absente
  def egg_groups_text(db_symbol)
    creature = data_creature(db_symbol)
    return '' if creature.nil? || creature.db_symbol == :__undef__

    form = creature.forms.find { |candidate| candidate.form == 0 }
    return '' if form.nil? || form.breed_groups.nil?

    return form.breed_groups.uniq.map { |group| ext_text(72, group - 1) }.join(', ')
  end
end

module GamePlay
  class Dex
    # Propriétés du Pokémon exposées à la fiche du Pokédex.
    module PokemonExt
      # Libellé complet des groupes d'œufs, préfixe compris, pour la fiche.
      # @return [String]
      def pokedex_egg_groups
        return ext_text(72, 15) + PokedexPresentation.egg_groups_text(db_symbol)
      end
    end
  end
end

module GamePlay
  class Dex
    class Presenter
      # Restreint les formes affichées à celles qui existent réellement,
      # en recherchant par numéro de forme et non par position dans le tableau.
      module ExistingFormsOnly
        # Resolve the form to display for a creature in the current dex state: the first seen
        # form, prioritising the preferred form when it has been seen.
        # Repli sur la forme 0 quand la forme résolue par le moteur n'existe pas dans les
        # données Studio (voir « Les formes et leur numérotation » dans le README).
        # @param db_symbol [Symbol]
        # @param preferred_form [Integer, nil] form to prioritise when seen
        # @return [Integer]
        def displayed_form(db_symbol, preferred_form = nil)
          form = super
          form = 0 unless form_exists?(db_symbol, form)
          return form unless @pokedex.show_form?(db_symbol)

          return caught_form_instead_of(db_symbol, form, preferred_form)
        end

        # Build the list of selectable forms for a creature (cycled with X in the info view).
        # @param pokemon [PFM::Pokemon]
        # @return [Array<Hash>] array of { form:, gender:, name: } (empty when there is no real choice)
        def form_options(pokemon)
          db_symbol = pokemon.db_symbol
          seen_bitmask = @pokedex.form_seen(db_symbol)
          return [] if seen_bitmask == 0

          return seen_form_options_by_number(db_symbol, seen_bitmask, data_creature(db_symbol))
        end

        # @param pokemon [PFM::Pokemon]
        # @return [Boolean] whether the displayed form has been caught shiny
        def shiny_caught?(pokemon)
          return @pokedex.shiny_caught?(pokemon.db_symbol, pokemon.form)
        end

        # Configure a reusable Pokemon object to represent a dex creature entry.
        # @param pokemon [PFM::Pokemon] reused display object (mutated in place)
        # @param creature [Studio::Dex::CreatureInfo]
        # @return [PFM::Pokemon] the same object, configured
        def configure_creature(pokemon, creature)
          result = super
          force_displayed_form(pokemon, displayed_form(creature.db_symbol, creature.form))

          return result
        end

        private

        # `form=` recalibre aussitôt les formes conditionnelles (mode Zen, météo,
        # saison), ce qui rend inaffichables des formes pourtant vues. Le Pokédex
        # est une visionneuse : il pose la forme demandée sans passer par la règle
        # de jeu.
        # @param pokemon [PFM::Pokemon]
        # @param form [Integer]
        def force_displayed_form(pokemon, form)
          pokemon.instance_variable_set(:@form, form)
        end

        # Une espèce capturée doit apparaître capturée : si la forme résolue n'a été que vue
        # alors qu'une autre a été capturée (Aegislash dont la forme 0 est la forme Blade du
        # combat, Exeggutor capturé seulement en forme d'Alola…), on montre la forme capturée,
        # la forme préférée du dex en priorité. Les formes seulement vues restent accessibles
        # avec X dans la fiche.
        # @param db_symbol [Symbol]
        # @param form [Integer] forme résolue d'après les formes vues
        # @param preferred_form [Integer, nil] forme de l'entrée du dex
        # @return [Integer]
        def caught_form_instead_of(db_symbol, form, preferred_form)
          caught_mask = @pokedex.form_caught(db_symbol).to_i
          return form if caught_mask == 0 || caught_mask[form] == 1

          candidates = [preferred_form, *0..MAX_SELECTABLE_FORM].compact.uniq
          caught = candidates.find { |candidate| caught_mask[candidate] == 1 && form_exists?(db_symbol, candidate) }
          return caught || form
        end

        # Indique si la forme existe réellement dans les données Studio.
        # @param db_symbol [Symbol]
        # @param form [Integer, nil]
        # @return [Boolean]
        def form_exists?(db_symbol, form)
          return false if db_symbol.nil? || form.nil?

          return data_creature(db_symbol).forms.any? { |candidate| candidate.form == form }
        end

        # Liste les options de formes vues, chaque forme étant cherchée par son numéro.
        # @param db_symbol [Symbol]
        # @param seen_bitmask [Integer] masque des formes vues (bit[form] == 1)
        # @param creature_data [Studio::Creature] données résolues de l'espèce
        # @return [Array<Hash>] { form:, gender:, name: } — même format que le moteur
        def seen_form_options_by_number(db_symbol, seen_bitmask, creature_data)
          options = []
          0.upto([seen_bitmask.bit_length - 1, MAX_SELECTABLE_FORM].min) do |form_id|
            next unless seen_bitmask[form_id] == 1

            form_data = creature_data.forms.find { |candidate| candidate.form == form_id }
            next unless form_data

            form_name = data_creature_form(db_symbol, form_id).form_name
            options << { form: form_id, gender: 0, name: form_name }
            options << { form: form_id, gender: 2, name: "#{form_name} ♀" } if gender_variant?(form_data)
          end

          return options
        end
      end

      prepend ExistingFormsOnly
    end
  end
end
