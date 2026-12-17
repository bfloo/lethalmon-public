module PFM
  # The class responsible of managing the randomizer plugin
  class Randomizer
    # The class responsible of telling the state of the random abilities mode
    class Abilities
      require 'set'

      # Set the state of the system
      # @param [Boolean]
      attr_writer :enabled

      # Set the randomizer mode
      # @param [Symbol]
      attr_accessor :mode

      # Get the current seed
      # @param [Integer]
      attr_reader :seed

      # Generation 9 abilities: no creature of the game naturally has them, they are kept out of the pool
      GEN9_ABILITIES = Set[
        :lingering_aroma, :seed_sower, :thermal_exchange, :anger_shell, :purifying_salt, :well_baked_body,
        :wind_rider, :guard_dog, :rocky_payload, :wind_power, :zero_to_hero, :commander, :electromorphosis,
        :protosynthesis, :quark_drive, :good_as_gold, :vessel_of_ruin, :sword_of_ruin, :tablets_of_ruin,
        :beads_of_ruin, :orichalcum_pulse, :hadron_engine, :opportunist, :cud_chew, :sharpness,
        :supreme_overlord, :costar, :toxic_debris, :armor_tail, :earth_eater, :mycelium_might, :hospitality,
        :mind_s_eye, :embody_aspect, :toxic_chain, :supersweet_syrup, :tera_shift, :tera_shell,
        :teraform_zero, :poison_puppeteer
      ]

      ABILITIES_BANLIST = Set[:__undef__, :disguise, :malediction_du_neant] | GEN9_ABILITIES

      # Create a new RandomWild object
      # @param game_state [PFM::GameState] game state storing this instance
      def initialize(_game_state = PFM.game_state)
        @enabled = false
        @mode = :shuffle
      end

      # If the system is activated
      # @return [Boolean]
      def enabled?
        @enabled
      end

      # Enable the Random mode
      def enable
        @mode ||= :shuffle
        @enabled = true
        update_every_ability
      end

      # Disable the Random mode
      def disable
        @enabled = false
        update_every_ability
      end

      # Switch between modes
      def switch
        @mode = @mode == :random ? :shuffle : :random
        log_info("The random abilities mode has been switched to #{@mode}.")
        nil
      end

      # Get the list of available abilities for the randomizer to use
      # Built per session, never read from the save: older saves stored a pool made with a previous banlist
      # @return [Array<Studio::Ability>]
      def ability_pool
        return Abilities.ability_pool
      end

      class << self
        # Get the list of available abilities for the randomizer to use
        # @return [Array<Studio::Ability>]
        def ability_pool
          @ability_pool ||= __game_data[:abilities__id].reject { |ability| ABILITIES_BANLIST.include?(ability.db_symbol) }.freeze
        end
      end

      # Triggers `update_ability` for every Pokémon
      def update_every_ability
        log_info('Updating every ability')
        block = proc { |pokemon| pokemon&.update_ability }
        $actors.each(&block)
        $storage.each_pokemon(&block)
        $wild_battle.each_roaming_pokemon(&block)
      end
    end
  end
end
