module PFM
  class GameState
    attr_accessor :lethalmon_state

    on_player_initialize(:lethalmon_state) { @lethalmon_state = {} }
    on_expand_global_variables(:lethalmon_state) do
      @lethalmon_state ||= {}

      $lethalmon_state = @lethalmon_state
    end
  end
end
