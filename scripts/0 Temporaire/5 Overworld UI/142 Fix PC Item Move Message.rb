# In the PC storage box, the "item" display mode (@mode_handler.mode == :item, toggled with R2)
# shows held items instead of Pokemon, and choosing "Move" there actually swaps items
# (action_a_fast_swap calls @selection.move_items_to_cursor when mode == :item, see
# pokemonsdk/scripts/4 Systems/200 Storage/3 GamePlay/003 Inputs.rb).
#
# But GamePlay::PokemonStorage#move_pokemon and #move_selected_pokemon always built their message
# from the Pokemon's name/count, regardless of mode. So moving an item showed "Choisissez où
# déplacer <nom du Pokémon>" instead of naming the item being moved.
#
# Text 9007-9 ("Choose where to move %<name>s.") is generic enough to reuse for a single item by
# passing the item's name instead of the Pokemon's. The plural text 9007-10 hardcodes "Pokemon"
# in every language, so a new generic entry (9007-24) was added to Data/Text/Dialogs/9007.csv for
# the multi-item case.
module GamePlay
  class PokemonStorage
    # Message shown when we want to move several items
    MOVE_SELECTED_ITEM_MESSAGE = [:ext_text, 9007, 24]

    module FixItemMoveMessage
      private

      def move_pokemon
        @moving_pokemon = true
        name = @mode_handler.mode == :item ? @current_pokemon.item_name : @current_pokemon.given_name
        @base_ui.show_win_text(format(send(*MOVE_POKEMON_MESSAGE), name: name))
      end

      def move_selected_pokemon
        @moving_pokemon = true
        message = @mode_handler.mode == :item ? MOVE_SELECTED_ITEM_MESSAGE : MOVE_SELECTED_POKEMON_MESSAGE
        @base_ui.show_win_text(format(send(*message), count: @current_pokemons.size))
      end
    end
    prepend FixItemMoveMessage
  end
end
