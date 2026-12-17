module Fishing
  # Redirige les anciens spots (timer + comptage des appuis) vers start_fishing, sans toucher aux
  # maps. Pool déduit de l'event : handle_battle_group_a => :a, _b => :b, sinon :tutorial.
  # À supprimer une fois tous les spots passés à start_fishing.
  module LegacyBridge
    ENABLED = true
    # Call Script caractéristique de la page d'action d'un ancien spot
    CAST_SCRIPT = 'gp.enter_in_fishing_state'
    # Commande « Timer » (timer du mashing)
    TIMER_CODE = 124
    # Commande Call Script
    SCRIPT_CODE = 355
    # Call Script des anciennes pages de combat => pool
    POOL_SCRIPTS = {
      'handle_battle_group_a' => :a,
      'handle_battle_group_b' => :b
    }
    # Pool des anciens spots sans page de combat
    FALLBACK_POOL = :tutorial

    module_function

    # @param list [Array<RPG::EventCommand>, nil]
    # @return [Boolean]
    def legacy_list?(list)
      return false unless list.is_a?(Array)

      cache = map_cache
      return cache.fetch(list) do
        cache[list] = list.any? { |command| command.code == TIMER_CODE } &&
                      list.any? { |command| command.code == SCRIPT_CODE && command.parameters[0] == CAST_SCRIPT }
      end
    end

    # Résultats de legacy_list? pour la map courante (vidé à chaque changement de map)
    # @return [Hash{Array => Boolean}]
    def map_cache
      key = [$game_map.object_id, $game_map.map_id]
      return @legacy_lists if @cache_key == key

      @cache_key = key
      return @legacy_lists = {}.compare_by_identity
    end

    # @param event_id [Integer]
    # @return [Array<RPG::EventCommand>]
    def replacement_list(event_id)
      pool = pool_for(event_id)
      log_info("Spot de pêche legacy #{event_id} (map #{$game_map.map_id}) redirigé vers start_fishing(:#{pool})")
      return [command(SCRIPT_CODE, ["start_fishing(:#{pool})"]), command(0, [])]
    end

    # @param event_id [Integer]
    # @return [Symbol]
    def pool_for(event_id)
      pages = $game_map.events[event_id]&.event&.pages || []
      pages.each do |page|
        page.list.each do |command|
          next unless command.code == SCRIPT_CODE

          pool = POOL_SCRIPTS[command.parameters[0].to_s.strip]
          return pool if pool
        end
      end
      return FALLBACK_POOL
    end

    # @param code [Integer]
    # @param parameters [Array]
    # @return [RPG::EventCommand]
    def command(code, parameters)
      command = RPG::EventCommand.new
      command.code = code
      command.indent = 0
      command.parameters = parameters
      return command
    end
  end
end

# Remplace à la volée la liste d'un ancien spot (cf. Fishing::LegacyBridge)
module InterpreterFishingLegacyBridge
  def setup(list, event_id, block = nil)
    if block.nil? && event_id.to_i > 0 && Fishing::LegacyBridge::ENABLED && Fishing::LegacyBridge.legacy_list?(list)
      list = Fishing::LegacyBridge.replacement_list(event_id)
    end
    super(list, event_id, block)
  end
end

Interpreter.prepend(InterpreterFishingLegacyBridge)
