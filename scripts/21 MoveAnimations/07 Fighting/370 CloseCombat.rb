ya = Yuki::Animation
# Close Combat — a rapid flurry of melee hits, sprite-sheet driven, with a double lunge so the
# user's movement doesn't go static during the 1.3s of strikes.
animation_user = ya.player(ya.user_lunge(0.35, 22, -11), ya.user_lunge(0.35, 22, -11))

frame_waits = [[0, 0.1], [1, 0.1], [2, 0.1], [3, 0.1], [4, 0.1], [5, 0.1], [6, 0.1], [7, 0.1],
               [8, 0.1], [9, 0.1], [10, 0.1], [11, 0.1], [12, 0.1]]
sprite_frames = frame_waits.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_target = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/close_combat', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :target),
    ya.se_play('moves/close_combat'),
    ya.wait(0.1),
    *sprite_frames
  ),
  ya.dispose_sprite(:sprite)
)

# Impact burst timed to the first wave of hits.
animation_target = ya.parallel(animation_target, ya.impact_burst(:target, delay: 0.35, tone: [1, 0.65, 0.2]))

Battle::MoveAnimation.register_specific_animation(:close_combat, :first_use, animation_user, animation_target)
