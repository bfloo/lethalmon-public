module PFM
  class Pokemon

    # Check evolve condition to evolve in Lancargot
    # @return [Boolean] if the condition is valid
    def elv_carabing
      PFM.game_state.has_pokemon?(616)
    end

    # Check evolve condition to evolve in Limaspeed
    # @return [Boolean] if the condition is valid
    def elv_escargaume
      PFM.game_state.has_pokemon?(588)
    end
  end
end