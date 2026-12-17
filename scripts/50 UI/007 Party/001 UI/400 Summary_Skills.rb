module UI
  # UI part displaying the Skills of the Pokemon in the Summary
  class Summary_Skills < SpriteStack
    private
    # Init the texts of the UI
    def init_texts
      texts = text_file_get(27)
      with_surface(114, 19, 95) do
        add_line(0, texts[3], color: 33).draw_shadow = false # Type
        add_line(1, texts[36], color: 33).draw_shadow = false # Category
        add_line(0, texts[37], dx: 1, color: 33).draw_shadow = false # Power
        add_line(1, texts[39], dx: 1, color: 33).draw_shadow = false # Accuracy
      end
      @move_info = SpriteStack.new(@viewport)
      @move_info.with_surface(114, 19, 95) do
        @move_info.add_line(0, :power_text, 2, type: SymText, color: 32, dx: 1).draw_shadow = false
        @move_info.add_line(1, :accuracy_text, 2, type: SymText, color: 32, dx: 1).draw_shadow = false
        @move_info.add_line(2, :description, type: SymMultilineText, color: 32).width = 195
        @move_info[2].draw_shadow = false
        @move_info[0].x -= 6
        @move_info[1].x -= 6
      end
      @move_info.push(175, 21, nil, type: TypeSprite)
      @move_info.push(175, 21 + 16, nil, type: CategorySprite)
    end
  end

  # UI part displaying a Skill in the Summary_Skills UI
  class Summary_Skill < SpriteStack

    def create_sprites
      # @type [Sprite::WithColor]
      @selector = push(-8, 0, selector_name, type: Sprite::WithColor)
      push(0, 2, nil, type: TypeSprite)
      add_text(34, 0, 110, 16, :name, type: SymText, color: 33).draw_shadow = false
      @pp_text = add_text(34, 16, 110, 16, text_get(27, 32), color: 33)
      @pp_text.draw_shadow = false # PP
      add_text(34, 16, 100, 16, pp_method, 1, type: SymText, color: 32).draw_shadow = false
    end
  end
end