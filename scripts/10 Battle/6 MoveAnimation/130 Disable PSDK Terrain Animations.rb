# =============================================================================
# 130 Disable PSDK Terrain Animations.rb
#
# PSDK 26.58 a introduit son propre système d'animation de terrain
# (UI::TerrainAnimation + les classes enregistrées ElectricTerrainAnimation,
# GrassyTerrainAnimation, ...) qui charge un battleback dans
# `visual.background.terrain_sprite` et le fait apparaître en fondu.
#
# Lethalmon utilise sa propre implémentation (UI::TerrainSprite, cf.
# `scripts/10 Battle/6 MoveAnimation/`), branchée sur Battle::Visual#
# show_terrain_animation. On neutralise donc le pipeline natif pour éviter que
# les deux systèmes se superposent.
# =============================================================================
module UI
  class TerrainAnimation
    # Neutralise le déclenchement des animations de terrain natives.
    module LethalmonDisableNativeTerrain
      # @param _terrain [Symbol]
      # @param _last_terrain [Symbol]
      # @return [void]
      def show_terrain_animation(_terrain, _last_terrain = :none)
        # no-op : géré par UI::TerrainSprite
      end

      # @return [void]
      def init_terrain_animation
        # no-op : géré par UI::TerrainSprite
      end

      # @return [void]
      def dispose_current_animation
        @db_symbol = :none
      end
    end

    prepend LethalmonDisableNativeTerrain
  end
end
