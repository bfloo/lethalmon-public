module UI
  module MoveTeaching
    # UI part displaying the Skill description in the Skill Learn scene
    class SkillDescription < SpriteStack
      # Create informations of the hovered skill
      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, 114, 16, default_cache: :interface)
        create_texts
      end

      # Set the data of the UI
      # @param skill [PFM::Skill]
      def data=(skill)
        super
        update_infos(skill)
      end

      # Set the visibility of the UI
      # @param value [Boolean] new visibility
      def visible=(value)
        super
        @skill_info.visible = value
      end

      # Move the UI (@skill_info is a detached stack, it does not follow automatically)
      # @param delta_x [Integer]
      # @param delta_y [Integer]
      def move(delta_x, delta_y)
        super
        @skill_info.move(delta_x, delta_y)
        return self
      end

      private

      # Update the informations of the Skill
      # @param skill [PFM::Skill]
      def update_infos(skill)
        @skill_info.each { |i| i.data = skill }
      end

      # Init the texts of the skill informations
      def create_texts
        texts = text_file_get(27)
        with_surface(0, 10, 95) do
          add_line(0, texts[3], color: 33).draw_shadow = false # Type
          add_line(1, texts[36],color: 33).draw_shadow = false # Category
          add_line(0, texts[37], color: 33, dx: 1).draw_shadow = false # Power
          add_line(1, texts[39], color: 33, dx: 1).draw_shadow = false # Accuracy
        end
        @skill_info = SpriteStack.new(@viewport)
        @skill_info.with_surface(114, 26, 95) do
          @skill_info.add_line(0, :power_text, 2, type: SymText, color: 32, dx: 1)
          @skill_info.add_line(1, :accuracy_text, 2, type: SymText, color: 32, dx: 1)
          @skill_info.add_line(2, :description, type: SymMultilineText, color: 32).width = 195
          @skill_info[0].draw_shadow = false
          @skill_info[1].draw_shadow = false
          @skill_info[2].draw_shadow = false
        end
        @skill_info.push(114 + 61, 26 + 1, nil, type: TypeSprite)
        @skill_info.push(114 + 61, 26 + 17, nil, type: CategorySprite)
      end
    end
  end
end
