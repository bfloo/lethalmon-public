ya = Yuki::Animation
# Headbutt — a head-butt on the target (4 frames of 104x192), with a user lunge and a layered
# impact burst.
animation_user = ya.user_lunge(0.35, 22, -11)

frame_waits = [[0, 0.085], [1, 0.085], [2, 0.085], [3, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/headbutt', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 1, 1),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/headbutt'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Impact burst layered on top, synced to the head-butt (0.36s animation).
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.15, tone: [1, 0.95, 0.75]))

Battle::MoveAnimation.register_specific_animation(:headbutt, :first_use, animation_user, animation_target)
