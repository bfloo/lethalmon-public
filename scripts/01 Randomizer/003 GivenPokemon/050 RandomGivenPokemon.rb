module PFM
  class Randomizer
    # Randomize a Pokemon given to the player, unless its species is already settled (already randomized,
    # or marked by PFM::Pokemon#keep_species_from_randomizer / PFM::Pokemon#exempt_from_randomizer)
    # @param pkmn [PFM::Pokemon]
    # @return [PFM::Pokemon] the Pokemon the player actually receives
    def randomize_given_pokemon(pkmn)
      return pkmn unless given_pokemon.enabled?

      properties = pkmn.randomizer_properties
      return pkmn if properties.nil? || properties.key?(:species)

      egg_init = {
        is_egg: pkmn.egg?,
        egg_how_obtained: pkmn.memo_text&.last == 31 ? :received : :found
      }
      pkmn = randomize_pokemon(given_pokemon, pkmn, pkmn.shiny?)
      if egg_init[:is_egg]
        text_id = egg_init[:egg_how_obtained] == :received ? 31 : 29
        pkmn.egg_init(egg_init[:egg_how_obtained])
        pkmn.memo_text = [28, text_id]
      end
      return pkmn
    end
  end
end

# Given Pokemon are randomized where events give them (Interpreter), never in PFM::GameState#add_pokemon nor in
# PFM::Storage#store: those also receive Pokemon the player already owns (team swap, daycare, Fusion, PC).
class Interpreter
  module RandomizerGivenPokemon
    # Randomize the Pokemon before adding it, so the event goes on with the Pokemon actually received
    # (received message, nickname, returned value)
    # @param pokemon [PFM::Pokemon]
    # @return [PFM::Pokemon]
    def internal_add_pokemon_final(pokemon)
      return super(PFM.game_state.randomizer.randomize_given_pokemon(pokemon))
    end

    # Randomize the Pokemon before storing it, so the event goes on with the Pokemon actually received
    # @param pokemon [PFM::Pokemon]
    # @return [PFM::Pokemon]
    def internal_store_pokemon_final(pokemon)
      return super(PFM.game_state.randomizer.randomize_given_pokemon(pokemon))
    end
  end
end

Interpreter.prepend(Interpreter::RandomizerGivenPokemon)

module GamePlay
  class Pokemon_Shop
    module Randomizer_Pokemon_Shop
      # Create the initial list from symbol_or_list
      def get_list_item
        super
        @list_item.each do |item|
          next if item[:randomized]

          item[:id] = PFM.game_state.randomizer.randomize_pokemon($randomizer.given_pokemon, PFM::Pokemon.new(item[:id], 1)).id
          item[:randomized] = true
        end
      end

      # Take the good amount of money from the player and some other things
      # @param nb [Integer] the number of items that the player is buying
      def money_checkout(nb)
        display_message(parse_text(11, 29))
        PFM.game_state.lose_money(nb * @list_item[@index][:price])
        pokemon = PFM::Pokemon.generate_from_hash(@list_item[@index])
        pokemon.randomizer_properties[:species] = nil # Randomizer addition
        PFM.game_state.add_pokemon(pokemon)
        @what_was_buyed << @list_item[@index][:id] unless @what_was_buyed.include?(@list_item[@index][:id])
        @shop.remove_from_pokemon_shop(@symbol_or_list, [@list_item[@index][:id]], [@list_item[@index]], [1]) if @symbol_or_list.is_a?(Symbol)
        update_shop_ui_after_buying(@index)
      end
    end
  end
end

GamePlay::Pokemon_Shop.prepend(GamePlay::Pokemon_Shop::Randomizer_Pokemon_Shop)

module Randomizer_GTS
  def open
    return super unless PFM.game_state.randomizer.enabled?

    $scene.display_message_and_wait(ext_text(700, 0))
  end
end

GTS.singleton_class.prepend(Randomizer_GTS)
