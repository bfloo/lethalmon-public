# Announce the Zacian/Zamazenta After You bond (AfterYouBond, registered in
# scripts/7 Command_Interpreter/2 Launch_Battle/4 Legendary_PostGame/500 Zacian_Zamazenta.rb) so the
# player understands why Zamazenta always attacks right after Zacian.
# @note show_message, not show_event_message: the latter (scripts/10 Battle/000 Show_Event_Message.rb)
#   animates an enemy TRAINER sprite sliding in — battler_sprite(1, -1) — which doesn't exist in this
#   wild boss battle and crashes with a nil sprite.
# @note ext_text(1, 44), not parse_text(110_000, ...): Data/Text/Dialogs/1.csv is this project's own
#   "external" text catalog (ex: Data/Events/Battle/00500 Giratina.rb).
Battle::Scene.register_event(:pre_battle_begin) do |scene|
  scene.show_message("1, 44")
end
