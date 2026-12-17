module PFM
  class Wild_Battle
    # Start a battle from a group if a group is found based on block requirements
    # @param group [Studio::Group] group use for battle
    def trigger_battle_by_group(group)
      @fish_battle = group
      @fished = false
    end
  end
end