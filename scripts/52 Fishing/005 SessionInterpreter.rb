module Fishing
  # Interpreter d'une session de pêche : débite les pas de donjon une fois la Fiber terminée.
  # Dans la Fiber, le display_message de handle_end_dungeon relancerait Scene_Map#update et donc
  # cette Fiber (FiberError).
  class SessionInterpreter < ::Interpreter
    # @return [Boolean]
    def execute_command
      result = super
      apply_deferred_dungeon_steps if @fiber.nil? && @deferred_dungeon_steps.to_i > 0
      return result
    end

    private

    # Pas à débiter après la session
    # @param amount [Integer]
    def defer_dungeon_steps(amount)
      @deferred_dungeon_steps = @deferred_dungeon_steps.to_i + amount.to_i
    end

    # Débite les pas un par un (plafonnés à la limite du donjon). Pendant l'opération, @list et
    # @message_waiting gardent cet interpreter « en cours » pour les updates imbriquées, comme
    # Interpreter#rmxp_message.
    def apply_deferred_dungeon_steps
      steps = @deferred_dungeon_steps
      @deferred_dungeon_steps = 0
      @list = []
      @message_waiting = true
      steps.times { PFM.game_state.apply_dungeon_step }
    ensure
      @message_waiting = false
      @list = nil
    end
  end
end
