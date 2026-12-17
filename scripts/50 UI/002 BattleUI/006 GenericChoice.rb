

module BattleUI
  # Class that allow a choice do be made
  #
  # The object tells the player validated on #validated? and the result is stored inside #result
  #
  # The object should be updated through #update otherwise no validation is possible
  #
  # When result was taken, the scene should call #reset to undo the validated state
  #
  # The goal of this class is to provide the cursor handling. You have to define the buttons!
  # Here's the list of methods you should define
  #   - create_buttons
  #   - create_sub_choice (add the subchoice as a stack item! & store it in @sub_choice)
  #   - validate (set the result to the proper value)
  #   - update_key_index
  #
  # To allow flexibility (sub actions) this generic choice allow you to define a "sub generic" choice
  # that only needs to responds to #update, #reset and #done? in @sub_choice
  class GenericChoice < UI::SpriteStack
    include UI
    include HideShow
    include GoingInOut
    # Creates the go_out animation
    # @return [Yuki::Animation::TimedAnimation]
    def go_out_animation
      ya = Yuki::Animation
      root = ya.send_command_to(@cursor, :stop_animation)
      root.play_before(ya.move_discreet(0.1, self, 0, y, @viewport.rect.width + 100, y)) # +100 rajouté pour sortir le curseur de l'écran
      return root
    end

    # Garde-fou de diagnostic : signale (en mode debug uniquement) un rejeu du SE de curseur
    # alors que l'index sélectionné n'a pas changé depuis le dernier appel. C'est la signature
    # exacte du bug de boucle audio corrigé dans SkillChoice#update_key_index ; ce hook permet de
    # détecter une régression ou un cas similaire ailleurs sans dépendre de l'absence du symptôme.
    def play_cursor_se
      log_debug("[#{self.class}] play_cursor_se rejoué sans changement d'index (@index=#{@index}) : possible boucle de SE curseur.") if @__last_cursor_se_index == @index
      @__last_cursor_se_index = @index
      super
    end
  end
end