ya = Yuki::Animation
# Wood Hammer — a wooden charge shatters on impact, with a user lunge, target knockback and
# screen shake (4 frames of 195x136).
animation_user = ya.parallel(ya.wait(0.1),
  ya.player(ya.wait(0.1), ya.user_lunge(0.35, 22, -11)),
  ya.player(ya.wait(0.1), ya.target_lunge(0.3, 14, -7)),
  ya.player(ya.wait(0.1), ya.battle_screen_shake(4, 0.07, 3))
)

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.25]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, 0, i * 136, 195, 136), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/wood_hammer', :animation], [:set_rect, 0, 0, 195, 136], [:zoom=, 0], [:set_origin, 130, 106]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/wood_hammer'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# --- Impact burst (00 Helpers/006 ImpactBurst.rb) ---
# A high-power move with recoil: the burst fires immediately, on the very first frame.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.12, count: 20, radius: 60, tone: [0.6, 1, 0.5]))

Battle::MoveAnimation.register_specific_animation(:wood_hammer, :first_use, animation_user, animation_target)
