# Fix flash scène de combat avant la transition :
# le fade_out(:transition) de fin de Scene_Map re-freeze Graphics alors que les
# viewports du combat (créés visibles par Battle::Scene.new) sont déjà enregistrés,
# écrasant le screenshot de la map fait par setup_start_battle. Graphics.transition(1)
# (Transition::Base#pre_transition) blende alors combat -> map : flash de 2-3 frames
# à 144 Hz. On neutralise ce fade (comme GamePlay::Menu) : le freeze de
# setup_start_battle (la map) reste actif et le blend devient map -> map, invisible.
class Scene_Map
  private

  def main_end
    @mef_type = :none if $scene.is_a?(Battle::Scene)
    super
  end
end
