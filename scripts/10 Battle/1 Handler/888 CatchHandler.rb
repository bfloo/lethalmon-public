module Battle
  class Logic
    # Handler responsive of answering properly Pokemon catching requests
    class CatchHandler < ChangeHandlerBase
      remove_const :ULTRA_BEAST
      # DB_Symbol of each Ultra-Beast
      # @return [Array<Symbol>]
      ULTRA_BEAST = %i[nihilego buzzwole pheromosa xurkitree celesteela kartana guzzlord poipole
      naganadel stakataka blacephalon necrozma cosmog cosmoem solagaleo lunala]
    end
  end
end