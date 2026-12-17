module PFM
  class Pokemon
    module BossFlareOptIn
      # Create a new Pokemon with specific parameters
      # @param id [Integer, Symbol] ID of the Pokemon in the database
      # @param level [Integer] level of the Pokemon
      # @param force_shiny [Boolean]
      # @param no_shiny [Boolean]
      # @param form [Integer]
      # @param opts [Hash]
      # @option opts [Boolean] :boss_flare whether this Boss plays its full aura entrance flare
      def initialize(id, level, force_shiny = false, no_shiny = false, form = -1, opts = {})
        super
        @boss_flare = opts[:boss_flare] || false
      end

      # Whether this Boss's aura plays its full entrance flare (charge/impact/camera-zoom/message)
      # the first time it reaches the field, instead of the silent aura-only entrance every other
      # boss gets. Opt in with generate_from_hash(..., boss_flare: true) — reserved for solo
      # legendary-style boss fights (ex: Kyogre), where the spectacle earns its place. A trainer's
      # whole team of mini-bosses (ex: Vaelis) is left off, or the flare would play six times in a row.
      # @return [Boolean]
      def boss_flare?
        return @boss_flare
      end
    end

    prepend BossFlareOptIn
  end
end

module Battle
  class Visual
    module BossAuraFlareGate
      # Keep the persistent Boss aura (glow + rising particles) but skip its entrance flare unless
      # the Boss opted into it (see PFM::Pokemon#boss_flare?). show_boss_aura_on_entry is only ever
      # reached from here (see "1 cc-pokemon-boss-system/3 Battle/02 Visual/003 BossAuraVisual.rb"),
      # so gating this single entry point keeps the rest of the aura feature (color, pulse,
      # particles, KO fade-out, and the plugin's own "already flared this battle" bookkeeping) intact.
      # @param pokemon [PFM::PokemonBattler, nil]
      def show_boss_aura_on_entry(pokemon)
        return super if pokemon&.original&.boss_flare?

        return unless pokemon&.boss? && pokemon.boss_aura

        light_boss_aura(pokemon)
      end
    end

    prepend BossAuraFlareGate
  end
end
