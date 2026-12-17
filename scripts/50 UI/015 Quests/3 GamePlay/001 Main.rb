module GamePlay
  class QuestUI < BaseCleanUpdate::FrameBalanced
    remove_const :CATEGORIES
    # List of the categories of the quests
    # @return [Array<Symbol>]
    CATEGORIES = %i[primary finished]
    # Initialize the whole Quest UI
    # @param quests [PFM::Quests] the quests to send to the Quest UI
    def initialize(quests = PFM.game_state.quests)
      super()
      @category = :primary # Possible categories are, in order, :primary, :secondary, :finished, :failed
      @quest_deployed = :compact
      @deployed_mode = :descr # Possible modes are :descr, :rewards and :objectives
      @last_key = nil
      @key_counter = 0
      @quests = quests
    end

    def create_base_ui
      @base_ui = UI::OptionsUI.new(@viewport, button_texts)
    end

    # Return the text for the X button
    # @return [String]
    def x_button_text
      hash = { descr: ext_text(9006, 3), objectives: ext_text(9006, 1) }
      return hash[@deployed_mode]
    end
  end
end
