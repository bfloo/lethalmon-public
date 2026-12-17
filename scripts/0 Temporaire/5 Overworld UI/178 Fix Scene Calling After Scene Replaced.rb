# Un event qui lance un combat avec $scene.call_scene(Battle::Scene, bi) (autel des orbes, DJ20,
# Agent, Vaelis...) : en fin de combat, Battle::Scene#return_to_last_scene fait
# $scene = Scene_Map.new, une NOUVELLE map pas encore lancée (pas de spriteset). L'ancienne
# Scene_Map finit pourtant son frame : l'event se termine, puis update_scene_calling lit le X (ou le
# clic sur le joueur) resté du dernier frame du combat et appelle call_menu. GamePlay.open_menu ouvre
# le menu sur $scene, la nouvelle map : son @__last_scene n'a pas de spriteset et le menu crashe à la
# fin de son animation d'entrée (NoMethodError `visible=' for nil, Menu#update_entering_animation ;
# Salle Orbe Légendaire map 64, 1.6.16).
#
# Correctif : une Scene_Map qui n'est plus $scene n'appelle plus aucune scène (menu, combat,
# boutique...) ; les demandes en attente restent posées dans $game_temp pour la nouvelle map.
# @note Chaîne d'alias et non prepend : 4 SystemTags/004 DJ26_Slide_State.rb fait un alias_method
#   de update_scene_calling après nous, ce qui boucle à l'infini sur une méthode prepend.
class Scene_Map
  alias_method :fix_replaced_scene_default_update_scene_calling, :update_scene_calling

  # Tell if this map scene was replaced by another scene during the current frame
  # @return [Boolean]
  def replaced_by_another_scene?
    return $scene != self
  end

  def update_scene_calling
    return if replaced_by_another_scene?

    fix_replaced_scene_default_update_scene_calling
  end
  private :update_scene_calling
end
