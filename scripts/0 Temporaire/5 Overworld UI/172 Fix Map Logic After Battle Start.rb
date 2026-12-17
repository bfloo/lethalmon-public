# Scene_Map#update runs auto_transfert_update through Graphics::FPSBalancer#run, which repeats it
# once per 1/60 s elapsed since the previous frame: after a hitch, the whole map logic (map, events,
# map interpreter) runs several times in a single frame.
#
# When an event starts a battle (call_battle_wild -> $scene = Battle::Scene.new), the interpreter
# only holds for @wait_count = 2 updates. A third balanced iteration in the same frame resumes the
# event although the battle has not been played yet: its "after battle" branches read the BT_*
# switches left by the previous battle (BT_Victory -> pick_item, BT_Player_Flee -> "s'est enfui" +
# delete_this_event_forever...), and a message shown there goes to $scene.display_message, i.e. the
# Battle::Scene whose graphics are not created yet (main_begin) -> Visual#update on @weather nil.
#
# Fix: once the scene has switched, the remaining balanced iterations of the frame do nothing, so the
# event resumes after the battle as intended.
module FixMapLogicAfterBattleStart
  private

  # Section of the update where we ensure that the game player is transfering correctly
  def auto_transfert_update
    return unless $scene == self

    super
  end
end

Scene_Map.prepend(FixMapLogicAfterBattleStart)
