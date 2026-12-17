ya = Yuki::Animation
# Fiery Dance — the user dances while igniting, then the flames catch on the target.
#
# Two-phase animation (:user -> :target): frames play on one anchor, then the sprite jumps
# instantly to the next anchor, rescaled accordingly.
animation_target = ya.wait(0.1)

frame_waits_1 = [[0, 0.12], [1, 0.12], [2, 0.12], [3, 0.12], [4, 0.12], [5, 0.12], [6, 0.2]]
sprite_frames_1 = frame_waits_1.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }
frame_waits_2 = [[0, 0.15], [1, 0.15], [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15],
                 [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15], [2, 0.15], [3, 0.15], [4, 0.15], [5, 0.15]]
sprite_frames_2 = frame_waits_2.flat_map { |i, w| [ya.send_command_to(:sprite, :set_rect, i * 104, 0, 104, 192), ya.wait(w)] }

animation_user = ya.player(
  ya.create_sprite(:viewport, :sprite, Sprite, nil, [:load, 'moves/fiery_dance', :animation], [:set_rect, 0, 0, 104, 192], [:zoom=, 0], [:set_origin, 52, 132]),
  ya.resolved(
    ya.particle_zoom(0, :sprite, :user, 0.75, 0.75),
    ya.particle_on_sprite_command(:sprite, :user),
    ya.se_play('moves/fiery_dance'),
    ya.wait(0.1),
    *sprite_frames_1,
    ya.particle_on_sprite_command(:sprite, :target),
    ya.particle_zoom(0, :sprite, :target, 0.75, 0.75),
    *sprite_frames_2
  ),
  ya.dispose_sprite(:sprite)
)

Battle::MoveAnimation.register_specific_animation(:fiery_dance, :first_use, animation_user, animation_target)
