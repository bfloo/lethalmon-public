module Battle
  class Logic
    # Handler responsive of answering properly statistic changes requests
    class StatChangeHandler < ChangeHandlerBase
      # Array containing all the possible stats
      MOODY_STATS = %i[atk dfe spd dfs ats]
    end
  end
end