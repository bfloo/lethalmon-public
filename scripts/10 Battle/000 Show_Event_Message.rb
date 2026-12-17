module Battle
  class Scene
    # Here we will define utility function on the visual because we call something that does not exist quite often
    # It's highly recommanded that you make a script that add this function to Battle::Scene instead of doing it here
    # We can't just add this to PSDK by default because all games are different!
    def show_event_message(*messages)
      ya = Yuki::Animation
      visual.lock do
        sp = visual.battler_sprite(1, -1) # Trainer sprites are in negative part: -1 = 1st trainer sprite
        # => Show enemy trainer sprite
        animation_to_left = ya.player(ya.move(0.4, sp, 320 + sp.width, sp.y, 290, sp.y))
        animation_to_left.start
        visual.animations << animation_to_left
        visual.hide_team_info
        visual.wait_for_animation

        # => Show all messages
        messages.each do |message|
          # Tell message box to let player read
          message_window.blocking = true
          message_window.wait_input = true
          # Actually show the message
          display_message_and_wait(message)
        end

        # => Hide enemy trainer sprite
        animation_to_right = ya.player(ya.move(0.4, sp, 290, sp.y, 320 + sp.width, sp.y))
        animation_to_right.start
        visual.animations << animation_to_right
        visual.show_team_info
        visual.wait_for_animation
      end
    end

    # Here we will define utility function on the visual because we call something that does not exist quite often
    # It's highly recommanded that you make a script that add this function to Battle::Scene instead of doing it here
    # We can't just add this to PSDK by default because all games are different!
    def show_message(*messages)
      # => Show all messages
      messages.each do |message|
        # Tell message box to let player read
        message_window.blocking = true
        message_window.wait_input = true
        # Actually show the message
        display_message_and_wait(message)
      end
    end
  end
end