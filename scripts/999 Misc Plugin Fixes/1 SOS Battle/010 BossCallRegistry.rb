module SOSBattles
  # Configuration registry for forced boss SOS calls: ties a boss_effects symbol to the bar
  # threshold that triggers it and the block that builds the reinforcement. Wires the symbol to
  # Battle::Effects::Boss::BossCall automatically, so a game creator only ever calls #register.
  module BossCallRegistry
    extend Battle::Effects::Boss::BarThresholdRegistry

    class << self
      # Register a forced SOS call usable as a boss_effects: [...] symbol.
      # @param db_symbol [Symbol] symbol to reference in boss_effects: [...]
      # @param at_bars_remaining [Integer] bar count at or below which the call fires
      # @param force_mega_evolve [Boolean] whether the reinforcement Mega Evolves (with its
      #   animation) the moment it lands, regardless of held item — see PFM::Pokemon#force_mega_evolve!
      # @param force_weather [Symbol, nil] weather the reinforcement sets the moment it lands (ex:
      #   :hail), if the field allows it — a purely scripted flourish, independent of whatever
      #   ability the reinforcement actually has
      # @yieldreturn [PFM::Pokemon] the reinforcement, typically built with PFM::Pokemon.generate_from_hash
      def register(db_symbol, at_bars_remaining:, force_mega_evolve: false, force_weather: nil, &build)
        raise "SOS boss call #{db_symbol}: a build block is required" unless build

        store_bar_threshold(db_symbol, Battle::Effects::Boss::BossCall, at_bars_remaining: at_bars_remaining,
                             build: build, force_mega_evolve: force_mega_evolve, force_weather: force_weather)
      end
    end
  end
end
