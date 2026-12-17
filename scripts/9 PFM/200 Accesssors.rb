module PFM
  # The game informations and Party management
  #
  # The global object is stored in PFM.game_state
  # @author Nuri Yuri
  class GameState
    # Update the processing of the poison event
    def poison_update
      return unless (@steps - (@steps / 8) * 8) == 0
      return if cant_process_event_tasks?

      psn_event = false
      @actors.each do |pokemon|
        next unless pokemon.poisoned? || pokemon.toxic?
        next if pokemon.ability_db_symbol == :poison_heal
        next if pokemon.ability_db_symbol == :immunity

        $scene.delay_display_call(:display_poison_animation) unless psn_event
        psn_event = true
        pokemon.hp -= (pokemon.toxic? ? 2 : 1)
        $scene.delay_display_call(:display_poison_faint, pokemon) if pokemon.hp <= 0 && $game_switches[::Yuki::Sw::OW_Poison]
        next unless pokemon.hp <= 1 && !$game_switches[::Yuki::Sw::OW_Poison]

        pokemon.hp = 1
        pokemon.cure
        $scene.delay_display_call(:display_poison_end, pokemon)
      end
      nuzlocke.clear_dead_pokemon if nuzlocke.enabled?
    end
  end
end
