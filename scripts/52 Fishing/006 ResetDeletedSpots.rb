module Fishing
  # Call Scripts qui identifient un spot de pêche (ancien format, nouveau format)
  SPOT_SCRIPTS = ['gp.enter_in_fishing_state', 'start_fishing']
  # Commande Call Script
  SCRIPT_COMMAND = 355

  module_function

  # Réaffiche les spots de pêche supprimés par delete_this_event_forever (anciennes sauvegardes).
  # Seuls les events qui sont des spots de pêche sont touchés ; un ID introuvable est ignoré.
  # Effet à la prochaine entrée sur la map concernée.
  # @return [Integer] nombre de spots réactivés
  def reset_deleted_spots
    deleted = $env.instance_variable_get(:@deleted_events)
    return 0 unless deleted.is_a?(Hash)

    count = 0
    deleted.each do |map_id, events|
      next unless events.is_a?(Hash) && events.value?(true)

      map_events = Yuki::MapLinker.load_map_data(map_id).events || {}
      events.select { |_, state| state }.each_key do |event_id|
        next unless (event = map_events[event_id]) && fishing_spot?(event)

        $env.set_event_delete_state(event_id, map_id, false)
        count += 1
      end
    end
    log_info("#{count} spot(s) de pêche réactivé(s)")
    return count
  end

  # @param event [RPG::Event]
  # @return [Boolean]
  def fishing_spot?(event)
    return Array(event.pages).any? do |page|
      Array(page.list).any? do |command|
        command.code == SCRIPT_COMMAND && SPOT_SCRIPTS.any? { |script| command.parameters[0].to_s.start_with?(script) }
      end
    end
  end
end

class Interpreter
  # Réaffiche les spots de pêche supprimés dans une ancienne sauvegarde
  # @return [Integer] nombre de spots réactivés
  def reset_fishing_spots
    return Fishing.reset_deleted_spots
  end
end
