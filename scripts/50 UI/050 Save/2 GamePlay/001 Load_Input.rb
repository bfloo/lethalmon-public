module GamePlay
  class Load
    private

    # Handles the "Y" action, typically for deleting a save file.
    #
    # This method sets the choice window class, plays a decision sound effect,
    # and displays a warning message asking the user to confirm deletion of a save file.
    # If the user confirms (selects the first option), it deletes the selected save file,
    # reloads all save data, updates sign data, and displays a confirmation message.
    # Finally, it resets the choice window class to nil.
    #
    # @return [void]
    def action_y
      $choice_window_class = Lethalmon::ChoiceWindow
      play_decision_se
      save_warning = display_message(text_get(25, 28), 2, ext_text(311110, 1), ext_text(311110, 2))
      if save_warning.zero?
        second_confirm = display_message(text_get(25, 44), 2, ext_text(311110, 1), ext_text(311110, 2))
        if second_confirm.zero?
          Save.delete(@index + 1)
          @all_saves = load_all_saves
          load_sign_data
          display_message(text_get(25, 29))
        end
      end
      $choice_window_class = nil
    end
  end
end
