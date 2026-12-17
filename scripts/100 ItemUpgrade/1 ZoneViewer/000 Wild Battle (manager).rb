module PFM
  class Wild_Battle
    def encounters_at_current_position
      return current_selected_group&.encounters || []
    end
  end
end