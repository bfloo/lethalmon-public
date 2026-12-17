class Interpreter
  # Detect if the move reminder can remind a move to the selected pokemon
  # @param mode [Integer] see {GamePlay::Move_Reminder#initialize}
  # @return [Boolean] if the scene can be called
  def can_move_reminder_be_called?(mode = 0)
    var = $game_variables[::Yuki::Var::Party_Menu_Sel]
    return false if var < 0 || var >= $actors.size

    if $actors[var].remindable_skills(mode).any? && !$actors[var].egg?
      move_reminder($actors[var], mode) # On passe bien le mode ici
      return true
    end

    return false
  end

  alias maitre_capacites_appelable? can_move_reminder_be_called?
end
