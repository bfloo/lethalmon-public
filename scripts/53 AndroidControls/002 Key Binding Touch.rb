# Menu des touches utilisable au tactile (#15). Sur Android, en attente d'une nouvelle touche,
# PSDK ne lisait que le clavier physique : sans clavier, impossible d'en sortir (softlock).
# Un bouton tactile appuyé pendant l'attente prend maintenant la touche choisie, par échange :
# choisir A puis appuyer sur le bouton b => b fait A et le bouton a récupère l'ancien rôle de b.
# Toute touche PSDK ayant déjà un bouton tactile, une simple affectation serait refusée
# (« déjà assignée »). Appuyer sur le bouton qui fait déjà cette touche, ou sur le bouton
# Touches, annule. Clavier et manette physiques restent gérés par PSDK.
if PSDK_PLATFORM == :android && defined?(LiteRGSS::TouchOverlay)
  module GamePlay
    class KeyBinding
      module TouchBinding
        def update_inputs
          return super unless @ui.blinking && @cool_down <= 0

          return action_b_blink if AndroidTouch.key_binding_requested?

          button = AndroidTouch::Overlay.consume_pressed_button
          return bind_touch_scancode(AndroidTouch::Overlay.own_scancode(button)) if button && @ui.key_index < 4

          return super
        end

        private

        # Lethalmon's "Réinitialiser" (Y, 050 KeyBinding_Pages.rb) restores one key: if its default
        # touch button had been swapped to another key, that key gets back the button this one had,
        # so no touch button ends up driving two keys
        def reset_current_row_to_default
          key = @ui.current_row_key
          before = Input::Keys[key].dup
          super
          return if Input::Keys[key] == before

          scancodes = AndroidTouch.scancodes
          default_code = scancodes.find { |code| Input::Keys[key].include?(code) }
          previous_code = scancodes.find { |code| before.include?(code) }
          return if !default_code || !previous_code || default_code == previous_code

          Input::Keys.each do |other_key, codes|
            codes.map! { |code| code == default_code ? previous_code : code } unless other_key == key
          end
          @ui.update
        end

        def action_a_sel
          super
          # The touch press that opened the wait must not be taken as the new key
          AndroidTouch::Overlay.consume_pressed_button
        end

        # Give the current key to the pressed touch button, swapping it with the button that had it
        # @param scancode [Integer] the pressed touch button's own scancode
        def bind_touch_scancode(scancode)
          bound = Input::Keys[@ui.current_key]
          current = AndroidTouch.scancodes.find { |code| bound.include?(code) }
          if current
            swap_scancodes(current, scancode) if current != scancode
          else
            # Touche sans bouton tactile (L2, HOME...) : le bouton quitte sa touche pour la case choisie
            previous = bound[@ui.current_key_index]
            swap_scancodes(scancode, previous)
            bound[@ui.current_key_index] = scancode
          end
          @ui.update
        ensure
          action_b_blink
          @cool_down = 10
        end

        # Exchange two scancodes everywhere in Input::Keys
        # @param first [Integer]
        # @param second [Integer]
        def swap_scancodes(first, second)
          Input::Keys.each_value do |codes|
            codes.map! do |code|
              next second if code == first
              next first if code == second

              next code
            end
          end
        end
      end
      prepend TouchBinding
    end
  end
end
