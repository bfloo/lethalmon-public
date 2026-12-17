module PFM
  class Pokedex
    # Stockage parallèle des espèces vues et capturées hors du dex courant.
    module RegisterAllCapturesPatch
      # Create a new Pokedex object
      # @param game_state [PFM::GameState] game state storing this instance
      def initialize(game_state = PFM.game_state)
        super(game_state)
        reset_non_dex_storage
      end

      # Mark a Creature as captured
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @param form [Integer] the specific form of the Creature
      def mark_captured(db_symbol, form = 0)
        db_symbol = resolve_db_symbol(db_symbol)
        return if db_symbol == :__undef__
        return super(db_symbol, form) if creature_unlocked?(db_symbol)

        @non_dex_captured ||= []
        @non_dex_caught_forms ||= Hash.new(0)

        unless @non_dex_captured.include?(db_symbol)
          @non_dex_captured << db_symbol
          @non_dex_caught_forms[db_symbol] = (1 << form)
        end
        @non_dex_caught_forms[db_symbol] |= (1 << form)
      end

      # Mark a creature as seen
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @param form [Integer] the specific form of the Creature
      # @param forced [Boolean] if the Creature is marked seen even if the Pokedex is disabled
      #                         (Giving Creature before givin the Pokedex).
      def mark_seen(db_symbol, form = 0, forced: false)
        return unless enabled? || forced

        db_symbol = resolve_db_symbol(db_symbol)
        return if db_symbol == :__undef__

        return super(db_symbol, form, forced: forced) if creature_unlocked?(db_symbol)

        @non_dex_seen_forms ||= Hash.new(0)
        @non_dex_seen_forms[db_symbol] |= (1 << form)
      end

      # Has the player caught this Creature
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @param form [Integer] the specific form of the Creature
      # @return [Boolean]
      def creature_caught?(db_symbol, form = false)
        return true if super(db_symbol, form)

        db_symbol = resolve_db_symbol(db_symbol)
        return false if db_symbol == :__undef__

        @non_dex_captured ||= []
        @non_dex_caught_forms ||= Hash.new(0)

        return (@non_dex_caught_forms[db_symbol] & (1 << form)) != 0 if form

        @non_dex_captured.include?(db_symbol)
      end

      # Has the player seen a Creature
      # @param db_symbol [Symbol] db_symbol of the Creature in the database
      # @return [Boolean]
      def creature_seen?(db_symbol, form = false)
        return true if super(db_symbol, form)

        db_symbol = resolve_db_symbol(db_symbol)
        return false if db_symbol == :__undef__

        @non_dex_seen_forms ||= Hash.new(0)

        return (@non_dex_seen_forms[db_symbol] & (1 << form)) != 0 if form

        @non_dex_seen_forms[db_symbol] != 0
      end

      # Complète le payload avec le stockage hors dex.
      # @return [Hash]
      def export_payload
        data = super

        @non_dex_captured ||= []
        @non_dex_caught_forms ||= Hash.new(0)
        @non_dex_seen_forms ||= Hash.new(0)

        data['non_dex_captured'] = @non_dex_captured.map(&:to_s)
        data['non_dex_caught_forms'] = @non_dex_caught_forms.transform_keys(&:to_s)
        data['non_dex_seen_forms'] = @non_dex_seen_forms.transform_keys(&:to_s)

        return data
      end

      # Restaure le stockage hors dex depuis le payload.
      # @param data [Hash]
      def import_payload(data)
        super

        reset_non_dex_storage

        data['non_dex_captured']&.each { |key| @non_dex_captured << key.to_sym }
        data['non_dex_caught_forms']&.each { |key, value| @non_dex_caught_forms[key.to_sym] = value.to_i }
        data['non_dex_seen_forms']&.each { |key, value| @non_dex_seen_forms[key.to_sym] = value.to_i }
      end

      # Vide toutes les entrées, stockage hors dex compris.
      def wipe_all_entries
        reset_non_dex_storage
        super
      end

      private

      # Réinitialise le stockage des captures et vues hors dex courant.
      def reset_non_dex_storage
        @non_dex_captured = []
        @non_dex_caught_forms = Hash.new(0)
        @non_dex_seen_forms = Hash.new(0)
      end
    end

    prepend RegisterAllCapturesPatch
  end
end
