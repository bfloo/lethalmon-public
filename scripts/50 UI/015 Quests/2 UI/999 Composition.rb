module UI
  module Quest
    # UI Composition of the quest scene
    class Composition < SpriteStack
      # Get the scrollbar element
      # @return [UI::Quest::ScrollBar]
      attr_accessor :scrollbar
      # Get the current state of the button
      # @return [Symbol]
      attr_accessor :button_state

      # Create the Composition of the scene
      # @param viewport [Viewport]
      # @param sub_viewport [Viewport]
      # @param sub_viewport2 [Viewport]
      # @param quests [PFM::Quests]
      def initialize(viewport, sub_viewport, sub_viewport2, quests)
        super(viewport)
        @viewport = viewport
        @sub_viewport = sub_viewport
        @sub_viewport2 = sub_viewport2
        @quests = quests
        @animation_handler = Yuki::Animation::Handler.new
        @category = :primary
        @state = :compact # Possible states being :compact and :deployed
        create_quest_list
        create_frame
        create_category_window
        create_scrollbar
        create_arrow
        create_quest_description
        create_quest_current_objective
        create_quest_objective_list
        update_max_index_scrollbar
        update_scrollbar
      end

      # Change the state in the deployed mode
      # @param mode [Symbol]
      def change_deployed_mode(mode)
        @description.visible = (mode == :descr)
        @objective_list.visible = (mode == :objectives)
      end

      private

      def update_quest_rewards

      end

      def create_quest_rewards
        # Désactivé volontairement
      end

      def create_quest_description
        @description = Text.new(0, @sub_viewport, 32, 63, 267, 16, '', 0, nil, 32)
        @description.draw_shadow = false
        update_quest_description unless current_list.nil?
        @sub_viewport.rect.height = 61
      end

      def create_quest_current_objective
        @current_objective = Text.new(0, @sub_viewport, 27, 129, 272, 16, '', 1, nil, 33)
        @current_objective.draw_shadow = false
        update_quest_current_objective if current_list
      end

      def create_quest_list
        unless @quests.active_quests.empty?
          list = @quests.active_quests.select { |_k, v| data_quest(v.quest_id).is_primary }
          @quest_list_primary = QuestList.new(@viewport, list, :primary) unless list.keys.empty?
        end
        unless @quests.finished_quests.empty?
          @quest_list_finished = QuestList.new(@viewport, @quests.finished_quests, :finished)
          @quest_list_finished.opacity = 0
        end
        # @type [Hash<QuestList>]
        @sym_to_list = { primary: @quest_list_primary, finished: @quest_list_finished}
      end
    end
  end
end
