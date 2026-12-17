module PFM
  class Pokedex
    # Formes capturées en shiny, par espèce, dans le dex courant comme hors de lui.
    module ShinyStorage
      # Create a new Pokedex object
      # @param game_state [PFM::GameState] game state storing this instance
      def initialize(game_state = PFM.game_state)
        super(game_state)
        reset_shiny_storage
      end

      # Mark a Creature as captured
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @param form [Integer] the specific form of the Creature
      # @param shiny [Boolean] whether the captured Creature was shiny
      def mark_captured(db_symbol, form = 0, shiny: false)
        super(db_symbol, form)
        return unless shiny

        mark_shiny_caught(db_symbol, form)
      end

      # Retient qu'une forme a été obtenue en shiny, sans rien enregistrer d'autre.
      # @param db_symbol [Integer, Symbol]
      # @param form [Integer]
      def mark_shiny_caught(db_symbol, form = 0)
        db_symbol = resolve_db_symbol(db_symbol)
        return if db_symbol == :__undef__

        shiny_storage_for(db_symbol)[db_symbol] |= (1 << stored_shiny_form(db_symbol, form))
      end

      # Rattrape les formes shiny des créatures déjà possédées, aucune n'ayant été
      # tracée avant l'introduction de ce stockage.
      # @param creatures [Enumerable<PFM::Pokemon, nil>]
      def backfill_shiny(creatures)
        creatures.each do |creature|
          next unless creature&.shiny?
          next if creature.egg?

          mark_shiny_caught(creature.db_symbol, creature.form)
        end
      end

      # Le joueur a-t-il capturé cette forme en shiny ?
      # @param db_symbol [Integer, Symbol]
      # @param form [Integer]
      # @return [Boolean]
      def shiny_caught?(db_symbol, form = 0)
        db_symbol = resolve_db_symbol(db_symbol)
        return false if db_symbol == :__undef__

        mask = shiny_storage_for(db_symbol)[db_symbol].to_i
        return mask[stored_shiny_form(db_symbol, form)] == 1
      end

      # Complète le payload avec les formes shiny.
      # @return [Hash]
      def export_payload
        data = super
        reset_shiny_storage unless @shiny_caught_forms

        data['shiny_caught_forms'] = @shiny_caught_forms.transform_keys(&:to_s)
        data['non_dex_shiny_caught_forms'] = @non_dex_shiny_caught_forms.transform_keys(&:to_s)

        return data
      end

      # Restaure les formes shiny depuis le payload.
      # @param data [Hash]
      def import_payload(data)
        super

        reset_shiny_storage

        data['shiny_caught_forms']&.each { |key, value| @shiny_caught_forms[key.to_sym] = value.to_i }
        data['non_dex_shiny_caught_forms']&.each { |key, value| @non_dex_shiny_caught_forms[key.to_sym] = value.to_i }
      end

      # Vide toutes les entrées, formes shiny comprises.
      def wipe_all_entries
        reset_shiny_storage
        super
      end

      private

      # Table des formes shiny où ranger une espèce, selon le périmètre du dex courant.
      # @param db_symbol [Symbol]
      # @return [Hash{Symbol => Integer}]
      def shiny_storage_for(db_symbol)
        reset_shiny_storage unless @shiny_caught_forms

        return creature_unlocked?(db_symbol) ? @shiny_caught_forms : @non_dex_shiny_caught_forms
      end

      # Forme sous laquelle un shiny est rangé, soumise à la même règle de forme
      # transitoire que le reste du stockage.
      # @param db_symbol [Symbol]
      # @param form [Integer]
      # @return [Integer]
      def stored_shiny_form(db_symbol, form)
        return PokedexFormNormalization.base_form_for(db_symbol, form)
      end

      def reset_shiny_storage
        @shiny_caught_forms = Hash.new(0)
        @non_dex_shiny_caught_forms = Hash.new(0)
      end
    end

    prepend ShinyStorage
  end
end
