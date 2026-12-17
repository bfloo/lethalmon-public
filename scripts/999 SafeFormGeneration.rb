module PFM
  # Protège la génération et la calibration de forme quand aucune partie n'est chargée.
  class Pokemon
    # Indique si le terrain du joueur est lisible (Burmy : bâtiment ou herbe).
    # `system_tag` lit la globale `$game_map` directement, alors que les autres
    # prédicats passent par `$env.game_state` : les deux sont donc testés.
    # @return [Boolean]
    def self.terrain_context_available?
      return false unless $env

      game_state = $env.game_state
      return false unless game_state&.game_switches && game_state.game_player && $game_map
      return false unless $game_map.map_id.to_i != 0

      # Teste que la carte est vraiment chargée (variable d'instance @map).
      # Voir le README du Pokédex, section « La génération de forme hors partie ».
      return !$game_map.instance_variable_get(:@map).nil?
    end

    # Indique si le calendrier est lisible (Deerling et Sawsbuck).
    # @return [Boolean]
    def self.calendar_context_available?
      return !$game_switches.nil? && !$game_variables.nil?
    end

    # Indique si le moment de la journée est lisible (Shaymin).
    # @return [Boolean]
    def self.daytime_context_available?
      return false unless $env

      return !$env.game_state&.game_switches.nil?
    end

    native_burmy = FORM_GENERATION[:burmy]
    FORM_GENERATION[:burmy] = proc do
      next @form = 1 unless PFM::Pokemon.terrain_context_available?

      instance_exec(&native_burmy)
    end

    native_deerling_generation = FORM_GENERATION[:deerling]
    FORM_GENERATION[:deerling] = FORM_GENERATION[:sawsbuck] = proc do
      next @form = 0 unless PFM::Pokemon.calendar_context_available?

      instance_exec(&native_deerling_generation)
    end

    # Contrairement à FORM_GENERATION, le repli de FORM_CALIBRATE ne réinitialise
    # pas la forme : elle est déjà persistée dans la sauvegarde du joueur.
    native_deerling_calibrate = FORM_CALIBRATE[:deerling]
    FORM_CALIBRATE[:deerling] = FORM_CALIBRATE[:sawsbuck] = proc do |reason|
      next @form unless PFM::Pokemon.calendar_context_available?

      instance_exec(reason, &native_deerling_calibrate)
    end

    native_shaymin_calibrate = FORM_CALIBRATE[:shaymin]
    FORM_CALIBRATE[:shaymin] = proc do |reason|
      next @form unless PFM::Pokemon.daytime_context_available?

      instance_exec(reason, &native_shaymin_calibrate)
    end
  end
end
