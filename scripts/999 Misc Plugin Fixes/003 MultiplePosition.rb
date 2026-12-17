module BattleUI
  module MultiplePosition
    # Tell if the sprite is from a enemy Boss
    # @note Restored after the boss plugin update removed its own copy of this method (used to live in
    #   "1 cc-pokemon-boss-system/3 Battle/01 Scene/0 BattleUI/001 MultiplePosition.rb"). The plugin's own
    #   UI now checks `pokemon.boss? && !pokemon.from_party?` instead, but that only works once `@pokemon`
    #   is set — InfoBar#create_sprites (core PSDK) runs before `self.pokemon=` in #initialize, so our
    #   sprite-creation-time overrides (006 InfoBarBossPatch.rb and friends) still need this lookup against
    #   the already-registered battler in logic rather than the not-yet-set ivar.
    # @return [Boolean]
    def enemy_boss?
      return false unless enemy?
      return false unless @scene.logic.battler(1, position)&.boss?

      return true
    end
  end
end
